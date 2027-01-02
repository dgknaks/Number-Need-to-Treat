# 95% CIs for NNT (ORR/MPR, 24-month OS) and NNH (grade >=3 TRAE).
# Reads data/cards.csv and data/per_arm_n.csv; writes data/ci_results.csv.
# Methods: Newcombe hybrid score CI for the risk difference (Stat Med 1998), inverted to NNT/NNH
# (Altman, BMJ 1998); HR-based 24-month NNT after Altman and Andersen (BMJ 1999).
# Run from the repository root: Rscript R/ci_compute.R
cards <- read.csv("data/cards.csv", stringsAsFactors = FALSE, check.names = FALSE, na.strings = c("", "NA"))
nn <- read.csv("data/per_arm_n.csv", stringsAsFactors = FALSE, check.names = FALSE, na.strings = c("", "NA"))
HR <- list(`1` = c(0.74, 0.62, 0.89), `2` = c(0.75, 0.62, 0.90), `4` = c(0.67, 0.55, 0.82), `5` = c(0.79, 0.64, 0.97),
  `6` = c(0.64, 0.46, 0.90), `7` = c(0.70, 0.57, 0.85), `8` = c(0.71, 0.61, 0.81), `9` = c(0.76, 0.67, 0.85),
  `11` = c(0.74, 0.66, 0.84), `12` = c(0.73, 0.60, 0.88), `13` = c(0.78, 0.67, 0.91), `14` = c(0.79, 0.66, 0.95),
  `15` = c(0.85, 0.70, 1.04), `16` = c(0.78, 0.63, 0.96), `17` = c(0.79, 0.63, 0.99), `18` = c(0.75, 0.64, 0.88),
  `19` = c(0.86, 0.75, 0.98), `20` = c(0.66, 0.52, 0.85), `21` = c(0.76, 0.65, 0.89), `22` = c(0.79, 0.65, 0.96),
  `23` = c(0.85, 0.71, 1.02), `24` = c(0.85, 0.73, 1.00), `25` = c(0.37, 0.24, 0.57), `26` = c(0.66, 0.44, 0.99), `27` = c(0.73, 0.53, 0.99),
  `29` = c(0.70, 0.49, 1.01), `30` = c(0.72, 0.57, 0.90))
z <- 1.959964
wilson <- function(x, n) {
  p <- x / n; d <- 1 + z^2 / n; c <- p + z^2 / (2 * n); h <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2))
  c((c - h) / d, (c + h) / d)
}
newcombe <- function(p1, n1, p2, n2) {
  w1 <- wilson(p1 * n1, n1); w2 <- wilson(p2 * n2, n2); d <- p1 - p2
  c(d, d - sqrt((p1 - w1[1])^2 + (w2[2] - p2)^2), d + sqrt((w1[2] - p1)^2 + (p2 - w2[1])^2))
}
ce <- function(x) if (abs(x) < 1e-12) "∞" else as.character(ceiling(1 / abs(x) - 1e-9))
fmt <- function(d, lo, hi, pos = "NNTB", neg = "NNTH") {
  if (lo >= 0 && d > 0) return(sprintf("%s (%s to %s)", ce(d), ce(hi), ce(lo)))
  if (hi < 0) return(sprintf("%s %s (%s to %s)", neg, ce(d), ce(lo), ce(hi)))
  pt <- if (d > 0) ce(d) else if (d < 0) paste(neg, ce(d)) else "∞"
  sprintf("%s (%s %s to ∞ to %s %s)", pt, pos, ce(hi), neg, ce(lo))
}
f1 <- function(x) sprintf("%.1f", x)
pp <- function(v) sprintf("%s (%s to %s)", f1(100 * v[1]), f1(100 * v[2]), f1(100 * v[3]))
OS_ITT <- list(`5` = c(210, 209), `20` = c(336, 165))
# ORR denominators that differ from the efficacy n (patients with measurable disease)
ORR_N <- list(`30` = c(280, 283))
keys <- c("id", "trial", "regimen", "population", "ORR_diff_pp", "ORR_NNT_95CI", "TRAE_diff_pp", "NNH_95CI", "OS24_obs_diff_pp",
  "OS24_obs_NNT", "OS24_AA_diff_pp", "OS24_AA_NNT_95CI", "OS24_binom_NNT_95CI")
out <- lapply(seq_len(nrow(cards)), function(k) {
  r <- cards[k, ]; i <- r$id; n <- nn[nn$id == i, ]
  row <- setNames(as.list(rep("", length(keys))), keys)
  row$id <- i; row$trial <- r$trial; row$regimen <- r$regimen; row$population <- r$biomarker
  ni <- n$n_io_efficacy; nc <- n$n_control_efficacy
  on <- ORR_N[[as.character(i)]]; if (is.null(on)) on <- c(ni, nc)
  if (!is.na(r$ORR_io) && !is.na(ni)) {
    v <- newcombe(r$ORR_io / 100, on[1], r$ORR_c / 100, on[2])
    row$ORR_diff_pp <- pp(v)
    row$ORR_NNT_95CI <- if (v[1] > 0) fmt(v[1], v[2], v[3]) else sprintf("NB; diff CI %s to %s pp", f1(100 * v[2]), f1(100 * v[3]))
  }
  if (!is.na(r$TRAE_io) && !is.na(n$n_io_safety)) {
    v <- newcombe(r$TRAE_io / 100, n$n_io_safety, r$TRAE_c / 100, n$n_control_safety)
    row$TRAE_diff_pp <- pp(v)
    row$NNH_95CI <- if (v[1] > 0) fmt(v[1], v[2], v[3], pos = "NNTH", neg = "NNTB") else
      sprintf("NEH (fewer events; diff %s pp, CI %s to %s)", f1(100 * v[1]), f1(100 * v[2]), f1(100 * v[3]))
  }
  s <- r$OS24_c; h <- HR[[as.character(i)]]
  if (!is.null(h) && !is.na(s)) {
    S <- s / 100; v <- c(S^h[1] - S, S^h[3] - S, S^h[2] - S)
    row$OS24_obs_NNT <- if (is.na(r$s_OS24)) "" else as.character(r$s_OS24)
    row$OS24_AA_NNT_95CI <- fmt(v[1], v[2], v[3]); row$OS24_AA_diff_pp <- pp(v)
    row$OS24_obs_diff_pp <- f1(r$OS24_io - s)
  }
  o <- OS_ITT[[as.character(i)]]; if (is.null(o)) o <- c(ni, nc)
  if (!is.na(s) && !is.na(r$OS24_io) && !is.na(ni)) {
    v <- newcombe(r$OS24_io / 100, o[1], s / 100, o[2])
    row$OS24_binom_NNT_95CI <- if (v[1] > 0) fmt(v[1], v[2], v[3]) else "NB"
  }
  row
})
res <- do.call(rbind, lapply(out, function(x) as.data.frame(x, stringsAsFactors = FALSE)))
con <- file("data/ci_results.csv", open = "w", encoding = "UTF-8")
write.csv(res[, keys], con, row.names = FALSE, na = "")
close(con)

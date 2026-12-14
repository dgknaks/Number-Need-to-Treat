# Agreement between manually extracted Table S1 landmark values and automated re-extraction (Table S5D).
# Reads data/digitization_manual_vs_automated.csv and data/digitization_printed_extra.csv; prints the summary statistics.
# Run from the repository root: Rscript R/manual_vs_automated.R
R <- read.csv("data/digitization_manual_vs_automated.csv", stringsAsFactors = FALSE)
V <- read.csv("data/digitization_printed_extra.csv", stringsAsFactors = FALSE)
icc21 <- function(a, b) {  # two-way random-effects, absolute-agreement, single-rater ICC(2,1)
  X <- cbind(a, b); n <- nrow(X); k <- ncol(X); gm <- mean(X)
  msr <- k * sum((rowMeans(X) - gm)^2) / (n - 1); msc <- n * sum((colMeans(X) - gm)^2) / (k - 1)
  sse <- sum((X - outer(rowMeans(X), rep(1, k)) - outer(rep(1, n), colMeans(X)) + gm)^2); mse <- sse / ((n - 1) * (k - 1))
  (msr - mse) / (msr + (k - 1) * mse + k * (msc - mse) / n)
}
R$flag <- abs(R$automated - R$table_s1) > 3
summ <- function(x, label) {
  d <- x$automated - x$table_s1; s <- sd(d)
  cat(sprintf("%s: n=%d, trials=%d, mean abs=%.2f, median=%.2f, max=%.1f, bias=%+.2f, LoA %+.2f to %+.2f, ICC(2,1)=%.4f, within 1 pp=%.0f%%, within 2 pp=%.0f%%\n",
    label, length(d), length(unique(x$trial)), mean(abs(d)), median(abs(d)), max(abs(d)), mean(d), mean(d) - 1.96 * s,
    mean(d) + 1.96 * s, icc21(x$table_s1, x$automated), 100 * mean(abs(d) <= 1), 100 * mean(abs(d) <= 2)))
}
summ(R, "All values (original Table S1)")
summ(R[!R$flag, ], "Values within 3 pp")
for (i in which(R$flag)) cat("  >3 pp:", R$trial[i], R$endpoint[i], R$month[i], R$arm[i], R$table_s1[i], "vs", R$automated[i], "\n")
nnt <- function(x, y) { d <- (x - y) / 100; if (d <= 0) "NB" else as.character(ceiling(1 / d - 1e-9)) }
key <- paste(R$trial, R$scenario, R$endpoint, R$month, sep = "|")
P <- do.call(rbind, lapply(split(seq_len(nrow(R)), factor(key, levels = unique(key))), function(ix) {
  if (length(ix) != 2 || any(R$flag[ix])) return(NULL)
  data.frame(s = nnt(R$table_s1[ix[1]], R$table_s1[ix[2]]), a = nnt(R$automated[ix[1]], R$automated[ix[2]]))
}))
num <- suppressWarnings(cbind(as.numeric(P$s), as.numeric(P$a)))
within1 <- P$s == P$a | (!is.na(num[, 1]) & !is.na(num[, 2]) & abs(num[, 1] - num[, 2]) <= 1)
cat(sprintf("NNT (arm pairs without a >3 pp value): %d pairs, identical %d, within 1 patient %d\n", nrow(P), sum(P$s == P$a), sum(within1)))
vd <- V$automated - V$reported
cat(sprintf("Printed values read by the script: n=%d, mean abs=%.2f, max=%.1f\n", length(vd), mean(abs(vd)), max(abs(vd))))

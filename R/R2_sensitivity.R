# =============================================================================
# Reviewer 2, comments 2 and 3: sensitivity analyses of the NNT < NNH proportion
#
# Run from the repository root: Rscript R/R2_sensitivity.R
# Reads the Table S1 NNT/NNH values (columns s_*) from data/cards.csv.
#
# Counting rule (reproduces the manuscript's 121/156 = 77.6% exactly):
#   - NNT "NA" or "NB" (no benefit)  -> comparison not counted
#   - NNH "NA"                       -> comparison not counted
#   - NNH "NEH" (no excess harm)     -> counted as NNT < NNH
#   - ties (NNT == NNH)              -> counted as NOT lower
# =============================================================================

cards  <- read.csv("data/cards.csv", colClasses = "character", na.strings = character(0))
S1_SET <- data.frame(trial = cards$trial,
                     ORR = cards$s_ORR, PFS12 = cards$s_PFS12, PFS24 = cards$s_PFS24, PFS36 = cards$s_PFS36,
                     OS12 = cards$s_OS12, OS24 = cards$s_OS24, OS36 = cards$s_OS36, NNH = cards$s_NNH,
                     stringsAsFactors = FALSE)
stopifnot(nrow(S1_SET) == 30)   # row 30 = HERIZON-GEA-01 (same population for efficacy and safety)

ENDPOINTS <- c("ORR", "PFS12", "PFS24", "PFS36", "OS12", "OS24", "OS36")

# Scenarios where efficacy comes from a biomarker SUBGROUP of the trial while
# NNH comes from the overall safety population (row numbers of S1_SET / CARDS ids).
# CheckMate 648 x2, KEYNOTE-590, RATIONALE-306, KEYNOTE-181, CheckMate 649 x2,
# KEYNOTE-859 x2, RATIONALE-305 x2, KEYNOTE-811, MATTERHORN CPS/TAP >=1.
SUBGROUP_ROWS <- c(1, 2, 3, 4, 6, 8, 9, 10, 11, 12, 13, 14, 17)

# One scenario per trial: the first listed row of each trial (the primary NCCN
# population). Change this rule here if the authors define it differently.
FIRST_PER_TRIAL <- !duplicated(toupper(gsub("[^A-Za-z0-9]", "", S1_SET$trial)))

# Long format: one row per scenario x endpoint
long <- do.call(rbind, lapply(ENDPOINTS, function(e) data.frame(
  row      = seq_len(nrow(S1_SET)),
  trial    = S1_SET$trial,
  endpoint = e,
  nnt      = S1_SET[[e]],
  nnh      = S1_SET$NNH,
  stringsAsFactors = FALSE)))

long$evaluable <- !(long$nnt %in% c("NA", "NB") | is.na(long$nnt) | long$nnh %in% "NA" | is.na(long$nnh))
long$favorable <- NA
ev <- long$evaluable
long$favorable[ev] <- ifelse(long$nnh[ev] == "NEH", TRUE,
                             suppressWarnings(as.numeric(long$nnt[ev]) < as.numeric(long$nnh[ev])))

summarise <- function(label, keep) {
  d <- long[keep & long$evaluable, ]
  data.frame(Analysis = label, Comparisons = nrow(d), NNT_lower = sum(d$favorable),
             Percent = round(100 * mean(d$favorable), 1))
}

res <- rbind(
  summarise("Primary",                               rep(TRUE, nrow(long))),
  summarise("24-month OS only",                                     long$endpoint == "OS24"),
  summarise("24-month OS, one scenario per trial",                  long$endpoint == "OS24" & FIRST_PER_TRIAL[long$row]),
  summarise("One scenario per trial, all endpoints",                FIRST_PER_TRIAL[long$row]),
  summarise("Same-population scenarios only (efficacy = safety)",   !(long$row %in% SUBGROUP_ROWS)),
  summarise("Excess-harm scenarios only (NEH excluded)",            long$nnh != "NEH")
)
print(res, row.names = FALSE)

# Expected output (Table S4 of the revised manuscript):
#  Primary 156/121/77.6; OS24 27/21/77.8; OS24 one per trial 20/16/80.0;
#  one per trial 117/93/79.5; same population 96/86/89.6; excess harm 90/55/61.1

# Per-endpoint breakdown of the primary analysis (should match the Results)
print(aggregate(favorable ~ endpoint, data = long[long$evaluable, ],
                FUN = function(x) sprintf("%d/%d (%.1f%%)", sum(x), length(x), 100 * mean(x))))

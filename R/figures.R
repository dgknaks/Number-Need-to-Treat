# =============================================================================
# International Journal of Cancer (IJC) – figures built in R
# "Number needed to treat and number needed to harm with NCCN-recommended
#  immunotherapy-based regimens in gastrointestinal cancers"
#
# One script makes every R figure, as vector PDF only (written to OUT_DIR):
#   Figure2.pdf   Absolute benefit and harm by treatment setting, panels (A)-(C)
#   Figure3.pdf   Study-specific NNT for OS and NNH for each scenario
#   Figure4.pdf   Example point-of-care cards, panels (A) and (B)
#   FigureS1.pdf  Point-of-care cards for all 30 scenarios, one card per page
# Figure 1 (trial overview) is made in BioRender and is not produced here.
#
# IJC figure requirements applied:
#   - line art supplied as vector PDF (resolution independent, fonts embedded)
#   - Arial for all text (IJC: Helvetica or Arial)
#   - panels labelled with capital letters in parentheses: (A), (B), (C)
#   - 7.0 in (178 mm) wide, i.e. full two-column width
# Data: Table S1 values and the trial percentages behind them, embedded below.
#       All checks run before anything is drawn; the script stops if any value
#       disagrees between the data blocks, with the manuscript, or with Table S1.
# Requirements: R >= 4.1 and ggplot2 >= 3.4.
#
# Revision 1 (December 2026): CheckMate 9DW 24-month OS on its card corrected to the
# reported 49% vs 39% (NNT unchanged, 10). Only FigureS1.pdf (card 22) changes.
# Revision 1, update: POD1UM-303 OS at 12 and 24 months corrected to 79.6 vs 67.4 and 61.3 vs 48.9
# (NNT 4 -> 9 and 13 -> 9) and KEYNOTE-181 chemotherapy OS at 12 months to 22.6 (NNT unchanged, 5),
# after the automated re-extraction check (Table S5D). Figures 2, 3 and S1 change; Figure 4 does not.
# Revision 1, final data (January 2027): Table S1 corrections from the full source check; CheckMate 648 CPS >=1
# (Kato 2026), CheckMate 8HW (Lonardi 2026) and HERIZON-GEA-01 curve values read in plotextractor.com by Claude and
# approved by the first author; RATIONALE-306 CPS >=1 OS computed from the published patient-level source data;
# MATTERHORN from the Lancet 2026 paper; HERIZON-GEA-01 added as scenario 30 (shown after KEYNOTE-811).
# =============================================================================

OUT_DIR    <- "Figures"   # output folder, relative to the working directory
FONT       <- "Arial"     # IJC: Helvetica or Arial
W          <- 7.0         # two-column width, inches (178 mm)
FIG4_CARDS <- c(1, 19)    # Figure 4: CheckMate 648 (nivolumab + ChT) and TOPAZ-1 (positions in the data blocks)

if (!requireNamespace("ggplot2", quietly = TRUE)) install.packages("ggplot2")
suppressPackageStartupMessages(library(ggplot2))
library(grid)
dir.create(OUT_DIR, recursive = TRUE, showWarnings = FALSE)

# =============================================================================
# 1. DATA (same 30 scenarios, same order, in all three blocks)
# =============================================================================
# Figure 2 input: Table S1 NNT/NNH. "NA" = not available, "NB" = no benefit, "NEH" = no excess harm.
S1_SET <- read.csv(text = '
trial,intervention,control,line,biomarker,ORR,PFS12,PFS24,PFS36,OS12,OS24,OS36,NNH
CHECKMATE 648,Nivolumab-ChT,ChT,First line,CPS >=1,5,11,15,21,8,10,15,9
CHECKMATE 648,Nivolumab-Ipilimumab,ChT,First line,CPS >=1,NB,13,12,19,10,8,10,NEH
KEYNOTE 590,Pembrolizumab-ChT,ChT,First line,CPS >=1,NA,NA,NA,NA,NA,NA,NA,25
RATIONALE 306,Tislelizumab-ChT,ChT,First line,CPS >=1,NA,NA,NA,NA,5,7,14,40
ATTRACTION 3,Nivolumab,ChT,Second line,NA,NB,22,34,38,9,15,16,NEH
KEYNOTE 181,Pembrolizumab,ChT,Second line,CPS >=10,7,7,NA,NA,5,20,NA,NEH
RATIONALE 302,Tislelizumab,ChT,Second line,NA,10,10,NA,NA,8,10,NA,NEH
CHECKMATE 649,Nivolumab-ChT,ChT,First line,CPS >=5,7,8,15,17,10,9,10,7
CHECKMATE 649,Nivolumab-ChT,ChT,First line,CPS >=1,8,10,15,20,13,12,12,7
KEYNOTE 859,Pembrolizumab-ChT,ChT,First line,CPS >=5,NA,NA,NA,NA,NA,NA,NA,13
KEYNOTE 859,Pembrolizumab-ChT,ChT,First line,CPS >=1,11,10,10,12,17,10,10,13
RATIONALE 305,Tislelizumab-ChT,ChT,First line,CPS >=5,NA,9,12,14,21,7,11,24
RATIONALE 305,Tislelizumab-ChT,ChT,First line,CPS >=1,15,NA,NA,NA,32,11,11,24
KEYNOTE 811,Pembrolizumab-trastuzumab-ChT,ChT-trastuzumab,First line,CPS >=1 and HER2 +,7,8,10,13,13,13,17,13
HERIZON-GEA-01,Zanidatamab-tislelizumab-ChT,ChT-trastuzumab,First line,HER2 +,20,6,5,5,20,7,7,10
CHECKMATE 577,Nivolumab,Placebo,Adjuvant,NA,NA,7,10,10,34,50,15,15
MATTERHORN,Durvalumab-ChT,ChT,Perioperative,NA,8,25,13,7,NB,19,15,200
MATTERHORN,Durvalumab-ChT,ChT,Perioperative,CPS >=1 / TAP >=1,NA,NA,NA,NA,NB,21,15,200
TOPAZ-1,Durvalumab-ChT,ChT,First line,NA,13,11,NA,NA,16,11,14,NEH
KEYNOTE 966,Pembrolizumab-ChT,ChT,First line,NA,NB,20,25,50,13,17,50,84
IMbrave150,Atezolizumab-Bevacizumab,Sorafenib,First line,NA,6,7,12,NA,10,9,NA,NEH
HIMALAYA,Durvalumab-Tremelimumab,Sorafenib,First line,NA,7,20,16,NA,24,13,10,NEH
CHECKMATE 9DW,Nivolumab-Ipilimumab,Sorafenib/Lenvatinib,First line,NA,5,91,7,7,NB,10,8,NEH
RATIONALE 301,Tislelizumab,Sorafenib,First line,NA,12,112,13,NA,NB,14,12,NEH
HIMALAYA,Durvalumab,Sorafenib,First line,NA,9,50,28,NA,31,15,21,NEH
CHECKMATE 8HW,Nivolumab-Ipilimumab,ChT,First line,dMMR/MSI-H,3,2,2,NA,9,6,4,NEH
CHECKMATE 8HW,Nivolumab-Ipilimumab,Nivolumab,First line,dMMR/MSI-H,8,9,9,9,50,15,10,13
KEYNOTE 177,Pembrolizumab,ChT,First line,dMMR/MSI-H,8,7,4,4,27,13,10,NEH
ATOMIC,Atezolizumab-ChT,ChT,Adjuvant,dMMR/MSI-H,NA,11,11,10,NA,NA,NA,10
POD1UM-303,Retifenlimab+ChT,ChT,First line,NA,9,6,7,NA,9,9,NA,13', colClasses = "character", check.names = FALSE, strip.white = TRUE)

# Figure 3 input: Table S1 OS NNT and NNH, with tumor group and display fields.
S1_OS <- read.csv(text = '
cancer,line,biomarker,trial,intervention,control,OS12,OS24,OS36,NNH
Esophageal SCC,First line,CPS >=1,CHECKMATE 648,Nivolumab-ChT,ChT,8,10,15,9
Esophageal SCC,First line,CPS >=1,CHECKMATE 648,Nivolumab-Ipilimumab,ChT,10,8,10,NEH
Esophageal SCC,First line,CPS >=1,KEYNOTE 590,Pembrolizumab-ChT,ChT,NA,NA,NA,25
Esophageal SCC,First line,CPS >=1,RATIONALE 306,Tislelizumab-ChT,ChT,5,7,14,40
Esophageal SCC,Second line,NA,ATTRACTION 3,Nivolumab,ChT,9,15,16,NEH
Esophageal SCC,Second line,CPS >=10,KEYNOTE 181,Pembrolizumab,ChT,5,20,NA,NEH
Esophageal SCC,Second line,NA,RATIONALE 302,Tislelizumab,ChT,8,10,NA,NEH
Gastric/esophageal Adenocarcinoma,First line,CPS >=5,CHECKMATE 649,Nivolumab-ChT,ChT,10,9,10,7
Gastric/esophageal Adenocarcinoma,First line,CPS >=1,CHECKMATE 649,Nivolumab-ChT,ChT,13,12,12,7
Gastric/esophageal Adenocarcinoma,First line,CPS >=5,KEYNOTE 859,Pembrolizumab-ChT,ChT,NA,NA,NA,13
Gastric/esophageal Adenocarcinoma,First line,CPS >=1,KEYNOTE 859,Pembrolizumab-ChT,ChT,17,10,10,13
Gastric/esophageal Adenocarcinoma,First line,CPS >=5,RATIONALE 305,Tislelizumab-ChT,ChT,21,7,11,24
Gastric/esophageal Adenocarcinoma,First line,CPS >=1,RATIONALE 305,Tislelizumab-ChT,ChT,32,11,11,24
Gastric/esophageal Adenocarcinoma,First line,CPS >=1 and HER2 +,KEYNOTE 811,Pembrolizumab-trastuzumab-ChT,ChT-trastuzumab,13,13,17,13
Gastric/esophageal Adenocarcinoma,First line,HER2 +,HERIZON-GEA-01,Zanidatamab-tislelizumab-ChT,ChT-trastuzumab,20,7,7,10
Esophageal and GEJ SCC and adenocarcinoma,Adjuvant,NA,CHECKMATE 577,Nivolumab,Placebo,34,50,15,15
Gastric/GEJ adenocarcinoma,Perioperative,NA,MATTERHORN,Durvalumab-ChT,ChT,NB,19,15,200
Gastric/GEJ adenocarcinoma,Perioperative,CPS >=1 / TAP >=1,MATTERHORN,Durvalumab-ChT,ChT,NB,21,15,200
BTC,First line,NA,TOPAZ-1,Durvalumab-ChT,ChT,16,11,14,NEH
BTC,First line,NA,KEYNOTE 966,Pembrolizumab-ChT,ChT,13,17,50,84
HCC,First line,NA,IMbrave150,Atezolizumab-Bevacizumab,Sorafenib,10,9,NA,NEH
HCC,First line,NA,HIMALAYA,Durvalumab-Tremelimumab,Sorafenib,24,13,10,NEH
HCC,First line,NA,CHECKMATE 9DW,Nivolumab-Ipilimumab,Sorafenib/Lenvatinib,NB,10,8,NEH
HCC,First line,NA,RATIONALE 301,Tislelizumab,Sorafenib,NB,14,12,NEH
HCC,First line,NA,HIMALAYA,Durvalumab,Sorafenib,31,15,21,NEH
CRC,First line,dMMR/MSI-H,CHECKMATE 8HW,Nivolumab-Ipilimumab,ChT,9,6,4,NEH
CRC,First line,dMMR/MSI-H,CHECKMATE 8HW,Nivolumab-Ipilimumab,Nivolumab,50,15,10,13
CRC,First line,dMMR/MSI-H,KEYNOTE 177,Pembrolizumab,ChT,27,13,10,NEH
Colon,Adjuvant,dMMR/MSI-H,ATOMIC,Atezolizumab-ChT,ChT,NA,NA,NA,10
Anal SCC,First line,NA,POD1UM-303,Retifenlimab+ChT,ChT,9,9,NA,13', colClasses = "character", check.names = FALSE, strip.white = TRUE, na.strings = character(0))

# Figure 4 and Figure S1 input: percentages (immunotherapy vs control) behind Table S1.
CARDS <- read.csv(text = '
id,trial,regimen,disease,setting,biomarker,category,subgroup,mode,pfs_lab,resp_lab,ORR_io,ORR_c,PFS12_io,PFS12_c,PFS24_io,PFS24_c,PFS36_io,PFS36_c,OS12_io,OS12_c,OS24_io,OS24_c,OS36_io,OS36_c,TRAE_io,TRAE_c,s_ORR,s_PFS12,s_PFS24,s_PFS36,s_OS12,s_OS24,s_OS36,s_NNH,note
1,CheckMate 648,Nivolumab + ChT vs ChT,Esophageal SCC,"Advanced, first line",CPS >=1,NCCN category 1,1,adv,PFS,ORR,49,28,24.4,15.2,12.1,5.3,8.8,4,55.7,42.5,29.1,18.3,18,11,49,37,5,11,15,21,8,10,15,9,
2,CheckMate 648,Nivolumab + ipilimumab vs ChT,Esophageal SCC,"Advanced, first line",CPS >=1,NCCN category 2A,1,adv,PFS,ORR,27,28,23.4,15.6,13.8,4.8,9.1,3.7,53.2,42.4,31.7,18.3,20.8,10.6,33,37,NB,13,12,19,10,8,10,NEH,
3,KEYNOTE-590,Pembrolizumab + ChT vs ChT,Esophageal SCC,"Advanced, first line",CPS >=1,NCCN category 1,1,adv,PFS,ORR,NA,NA,NA,NA,NA,NA,NA,NA,NA,NA,NA,NA,NA,NA,72,68,NA,NA,NA,NA,NA,NA,NA,25,
4,RATIONALE-306,Tislelizumab + ChT vs ChT,Esophageal SCC,"Advanced, first line",CPS >=1,NCCN category 1,1,adv,PFS,ORR,NA,NA,NA,NA,NA,NA,NA,NA,65.8,42.8,38.2,23.2,21.6,14,67,64.5,NA,NA,NA,NA,5,7,14,40,
5,ATTRACTION-3,Nivolumab vs ChT,Esophageal SCC,"Advanced, second line",All-comers,NCCN category 1,0,adv,PFS,ORR,19.3,21.5,11.9,7.2,5.4,2.4,4.3,1.6,46.9,34.7,20.2,13.5,15.3,8.7,19.1,63.9,NB,22,34,38,9,15,16,NEH,
6,KEYNOTE-181,Pembrolizumab vs ChT,Esophageal SCC,"Advanced, second line",CPS >=10,NCCN category 1,1,adv,PFS,ORR,22,7,23,7,NA,NA,NA,NA,47.2,22.6,15.8,10.7,NA,NA,18.2,40.9,7,7,NA,NA,5,20,NA,NEH,
7,RATIONALE-302,Tislelizumab vs ChT,Esophageal SCC,"Advanced, second line",All-comers,NCCN category 1,0,adv,PFS,ORR,20.3,9.8,12.7,1.9,NA,NA,NA,NA,37.4,23.7,18,7.7,NA,NA,18.8,55.8,10,10,NA,NA,8,10,NA,NEH,
8,CheckMate 649,Nivolumab + ChT vs ChT,Gastric/esophageal adenocarcinoma,"Advanced, first line",CPS >=5,NCCN category 1,1,adv,PFS,ORR,60,45,37,23,19,12,14,8,57,47,31,19,21,11,60,45,7,8,15,17,10,9,10,7,
9,CheckMate 649,Nivolumab + ChT vs ChT,Gastric/esophageal adenocarcinoma,"Advanced, first line",CPS >=1,NCCN category 2A,1,adv,PFS,ORR,60,46,34,24,17,10,12,7,55,47,29,20,19,10,60,45,8,10,15,20,13,12,12,7,
10,KEYNOTE-859,Pembrolizumab + ChT vs ChT,Gastric/esophageal adenocarcinoma,"Advanced, first line",CPS >=5,NCCN category 1,1,adv,PFS,ORR,NA,NA,NA,NA,NA,NA,NA,NA,NA,NA,NA,NA,NA,NA,59.4,51.3,NA,NA,NA,NA,NA,NA,NA,13,
11,KEYNOTE-859,Pembrolizumab + ChT vs ChT,Gastric/esophageal adenocarcinoma,"Advanced, first line",CPS >=1,NCCN category 2A,1,adv,PFS,ORR,51.9,42.6,29,18,19,8,15.2,6.6,52,46,29,18,20,10,59.4,51.3,11,10,10,12,17,10,10,13,
12,RATIONALE-305,Tislelizumab + ChT vs ChT,Gastric/esophageal adenocarcinoma,"Advanced, first line",CPS >=5,NCCN category 1,1,adv,PFS,ORR,NA,NA,34.6,23.1,20.1,11.3,16.8,9.5,62,57.1,39.6,23.1,26.4,16.5,54,49.8,NA,9,12,14,21,7,11,24,
13,RATIONALE-305,Tislelizumab + ChT vs ChT,Gastric/esophageal adenocarcinoma,"Advanced, first line",CPS >=1,NCCN category 2A,1,adv,PFS,ORR,49,42,NA,NA,NA,NA,NA,NA,59.1,55.9,33.5,23.7,22.2,12.7,54,49.8,15,NA,NA,NA,32,11,11,24,
14,KEYNOTE-811,Pembrolizumab + trastuzumab + ChT vs trastuzumab + ChT,Gastric/esophageal adenocarcinoma,"Advanced, first line","CPS >=1, HER2+",NCCN category 1,1,adv,PFS,ORR,73.2,58.4,46,33,24,14,19,11,69,61,43,35,29,23,59,51,7,8,10,13,13,13,17,13,
30,HERIZON-GEA-01,Zanidatamab + tislelizumab + ChT vs trastuzumab + ChT,Gastric/esophageal adenocarcinoma,"Advanced, first line",HER2+,NCCN category 2A,0,adv,PFS,ORR,70.7,65.7,51.3,32.6,38.1,15.7,34.2,10.5,74.2,69.0,54.3,38.8,39.3,24.8,69.4,58.3,20,6,5,5,20,7,7,10,
15,CheckMate 577,Nivolumab vs placebo,Esophageal/GEJ cancer,"Adjuvant, after neoadjuvant CRT",All-comers,NCCN category 1,0,adj,DFS,NONE,NA,NA,61,46,48,37,44,33,88,85,68,66,57,50,14,7,NA,7,10,10,34,50,15,15,
16,MATTERHORN,Durvalumab + ChT vs ChT,Gastric/GEJ adenocarcinoma,Perioperative,All-comers,NCCN category 1/2A,0,adj,EFS,MPR,26.8,14.3,77.6,73.6,67,59,61.7,46.7,86.5,86.5,75.7,70.4,68.6,61.9,59.6,59.1,8,25,13,7,NB,19,15,200,
17,MATTERHORN,Durvalumab + ChT vs ChT,Gastric/GEJ adenocarcinoma,Perioperative,CPS/TAP >=1,NCCN category 1,1,adj,EFS,MPR,NA,NA,NA,NA,NA,NA,NA,NA,86,86,75,70.1,68.9,62.2,59.6,59.1,NA,NA,NA,NA,NB,21,15,200,
18,TOPAZ-1,Durvalumab + ChT vs ChT,Biliary tract cancer,"Advanced, first line",All-comers,NCCN category 1,0,adv,PFS,ORR,26.7,18.7,16.1,6.9,NA,NA,NA,NA,53.6,47.2,23.2,13.7,15,7.6,62.7,64.9,13,11,NA,NA,16,11,14,NEH,
19,KEYNOTE-966,Pembrolizumab + ChT vs ChT,Biliary tract cancer,"Advanced, first line",All-comers,NCCN category 1,0,adv,PFS,ORR,28.7,28.7,24,19,10,6,5,3,52,44,25,19,13,11,69.9,68.7,NB,20,25,50,13,17,50,84,
20,IMbrave150,Atezolizumab + bevacizumab vs sorafenib,Hepatocellular carcinoma,"Advanced, first line",All-comers,NCCN category 1,0,adv,PFS,ORR,30,11,35.1,20.6,13.4,4.4,NA,NA,66.7,55.9,42.4,31.1,NA,NA,43,46,6,7,12,NA,10,9,NA,NEH,
21,HIMALAYA,Durvalumab + tremelimumab vs sorafenib,Hepatocellular carcinoma,"Advanced, first line",All-comers,NCCN category 1,0,adv,PFS,ORR,20.1,5.1,21.9,16.7,12.2,5.9,NA,NA,60.5,56.2,40.5,32.6,30.7,19.9,25.8,36.9,7,20,16,NA,24,13,10,NEH,
22,CheckMate 9DW,Nivolumab + ipilimumab vs sorafenib or lenvatinib,Hepatocellular carcinoma,"Advanced, first line",All-comers,NCCN category 1,0,adv,PFS,ORR,36,13,41.5,40.4,28.6,12.3,20.3,4.9,69.3,69.3,49,39,38.1,23.9,41,42,5,91,7,7,NB,10,8,NEH,
23,RATIONALE-301,Tislelizumab vs sorafenib,Hepatocellular carcinoma,"Advanced, first line",All-comers,NCCN category 1,0,adv,PFS,ORR,14.3,5.4,19,18.1,13.9,6.1,NA,NA,59.5,59.5,39,31.8,29.2,20.3,22.2,53.4,12,112,13,NA,NB,14,12,NEH,
24,HIMALAYA,Durvalumab vs sorafenib,Hepatocellular carcinoma,"Advanced, first line",All-comers,NCCN category 1,0,adv,PFS,ORR,17,5.1,18.7,16.7,9.5,5.9,NA,NA,59.3,56,39.6,32.6,24.7,19.9,12.9,36.9,9,50,28,NA,31,15,21,NEH,
25,CheckMate 8HW,Nivolumab + ipilimumab vs ChT,Colorectal cancer,"Advanced, first line",dMMR/MSI-H,NCCN category 2A,0,adv,PFS,ORR,74,27,79,21,72,14,NA,NA,89.9,77.5,85.5,66.2,83.6,57.5,23,48,3,2,2,NA,9,6,4,NEH,
26,CheckMate 8HW,Nivolumab + ipilimumab vs nivolumab,Colorectal cancer,"Advanced, first line",dMMR/MSI-H,NCCN category 2A,0,adv,PFS,ORR,74,61,79,67,75,63,70,58,90,88,85,78,84,73,22,14,8,9,9,9,50,15,10,13,
27,KEYNOTE-177,Pembrolizumab vs ChT,Colorectal cancer,"Advanced, first line",dMMR/MSI-H,NCCN category 2A,0,adv,PFS,ORR,45.8,33.1,53,38.4,49,22.5,42.7,13.4,77.8,74,67.9,60,61.4,50.3,21.6,67.1,8,7,4,4,27,13,10,NEH,
28,ATOMIC,Atezolizumab + ChT vs ChT,Colon cancer,Adjuvant,dMMR/MSI-H,NCCN category 2A,0,adj,DFS,NONE,NA,NA,95.4,86,89.7,80,86.3,76.2,NA,NA,NA,NA,NA,NA,72.5,61.7,NA,11,11,10,NA,NA,NA,10,
29,POD1UM-303,Retifanlimab + ChT vs ChT,Anal SCC,"Advanced, first line",All-comers,NCCN category 2A,0,adv,PFS,ORR,55.8,44.2,41.3,22,26.6,10.8,NA,NA,79.6,67.4,61.3,48.9,NA,NA,34,26,9,6,7,NA,9,9,NA,13,', stringsAsFactors = FALSE, check.names = FALSE, na.strings = "NA", colClasses = "character")

# =============================================================================
# 2. CHECKS (run before anything is drawn)
# =============================================================================
stopifnot(nrow(S1_SET) == 30, nrow(S1_OS) == 30, nrow(CARDS) == 30)
key_of  <- function(x) toupper(gsub("[^A-Za-z0-9]", "", x))
s1_norm <- function(x) { x <- as.character(x); x[is.na(x)] <- "NA"; x }
same_trials <- identical(key_of(S1_SET$trial), key_of(CARDS$trial)) && identical(key_of(S1_OS$trial), key_of(CARDS$trial))
same_set <- all(vapply(c("ORR", "PFS12", "PFS24", "PFS36", "OS12", "OS24", "OS36", "NNH"),
                       function(cn) identical(s1_norm(S1_SET[[cn]]), s1_norm(CARDS[[paste0("s_", cn)]])), logical(1)))
same_os  <- all(vapply(c("OS12", "OS24", "OS36", "NNH"),
                       function(cn) identical(s1_norm(S1_OS[[cn]]), s1_norm(CARDS[[paste0("s_", cn)]])), logical(1)))
if (!(same_trials && same_set && same_os)) stop("The three data blocks disagree (trial order or Table S1 values).")
message("Data check passed: the three data blocks list the same 30 scenarios with identical Table S1 values.")

# NNT/NNH recomputed from the card percentages must equal Table S1
num <- function(x) suppressWarnings(as.numeric(x))
EP <- c("OS12", "OS24", "OS36", "PFS12", "PFS24", "PFS36", "ORR")

calc <- function(io, ctl, harm = FALSE) {
  io <- num(io); ctl <- num(ctl)
  if (is.na(io) || is.na(ctl)) return(NA_character_)
  d <- round(io - ctl, 6)
  if (d <= 0) return(if (harm) "NEH" else "NB")
  as.character(ceiling(100 / d - 1e-9))
}
bad <- character(0)
for (i in seq_len(nrow(CARDS))) {
  for (e in EP) {
    got <- calc(CARDS[i, paste0(e, "_io")], CARDS[i, paste0(e, "_c")]); ref <- CARDS[i, paste0("s_", e)]
    if (!identical(got, if (is.na(ref)) NA_character_ else ref)) bad <- c(bad, sprintf("card %d %s: %s vs %s", i, e, got, ref))
  }
  got <- calc(CARDS$TRAE_io[i], CARDS$TRAE_c[i], TRUE)
  if (!identical(got, CARDS$s_NNH[i])) bad <- c(bad, sprintf("card %d NNH: %s vs %s", i, got, CARDS$s_NNH[i]))
}
if (length(bad)) stop("Card values differ from the Supplementary Table:\n", paste(bad, collapse = "\n"))
message("Consistency check passed: all NNT/NNH recomputed from the card percentages match the Supplementary Table.")

# =============================================================================
# Shared helpers
# =============================================================================
.meas <- new.env()
sw <- function(s, pt, face = "plain") {
  if (is.null(.meas$dev) || !(.meas$dev %in% dev.list())) { cairo_pdf(tempfile(fileext = ".pdf")); .meas$dev <- dev.cur() }
  cur <- dev.cur(); dev.set(.meas$dev)
  w <- max(vapply(s, function(z) convertWidth(grobWidth(textGrob(z, gp = gpar(fontfamily = FONT, fontsize = pt, fontface = face))),
                                              "in", valueOnly = TRUE), 0))
  if (cur != 1) dev.set(cur)
  w
}
rrect <- function(x0, x1, y0, y1, r = 0.05, id = 1, n = 7) {
  r <- min(r, (x1 - x0) / 2, (y1 - y0) / 2)
  arc <- function(cx, cy, a0, a1) { a <- seq(a0, a1, length.out = n); data.frame(x = cx + r * cos(a), y = cy + r * sin(a)) }
  d <- rbind(arc(x1 - r, y1 - r, 0, pi / 2), arc(x0 + r, y1 - r, pi / 2, pi), arc(x0 + r, y0 + r, pi, 3 * pi / 2), arc(x1 - r, y0 + r, 3 * pi / 2, 2 * pi))
  d$id <- id; d
}
tx <- function(x, y, label, pt = 7, col = INK, face = "plain", hjust = 0.5)
  data.frame(x = x, y = y, label = label, pt = pt, col = col, face = face, hjust = hjust, stringsAsFactors = FALSE)
add <- function(l, d) { l[[length(l) + 1]] <- d; l }
save_pdf <- function(p, file, width, height) {          # vector PDF, Arial embedded
  cairo_pdf(file.path(OUT_DIR, file), width = width, height = height, family = FONT)
  print(p); invisible(dev.off())
}

# =============================================================================
# 3. FIGURE 2 – absolute benefit and harm by treatment setting, panels (A)-(C)
#    Summaries: median and IQR, R default quantile (type 7), as in the Results.
# =============================================================================
local({
raw <- S1_SET
stopifnot(nrow(raw) == 30, all(raw$line %in% c("First line", "Second line", "Adjuvant", "Perioperative")))
raw$setting <- ifelse(raw$line == "First line", "1L", ifelse(raw$line == "Second line", "2L", "ADJ"))

GE3 <- "\u2265"   # "greater than or equal to" sign
SET <- data.frame(key   = c("1L", "2L", "ADJ"),
                  title = c("Advanced, first line", "Advanced, second line", "Adjuvant/perioperative"),
                  stringsAsFactors = FALSE)
SET$n <- sapply(SET$key, function(k) sum(raw$setting == k))
ROWS <- data.frame(
  col     = c("ORR", "PFS12", "PFS24", "PFS36", "OS12", "OS24", "OS36", "NNH"),
  lab_adv = c("ORR", "PFS 12 mo", "PFS 24 mo", "PFS 36 mo", "OS 12 mo", "OS 24 mo", "OS 36 mo", paste0("Grade ", GE3, "3 TRAE")),
  lab_adj = c("MPR", "EFS/DFS 12 mo", "EFS/DFS 24 mo", "EFS/DFS 36 mo", "OS 12 mo", "OS 24 mo", "OS 36 mo", paste0("Grade ", GE3, "3 TRAE")),
  grp     = c("resp", "pfs", "pfs", "pfs", "os", "os", "os", "harm"),
  kind    = c(rep("benefit", 7), "harm"), stringsAsFactors = FALSE)

fmt <- function(x) ifelse(abs(x - round(x)) < 1e-9, sprintf("%d", as.integer(round(x))), sprintf("%.1f", x))
summ <- function(v) {
  v <- suppressWarnings(as.numeric(v)); v <- v[!is.na(v)]      # NA, NB and NEH are excluded
  if (!length(v)) return(NULL)
  q <- unname(quantile(v, c(0.25, 0.5, 0.75), type = 7))
  list(v = v, q1 = q[1], med = q[2], q3 = q[3], n = length(v), med_s = fmt(q[2]))
}
STATS <- list()
for (k in SET$key) for (cn in ROWS$col) STATS[[paste(k, cn)]] <- summ(raw[raw$setting == k, cn])
NEH <- sapply(SET$key, function(k) sum(raw$NNH[raw$setting == k] %in% "NEH"))

# ---- consistency check against the values reported in the manuscript --------
expected <- c(
  "1L ORR" = "8 (7-11) n=17", "1L PFS12" = "10 (7.5-16.5) n=19", "1L PFS24" = "12 (7.5-15) n=18", "1L PFS36" = "13.5 (8.5-19.2) n=12",
  "1L OS12" = "13 (10-22.5) n=19", "1L OS24" = "10 (9-13) n=21", "1L OS36" = "11 (10-14) n=19", "1L NNH" = "13 (10.8-24) n=14",
  "2L ORR" = "8.5 (7.8-9.2) n=2", "2L PFS12" = "10 (8.5-16) n=3", "2L PFS24" = "34 (34-34) n=1", "2L PFS36" = "38 (38-38) n=1",
  "2L OS12" = "8 (6.5-8.5) n=3", "2L OS24" = "15 (12.5-17.5) n=3", "2L OS36" = "16 (16-16) n=1",
  "ADJ ORR" = "8 (8-8) n=1", "ADJ PFS12" = "11 (9-18) n=3", "ADJ PFS24" = "11 (10.5-12) n=3", "ADJ PFS36" = "10 (8.5-10) n=3",
  "ADJ OS12" = "34 (34-34) n=1", "ADJ OS24" = "21 (20-35.5) n=3", "ADJ OS36" = "15 (15-15) n=3", "ADJ NNH" = "107.5 (13.8-200) n=4")
got <- sapply(names(expected), function(k) { st <- STATS[[k]]; sprintf("%s (%s-%s) n=%d", st$med_s, fmt(st$q1), fmt(st$q3), st$n) })
bad <- names(expected)[got != expected]
if (length(bad) || !identical(unname(NEH), c(9L, 3L, 0L)) || !is.null(STATS[["2L NNH"]])) {
  stop("Figure 2 summaries differ from the manuscript values: ", paste(bad, collapse = ", "))
} else message("Consistency check passed: all 23 summaries and no-excess-harm counts match the manuscript.")

# ---- style ------------------------------------------------------------------
INK <- "#000000"; NEH_COL <- "#8E1B1B"; FRAME <- "#B9C0C9"; GRIDC <- "#E1E5EA"
C_B <- c(pt = "#3A86C8", bar = "#3A86C8", med = "#0B3C6E")      # benefit (NNT), blue
C_H <- c(pt = "#D7263D", bar = "#D7263D", med = "#8C1020")      # harm (NNH), red
BAND_STYLE <- "block"    # "block" = one light-blue block behind all benefit rows + light red behind harm
                         # "harm" = light red behind harm only; "all" = blue per benefit group + red;
                         # "alternate" = PFS and harm; "none" = no shading
BAND <- switch(BAND_STYLE,
               block     = c(benefit = "#EEF3F9", harm = "#FCEDEF"),
               harm      = c(harm = "#FCEDEF"),
               all       = c(resp = "#EEF3F9", pfs = "#EEF3F9", os = "#EEF3F9", harm = "#FCEDEF"),
               alternate = c(pfs = "#EEF3F9", harm = "#FCEDEF"),
               none      = character(0))
LO <- 1.5; HI <- 400; BREAKS <- c(2, 5, 10, 20, 50, 100, 200)
LAB_PT <- 6.6; NEH_PT <- 6.3
MED_SIZE <- 1.4; MED_STROKE <- 0.7

# ---- helpers ------------------------------------------------------------------
logx <- function(v, x0, x1) x0 + (log10(v) - log10(LO)) / (log10(HI) - log10(LO)) * (x1 - x0)
swarm <- function(x, d, step) {                          # vertical offsets so points never overlap
  ord <- order(x); xs <- x[ord]; slot <- numeric(length(xs)); cand <- c(0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5)
  for (i in seq_along(xs)) for (s in cand) {
    if (!any(slot[seq_len(i - 1)] == s & abs(xs[seq_len(i - 1)] - xs[i]) < d)) { slot[i] <- s; break }
  }
  out <- numeric(length(x)); out[ord] <- slot * step; out
}

# ---- layout inside a frame (inches below the frame top) ---------------------
ROW_H <- 0.2; GRP_GAP <- 0.045; NEH_H <- 0.15
v <- list(title = 0.135, head = 0.135); yy <- 0.215; v$rows_top <- yy   # title shares the Median/n header line
v$row <- numeric(nrow(ROWS)); v$band <- list()
for (r in seq_len(nrow(ROWS))) {
  if (r > 1 && ROWS$grp[r] != ROWS$grp[r - 1]) yy <- yy + GRP_GAP
  g <- ROWS$grp[r]; y_start <- yy
  v$row[r] <- yy + ROW_H / 2; yy <- yy + ROW_H
  if (g == "harm") yy <- yy + NEH_H
  v$band[[g]] <- c(min(c(v$band[[g]], y_start)), max(c(v$band[[g]], yy)))
}
v$neh <- v$row[nrow(ROWS)] + ROW_H / 2 + NEH_H / 2 - 0.02
v$axis <- yy + 0.03; v$ticklab <- v$axis + 0.1; v$axtitle <- v$axis + 0.26; v$bot <- v$axis + 0.36

# ---- frames: first line on top (full width), the other two side by side below ----
M_OUT <- 0.02; GAP <- 0.1; TOP <- 0.02
hw <- (W - 2 * M_OUT - GAP) / 2
FR <- data.frame(x0 = c(M_OUT, M_OUT, M_OUT + hw + GAP), x1 = c(W - M_OUT, M_OUT + hw, W - M_OUT),
                 top = c(TOP, TOP + v$bot + GAP, TOP + v$bot + GAP))
key_y <- max(FR$top) + v$bot + 0.16
H <- key_y + 0.13
Y <- function(z) H - z

labw <- max(sw(c(ROWS$lab_adv, ROWS$lab_adj), LAB_PT), sw("No excess harm", NEH_PT))
FR$lab_r <- FR$x0 + 0.12 + labw; FR$pl0 <- FR$lab_r + 0.08; FR$pl1 <- FR$x1 - 0.5
FR$med_x <- FR$x1 - 0.3; FR$n_x <- FR$x1 - 0.1
FR$med_c <- FR$med_x - sw("Median", 6.3, "bold") / 2          # centre of the "Median" header

SUFFIX <- sprintf(" (n = %d scenarios)", SET$n)
PANEL <- c("(A)", "(B)", "(C)")                              # IJC panel labels
PANEL_PT <- 8
PANEL_W <- sw(PANEL, PANEL_PT, "bold") + 0.06
TITLE_PT <- 7.4
fits <- function(tp) all(sapply(1:3, function(s) PANEL_W + sw(SET$title[s], tp, "bold") + sw(SUFFIX[s], tp - 0.6) <=
                                    FR$med_x[s] - sw("Median", 6.3, "bold") - 0.12 - (FR$x0[s] + 0.08)))
while (!fits(TITLE_PT) && TITLE_PT > 6.4) TITLE_PT <- TITLE_PT - 0.1

# ---- build layers -------------------------------------------------------------
T <- list(); pts <- list(); bars <- list(); meds <- list(); bands <- list(); frames <- list(); grid_l <- list(); ticks <- list()
for (s in 1:3) {
  k <- SET$key[s]; f <- FR[s, ]; o <- f$top
  labs_all <- if (k == "ADJ") ROWS$lab_adj else ROWS$lab_adv
  frames <- add(frames, rrect(f$x0, f$x1, Y(o + v$bot), Y(o), 0.05, s))
  bx0 <- f$lab_r - max(sw(c(labs_all, "No excess harm"), LAB_PT)) - 0.05   # bands span row labels -> n column,
  bx1 <- f$n_x + 0.045                                                    # stopping short of the frame
  for (g in names(BAND)) {
    gg <- if (g == "benefit") c("resp", "pfs", "os") else g               # "benefit" = one continuous block
    yr <- range(unlist(v$band[gg]))
    bands <- add(bands, cbind(rrect(bx0, bx1, Y(o + yr[2] + 0.005), Y(o + yr[1] - 0.005), 0.035,
                                    100 * s + match(g, names(BAND))), fill = BAND[[g]]))
  }
  T <- add(T, tx(f$x0 + 0.08, Y(o + v$title), PANEL[s], PANEL_PT, INK, "bold", 0))
  x_t <- f$x0 + 0.08 + PANEL_W
  T <- add(T, tx(x_t, Y(o + v$title), SET$title[s], TITLE_PT, INK, "bold", 0))
  T <- add(T, tx(x_t + sw(SET$title[s], TITLE_PT, "bold"), Y(o + v$title), SUFFIX[s], TITLE_PT - 0.6, INK, "plain", 0))
  labs <- if (k == "ADJ") ROWS$lab_adj else ROWS$lab_adv
  for (r in seq_len(nrow(ROWS))) T <- add(T, tx(f$lab_r, Y(o + v$row[r]), labs[r], LAB_PT, INK, "plain", 1))
  T <- add(T, tx(f$lab_r, Y(o + v$neh), "No excess harm", NEH_PT, NEH_COL, "plain", 1))
  T <- add(T, tx(f$med_x, Y(o + v$head), "Median", 6.3, INK, "bold", 1))
  T <- add(T, tx(f$n_x, Y(o + v$head), "n", 6.3, INK, "bold", 1))
  grid_l <- add(grid_l, data.frame(x = logx(BREAKS, f$pl0, f$pl1), y1 = Y(o + v$rows_top - 0.02), y2 = Y(o + v$axis)))
  ticks  <- add(ticks, data.frame(x = logx(BREAKS, f$pl0, f$pl1), label = BREAKS, x0 = f$pl0, x1 = f$pl1,
                                  ya = Y(o + v$axis), yl = Y(o + v$ticklab)))
  T <- add(T, tx((f$pl0 + f$pl1) / 2, Y(o + v$axtitle), "NNT or NNH (log scale)", 6.4, INK))
  for (r in seq_len(nrow(ROWS))) {
    cn <- ROWS$col[r]; cc <- if (ROWS$kind[r] == "harm") C_H else C_B; yc <- o + v$row[r]
    st <- STATS[[paste(k, cn)]]
    if (is.null(st)) next
    xv <- logx(st$v, f$pl0, f$pl1)
    pts  <- add(pts, data.frame(x = xv, y = Y(yc) + swarm(xv, 0.036, 0.024), col = cc[["pt"]]))
    bars <- add(bars, data.frame(x = logx(st$q1, f$pl0, f$pl1), xend = logx(st$q3, f$pl0, f$pl1), y = Y(yc), col = cc[["bar"]]))
    meds <- add(meds, data.frame(x = logx(st$med, f$pl0, f$pl1), y = Y(yc), col = cc[["med"]]))
    T <- add(T, tx(f$med_c, Y(yc), st$med_s, 7, cc[["med"]], "bold", 0.5))   # centred under "Median"
    T <- add(T, tx(f$n_x, Y(yc), st$n, 6.6, INK, "plain", 1))
  }
  T <- add(T, tx(f$n_x, Y(o + v$neh), sprintf("%d/%d", NEH[[k]], SET$n[s]), 6.6, NEH_COL, "bold", 1))
}
bind <- function(l) do.call(rbind, l)
Tt <- bind(T); P <- bind(pts); B <- bind(bars); M <- bind(meds); BD <- bind(bands); FRp <- bind(frames)
G <- bind(grid_l); K <- bind(ticks); AX <- unique(K[, c("x0", "x1", "ya")])

# key (symbols only; abbreviations are defined in the figure legend)
KP <- 6.6; k_lab <- c("Individual comparisons", "Interquartile range", "Median"); k_gw <- c(0.13, 0.2, 0.08)
k_x <- numeric(3); cur <- FR$x0[1] + 0.08
for (i in 1:3) { k_x[i] <- cur + k_gw[i] + 0.05; cur <- k_x[i] + sw(k_lab[i], KP) + 0.3 }
Tk <- bind(lapply(1:3, function(i) tx(k_x[i], Y(key_y), k_lab[i], KP, INK, "plain", 0)))
key_pts <- data.frame(x = k_x[1] - c(0.15, 0.09), y = Y(key_y), col = c(C_B[["pt"]], C_H[["pt"]]))
key_bar <- data.frame(x = k_x[2] - 0.24, xend = k_x[2] - 0.09, y = Y(key_y))
key_med <- data.frame(x = k_x[3] - 0.09, y = Y(key_y))

TXT <- function(df) geom_text(data = df, aes(x = x, y = y, label = label, hjust = hjust, fontface = face,
                               size = I(pt / .pt), colour = I(col)), family = FONT)
p <- ggplot() +
  geom_polygon(data = FRp, aes(x = x, y = y, group = id), fill = "white", colour = NA) +
  (if (length(BAND)) geom_polygon(data = BD, aes(x = x, y = y, group = id, fill = I(fill)))) +
  geom_segment(data = G, aes(x = x, xend = x, y = y1, yend = y2), colour = GRIDC, linewidth = 0.3) +
  geom_segment(data = AX, aes(x = x0, xend = x1, y = ya, yend = ya), colour = INK, linewidth = 0.35) +
  geom_segment(data = K, aes(x = x, xend = x, y = ya, yend = ya - 0.035), colour = INK, linewidth = 0.35) +
  geom_text(data = K, aes(x = x, y = yl, label = label), size = 6.3 / .pt, family = FONT, colour = INK) +
  geom_segment(data = B, aes(x = x, xend = xend, y = y, yend = y, colour = I(col)), linewidth = 2.5, lineend = "round", alpha = 0.3) +
  geom_point(data = P, aes(x = x, y = y, colour = I(col)), size = 1.0, alpha = 0.85, stroke = 0) +
  geom_point(data = M, aes(x = x, y = y, colour = I(col)), shape = 21, fill = "white", size = MED_SIZE, stroke = MED_STROKE) +
  geom_polygon(data = FRp, aes(x = x, y = y, group = id), fill = NA, colour = FRAME, linewidth = 0.45) +
  TXT(Tt) +
  geom_point(data = key_pts, aes(x = x, y = y, colour = I(col)), size = 1.3, stroke = 0) +
  geom_segment(data = key_bar, aes(x = x, xend = xend, y = y, yend = y), colour = C_B[["bar"]], linewidth = 2.5, lineend = "round", alpha = 0.3) +
  geom_point(data = key_med, aes(x = x, y = y), colour = C_B[["med"]], shape = 21, fill = "white", size = MED_SIZE, stroke = MED_STROKE) +
  TXT(Tk) +
  scale_x_continuous(limits = c(0, W), expand = c(0, 0)) +
  scale_y_continuous(limits = c(0, H), expand = c(0, 0)) +
  theme_void() +
  theme(plot.margin = margin(0, 0, 0, 0), plot.background = element_rect(fill = "white", colour = NA))

save_pdf(p, "Figure2.pdf", W, H)
message(sprintf("Saved Figure2.pdf (%.2f x %.2f in)", W, H))
})

# =============================================================================
# 4. FIGURE 3 – study-specific NNT for OS (12, 24, 36 months) and NNH
# =============================================================================
local({
raw <- S1_OS
stopifnot(nrow(raw) == 30)
VAL <- c("OS12", "OS24", "OS36", "NNH")
stopifnot(all(unlist(raw[VAL]) %in% c("NA", "NB", "NEH") | !is.na(suppressWarnings(as.numeric(unlist(raw[VAL]))))))

GE <- "\u2265"
# ---- display labels (presentation only) -------------------------------------
TRIAL <- c("CHECKMATE 648" = "CheckMate 648", "KEYNOTE 590" = "KEYNOTE-590", "RATIONALE 306" = "RATIONALE-306",
           "ATTRACTION 3" = "ATTRACTION-3", "KEYNOTE 181" = "KEYNOTE-181", "RATIONALE 302" = "RATIONALE-302",
           "CHECKMATE 649" = "CheckMate 649", "KEYNOTE 859" = "KEYNOTE-859", "RATIONALE 305" = "RATIONALE-305",
           "KEYNOTE 811" = "KEYNOTE-811", "HERIZON-GEA-01" = "HERIZON-GEA-01", "CHECKMATE 577" = "CheckMate 577", "MATTERHORN" = "MATTERHORN",
           "TOPAZ-1" = "TOPAZ-1", "KEYNOTE 966" = "KEYNOTE-966", "IMbrave150" = "IMbrave150", "HIMALAYA" = "HIMALAYA",
           "CHECKMATE 9DW" = "CheckMate 9DW", "RATIONALE 301" = "RATIONALE-301", "CHECKMATE 8HW" = "CheckMate 8HW",
           "KEYNOTE 177" = "KEYNOTE-177", "ATOMIC" = "ATOMIC", "POD1UM-303" = "POD1UM-303")
INTERV <- c("Nivolumab-ChT" = "Nivolumab + ChT", "Nivolumab-Ipilimumab" = "Nivolumab + ipilimumab",
            "Pembrolizumab-ChT" = "Pembrolizumab + ChT", "Tislelizumab-ChT" = "Tislelizumab + ChT",
            "Nivolumab" = "Nivolumab", "Pembrolizumab" = "Pembrolizumab", "Tislelizumab" = "Tislelizumab",
            "Pembrolizumab-trastuzumab-ChT" = "Pembrolizumab + trastuzumab + ChT", "Zanidatamab-tislelizumab-ChT" = "Zanidatamab + tislelizumab + ChT", "Durvalumab-ChT" = "Durvalumab + ChT",
            "Atezolizumab-Bevacizumab" = "Atezolizumab + bevacizumab", "Durvalumab-Tremelimumab" = "Durvalumab + tremelimumab",
            "Durvalumab" = "Durvalumab", "Atezolizumab-ChT" = "Atezolizumab + ChT", "Retifenlimab+ChT" = "Retifanlimab + ChT")
CONTROL <- c("ChT" = "ChT", "Placebo" = "placebo", "Sorafenib" = "sorafenib", "Sorafenib/Lenvatinib" = "sorafenib or lenvatinib",
             "Nivolumab" = "nivolumab", "ChT-trastuzumab" = "trastuzumab + ChT")
bio_lab <- function(b) {
  b <- gsub("CPS >=1 and HER2 +", "CPS >=1, HER2+", b, fixed = TRUE)
  b <- gsub("^HER2 \\+$", "HER2+", b)
  b <- gsub("CPS >=1 / TAP >=1", "CPS/TAP >=1", b, fixed = TRUE)
  b <- gsub(">=", GE, b, fixed = TRUE)
  ifelse(b == "NA", "All-comers", b)
}
raw$trial_lab <- unname(TRIAL[raw$trial])
raw$regimen   <- paste(unname(INTERV[raw$intervention]), "vs", unname(CONTROL[raw$control]))
raw$bio_lab   <- bio_lab(raw$biomarker)
stopifnot(!anyNA(raw$trial_lab), !grepl("NA", raw$regimen))

# ---- panels (frames): column, title, setting suffix, sub-groups ---------------
sel <- function(cancer, line = NULL) which(raw$cancer == cancer & (is.null(line) | raw$line %in% line))
PANELS <- list(
  list(col = 1, title = "Esophageal SCC",
       subs = list(list(lab = "Advanced, first line", rows = sel("Esophageal SCC", "First line")),
                   list(lab = "Advanced, second line", rows = sel("Esophageal SCC", "Second line")))),
  list(col = 1, title = "Gastric/esophageal adenocarcinoma",
       subs = list(list(lab = "Advanced, first line", rows = sel("Gastric/esophageal Adenocarcinoma")))),
  list(col = 1, title = "Esophagogastric cancer, resectable",
       subs = list(list(lab = "Adjuvant, after neoadjuvant CRT", rows = sel("Esophageal and GEJ SCC and adenocarcinoma")),
                   list(lab = "Perioperative", rows = sel("Gastric/GEJ adenocarcinoma")))),
  list(col = 2, title = "Biliary tract cancer",
       subs = list(list(lab = "Advanced, first line", rows = sel("BTC")))),
  list(col = 2, title = "Hepatocellular carcinoma",
       subs = list(list(lab = "Advanced, first line", rows = sel("HCC")))),
  list(col = 2, title = "Colorectal cancer",
       subs = list(list(lab = "Advanced, first line", rows = sel("CRC")),
                   list(lab = "Adjuvant (colon)", rows = sel("Colon")))),
  list(col = 2, title = "Anal SCC",
       subs = list(list(lab = "Advanced, first line", rows = sel("Anal SCC")))))
used <- unlist(lapply(PANELS, function(p) unlist(lapply(p$subs, `[[`, "rows"))))
stopifnot(length(used) == 30, setequal(used, 1:30))          # every scenario shown exactly once

# ---- style ------------------------------------------------------------------
INK <- "#000000"; FRAME <- "#B9C0C9"; LINE <- "#C3C9D1"; TAG_FILL <- "#E9ECEF"
BINS <- c("\u22645", "6\u201310", "11\u201320", "21\u201350", ">50")
bin_of <- function(x) as.integer(cut(x, c(-Inf, 5, 10, 20, 50, Inf)))
BLUE <- c("#0B3C6E", "#1F63A8", "#4A90D0", "#9CC3E8", "#D3E4F4"); BLUE_TXT <- c(rep("white", 3), rep(INK, 2))
RED  <- c("#6B0F1A", "#A3162A", "#D7263D", "#EE9AA3", "#F8D0D4"); RED_TXT  <- c(rep("white", 3), rep(INK, 2))
SPECIAL_FILL <- "#E6E8EB"
BAND_B <- "#EEF3F9"; BAND_H <- "#FCEDEF"
CIRC_D <- 0.225                                  # circle diameter, inches
PT_NUM <- 6.2; PT_LAB <- 6.6; PT_TAG <- 6.2; PT_TITLE <- 7.4

# ---- helpers ------------------------------------------------------------------
pt_size <- function(d_in, stroke) (d_in * 72 - stroke * .stroke / 2) / .pt   # geom_point size for a diameter in inches

# ---- horizontal geometry ------------------------------------------------------
M_OUT <- 0.02; GAP <- 0.1
fw <- (W - 2 * M_OUT - GAP) / 2
COLX0 <- c(M_OUT, M_OUT + fw + GAP); COLX1 <- COLX0 + fw
PITCH <- 0.29; NNH_GAP <- 0.5
xs_of <- function(x1) { nnh <- x1 - 0.3; os36 <- nnh - NNH_GAP; c(OS12 = os36 - 2 * PITCH, OS24 = os36 - PITCH, OS36 = os36, NNH = nnh) }
LAB_X <- function(x0) x0 + 0.09
lab_room <- function(x0, x1) xs_of(x1)[["OS12"]] - CIRC_D / 2 - 0.1 - LAB_X(x0)

# ---- vertical geometry (inches from the top) -----------------------------------
TOP0 <- 0.03
HEAD_H <- 0.2; TAG_H <- 0.22; IN_TOP <- 0.04; ROW2_H <- 0.25; ROW3_H <- 0.335; PAD_B <- 0.05; FGAP <- 0.1
room <- lab_room(COLX0[1], COLX1[1])
raw$wrap <- sapply(raw$regimen, function(s) sw(s, PT_LAB) > room)
raw$line2 <- ifelse(raw$wrap, sub(" vs .*$", "", raw$regimen), raw$regimen)
raw$line3 <- ifelse(raw$wrap, sub("^.* (vs .*)$", "\\1", raw$regimen), NA)

col_y <- c(TOP0, TOP0)
drawn <- list(); T <- list(); frames <- list(); bands <- list(); tags <- list(); circ <- list(); lines_l <- list(); ctext <- list()
fid <- 0; first_in_col <- c(TRUE, TRUE)
for (p in PANELS) {
  cx0 <- COLX0[p$col]; cx1 <- COLX1[p$col]; xs <- xs_of(cx1); y0 <- col_y[p$col]
  fid <- fid + 1
  first <- first_in_col[p$col]
  head_y <- if (first) y0 + HEAD_H + 0.06 else y0 + HEAD_H / 2                         # heading sits just above its frame
  T <- add(T, tx(cx0 + 0.03, head_y, p$title, PT_TITLE, INK, "bold", 0))
  hh <- HEAD_H
  if (first) {                                                                          # column headers, outside the frame
    T <- add(T, tx(xs[["OS24"]], y0 + HEAD_H / 2, "Overall survival NNT", 6.8, INK, "bold"))
    T <- add(T, tx(xs[["NNH"]], y0 + HEAD_H / 2, "NNH", 6.8, INK, "bold"))
    T <- add(T, tx(xs[c("OS12", "OS24", "OS36")], y0 + HEAD_H + 0.06, c("12 mo", "24 mo", "36 mo"), 6.3, INK, "bold"))
    T <- add(T, tx(xs[["NNH"]], y0 + HEAD_H + 0.06, paste0("Grade ", GE, "3 TRAE"), 6.0, INK, "bold"))
    hh <- HEAD_H + 0.15
    first_in_col[p$col] <- FALSE
  }
  f_top <- y0 + hh; y <- f_top + IN_TOP; band_top <- y
  for (sgrp in p$subs) {
    tw <- sw(sgrp$lab, PT_TAG)                                                          # setting tag (small box)
    tags <- add(tags, rrect(LAB_X(cx0) - 0.02, LAB_X(cx0) + tw + 0.1, -(y + 0.035 + 0.15), -(y + 0.035), 0.035, 3000 + length(tags)))
    T <- add(T, tx(LAB_X(cx0) + 0.04, y + 0.035 + 0.075, sgrp$lab, PT_TAG, INK, "plain", 0))
    y <- y + TAG_H
    for (i in sgrp$rows) {
      h <- if (raw$wrap[i]) ROW3_H else ROW2_H
      yc <- y + h / 2
      l1 <- y + 0.073; l2 <- y + 0.166; l3 <- y + 0.252
      T <- add(T, tx(LAB_X(cx0), l1, raw$trial_lab[i], PT_LAB + 0.2, INK, "bold", 0))
      T <- add(T, tx(LAB_X(cx0) + sw(raw$trial_lab[i], PT_LAB + 0.2, "bold") + 0.08, l1, raw$bio_lab[i], PT_LAB - 0.4, INK, "plain", 0))
      T <- add(T, tx(LAB_X(cx0), l2, raw$line2[i], PT_LAB - 0.2, INK, "plain", 0))
      if (raw$wrap[i]) T <- add(T, tx(LAB_X(cx0), l3, raw$line3[i], PT_LAB - 0.2, INK, "plain", 0))
      lines_l <- add(lines_l, data.frame(x = xs[["OS12"]], xend = xs[["OS36"]], y = yc))
      for (v in VAL) {
        val <- raw[[v]][i]; num <- suppressWarnings(as.numeric(val)); harm <- v == "NNH"
        drawn <- add(drawn, data.frame(i = i, v = v, shown = if (!is.na(num) || val %in% c("NB", "NEH")) val else "NA"))
        if (!is.na(num)) {
          b <- bin_of(num)
          circ  <- add(circ, data.frame(x = xs[[v]], y = yc, fill = if (harm) RED[b] else BLUE[b], col = "white", kind = "value"))
          ctext <- add(ctext, tx(xs[[v]], yc, val, PT_NUM, if (harm) RED_TXT[b] else BLUE_TXT[b], "bold"))
        } else if (val %in% c("NB", "NEH")) {
          circ  <- add(circ, data.frame(x = xs[[v]], y = yc, fill = SPECIAL_FILL, col = "white", kind = "special"))
          ctext <- add(ctext, tx(xs[[v]], yc, val, PT_NUM - 0.2, INK, "bold"))
        } else {
          circ  <- add(circ, data.frame(x = xs[[v]], y = yc, fill = "white", col = "#A7AFBA", kind = "na"))
        }
      }
      y <- y + h
    }
  }
  band_bot <- y
  y <- y + PAD_B
  frames <- add(frames, rrect(cx0, cx1, -y, -f_top, 0.05, fid))                        # stored as negated "from top"
  r <- CIRC_D / 2 + 0.05
  bands <- add(bands, cbind(rrect(xs[["OS12"]] - r, xs[["OS36"]] + r, -band_bot - 0.01, -band_top + 0.005, 0.04, 1000 + fid), fill = BAND_B))
  bands <- add(bands, cbind(rrect(xs[["NNH"]] - r, xs[["NNH"]] + r, -band_bot - 0.01, -band_top + 0.005, 0.04, 2000 + fid), fill = BAND_H))
  col_y[p$col] <- y + FGAP
}

# ---- key (bottom of the right-hand column) -------------------------------------
ky <- col_y[2] + 0.06; kx0 <- LAB_X(COLX0[2]); key_c <- list(); key_t <- list()
key_row <- function(y, title, pal, txtc) {
  x <- kx0 + sw(c("OS NNT", "NNH"), 6.4, "bold") + 0.14
  key_t <<- add(key_t, tx(kx0, y, title, 6.4, INK, "bold", 0))
  for (b in seq_along(BINS)) {
    key_c <<- add(key_c, data.frame(x = x + 0.07, y = y, fill = pal[b], col = "white", kind = "value"))
    key_t <<- add(key_t, tx(x + 0.17, y, BINS[b], 6.3, INK, "plain", 0)); x <- x + 0.17 + sw(">50", 6.3) + 0.22
  }
}
key_row(ky + 0.08, "OS NNT", BLUE); key_row(ky + 0.3, "NNH", RED)
x <- kx0; yk <- ky + 0.52
for (it in list(list("NB", "No benefit", INK, SPECIAL_FILL, "white"), list("NEH", "No excess harm", INK, SPECIAL_FILL, "white"),
                list("", "Not available", INK, "white", "#A7AFBA"))) {
  key_c <- add(key_c, data.frame(x = x + 0.11, y = yk, fill = it[[4]], col = it[[5]], kind = "special"))
  if (nzchar(it[[1]])) key_t <- add(key_t, tx(x + 0.11, yk, it[[1]], PT_NUM - 0.2, it[[3]], "bold"))
  key_t <- add(key_t, tx(x + 0.26, yk, it[[2]], 6.3, INK, "plain", 0)); x <- x + 0.26 + sw(it[[2]], 6.3) + 0.25
}
H <- max(col_y[1] - FGAP, yk + 0.16) + 0.03

# ---- assemble (convert "inches from top" to plot coordinates) ------------------
Y <- function(v) H - v
bind <- function(l) do.call(rbind, l)
FR <- bind(frames); FR$y <- H + FR$y                        # negated-from-top -> plot
BD <- bind(bands);  BD$y <- H + BD$y
CI <- rbind(bind(circ), bind(key_c)); CI$y <- Y(CI$y)
LN <- bind(lines_l); LN$y <- Y(LN$y)
TT <- rbind(bind(T), bind(ctext), bind(key_t)); TT$y <- Y(TT$y)
TG <- bind(tags); TG$y <- H + TG$y
S_OUT <- pt_size(CIRC_D, 0.6)

TXT <- function(df) geom_text(data = df, aes(x = x, y = y, label = label, hjust = hjust, fontface = face,
                               size = I(pt / .pt), colour = I(col)), family = FONT)
p <- ggplot() +
  geom_polygon(data = FR, aes(x = x, y = y, group = id), fill = "white", colour = NA) +
  geom_polygon(data = BD, aes(x = x, y = y, group = id, fill = I(fill))) +
  geom_polygon(data = TG, aes(x = x, y = y, group = id), fill = TAG_FILL) +
  geom_segment(data = LN, aes(x = x, xend = xend, y = y, yend = y), colour = LINE, linewidth = 0.55) +
  geom_point(data = CI, aes(x = x, y = y, fill = I(fill), colour = I(col)), shape = 21, size = S_OUT, stroke = 0.6) +
  geom_polygon(data = FR, aes(x = x, y = y, group = id), fill = NA, colour = FRAME, linewidth = 0.45) +
  TXT(TT) +
  scale_x_continuous(limits = c(0, W), expand = c(0, 0)) +
  scale_y_continuous(limits = c(0, H), expand = c(0, 0)) +
  theme_void() +
  theme(plot.margin = margin(0, 0, 0, 0), plot.background = element_rect(fill = "white", colour = NA))

# ---- consistency check: every plotted value equals the Supplementary Table -----
DR <- bind(drawn)
stopifnot(nrow(DR) == nrow(raw) * length(VAL), !any(duplicated(DR[c("i", "v")])),
          all(DR$shown == mapply(function(i, v) raw[[v]][i], DR$i, DR$v)))
message(sprintf("Consistency check passed: %d scenarios x 4 values plotted exactly as in the Supplementary Table.", nrow(raw)))

save_pdf(p, "Figure3.pdf", W, H)
message(sprintf("Saved Figure3.pdf (%.2f x %.2f in)", W, H))
})

# =============================================================================
# 5. FIGURE 4 (two example cards, panels (A) and (B)) and FIGURE S1 (all cards)
# =============================================================================
local({
cards <- CARDS
stopifnot(nrow(cards) == 30)
GE <- "\u2265"; MINUS <- "\u2212"; NDASH <- "\u2013"
cards$biomarker <- gsub(">=", GE, cards$biomarker, fixed = TRUE)

# ---- visual language (same as Figures 2 and 3) -------------------------------
INK <- "#000000"; FRAME <- "#B9C0C9"; TAG_FILL <- "#E9ECEF"; TRACK <- "#E3E7EC"
BAND_B <- "#EEF3F9"; BAND_H <- "#FCEDEF"; SPECIAL_FILL <- "#E6E8EB"; NA_LINE <- "#A7AFBA"
BLUE <- c("#0B3C6E", "#1F63A8", "#4A90D0", "#9CC3E8", "#D3E4F4"); BLUE_TXT <- c(rep("white", 3), rep(INK, 2))
RED  <- c("#6B0F1A", "#A3162A", "#D7263D", "#EE9AA3", "#F8D0D4"); RED_TXT  <- c(rep("white", 3), rep(INK, 2))
bin_of <- function(x) as.integer(cut(x, c(-Inf, 5, 10, 20, 50, Inf)))
DOT_CTRL <- "#8A94A3"; DOT_IO_B <- "#1F63A8"; DOT_IO_H <- "#D7263D"; BAR_B <- "#9CC3E8"; BAR_H <- "#EE9AA3"

fmt_pct  <- function(x) ifelse(abs(x - round(x)) < 1e-9, sprintf("%d%%", as.integer(round(x))), sprintf("%.1f%%", x))
fmt_diff <- function(d) paste0(ifelse(d > 0, "+", ifelse(d < 0, MINUS, "")), sub("%", "", fmt_pct(abs(d))), "%")
round_half_up <- function(x) floor(x + 0.5 + 1e-9)
per100 <- function(d) { if (is.na(d)) return(NDASH); r <- round_half_up(abs(d)); if (r == 0) "0" else paste0(if (d > 0) "+" else MINUS, r) }

# ---- one card -----------------------------------------------------------------
CW <- 3.4
X_LAB <- 0.14; X_TRK0 <- 0.9; X_TRK1 <- 1.7; X_VAL <- 1.8; X_DIF <- 2.76; X_CIR <- 3.12
CIRC_D <- 0.2; ROW_H <- 0.2; PT_ROW <- 6.6

card_spec <- function(i) {
  cd <- cards[i, ]
  lab <- c(OS12 = "OS 12 mo", OS24 = "OS 24 mo", OS36 = "OS 36 mo",
           PFS12 = paste(cd$pfs_lab, "12 mo"), PFS24 = paste(cd$pfs_lab, "24 mo"), PFS36 = paste(cd$pfs_lab, "36 mo"),
           ORR = if (cd$resp_lab == "NONE") "Response" else cd$resp_lab)
  ben <- data.frame(label = unname(lab[EP]), io = num(unlist(cd[paste0(EP, "_io")])), ctl = num(unlist(cd[paste0(EP, "_c")])),
                    nnt = vapply(EP, function(e) calc(cd[[paste0(e, "_io")]], cd[[paste0(e, "_c")]]), ""),
                    na_text = ifelse(EP == "ORR" & cd$resp_lab == "NONE", "Not applicable", "Not available"), stringsAsFactors = FALSE)
  d <- function(e) num(cd[[paste0(e, "_io")]]) - num(cd[[paste0(e, "_c")]])
  if (cd$mode == "adv") {
    tiles <- data.frame(big = c(per100(d("OS12")), per100(d("OS24")), per100(d("ORR")), per100(d("TRAE"))),
                        cap = c("alive at 12 mo", "alive at 24 mo", "responders", paste0("grade ", GE, "3 TRAE")))
  } else {
    free <- if (cd$pfs_lab == "EFS") "event-free" else "disease-free"
    tiles <- data.frame(big = c(per100(d("PFS24")), per100(d("PFS36")), per100(d("OS36")), per100(d("TRAE"))),
                        cap = c(paste(free, "at 24 mo"), paste(free, "at 36 mo"), "alive at 36 mo", paste0("grade ", GE, "3 TRAE")))
  }
  tiles$kind <- c("benefit", "benefit", "benefit", "harm")
  foot <- character(0)                                          # explanations go in the legend text, not on the card
  list(trial = cd$trial, regimen = cd$regimen, tags = c(cd$disease, cd$setting, cd$biomarker), category = cd$category,
       benefit = ben, harm = list(io = num(cd$TRAE_io), ctl = num(cd$TRAE_c), nnh = calc(cd$TRAE_io, cd$TRAE_c, TRUE)),
       per100 = tiles, foot = foot)
}

draw_card <- function(cd, ox = 0, oy = 0, H_fixed = NA) {
  L <- list(T = list(), poly = list(), band = list(), seg = list(), dot = list(), circ = list())
  pid <- 0; newid <- function() { pid <<- pid + 1; pid + 1e4 * (round(ox * 10) + 100 * round(oy * 10) + 1) }
  y <- 0.1
  L$T <- add(L$T, tx(X_LAB, y + 0.1, cd$trial, 11, INK, "bold", 0))
  cw_ <- sw(cd$category, 6.3) + 0.12
  L$poly <- add(L$poly, cbind(rrect(CW - 0.12 - cw_, CW - 0.12, -(y + 0.18), -(y + 0.02), 0.035, newid()), fill = TAG_FILL))
  L$T <- add(L$T, tx(CW - 0.12 - cw_ + 0.06, y + 0.1, cd$category, 6.3, INK, "plain", 0))
  y <- y + 0.25
  L$T <- add(L$T, tx(X_LAB, y + 0.06, cd$regimen, 7.6, INK, "plain", 0)); y <- y + 0.17
  tx0 <- X_LAB - 0.02; xcur <- tx0; ytag <- y + 0.02
  for (tg in cd$tags) {
    w <- sw(tg, 6.3) + 0.12
    if (xcur + w > CW - 0.12) { xcur <- tx0; ytag <- ytag + 0.2 }
    L$poly <- add(L$poly, cbind(rrect(xcur, xcur + w, -(ytag + 0.16), -ytag, 0.035, newid()), fill = TAG_FILL))
    L$T <- add(L$T, tx(xcur + 0.06, ytag + 0.08, tg, 6.3, INK, "plain", 0))
    xcur <- xcur + w + 0.05
  }
  y <- ytag + 0.28

  row <- function(lab, io, ctl, val, harm = FALSE, na_text = "Not available") {
    yc <- y + ROW_H / 2
    L$T   <<- add(L$T, tx(X_LAB, yc, lab, PT_ROW, INK, "plain", 0))
    L$seg <<- add(L$seg, data.frame(x = X_TRK0, xend = X_TRK1, y = yc, col = TRACK, lw = 1.6))
    if (!is.na(io) && !is.na(ctl)) {
      xi <- X_TRK0 + io / 100 * (X_TRK1 - X_TRK0); xc <- X_TRK0 + ctl / 100 * (X_TRK1 - X_TRK0)
      L$seg <<- add(L$seg, data.frame(x = xc, xend = xi, y = yc, col = if (harm) BAR_H else BAR_B, lw = 1.6))
      L$dot <<- add(L$dot, data.frame(x = c(xc, xi), y = yc, col = c(DOT_CTRL, if (harm) DOT_IO_H else DOT_IO_B)))
      L$T   <<- add(L$T, tx(X_VAL, yc, sprintf("%s vs %s", fmt_pct(io), fmt_pct(ctl)), PT_ROW, INK, "plain", 0))
      L$T   <<- add(L$T, tx(X_DIF, yc, fmt_diff(io - ctl), PT_ROW, INK, "bold"))
    } else L$T <<- add(L$T, tx(X_VAL, yc, na_text, PT_ROW, INK, "plain", 0))
    n <- num(val)
    if (!is.na(n)) {
      b <- bin_of(n)
      L$circ <<- add(L$circ, data.frame(x = X_CIR, y = yc, fill = if (harm) RED[b] else BLUE[b], col = "white"))
      L$T    <<- add(L$T, tx(X_CIR, yc, val, 6.2, if (harm) RED_TXT[b] else BLUE_TXT[b], "bold"))
    } else if (!is.na(val) && val %in% c("NB", "NEH")) {
      L$circ <<- add(L$circ, data.frame(x = X_CIR, y = yc, fill = SPECIAL_FILL, col = "white"))
      L$T    <<- add(L$T, tx(X_CIR, yc, val, 6, INK, "bold"))
    } else L$circ <<- add(L$circ, data.frame(x = X_CIR, y = yc, fill = "white", col = NA_LINE))
    y <<- y + ROW_H
  }

  b_top <- y                                                   # benefit block
  L$T <- add(L$T, tx(X_LAB, y + 0.1, "Benefit", 7.2, INK, "bold", 0))
  L$T <- add(L$T, tx(X_DIF, y + 0.1, "Difference", 6.2, INK, "bold"))
  L$T <- add(L$T, tx(X_CIR, y + 0.1, "NNT", 6.4, INK, "bold"))
  y <- y + 0.21
  for (r in seq_len(nrow(cd$benefit))) with(cd$benefit[r, ], row(label, io, ctl, nnt, na_text = na_text))
  b_bot <- y + 0.04
  L$band <- add(L$band, cbind(rrect(0.06, CW - 0.06, -b_bot, -b_top, 0.05, newid()), fill = BAND_B))

  y <- b_bot + 0.06; h_top <- y                                # harm block
  L$T <- add(L$T, tx(X_LAB, y + 0.1, "Harm", 7.2, INK, "bold", 0))
  L$T <- add(L$T, tx(X_CIR, y + 0.1, "NNH", 6.4, INK, "bold"))
  y <- y + 0.19
  row(paste0("Grade ", GE, "3 TRAE"), cd$harm$io, cd$harm$ctl, cd$harm$nnh, harm = TRUE)
  h_bot <- y + 0.04
  L$band <- add(L$band, cbind(rrect(0.06, CW - 0.06, -h_bot, -h_top, 0.05, newid()), fill = BAND_H))

  y <- h_bot + 0.1                                             # per 100 patients
  L$T <- add(L$T, tx(X_LAB, y + 0.09, "Per 100 patients treated", 7.2, INK, "bold", 0)); y <- y + 0.2
  n_t <- nrow(cd$per100); gap <- 0.06; tw <- (CW - 0.12 - (n_t - 1) * gap) / n_t; TH <- 0.52
  for (k in seq_len(n_t)) {
    x0 <- 0.06 + (k - 1) * (tw + gap); harm <- cd$per100$kind[k] == "harm"
    L$band <- add(L$band, cbind(rrect(x0, x0 + tw, -(y + TH), -y, 0.05, newid()), fill = if (harm) BAND_H else BAND_B))
    L$seg  <- add(L$seg, data.frame(x = x0 + 0.08, xend = x0 + tw - 0.08, y = y + 0.035, col = if (harm) DOT_IO_H else DOT_IO_B, lw = 1.2))
    L$T    <- add(L$T, tx(x0 + tw / 2, y + 0.19, cd$per100$big[k], 12, INK, "bold"))
    cap <- cd$per100$cap[k]
    if (sw(cap, 6.1) > tw - 0.08) {                            # wrap long captions onto two lines
      parts <- strsplit(cap, " ")[[1]]; cut_at <- ceiling(length(parts) / 2)
      L$T <- add(L$T, tx(x0 + tw / 2, y + 0.345, paste(parts[1:cut_at], collapse = " "), 6.1, INK, "plain"))
      L$T <- add(L$T, tx(x0 + tw / 2, y + 0.435, paste(parts[-(1:cut_at)], collapse = " "), 6.1, INK, "plain"))
    } else L$T <- add(L$T, tx(x0 + tw / 2, y + 0.37, cap, 6.1, INK, "plain"))
  }
  y <- y + TH + 0.1
  foot_h <- if (length(cd$foot)) length(cd$foot) * 0.11 + 0.05 else 0
  H <- if (is.na(H_fixed)) y + foot_h else H_fixed
  yf <- H - foot_h                                             # footnote sits at the bottom of the card
  for (ln in cd$foot) { L$T <- add(L$T, tx(X_LAB, yf + 0.05, ln, 6, INK, "plain", 0)); yf <- yf + 0.11 }
  L$frame <- rrect(0, CW, -H, 0, 0.07, newid())
  shift <- function(d, neg = FALSE) {
    if (is.null(d)) return(NULL)
    d$x <- d$x + ox; if (!is.null(d$xend)) d$xend <- d$xend + ox
    d$y <- if (neg) -oy + d$y else -(oy + d$y); d
  }
  bind <- function(l) if (length(l)) do.call(rbind, l) else NULL
  list(T = shift(bind(L$T)), poly = shift(bind(L$poly), TRUE), band = shift(bind(L$band), TRUE), seg = shift(bind(L$seg)),
       dot = shift(bind(L$dot)), circ = shift(bind(L$circ)), frame = shift(L$frame, TRUE), H = H)
}

layers_of <- function(g) list(
  geom_polygon(data = g$frame, aes(x = x, y = y, group = id), fill = "white", colour = NA),
  geom_polygon(data = g$band, aes(x = x, y = y, group = id, fill = I(fill))),
  geom_polygon(data = g$poly, aes(x = x, y = y, group = id, fill = I(fill))),
  geom_segment(data = g$seg, aes(x = x, xend = xend, y = y, yend = y, colour = I(col), linewidth = I(lw)), lineend = "round"),
  geom_point(data = g$dot, aes(x = x, y = y, colour = I(col)), size = 1.7, stroke = 0),
  geom_point(data = g$circ, aes(x = x, y = y, fill = I(fill), colour = I(col)), shape = 21, size = (CIRC_D * 72 - 0.6 * .stroke / 2) / .pt, stroke = 0.6),
  geom_polygon(data = g$frame, aes(x = x, y = y, group = id), fill = NA, colour = FRAME, linewidth = 0.45),
  geom_text(data = g$T, aes(x = x, y = y, label = label, hjust = hjust, fontface = face, size = I(pt / .pt), colour = I(col)), family = FONT))
canvas <- function(layers, W, H) ggplot() + layers +
  scale_x_continuous(limits = c(0, W), expand = c(0, 0)) + scale_y_continuous(limits = c(-H, 0), expand = c(0, 0)) +
  theme_void() + theme(plot.margin = margin(0, 0, 0, 0), plot.background = element_rect(fill = "white", colour = NA))
txt_layer <- function(df) geom_text(data = df, aes(x = x, y = y, label = label, hjust = hjust, fontface = face, size = I(pt / .pt), colour = I(col)), family = FONT)

specs <- lapply(seq_len(nrow(cards)), card_spec)
H_CARD <- max(sapply(specs, function(s) draw_card(s)$H))          # one height for every card

# ---- key: meaning of the circles (same as Figure 3) --------------------------------
BINS <- c("\u22645", "6\u201310", "11\u201320", "21\u201350", ">50")
key_block <- function(ox, oy, wide = TRUE) {
  T <- list(); C <- list(); KD <- CIRC_D
  title_w <- sw(c("NNT", "NNH"), 6.6, "bold") + 0.12
  bins_row <- function(x, yy, title, pal) {
    T <<- add(T, tx(x, yy, title, 6.6, INK, "bold", 0)); x <- x + title_w
    for (b in seq_along(BINS)) {
      C <<- add(C, data.frame(x = x + KD / 2, y = yy, fill = pal[b], col = "white"))
      T <<- add(T, tx(x + KD + 0.05, yy, BINS[b], 6.4, INK, "plain", 0)); x <- x + KD + 0.05 + sw(">50", 6.4) + 0.14
    }
    x
  }
  special_row <- function(x, yy) {
    for (it in list(c("NB", "No benefit"), c("NEH", "No excess harm"), c("", "Not available"))) {
      C <<- add(C, data.frame(x = x + KD / 2, y = yy, fill = if (nzchar(it[1])) SPECIAL_FILL else "white",
                              col = if (nzchar(it[1])) "white" else NA_LINE))
      if (nzchar(it[1])) T <<- add(T, tx(x + KD / 2, yy, it[1], 6, INK, "bold"))
      T <<- add(T, tx(x + KD + 0.06, yy, it[2], 6.4, INK, "plain", 0)); x <- x + KD + 0.06 + sw(it[2], 6.4) + 0.2
    }
  }
  if (wide) {                                  # 2 rows: NNT and NNH bins side by side, then NB / NEH / not available
    xe <- bins_row(ox, oy + 0.12, "NNT", BLUE); bins_row(xe + 0.2, oy + 0.12, "NNH", RED)
    special_row(ox, oy + 0.37); h <- 0.5
  } else {                                     # 3 rows (card width)
    bins_row(ox, oy + 0.12, "NNT", BLUE); bins_row(ox, oy + 0.37, "NNH", RED)
    special_row(ox, oy + 0.62); h <- 0.75
  }
  bind <- function(l) do.call(rbind, l)
  Td <- bind(T); Td$y <- -Td$y; Cd <- bind(C); Cd$y <- -Cd$y
  list(layers = list(geom_point(data = Cd, aes(x = x, y = y, fill = I(fill), colour = I(col)), shape = 21,
                                size = (KD * 72 - 0.6 * .stroke / 2) / .pt, stroke = 0.6),
                     txt_layer(Td)), h = h)
}

# ---- Figure 4: two example cards + key -----------------------------------------
H_FIG4 <- max(sapply(specs[FIG4_CARDS], function(s) draw_card(s)$H))
W4 <- W; gap4 <- W4 - 2 * CW - 0.04; top4 <- 0.24
kb <- key_block(0.1, top4 + H_FIG4 + 0.1, wide = TRUE)
H4 <- top4 + H_FIG4 + 0.1 + kb$h + 0.02
lay <- list()
for (k in 1:2) {
  ox <- 0.02 + (k - 1) * (CW + gap4)
  lay <- c(lay, layers_of(draw_card(specs[[FIG4_CARDS[k]]], ox = ox, oy = top4, H_fixed = H_FIG4)))
  lay <- c(lay, list(txt_layer(tx(ox + 0.02, -0.11, paste0("(", LETTERS[k], ")"), 11, INK, "bold", 0))))   # IJC panel labels
}
save_pdf(canvas(c(lay, kb$layers), W4, H4), "Figure4.pdf", W4, H4)
message(sprintf("Saved Figure4.pdf (%.2f x %.2f in)", W4, H4))

# ---- Figure S1: all 30 cards, one card per page, each with the key ---------------
kb1 <- key_block(0.1, H_CARD + 0.1, wide = FALSE)
W1 <- CW + 0.04; H1 <- H_CARD + 0.1 + kb1$h + 0.02
card_page <- function(i) canvas(c(layers_of(draw_card(specs[[i]], ox = 0.02, oy = 0.02, H_fixed = H_CARD)), kb1$layers), W1, H1)
cairo_pdf(file.path(OUT_DIR, "FigureS1.pdf"), width = W1, height = H1, family = FONT, onefile = TRUE)
for (i in seq_along(specs)) print(card_page(i))
invisible(dev.off())
message(sprintf("Saved FigureS1.pdf (%d pages, %.2f x %.2f in)", length(specs), W1, H1))
})

if (!is.null(.meas$dev) && .meas$dev %in% dev.list()) invisible(dev.off(.meas$dev))
message("All figures saved to:\n", OUT_DIR)

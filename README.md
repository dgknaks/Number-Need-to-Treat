# NNT and NNH with NCCN-recommended immunotherapy in gastrointestinal cancers

Code and extracted trial-level data for:

> Aksu MD, Kayaalp M, Baba K, Akkus E. Number needed to treat and number needed to harm with NCCN-recommended immunotherapy-based regimens in gastrointestinal cancers: A trial-level analysis of phase III trials. *International Journal of Cancer* (under review).

Repository: https://github.com/dgknaks/Number-Need-to-Treat

All inputs are published, aggregate trial data; the sources are cited in the article and in `data/per_arm_n.csv`. All calculations, statistical analyses and figures are in R; only the automated Kaplan–Meier digitizer is in Python.

## Contents

| Path | What it does |
|---|---|
| `R/ci_compute.R` | 95% CIs for NNT (ORR/MPR and 24-month OS) and NNH (grade ≥3 TRAE) (Table S3). Writes `data/ci_results.csv`. |
| `R/R2_sensitivity.R` | Sensitivity analyses of the proportion of comparisons with NNT < NNH (Table S4), using the NNT/NNH values in `data/cards.csv`. |
| `R/manual_vs_automated.R` | Agreement statistics for Table S5D (mean absolute difference, Bland–Altman limits, ICC(2,1), NNT agreement). |
| `R/figure_s2.R` | Draws Figure S2 (digitized versus reported landmark estimates). Output goes to `Figures/`. |
| `R/figures.R` | Draws Figures 2–4 and the point-of-care cards of Figure S1 (30 scenarios), after checking every value against Table S1. Output goes to `Figures/`. |
| `python/rationale306_km.py` | Kaplan–Meier OS at 12, 24 and 36 months for RATIONALE-306 in the CPS ≥1 population, from the published patient-level Source Data of the 3-year report (not redistributed). |
| `python/km_digitize.py` | Automated Kaplan–Meier digitizer used for the digitization accuracy checks (Tables S5A and S5D). |
| `data/cards.csv` | Rates per scenario and endpoint (immunotherapy vs control) and the resulting NNT/NNH (Table S1). |
| `data/per_arm_n.csv` | Per-arm efficacy and safety denominators with their sources. |
| `data/digitization_reported_vs_digitized.csv` | Reported vs automatically digitized landmark values (Table S5A). |
| `data/digitization_manual_himalaya.csv` | HIMALAYA 24-month OS digitized manually by two investigators (Table S5C). |
| `data/digitization_manual_vs_automated.csv` | Manually extracted versus automatically re-extracted values (Table S5D). |
| `data/digitization_printed_extra.csv` | Printed landmark values read with the digitizer, as a check of the method. |
| `data/ci_results.csv` | Output of `R/ci_compute.R` (Table S3). |
| `data/curve_readings_by_Claude/` | Landmark values for CheckMate 648 (CPS ≥1), CheckMate 8HW (versus chemotherapy) and HERIZON-GEA-01, read in plotextractor.com by Claude (Anthropic) and approved by the first author, with calibration checks against printed landmarks and a comparison with the automated digitizer. |

## Requirements

- R ≥ 4.1 with ggplot2 ≥ 3.4 (for the figures); the other R scripts use base R only. Run R in a UTF-8 locale (the default on current macOS, Windows and Linux) so that "∞" is written correctly.
- Python ≥ 3.9 with numpy and Pillow, and poppler (`pdftoppm`), for the digitizer; numpy and openpyxl for `rationale306_km.py`.

## Usage

Run from the repository root:

```bash
Rscript R/ci_compute.R            # Table S3 -> data/ci_results.csv
Rscript R/R2_sensitivity.R        # Table S4
Rscript R/manual_vs_automated.R   # Table S5D
Rscript R/figure_s2.R             # Figure S2 -> Figures/
Rscript R/figures.R               # Figures 2-4 and S1 -> Figures/
python python/rationale306_km.py <Source_Data.xlsx>
python python/km_digitize.py <pdf> <page> <x0> <y0> <x1> <y1> <xmax> <xstep> <times> <name:R,G,B> ...
```

For `km_digitize.py`, the crop box is given in pixel coordinates at 110 dpi on the rendered page, `xmax` and `xstep` describe the time axis, `times` is a comma-separated list of landmarks, and each curve is identified by its name and RGB colour. The script renders the page at 400 dpi, calibrates the axes from the tick marks and traces each curve from time zero. Optional environment settings (axis calibration, masking of legends and labels, page rotation) are described at the top of the script.

## Methods in brief

- NNT = 1 / (P_immunotherapy − P_control), NNH likewise for grade ≥3 TRAEs; both rounded up to the next whole patient.
- 95% CI of the risk difference: Newcombe hybrid score method (Newcombe, Stat Med 1998), inverted to NNT/NNH; intervals that include zero are written as NNTB x to ∞ to NNTH y (Altman, BMJ 1998).
- HR-based 24-month NNT: 1 / (S_c(24)^HR − S_c(24)), with the CI from the HR's 95% CI (Altman and Andersen, BMJ 1999).
- Manual versus automated extraction (Table S5D): every Table S1 landmark value read manually from a published curve, with its source figure available (71 values, 12 trials), was re-read with `python/km_digitize.py`. Values that differed by more than 3 percentage points were rechecked against the source figure. Curve values added in the January 2027 update (CheckMate 648 CPS ≥1, CheckMate 8HW versus chemotherapy, HERIZON-GEA-01) were read by Claude in plotextractor.com, checked against printed landmarks and the numbers at risk, and approved by the first author (`data/curve_readings_by_Claude/`).

## AI assistance

Claude (Anthropic) assisted with code generation and read the curves listed above. All code was reviewed by the authors, and its output was verified against the published values.

## License

MIT (see `LICENSE`).

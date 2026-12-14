# NNT and NNH with NCCN-recommended immunotherapy in gastrointestinal cancers

Code and extracted trial-level data for:

> Aksu MD, Kayaalp M, Baba K, Akkus E. Number needed to treat and number needed to harm with NCCN-recommended immunotherapy-based regimens in gastrointestinal cancers: A trial-level analysis of phase III trials. *International Journal of Cancer* (under review).

Repository: https://github.com/dgknaks/Number-Need-to-Treat

All inputs are published, aggregate trial data; the sources are cited in the article and in `data/per_arm_n.csv`.

## Contents

| Path | What it does |
|---|---|
| `R/R2_sensitivity.R` | Sensitivity analyses of the proportion of comparisons with NNT < NNH (Table S4), using the NNT/NNH values in `data/cards.csv`. |
| `python/ci_compute.py` | 95% CIs for NNT (ORR/MPR and 24-month OS) and NNH (grade ≥3 TRAE) (Table S3). Writes `data/ci_results.csv`. |
| `python/km_digitize.py` | Automated Kaplan–Meier digitizer used for the digitization accuracy checks (Tables S5A and S5D). |
| `python/figure_s2.py` | Draws Figure S2 (digitized versus reported landmark estimates) from `data/digitization_reported_vs_digitized.csv` and `data/digitization_manual_himalaya.csv`. Requires matplotlib. Output goes to `Figures/`. |
| `data/cards.csv` | Rates per scenario and endpoint (immunotherapy vs control) and the resulting NNT/NNH (Table S1). |
| `data/per_arm_n.csv` | Per-arm efficacy and safety denominators with their sources. |
| `data/digitization_reported_vs_digitized.csv` | Reported vs automatically digitized landmark values (Table S5A). |
| `data/digitization_manual_himalaya.csv` | HIMALAYA 24-month OS digitized manually by two investigators (Table S5C). |
| `python/manual_vs_automated.py` | Agreement statistics for Table S5D (mean absolute difference, Bland–Altman limits, ICC(2,1), NNT agreement). |
| `data/digitization_manual_vs_automated.csv` | Manually extracted (original Table S1) versus automated values (Table S5D). |
| `data/digitization_printed_extra.csv` | Printed landmark values read with the digitizer, as a check of the method. |

## Requirements

- R ≥ 4.1 (base R only).
- Python ≥ 3.9 with numpy, Pillow and matplotlib, and poppler (`pdftoppm`) for the digitizer.

## Usage

Run from the repository root:

```r
source("R/R2_sensitivity.R")  # sensitivity analyses (Table S4)
```

```bash
python python/ci_compute.py
python python/figure_s2.py
python python/km_digitize.py <pdf> <page> <x0> <y0> <x1> <y1> <xmax> <xstep> <times> <name:R,G,B> ...
python python/manual_vs_automated.py   # Table S5D
```

For `km_digitize.py`, the crop box is given in pixel coordinates at 110 dpi on the rendered page, `xmax` and `xstep` describe the time axis, `times` is a comma-separated list of landmarks, and each curve is identified by its name and RGB colour. The script renders the page at 400 dpi, calibrates the axes from the tick marks and traces each curve from time zero.

## Methods in brief

- NNT = 1 / (P_immunotherapy − P_control), NNH likewise for grade ≥3 TRAEs; both rounded up to the next whole patient.
- 95% CI of the risk difference: Newcombe hybrid score method (Newcombe, Stat Med 1998), inverted to NNT/NNH; intervals that include zero are written as NNTB x to ∞ to NNTH y (Altman, BMJ 1998).
- HR-based 24-month NNT: 1 / (S_c(24)^HR − S_c(24)), with the CI from the HR's 95% CI (Altman and Andersen, BMJ 1999).
- Manual versus automated extraction (Table S5D): every Table S1 landmark value read manually from a published curve, with its source figure available (71 values, 12 trials), was re-read with `python/km_digitize.py` (with optional settings for axis calibration, masking of legends and labels, and page rotation; crop box, colours and settings were chosen per figure). `data/digitization_manual_vs_automated.csv` lists the original Table S1 value and the automated value; `data/digitization_printed_extra.csv` lists 50 printed values read with the same script as a check of the method. Five values that differed by more than 3 percentage points (POD1UM-303 OS at 12 and 24 months; KEYNOTE-181 chemotherapy OS at 12 months) were rechecked and corrected in `data/cards.csv`.

## License

MIT (see `LICENSE`).

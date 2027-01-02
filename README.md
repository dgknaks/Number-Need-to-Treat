# Automated Kaplan–Meier digitizer

Script used for the digitization accuracy checks in:

> Aksu MD, Kayaalp M, Baba K, Akkus E. Number needed to treat and number needed to harm with NCCN-recommended immunotherapy-based regimens in gastrointestinal cancers: A trial-level analysis of phase III trials. *International Journal of Cancer* (under review).

`python/km_digitize.py` reads survival probabilities at chosen landmarks from a Kaplan–Meier figure in a PDF. It was used to check curve extraction against numerically reported landmark estimates and to re-extract the values read manually from published curves (Supporting Information, Methods S1 and Table S5).

## Requirements

Python ≥ 3.9 with numpy and Pillow, and poppler (`pdftoppm`).

## Usage

```bash
python python/km_digitize.py <pdf> <page> <x0> <y0> <x1> <y1> <xmax> <xstep> <times> <name:R,G,B> ...
```

The crop box is given in pixel coordinates at 110 dpi on the rendered page, `xmax` and `xstep` describe the time axis, `times` is a comma-separated list of landmarks, and each curve is identified by its name and RGB colour. The script renders the page at 400 dpi, calibrates the axes from the tick marks and traces each curve from time zero. Optional environment settings (axis calibration, masking of legends and labels, page rotation) are described at the top of the script.

## AI assistance

Claude (Anthropic) assisted with code generation. The code was reviewed by the authors, and its output was verified against published values.

## License

MIT (see `LICENSE`).

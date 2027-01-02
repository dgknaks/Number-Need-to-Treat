"""RATIONALE-306, PD-L1 CPS >=1 population: Kaplan-Meier OS at 12, 24 and 36 months.

The published patient-level Source Data of the 3-year report (Yoon et al., Nat Commun 2026;
Source Data file of the article) give OS times and events for the CPS >=10 subgroup (sheet
figure_1c) and the CPS 1 to <10 subgroup (sheet Supplementary_figure_S4f). Pooling the two
gives the CPS >=1 population (233 tislelizumab + ChT, 247 placebo + ChT).
The Source Data file is not redistributed here; download it from the article page.

Usage: python python/rationale306_km.py <Source_Data.xlsx>
Expected output: tislelizumab + ChT 65.8, 38.2, 21.6 (median 16.8 mo);
                 placebo + ChT 42.8, 23.2, 14.0 (median 9.6 mo).
Check (all randomized, sheet figure_1a): 65.0/37.9/22.1 vs 44.7/24.8/14.1, as printed.
Requires openpyxl and numpy.
"""
import sys
import numpy as np
import openpyxl

wb = openpyxl.load_workbook(sys.argv[1], read_only=True)


def load(sheet):
    arms = {}
    for row in list(wb[sheet].iter_rows(values_only=True))[1:]:
        if row[0] is None:
            continue
        arm = 'tislelizumab + ChT' if str(row[0]).startswith('Tis') else 'placebo + ChT'
        arms.setdefault(arm, []).append((float(row[1]), int(row[2])))
    return arms


def km(data, times=(12, 24, 36)):
    t = np.array([x for x, _ in data]); e = np.array([y for _, y in data])
    s, steps = 1.0, []
    for u in np.unique(t[e == 1]):
        s *= 1 - ((t == u) & (e == 1)).sum() / (t >= u).sum()
        steps.append((u, s))
    rates = {q: float(round(100 * ([v for u, v in steps if u <= q] or [1.0])[-1], 1)) for q in times}
    median = next((u for u, v in steps if v <= 0.5), None)
    return rates, median


cps10, cps1_10 = load('figure_1c'), load('Supplementary_figure_S4f')
for arm in ('tislelizumab + ChT', 'placebo + ChT'):
    pooled = cps10[arm] + cps1_10[arm]
    rates, median = km(pooled)
    print(f'CPS >=1, {arm}: n={len(pooled)}, events={sum(e for _, e in pooled)}, OS % {rates}, median {median:.1f} mo')
allr = load('figure_1a')
for arm in ('tislelizumab + ChT', 'placebo + ChT'):
    print(f'All randomized (check), {arm}: OS % {km(allr[arm])[0]}')

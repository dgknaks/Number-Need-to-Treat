"""Agreement between manually extracted Table S1 landmark values and automated re-extraction (Table S5D).
Reads data/digitization_manual_vs_automated.csv and data/digitization_printed_extra.csv; prints the summary statistics."""
import csv, math
import numpy as np

R = list(csv.DictReader(open('data/digitization_manual_vs_automated.csv')))
V = list(csv.DictReader(open('data/digitization_printed_extra.csv')))

def icc21(a, b):
    """Two-way random-effects, absolute-agreement, single-rater ICC(2,1)."""
    X = np.array([a, b]).T; n, k = X.shape; gm = X.mean()
    msr = k * ((X.mean(1) - gm) ** 2).sum() / (n - 1); msc = n * ((X.mean(0) - gm) ** 2).sum() / (k - 1)
    sse = ((X - X.mean(1, keepdims=True) - X.mean(0, keepdims=True) + gm) ** 2).sum(); mse = sse / ((n - 1) * (k - 1))
    return (msr - mse) / (msr + (k - 1) * mse + k * (msc - mse) / n)

flag = lambda r: abs(float(r['automated']) - float(r['table_s1'])) > 3
def summary(rows, label):
    m = np.array([float(r['table_s1']) for r in rows]); a = np.array([float(r['automated']) for r in rows]); d = a - m; sd = d.std(ddof=1)
    print(f"{label}: n={len(d)}, trials={len(set(r['trial'] for r in rows))}, mean abs={abs(d).mean():.2f}, median={np.median(abs(d)):.2f}, "
          f"max={abs(d).max():.1f}, bias={d.mean():+.2f}, LoA {d.mean()-1.96*sd:+.2f} to {d.mean()+1.96*sd:+.2f}, ICC(2,1)={icc21(m, a):.4f}, "
          f"within 1 pp={np.mean(abs(d) <= 1)*100:.0f}%, within 2 pp={np.mean(abs(d) <= 2)*100:.0f}%")
summary(R, 'All values (original Table S1)')
summary([r for r in R if not flag(r)], 'Values within 3 pp')
for r in R:
    if flag(r): print('  >3 pp:', r['trial'], r['endpoint'], r['month'], r['arm'], r['table_s1'], 'vs', r['automated'])

def nnt(x, y):
    d = (x - y) / 100
    return 'NB' if d <= 0 else math.ceil(1 / d - 1e-9)
pairs = {}
for r in R: pairs.setdefault((r['trial'], r['scenario'], r['endpoint'], r['month']), []).append(r)
P = [(nnt(float(io['table_s1']), float(c['table_s1'])), nnt(float(io['automated']), float(c['automated'])))
     for v in pairs.values() if len(v) == 2 for io, c in [v] if not (flag(io) or flag(c))]
same = sum(s == a for s, a in P)
within1 = sum(s == a or (isinstance(s, int) and isinstance(a, int) and abs(s - a) <= 1) for s, a in P)
print(f"NNT (arm pairs without a >3 pp value): {len(P)} pairs, identical {same}, within 1 patient {within1}")
vd = np.array([float(v['automated']) - float(v['reported']) for v in V])
print(f"Printed values read by the script: n={len(vd)}, mean abs={abs(vd).mean():.2f}, max={abs(vd).max():.1f}")

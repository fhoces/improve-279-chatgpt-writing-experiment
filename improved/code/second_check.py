"""Second computation of the main number, in Python, written from the authors' do-files and not from the R scripts.

Usage: python3 -I second_check.py <package folder> <output folder of clean.R and main.R>
Reads the package only. Prints totals, never a row. Exit code 1 when the two computations differ.
"""
import csv, math, os, re, sys
import numpy as np
import openpyxl

pkg, out = sys.argv[1:3]
csv.field_size_limit(10**9)


def rows(name):
    with open(os.path.join(pkg, "raw", name), encoding="latin1", newline="") as f:
        r = csv.reader(f)
        h = [c.lower() for c in next(r)]
        return [dict(zip(h, x)) for x in r]


num = lambda s: float(s) if s != "" else None
S = [r for r in rows("fullsurvey.csv") if num(r["finished"]) != 0 and num(r["consent"]) != 2 and num(r["consent_exact"]) != 2]
first = {}
for r in S:                                             # do-file 2, lines 92 to 94
    k = r["prolific_pid"]
    if k not in first or r["startdate"] < first[k]["startdate"]:
        first[k] = r
text = open(os.path.join(pkg, "code", "2 - clean.do"), encoding="latin1").read()
block = text[text.index("gen plagiarism"):text.index("dropping bad responses and duplicate IDs")]
for k in set(re.findall(r'prolific_pid=="([0-9a-f]{64})"', block)):   # lines 84 to 89, 96
    first.pop(k, None)
marks = {}
for name in ("grading.xlsx", "grading_retry.xlsx"):     # lines 103 to 137
    ws = openpyxl.load_workbook(os.path.join(pkg, "raw", name), read_only=True, data_only=True)["Sheet1"]
    it = ws.iter_rows(values_only=True)
    h = list(next(it))
    p, q = h.index("prolific_pid"), h.index("qcheck")
    here = {}
    for r in it:
        if r[p] is not None and r[q] is not None:
            here.setdefault(str(r[p]), []).append(1 if float(r[q]) == 3 else float(r[q]))
    for k, v in here.items():
        marks.setdefault(k, v)
graded = {}
for r in rows("grading_long_complete.csv"):             # lines 152 to 163
    k, day = r["grader_id"], r["startdate"][:10]
    graded[k] = min(day, graded.get(k, "9999"))
keep = []
for k, r in first.items():
    m = marks.get(k, [1])
    if max(m) > 1 or min(m) < 1 or r["startdate"][:10] > graded.get(k, "9999"):
        continue
    for n in "12":
        v = [num(r[f"time{n}_{j}"]) for j in (4, 5, 6, 7)]
        r["t" + n] = None if None in v else sum(v)
    keep.append(r)

lc = [r for r in keep if r["incentive_arm"] != "exact"]
use = [r for r in lc if None not in (r["t1"], r["t2"]) and "" not in (r["treatment"], r["a_first"], r["occupation"], r["incentive_arm"])]
cells = sorted({(r["occupation"], r["a_first"]) for r in use})   # one dummy per occupation and order: the same span
X = np.array([[float(r["treatment"])] + [float((r["occupation"], r["a_first"]) == c) for c in cells] +
              [float(r["incentive_arm"] == "linear")] for r in use])
y = np.array([r["t2"] - r["t1"] for r in use])
beta, _, rank, _ = np.linalg.lstsq(X, y, rcond=None)
assert rank == X.shape[1]
e, B = y - X @ beta, np.linalg.inv(X.T @ X)
n, k = X.shape
se = math.sqrt((n / (n - k) * B @ (X.T * e**2) @ X @ B)[0, 0])
sd = float(np.std([r["t1"] for r in lc if r["t1"] is not None], ddof=1))
got = {"participants": len(keep), "N": n, "coefficient": beta[0], "se": se, "sd": sd, "effect_sd": beta[0] / sd}

txt = open(os.path.join(out, "main_output.txt")).read()
pick = lambda p: float(re.search(p, txt).group(1))
want = {"participants": pick(r"all three arms: (\d+)"), "N": pick(r"Regression: N (\d+)"),
        "coefficient": pick(r"coefficient, minutes: (-?[\d.]+)"), "se": pick(r"standard error, minutes: ([\d.]+)"),
        "sd": pick(r"convex arms: N \d+, mean [\d.]+, SD ([\d.]+)"), "effect_sd": pick(r"effect in SDs: (-?[\d.]+)")}
bad = 0
with open(os.path.join(out, "second_check.tsv"), "w") as o:
    o.write("item\tpython\tR\tequal\n")
    for i, g in got.items():
        ok = abs(g - want[i]) < 1e-4            # effect_sd: the R script divides the coefficient rounded to 0.001
        bad += not ok
        line = f"{i}\t{g:.6f}\t{want[i]:.6f}\t{ok}"
        o.write(line + "\n"); print(line)
sys.exit(1 if bad else 0)

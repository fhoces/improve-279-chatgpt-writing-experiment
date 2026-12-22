"""Reads the drawn points of the figure "Robustness of Main Results to Selective Attrition" from a PDF.

It is Figure S.15 of the Science supplement (page 101) and Figure A.1 of the working paper's online appendix (page 2).
Its black point for time is the effect with no controls, in standard deviations, drawn at
"5 - appendix figures.do" lines 562 to 583 and 648 to 656. No number is printed there.
Usage: python3 -I read_figure.py <pdf> <page>
"""
import sys
import fitz

page = fitz.open(sys.argv[1])[int(sys.argv[2]) - 1]
words = [w for w in page.get_text("words") if w[4] in ("-1", "-.5", "0", ".5", "1") and 110 < w[0] < 130 and w[1] < 400]
segments, dots = [], []
for d in page.get_drawings():
    r = d["rect"]
    if r.y1 > 420:
        continue
    if d["type"] == "s":
        for it in d["items"]:
            if it[0] == "l":
                segments.append((it[1], it[2], d["color"]))
    elif d["fill"] == (0, 0, 0) and r.width < 12 and abs(r.width - r.height) < 1:
        dots.append(((r.x0 + r.x1) / 2, (r.y0 + r.y1) / 2))
# axis ticks: short level lines beside each label
pairs = []
for w in words:
    mid = (w[1] + w[3]) / 2
    t = [a.y for a, b, c in segments if abs(a.y - b.y) < .01 and 1 < abs(a.x - b.x) < 8 and abs(a.y - mid) < 4 and max(a.x, b.x) < 145]
    if t:
        pairs.append((min(t, key=lambda y: abs(y - mid)), float(w[4])))
pairs.sort()
n = len(pairs); my = sum(p[0] for p in pairs) / n; mv = sum(p[1] for p in pairs) / n
slope = sum((y - my) * (v - mv) for y, v in pairs) / sum((y - my) ** 2 for y, v in pairs)
val = lambda y: mv + slope * (y - my)
print("ticks", n, "largest tick error", round(max(abs(val(y) - v) for y, v in pairs), 5))
for x, y in sorted(set((round(a, 2), round(b, 2)) for a, b in dots)):
    ends = [val(a.y) for a, b, c in segments if c == (0, 0, 0) and abs(a.x - b.x) < .01 and abs(a.x - x) < .3 and abs(a.y - b.y) > 5 for a in (a, b)]
    print(f"black point at x {x}: {val(y):.4f}", f"bar {min(ends):.4f} to {max(ends):.4f}" if ends else "")

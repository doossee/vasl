import math, sys
# Draws vasl-ring-drawing.svg from the same numbers as make_ring.py.
sys.path.insert(0, __file__.rsplit("/", 1)[0] if "/" in __file__ else ".")
from make_ring import RI, RO, T, W, R_OUT_EDGE, R_IN_EDGE, MARK_HALF, MARK_CAP, GROOVE_W, GROOVE_D

INK, DIM, MUTED, LINE = "#111418", "#1d4ed8", "#5b6470", "#cfd5dd"
out = []


def add(s):
    out.append(s)


def text(x, y, s, size=13, anchor="middle", color=DIM, weight="400"):
    add(f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size}" text-anchor="{anchor}" fill="{color}" font-weight="{weight}">{s}</text>')


def line(x1, y1, x2, y2, color=INK, w=1.6, dash=None):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    add(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{color}" stroke-width="{w}"{d}/>')


def hdim(x1, x2, y, ybase1, ybase2, label, above=True):
    line(x1, ybase1, x1, y + (-4 if above else 4), DIM, 0.8)
    line(x2, ybase2, x2, y + (-4 if above else 4), DIM, 0.8)
    add(f'<line x1="{x1:.1f}" y1="{y:.1f}" x2="{x2:.1f}" y2="{y:.1f}" stroke="{DIM}" stroke-width="1" marker-start="url(#a)" marker-end="url(#a)"/>')
    text((x1 + x2) / 2, y - 6, label)


def vdim(y1, y2, x, xbase1, xbase2, label, right=True):
    line(xbase1, y1, x + (4 if right else -4), y1, DIM, 0.8)
    line(xbase2, y2, x + (4 if right else -4), y2, DIM, 0.8)
    add(f'<line x1="{x:.1f}" y1="{y1:.1f}" x2="{x:.1f}" y2="{y2:.1f}" stroke="{DIM}" stroke-width="1" marker-start="url(#a)" marker-end="url(#a)"/>')
    text(x + (8 if right else -8), (y1 + y2) / 2 + 4, label, anchor="start" if right else "end")


def leader(x1, y1, x2, y2, label, anchor="start"):
    add(f'<line x1="{x2:.1f}" y1="{y2:.1f}" x2="{x1:.1f}" y2="{y1:.1f}" stroke="{DIM}" stroke-width="1" marker-end="url(#a)"/>')
    text(x2 + (4 if anchor == "start" else -4), y2 + 4, label, anchor=anchor)


def stadium_path(cx, cy, s, half, cap):
    a = (half - cap) * s
    r = cap * s
    return (f'M {cx - a:.1f} {cy - r:.1f} L {cx + a:.1f} {cy - r:.1f} A {r:.1f} {r:.1f} 0 0 1 {cx + a:.1f} {cy + r:.1f} '
            f'L {cx - a:.1f} {cy + r:.1f} A {r:.1f} {r:.1f} 0 0 1 {cx - a:.1f} {cy - r:.1f} Z')


Wd, Hd = 1190, 842
add(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {Wd} {Hd}" width="{Wd}" height="{Hd}" font-family="Helvetica, Arial, sans-serif">')
add('<defs><marker id="a" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">'
    f'<path d="M0 1 L10 5 L0 9 z" fill="{DIM}"/></marker>'
    '<pattern id="h" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">'
    f'<line x1="0" y1="0" x2="0" y2="6" stroke="{MUTED}" stroke-width="0.8"/></pattern></defs>')
add(f'<rect width="{Wd}" height="{Hd}" fill="#ffffff"/>')
add(f'<rect x="16" y="16" width="{Wd - 32}" height="{Hd - 32}" fill="none" stroke="{INK}" stroke-width="1.5"/>')

# 1. Front view, 12 px per mm (about 3:1 on screen)
s1, cx, cy = 12.0, 250, 330
text(40, 52, "FRONT VIEW (along the finger)", 14, "start", INK, "700")
add(f'<circle cx="{cx}" cy="{cy}" r="{RO * s1:.1f}" fill="none" stroke="{INK}" stroke-width="1.8"/>')
add(f'<circle cx="{cx}" cy="{cy}" r="{RI * s1:.1f}" fill="none" stroke="{INK}" stroke-width="1.8"/>')
for rr in (RO - R_OUT_EDGE, RI + R_IN_EDGE):  # tangent lines of the edge roundings
    add(f'<circle cx="{cx}" cy="{cy}" r="{rr * s1:.1f}" fill="none" stroke="{MUTED}" stroke-width="0.8"/>')
line(cx - RO * s1 - 14, cy, cx + RO * s1 + 14, cy, MUTED, 0.8, "10 4 2 4")
line(cx, cy - RO * s1 - 14, cx, cy + RO * s1 + 14, MUTED, 0.8, "10 4 2 4")
ang = (MARK_HALF + GROOVE_W / 2) / RO  # the mark seen edge-on: a short arc at the top
add(f'<path d="M {cx - RO * s1 * math.sin(ang):.1f} {cy - RO * s1 * math.cos(ang):.1f} A {RO * s1:.1f} {RO * s1:.1f} 0 0 1 {cx + RO * s1 * math.sin(ang):.1f} {cy - RO * s1 * math.cos(ang):.1f}" fill="none" stroke="{DIM}" stroke-width="4"/>')
vdim(cy - RO * s1, cy + RO * s1, cx - RO * s1 - 34, cx, cx, f"Ø{2 * RO:.1f}", right=False)
hdim(cx - RI * s1, cx + RI * s1, cy + 60, cy, cy, f"Ø{2 * RI:.1f} (size 9)")
leader(cx + 30, cy - RO * s1 + 3, cx + 70, cy - RO * s1 - 26, "mark (detail B)")
text(cx, cy - RO * s1 - 52, "A", 15, "middle", INK, "700")
text(cx, cy + RO * s1 + 96, "A", 15, "middle", INK, "700")
line(cx, cy - RO * s1 - 46, cx, cy - RO * s1 - 20, INK, 2.2)
line(cx, cy + RO * s1 + 20, cx, cy + RO * s1 + 80, INK, 2.2)

# 2. Section A-A through the band, 45 px per mm (outer surface on top)
s2, x0, ytop = 40.0, 500, 170
text(440, 52, "SECTION A-A (band profile)", 14, "start", INK, "700")
h = W / 2
pts = []
def corner(cx_, cy_, r, a0, a1, n=24):
    return [(cx_ + r * math.cos(a0 + (a1 - a0) * k / n), cy_ + r * math.sin(a0 + (a1 - a0) * k / n)) for k in range(n + 1)]
# profile in (y across the band, r) -> screen (x0 + (y + h) * s2, ytop + (RO - r) * s2)
prof = corner(-h + R_OUT_EDGE, RO - R_OUT_EDGE, R_OUT_EDGE, math.pi, math.pi / 2) \
    + corner(h - R_OUT_EDGE, RO - R_OUT_EDGE, R_OUT_EDGE, math.pi / 2, 0) \
    + corner(h - R_IN_EDGE, RI + R_IN_EDGE, R_IN_EDGE, 0, -math.pi / 2) \
    + corner(-h + R_IN_EDGE, RI + R_IN_EDGE, R_IN_EDGE, -math.pi / 2, -math.pi)
d = "M " + " L ".join(f"{x0 + (y + h) * s2:.1f} {ytop + (RO - r) * s2:.1f}" for y, r in prof) + " Z"
add(f'<path d="{d}" fill="url(#h)" stroke="{INK}" stroke-width="1.8"/>')
xl, xr = x0, x0 + W * s2
yo, yi = ytop, ytop + T * s2
hdim(xl, xr, yi + 46, yi - R_IN_EDGE * s2, yi - R_IN_EDGE * s2, f"{W:.1f}", above=False)
hdim(x0 + R_OUT_EDGE * s2, xr - R_OUT_EDGE * s2, yo - 30, yo, yo, f"{W - 2 * R_OUT_EDGE:.1f} flat")
vdim(yo, yi, xr + 40, xr - R_OUT_EDGE * s2, xr - R_IN_EDGE * s2, f"{T:.1f}")
c = (x0 + R_OUT_EDGE * s2, yo + R_OUT_EDGE * s2)
p = (c[0] - R_OUT_EDGE * s2 * math.cos(math.pi / 4), c[1] - R_OUT_EDGE * s2 * math.sin(math.pi / 4))
leader(p[0], p[1], x0 - 40, yo - 40, f"R{R_OUT_EDGE}", "end")
c = (x0 + R_IN_EDGE * s2, yi - R_IN_EDGE * s2)
p = (c[0] - R_IN_EDGE * s2 * math.cos(math.pi / 4), c[1] + R_IN_EDGE * s2 * math.sin(math.pi / 4))
leader(p[0], p[1], x0 - 40, yi + 40, f"R{R_IN_EDGE}", "end")
text((xl + xr) / 2, yo - 62, "outside", 12, "middle", MUTED)
text((xl + xr) / 2, yi + 92, "inside (finger)", 12, "middle", MUTED)

# 3. Detail B: the mark from above, 60 px per mm
s3, mx, my = 52.0, 1000, 205
text(830, 52, "DETAIL B: MARK (view from above)", 14, "start", INK, "700")
add(f'<path d="{stadium_path(mx, my, s3, MARK_HALF + GROOVE_W / 2, MARK_CAP + GROOVE_W / 2)}" fill="none" stroke="{INK}" stroke-width="1.6"/>')
add(f'<path d="{stadium_path(mx, my, s3, MARK_HALF - GROOVE_W / 2, MARK_CAP - GROOVE_W / 2)}" fill="none" stroke="{INK}" stroke-width="1.6"/>')
add(f'<path d="{stadium_path(mx, my, s3, MARK_HALF, MARK_CAP)}" fill="none" stroke="{MUTED}" stroke-width="0.9" stroke-dasharray="8 3 2 3"/>')
ho, co = MARK_HALF + GROOVE_W / 2, MARK_CAP + GROOVE_W / 2
hdim(mx - MARK_HALF * s3, mx + MARK_HALF * s3, my - co * s3 - 22, my, my, f"{2 * MARK_HALF:.1f} centreline")
hdim(mx - ho * s3, mx + ho * s3, my + co * s3 + 40, my, my, f"{2 * ho:.2f} outer edge", above=False)
vdim(my - MARK_CAP * s3, my + MARK_CAP * s3, mx + ho * s3 + 28, mx + (MARK_HALF - MARK_CAP) * s3, mx + (MARK_HALF - MARK_CAP) * s3, f"{2 * MARK_CAP:.1f}")
vdim(my - co * s3, my + co * s3, mx - ho * s3 - 28, mx - (MARK_HALF - MARK_CAP) * s3, mx - (MARK_HALF - MARK_CAP) * s3, f"{2 * co:.2f}", right=False)
text(mx, my + co * s3 + 74, "long side runs around the ring", 12, "middle", MUTED)

# 4. Groove cross-section, 120 px per mm
s4, gx, gy = 120.0, 960, 430
text(830, 352, "GROOVE SECTION", 14, "start", INK, "700")
gw, gd = GROOVE_W * s4, GROOVE_D * s4
add(f'<path d="M {gx - 150} {gy} L {gx - gw / 2:.1f} {gy} L {gx - gw / 2:.1f} {gy + gd:.1f} L {gx + gw / 2:.1f} {gy + gd:.1f} '
    f'L {gx + gw / 2:.1f} {gy} L {gx + 150} {gy} L {gx + 150} {gy + 70} L {gx - 150} {gy + 70} Z" fill="url(#h)" stroke="{INK}" stroke-width="1.6"/>')
hdim(gx - gw / 2, gx + gw / 2, gy - 24, gy, gy, f"{GROOVE_W}")
vdim(gy, gy + gd, gx + gw / 2 + 60, gx + gw / 2, gx + gw / 2, f"{GROOVE_D} deep")
text(gx, gy + 100, "light comes from the groove bottom", 12, "middle", MUTED)

# Notes and title block
notes = [
    "CONCEPT FOR DISCUSSION. All dimensions in mm; to be confirmed with the factory.",
    f"Wall {T} is the v1 target (2.4-2.7); the vibration motor and the battery may need up to ~3.0.",
    "Material: titanium. Colour only by coating (PVD); v1 matte black. One body and mark geometry for all colours.",
    "The outer shell only: the battery, board, motor and light guide inside are not modelled.",
    "Groove bottom: flat in the CAD files; a round bottom (0.38 ball tool) is also acceptable.",
]
y = 610
text(40, y - 24, "NOTES", 14, "start", INK, "700")
for n_ in notes:
    text(40, y, n_, 12.5, "start", INK)
    y += 22
bx, by = 830, 700
add(f'<rect x="{bx}" y="{by}" width="{Wd - 16 - bx}" height="{Hd - 16 - by}" fill="none" stroke="{INK}" stroke-width="1.5"/>')
text(bx + 16, by + 32, "VASL RING", 20, "start", INK, "700")
text(bx + 16, by + 58, "Concept CAD, size 9", 13, "start", INK)
text(bx + 16, by + 82, "2026-12-10 · units mm · not to scale", 12, "start", MUTED)
text(bx + 16, by + 104, "Confidential: share only under an NDA", 12, "start", MUTED)
add('</svg>')
open(sys.argv[1] if len(sys.argv) > 1 else "vasl-ring-drawing.svg", "w").write("\n".join(out))

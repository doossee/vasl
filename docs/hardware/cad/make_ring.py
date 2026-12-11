import math, sys
# Generates ring.sculta (body) or ring-show.sculta (show) for Sculta 0.4.6.
# Shape and numbers follow the approved 3D page "Vasl в 3D" (docs/brand.md)
# and docs/SPEC.md §5.2a. Finger axis = Y; the mark sits at the top (+Z).

RI = 9.45            # inner radius: size 9, inner diameter 18.9
T = 2.4              # wall
RO = RI + T          # outer radius 11.85, outer diameter 23.7
W = 6.0              # band width
R_OUT_EDGE = 1.1     # rounding of the outer edges
R_IN_EDGE = 0.6      # rounding of the inner edges

MARK_HALF = 1.9      # mark centreline: 3.8 long (around the ring) ...
MARK_CAP = 0.75      # ... and 1.5 high (across the band); round ends
GROOVE_W = 0.37      # groove width on the surface
GROOVE_D = 0.24      # groove depth. The 3D page has a round bottom (a 0.38 ball tool);
                     # Sculta cannot cut that on the curved band, so the bottom here is flat.
LIGHT_H = 0.05       # glowing layer on the groove bottom (show only)
# Halo rings (show only): outer and inner end radius of each ring, and its opacity.
# Outside the groove (end radius above 0.935) and inside the island (below 0.565).
def _halo(start, end, steps, a0, a1):
    edges = [start + (end - start) * k / steps for k in range(steps + 1)]
    rings = []
    for k in range(steps):
        alpha = round(a0 * (a1 / a0) ** (k / (steps - 1)), 3)
        lo, hi = sorted((edges[k], edges[k + 1]))
        rings.append((hi, lo, alpha))
    return rings


HALO = _halo(0.935, 1.55, 10, 0.5, 0.03) + _halo(0.565, 0.2, 6, 0.4, 0.05)


def arc(cx, cz, r, a0, a1, n=15):
    return [(cx + r * math.cos(a0 + (a1 - a0) * k / n), cz + r * math.sin(a0 + (a1 - a0) * k / n)) for k in range(n + 1)]


def pts2(points):
    return "[" + ", ".join(f"({a:.4f}, {b:.4f})" for a, b in points) + "]"


def stadium(cap):
    """Mark outline with the given end radius, as (u, v): u around the ring, v across it."""
    a = MARK_HALF - MARK_CAP
    flat = []
    for k in range(40):  # right end, bottom to top
        t = -math.pi / 2 + math.pi * k / 40
        flat.append((a + cap * math.cos(t), cap * math.sin(t)))
    for k in range(24):  # top side, right to left
        flat.append((a - 2 * a * k / 24, cap))
    for k in range(40):  # left end, top to bottom
        t = math.pi / 2 + math.pi * k / 40
        flat.append((-a + cap * math.cos(t), cap * math.sin(t)))
    for k in range(24):  # bottom side, left to right
        flat.append((-a + 2 * a * k / 24, -cap))
    return flat


def projected(flat):
    """Outline wrapped onto the outer surface, seen from above (for a straight cut)."""
    return [(RO * math.sin(u / RO), v) for u, v in flat]


h = W / 2
outer = [(0, -h)] + arc(RO - R_OUT_EDGE, -h + R_OUT_EDGE, R_OUT_EDGE, -math.pi / 2, 0) \
    + arc(RO - R_OUT_EDGE, h - R_OUT_EDGE, R_OUT_EDGE, 0, math.pi / 2) + [(0, h)]
inner = [(0, -h - 1), (RI + R_IN_EDGE, -h - 1)] \
    + arc(RI + R_IN_EDGE, -h + R_IN_EDGE, R_IN_EDGE, -math.pi / 2, -math.pi) \
    + arc(RI + R_IN_EDGE, h - R_IN_EDGE, R_IN_EDGE, math.pi, math.pi / 2) + [(RI + R_IN_EDGE, h + 1), (0, h + 1)]
groove_out = projected(stadium(MARK_CAP + GROOVE_W / 2))
groove_in = projected(stadium(MARK_CAP - GROOVE_W / 2))

if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "body"
    # show: smooth shading, so the faceted surface looks round in the GLB and pictures
    body_mat = ' | smooth(angle=35) | mat("titanium_black", color=(0.2, 0.2, 0.21), metallic=0.8, roughness=0.3)' if mode == "show" else ""
    lines = [
        'units("mm")',
        f'_zone = cyl({RO + 1}, 3.0, segs=128, axis=y) | cut(cyl({RO - GROOVE_D}, 4.0, segs=128, axis=y))',
        f'_groove = extrude2d({pts2(groove_out)}, {RO - 1}, {RO + 1}, holes=[{pts2(groove_in)}]) | intersect(_zone)',
        f'band = revolve({pts2(outer)}, segs=128) | cut(revolve({pts2(inner)}, segs=128)) | rot(90, 0, 0) | cut(_groove){body_mat}',
    ]
    if mode == "show":
        lines += [
            f'_lzone = cyl({RO - GROOVE_D + LIGHT_H}, 3.0, segs=128, axis=y) | cut(cyl({RO - GROOVE_D}, 4.0, segs=128, axis=y))',
            f'light = extrude2d({pts2(groove_out)}, {RO - 1}, {RO + 1}, holes=[{pts2(groove_in)}]) | intersect(_lzone)'
            ' | mat("glow", color=(1.0, 0.69, 0.29), emissive=(1.0, 0.69, 0.29))',
            # Halo for viewers without bloom: thin see-through glowing sheets just above the
            # surface, around and inside the mark, fainter further from the groove.
            f'_hzone = cyl({RO + 0.012}, 3.0, segs=128, axis=y) | cut(cyl({RO + 0.004}, 4.0, segs=128, axis=y))',
        ]
        for k, (c_out, c_in, alpha) in enumerate(HALO):
            lines.append(f'halo{k + 1} = extrude2d({pts2(projected(stadium(c_out)))}, {RO - 1}, {RO + 1}, '
                         f'holes=[{pts2(projected(stadium(c_in)))}]) | intersect(_hzone)'
                         f' | mat("halo{k + 1}", color=(1.0, 0.69, 0.29), emissive=(1.0, 0.69, 0.29), alpha={alpha})')
    print("\n".join(lines))

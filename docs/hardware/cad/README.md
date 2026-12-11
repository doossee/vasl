# Vasl ring: concept CAD

A concept model of the final ring for first talks with factories and for investors. Not a production drawing: the factory's engineer refines it in their own CAD.

The shape repeats the approved 3D page "Vasl в 3D" (`docs/brand.md`, mockup links); the numbers come from that page and `docs/SPEC.md` §5.2a. Made on 2026-12-10 with Sculta 0.4.6 (`npx -y sculta-3d@0.4.6`), offline.

## Dimensions (mm)

| What | Value |
|---|---|
| Ring size | 9: inner diameter 18.9, outer diameter 23.7 |
| Band | width 6.0, wall 2.4 (target 2.4–2.7; the motor and battery may need up to ~3.0) |
| Edges | rounded: R1.1 on the outer edges, R0.6 on the inner edges; outer surface flat over 3.8 |
| Mark | horizontal oval groove at the top: centreline 3.8 × 1.5, long side around the ring; outer edge 4.17 × 1.87 |
| Groove | width 0.37, depth 0.24; light comes from the groove bottom |
| Material | titanium; colour only by coating (PVD); v1 matte black |

## Files

| File | For |
|---|---|
| `vasl-ring.step` | factories (CAD). Millimetres. Outer and inner surfaces and the groove bottom are exact cylinders; the edge roundings and groove walls are made of small facets. |
| `vasl-ring.stl`, `vasl-ring.3mf` | a 3D-printed sample |
| `vasl-ring-drawing.pdf` (`.svg`, `.png`) | the drawing: front view, band section, mark detail, groove section |
| `vasl-ring.glb` | a 3D view in any glTF viewer: smooth graphite-black body, glowing amber mark. The glow is built into the file as thin see-through glowing layers around the mark (`halo1`…`halo16`), so it shows even in viewers without bloom; viewers with bloom also use the mark's emissive strength ×4 |
| `vasl-ring-iso.png`, `vasl-ring-top.png`, `vasl-ring-views.png` | pictures with the amber glow (Sculta render + glow added by `glow.html` in a browser) |
| `make_ring.py`, `make_drawing.py`, `fix_glb.py`, `glow.html`, `ring.sculta`, `ring-show.sculta` | the source; change the numbers at the top of `make_ring.py` |

## Differences from the 3D page

- Pictures: Sculta renders without bloom and in an orthographic view; the glow is added afterwards, and the body is shown graphite-black so its rounded edges stay visible.
- Groove bottom: the page cuts a round bottom (a 0.38 ball tool); Sculta cannot cut that on the curved band, so the bottom is flat here. Width, depth and outline are the same.

## Not in the model

- The inside: battery, board, motor, light guide. The model is the outer shell only.
- Other ring sizes.

## Rebuild

```bash
python3 make_ring.py body > ring.sculta
python3 make_ring.py show > ring-show.sculta
npx -y sculta-3d@0.4.6 eval --strict --out vasl-ring.step ring.sculta
npx -y sculta-3d@0.4.6 eval --strict --scene --out raw.glb ring-show.sculta
python3 fix_glb.py raw.glb vasl-ring.glb   # exact smooth normals, stronger glow
python3 make_drawing.py vasl-ring-drawing.svg
npx -y sculta-3d@0.4.6 render --scene --view iso --size 1600 --out base-iso.png ring-show.sculta
```

For the glow, replace `SRC` in `glow.html` with the picture as a `data:image/png;base64,…` URL, open the page in a browser at 1600 × 1600 and save a screenshot.

The files are a trade secret: share them only under an NDA.

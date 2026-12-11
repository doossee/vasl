import json, math, struct, sys
# Post-processes Sculta's vasl-ring.glb for viewers:
# 1. exact smooth normals on the band (Sculta exports averaged facet normals, so the ring looks faceted);
# 2. a stronger glow on the mark (KHR_materials_emissive_strength), for viewers with bloom.
# Usage: python3 fix_glb.py in.glb out.glb
sys.path.insert(0, __file__.rsplit("/", 1)[0] if "/" in __file__ else ".")
from make_ring import RI, RO, W, R_OUT_EDGE, R_IN_EDGE, MARK_HALF, MARK_CAP, GROOVE_W

EMISSIVE_STRENGTH = 4.0
src, dst = sys.argv[1], sys.argv[2]
b = bytearray(open(src, "rb").read())
json_len = struct.unpack_from("<I", b, 12)[0]
gltf = json.loads(bytes(b[20:20 + json_len]))
bin_start = 20 + json_len + 8


def view(acc_index):
    a = gltf["accessors"][acc_index]
    v = gltf["bufferViews"][a["bufferView"]]
    assert a["componentType"] == 5126 and a["type"] == "VEC3"
    stride = v.get("byteStride", 12)
    return bin_start + v.get("byteOffset", 0) + a.get("byteOffset", 0), stride, a["count"]


band = next(m for m in gltf["meshes"] if m.get("name") == "band")["primitives"][0]
p_off, p_stride, count = view(band["attributes"]["POSITION"])
n_off, n_stride, _ = view(band["attributes"]["NORMAL"])
pts = [struct.unpack_from("<3f", b, p_off + i * p_stride) for i in range(count)]

# The finger axis is the axis with the smallest extent (the 6 mm width); the mark is on the
# side of the largest coordinate along the axis that carries it.
ext = [max(p[k] for p in pts) - min(p[k] for p in pts) for k in range(3)]
ax = ext.index(min(ext))
others = [k for k in range(3) if k != ax]

h = W / 2
changed = 0
for i, p in enumerate(pts):
    q = [c * 1000 for c in p]           # glTF metres -> mm
    y = q[ax]
    u, w = q[others[0]], q[others[1]]
    r = math.hypot(u, w)
    if r < 1e-6:
        continue
    ru, rw = u / r, w / r
    # leave the groove (walls and bottom) as exported
    if r < RO - 0.005 and r > RO - 0.5 and abs(y) < MARK_CAP + GROOVE_W:
        continue
    if r > RO - 0.005 and abs(y) <= h - R_OUT_EDGE + 1e-3:            # outer cylinder
        nr, ny = 1.0, 0.0
    elif r > (RI + RO) / 2 and abs(y) > h - R_OUT_EDGE:                 # outer rounding
        cr, cy = RO - R_OUT_EDGE, math.copysign(h - R_OUT_EDGE, y)
        nr, ny = r - cr, y - cy
    elif abs(abs(y) - h) < 1e-3:                                        # side face
        nr, ny = 0.0, math.copysign(1.0, y)
    elif r < (RI + RO) / 2 and abs(y) > h - R_IN_EDGE:                  # inner rounding
        cr, cy = RI + R_IN_EDGE, math.copysign(h - R_IN_EDGE, y)
        nr, ny = r - cr, y - cy
    elif r < RI + 0.005:                                                # inner cylinder
        nr, ny = -1.0, 0.0
    else:
        continue
    ln = math.hypot(nr, ny)
    n = [0.0, 0.0, 0.0]
    n[ax] = ny / ln
    n[others[0]] = nr / ln * ru
    n[others[1]] = nr / ln * rw
    struct.pack_into("<3f", b, n_off + i * n_stride, *n)
    changed += 1

for m in gltf["materials"]:
    if m.get("name") == "glow":
        m.setdefault("extensions", {})["KHR_materials_emissive_strength"] = {"emissiveStrength": EMISSIVE_STRENGTH}
gltf.setdefault("extensionsUsed", [])
if "KHR_materials_emissive_strength" not in gltf["extensionsUsed"]:
    gltf["extensionsUsed"].append("KHR_materials_emissive_strength")

new_json = json.dumps(gltf, separators=(",", ":")).encode()
new_json += b" " * ((4 - len(new_json) % 4) % 4)
binchunk = bytes(b[20 + json_len:])
out = struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(new_json) + len(binchunk))
out += struct.pack("<II", len(new_json), 0x4E4F534A) + new_json + binchunk
open(dst, "wb").write(out)
print(f"normals rewritten: {changed} of {count} band vertices; finger axis = {'xyz'[ax]}")

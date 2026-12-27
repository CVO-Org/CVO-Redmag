"""Parametric geometry of the US ammo cans M2A1 and M19A1 and of what is packed in them.

Sizes in mm, turned into metres when a face is added. Z up, X = long axis, the latch is at +X.
Mesh, rings and the exporter come from ../soviet_tin.
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "soviet_tin"))

import numpy as np  # noqa: E402

import geometry as g  # noqa: E402
from geometry import MM, Mesh  # noqa: E402

CAN, SIDE, PACK = "can", "side", "pack"
g.TEX_SIZE.update({CAN: (1024, 1024), SIDE: (1024, 512), PACK: (1024, 512), g.CRATE: (2048, 1024)})
SIDE_PX = 2.8                       # px per mm on the long sides

# body: outer length, width, height up to the rim; lid: length, width, top. The rest follows from these.
CANS = {
    "m2a1": dict(size=(298.5, 152.4, 190.5), body=(282.6, 142.9, 179.8), lid=(290, 152.4, 184), kg=2.4),
    "m19a1": dict(size=(298, 95, 178), body=(281, 86, 167.3), lid=(289, 95, 171.5), kg=1.7),
}
CORNER, WALL, FLOOR = 9, 1.6, 2
OPEN, LATCH, LOOP = 1.95, .9, .7    # angles in radians
GRIP, PIVOT, REACH = 56, 78, 32     # handle: half length of the strap, where its loops hinge, their length


def _boxes(nx, ny, layers, px, py, pz, z0=0.0):
    return [(px * (i - (nx - 1) / 2), py * (j - (ny - 1) / 2), z0 + pz * k, 0) for k in range(layers) for i in range(nx) for j in range(ny)]


def _belt():
    """100 cartridges, laid back and forth in rows of twelve, each row in the gaps of the one below."""
    out = []
    for i in range(100):
        row, k = divmod(i, 12)
        k = k if row % 2 == 0 else 11 - k
        out.append((22 * (k - 5.5) + (5.5 if row % 2 else -5.5), row * 18.2))
    return out[::-1]                # the loose end on top is taken first


BELT = _belt()

# How each caliber is packed.
#   can     which can;  crate: how many cans go into the wire-bound box
#   total   rounds in the can;  rounds: in one pack
#   kind    bandoleer, plastic, belted (cardboard box in a sling), carton or belt
#   size    of one pack, x, y, z
#   items   x, y, z of the bottom, turn: 0 = as it is, 1 = quarter turn, 2 = lying on its side
#   round_g weight of one cartridge with its share of link or clip, in grams
PACKING = {
    "556x45": dict(can="m2a1", crate=2, total=840, rounds=120, kind="bandoleer", size=(39, 136, 158), round_g=13.0,
                   items=_boxes(7, 1, 1, 39.9, 0, 0)),
    "556x45_link": dict(can="m2a1", crate=2, total=800, rounds=200, kind="plastic", size=(137.5, 68, 160), round_g=14.2,
                        items=_boxes(2, 2, 1, 139, 70, 0)),
    "762x51_link": dict(can="m19a1", crate=4, total=200, rounds=100, kind="belted", size=(134, 81, 152), round_g=28.0,
                        items=_boxes(2, 1, 1, 137, 0, 0)),
    "762x51_lr": dict(can="m2a1", crate=2, total=460, rounds=20, kind="carton", size=(24.8, 122, 72.5), round_g=25.5,
                      items=_boxes(11, 1, 2, 25.3, 0, 72.9) + [(0, 0, 146, 2)]),
    "127x99": dict(can="m2a1", crate=2, total=100, rounds=10, kind="belt", size=(220, 138.4, 21.8), round_g=130.0,
                   items=[(0, 0, BELT[i][1], 0) for i in range(0, 100, 10)]),
    "9x19": dict(can="m2a1", crate=2, total=1000, rounds=50, kind="carton", size=(66, 131, 33), round_g=12.0,
                 items=_boxes(4, 1, 5, 69, 0, 33.3)),
    "12ga": dict(can="m2a1", crate=2, total=160, rounds=5, kind="carton", size=(22.6, 110, 66), round_g=45.0,
                 items=[(x, y - 12.5, z, t) for x, y, z, t in _boxes(12, 1, 2, 23, 0, 66.3)]
                 + [(x, 55.5, z, 1) for x in (-58, 58) for z in (0, 66.3)]
                 + [(69 * (i - 1.5), -12, 132.6, 2) for i in range(4)]),
    "65x39": dict(can="m2a1", crate=2, total=720, rounds=30, kind="carton", size=(67.5, 67, 56), round_g=17.0,
                  items=_boxes(4, 2, 3, 69, 69, 56.4)),
}


def inside(can):
    """Half length, half width and height of the inside."""
    lx, ly, lz = CANS[can]["body"]
    return lx / 2 - WALL, ly / 2 - WALL, lz - FLOOR


def outer(size, turn):
    """Size of a pack as it stands in the can."""
    x, y, z = size
    return {0: (x, y, z), 1: (y, x, z), 2: (z, y, x)}[turn]


def order(caliber):
    """The packs in the order they are taken: from the top, then along the can."""
    p = PACKING[caliber]
    if p["kind"] == "belt":
        return p["items"]
    return sorted(p["items"], key=lambda i: (-round(i[2], 1), i[0], i[1]))


for _cal, _p in PACKING.items():        # everything has to fit
    assert len(_p["items"]) * _p["rounds"] == _p["total"], _cal
    if _p["kind"] != "belt":
        _hx, _hy, _hz = inside(_p["can"])
        _b = []
        for _x, _y, _z, _t in _p["items"]:
            _s = outer(_p["size"], _t)
            assert abs(_x) + _s[0] / 2 <= _hx and abs(_y) + _s[1] / 2 <= _hy and _z + _s[2] <= _hz, (_cal, _x, _y, _z)
            _c = [max(0, abs(_x) + _s[0] / 2 - _hx - WALL + CORNER), max(0, abs(_y) + _s[1] / 2 + .8 - _hy - WALL + CORNER)]
            assert _p["kind"] == "bandoleer" or math.hypot(*_c) < CORNER + (1.5 if _p["kind"] == "plastic" else 0), (_cal, "corner", _x, _y)    # rounded
            _b.append(((_x, _y, _z + _s[2] / 2), _s))
        for _i, (_c, _s) in enumerate(_b):
            for _d, _t in _b[:_i]:
                assert any(abs(_c[k] - _d[k]) >= (_s[k] + _t[k]) / 2 - .01 for k in range(3)), (_cal, _c, _d)


# --- helpers --------------------------------------------------------------------------------
def add(mesh, pts, uv, mat, part, sel=(), tp=None):
    mesh.add([[c * MM for c in p] for p in pts], uv, mat, part, tp=None if tp is None else [[c * MM for c in p] for p in tp], sel=sel)


def normal(pts):
    n = g.face_normal([np.array(p, float) for p in pts])
    return n / (np.linalg.norm(n) or 1)


def uv_metal(pts, n, seed):
    """Small parts take their paint from a patch of the can's texture, 212 x 158 mm of it."""
    k = int(np.abs(n).argmax())
    a, b = [i for i in range(3) if i != k]
    rnd = random.Random(seed)
    u0, v0 = min(p[a] for p in pts), min(p[b] for p in pts)
    du, dv = max(p[a] for p in pts) - u0, max(p[b] for p in pts) - v0
    x, y = rnd.uniform(0, max(0, 205 - du)), rnd.uniform(0, max(0, 150 - dv))
    return [g.px(CAN, 606 + (x + p[a] - u0) * 2, 4 + (y + p[b] - v0) * 2) for p in pts]


def box(mesh, x, y, z, sel, part="metal", skip=()):
    c = [[(x[i], y[j], z[k]) for k in (0, 1)] for i in (0, 1) for j in (0, 1)]
    a, b, d, e = c                                      # x0y0, x0y1, x1y0, x1y1
    faces = {"-x": (b[0], a[0], a[1], b[1]), "+x": (d[0], e[0], e[1], d[1]), "-y": (a[0], d[0], d[1], a[1]),
             "+y": (e[0], b[0], b[1], e[1]), "-z": (a[0], b[0], e[0], d[0]), "+z": (a[1], d[1], e[1], b[1])}
    for i, (key, q) in enumerate(faces.items()):
        if key not in skip:
            add(mesh, q, uv_metal(q, normal(q), hash((round(x[0]), round(y[0]), i)) & 0xffff), CAN, part, sel)


def tube(mesh, line, r, sides, sel, uvf=None, mat=CAN, part="metal"):
    """A round bar along a line of points, closed at both ends."""
    line = [np.array(p, float) for p in line]
    rings, up = [], None
    for i, p in enumerate(line):
        d = line[min(i + 1, len(line) - 1)] - line[max(i - 1, 0)]
        d = d / np.linalg.norm(d)
        ref = np.array((0, 0, 1.)) if abs(d[2]) < .9 else np.array((1., 0, 0))
        up = ref - d * (ref @ d) if up is None else up - d * (up @ d)
        up = up / np.linalg.norm(up)
        side = np.cross(d, up)
        rings.append([p + r * (math.cos(2 * math.pi * k / sides) * up + math.sin(2 * math.pi * k / sides) * side) for k in range(sides)])
    run = 0.0
    for a, b, p, q in zip(rings, rings[1:], line, line[1:]):
        step = float(np.linalg.norm(q - p))
        for k in range(sides):
            j = (k + 1) % sides
            quad = [a[k], a[j], b[j], b[k]]
            uv = [g.px(CAN, 606 + (run + s) % 200 * 2, 40 + 8 * r * t_) for s, t_ in
                  ((0, k / sides), (0, (k + 1) / sides), (step, (k + 1) / sides), (step, k / sides))]
            add(mesh, quad, uv, mat, part, sel)
        run += step
    for end, flip in ((rings[0], True), (rings[-1], False)):
        for k in range(1, sides - 1):
            t_ = [end[0], end[k], end[k + 1]]
            add(mesh, t_[::-1] if flip else t_, [g.px(CAN, 620 + 2 * i, 60 + 2 * (i % 2)) for i in range(3)], mat, part, sel)


# --- UV layout of the can: 1024 x 1024, see also paint.py -----------------------------------
def uv_top(x, y):
    return g.px(CAN, 300 + x * 2, 160 - y * 2)


def uv_under(x, y):
    return g.px(CAN, 790 + x * .9, 660 - y * .9)


def uv_bottom(x, y):
    return g.px(CAN, 250 + x * 1.7, 892 + y * 1.7)


def uv_floor(x, y):
    return g.px(CAN, 680 + x * 1.2, 852 - y * 1.2)


def in_mm(f):
    return lambda *a: f(*(v / MM for v in a[:2]), *a[2:])


def shell(mesh, detail, can, sel=("camo",), side=("label",)):
    """The body from outside. The long sides carry the lettering and have a texture of their own."""
    lx, ly, lz = CANS[can]["body"]
    segs = {0: 4, 1: 3, 2: 1, 3: 1}[detail]
    hx, hy = lx / 2, ly / 2
    prof = {0: [(-4, 0), (-1, 1), (0, 4), (0, lz - 4), (1.2, lz - 2.5), (1, lz)], 1: [(-3, 0), (0, 3), (0, lz)]}.get(detail, [(0, 0), (0, lz)])
    end = hy - CORNER + CORNER * math.pi / 2             # half of a short side with its corners

    def strip(u, v, half):
        _, _, total = g.ring(hx, hy, CORNER, segs)
        near = u <= end + .1
        x = u if near else u - total / 2
        first = near == (half == 0)
        return g.px(CAN, (162 if first else 488) + x * 2, 752 - v * 2)
    part = Mesh()
    g.lathe(part, [(o * MM, z * MM, z * MM) for o, z in prof], segs, in_mm(strip), CAN, "wall",
            shape=(hx * MM, hy * MM, CORNER * MM), sel=sel)
    for f in part.faces:
        n = g.face_normal(f["p"])
        n = n / np.linalg.norm(n)
        wide = max(p[0] for p in f["p"]) - min(p[0] for p in f["p"])
        if wide > lx * MM / 2:                          # long side
            s = -1 if n[1] < 0 else 1
            f["uv"] = [g.px(SIDE, 512 - s * p[0] / MM * SIDE_PX, 506 - p[2] / MM * SIDE_PX) for p in f["p"]]
            f["mat"], f["sel"] = SIDE, tuple(side)
    mesh.faces += part.faces
    g.cap(mesh, g.ring(hx * MM, hy * MM, CORNER * MM, segs, prof[0][0] * MM)[0], 0, in_mm(uv_bottom), CAN, "bottom", down=True, sel=sel)
    return segs


def lid(mesh, detail, can, segs, sel, inner=True):
    """Flat lid. Its skirt runs down the long sides and around the corners; at the ends it is only a lip."""
    lx, ly, top = CANS[can]["lid"]
    hx, hy, low, lip = lx / 2, ly / 2, top - 24, top - 9

    def skirt(u, v, half):
        return g.px(CAN, 8 + u * 2, 352 + half * 33 - v * 1.25)

    def ends_off(part):
        """Leaves the deep part of the skirt away at both ends."""
        for f in part.faces:
            n = g.face_normal(f["p"])
            if max(p[2] for p in f["p"]) > (lip + .1) * MM or abs(n[0]) < .8 * np.linalg.norm(n):
                mesh.faces.append(f)
    prof = {0: [(-3, low), (-2, low + 2), (-.8, lip), (0, top - 5), (0, top - 1.6), (-.6, top - .4), (-2, top)],
            1: [(-3, low), (-.8, lip), (0, top - 1.5), (-1.5, top)]}.get(detail, [(-3, low), (0, lip), (0, top)])
    shape = (hx * MM, hy * MM, (CORNER + 3) * MM)
    part = Mesh()
    g.lathe(part, [(o * MM, z * MM, (z - low) * MM) for o, z in prof], segs, in_mm(skirt), CAN, "skirt", shape=shape, sel=sel)
    ends_off(part)
    if detail < 2:                                      # close the cut in the corners, where the deep part ends
        turn, r = {4: math.pi / 4, 3: math.pi / 6}.get(segs, 0), CORNER + 3
        for sx in (-1, 1):
            for sy in (-1, 1):
                q = [(sx * (hx - r + (r + o) * math.cos(turn)), sy * (hy - r + (r + o) * math.sin(turn)), h)
                     for o, h in ((-3, low), (-4, low), (-1.8, lip), (-.8, lip))]
                q = q if normal(q)[0] * sx > 0 else q[::-1]
                add(mesh, q, uv_metal(q, normal(q), 4), CAN, "metal", sel)
    g.cap(mesh, g.ring(*shape, segs, prof[-1][0] * MM)[0], top * MM, in_mm(uv_top), CAN, "top", sel=sel)
    if detail < 2:                                      # two bumps near the latch
        for y in (-ly * .29, ly * .29):
            bump(mesh, hx - 30, y, top, 8.5, 2.2, 10 if detail < 1 else 6, sel)
    if inner:                                           # seen when it is open: turned-in edge, underside
        z, part = top - 1.5, Mesh()
        prof = [(-3, low), (-4, low), (-1.8, lip), (-1.2, z)]
        g.lathe(part, [(o * MM, h * MM, max(0, h - low) * .4 * MM) for o, h in prof][::-1], segs, in_mm(skirt), CAN, "skirt", shape=shape, sel=sel)
        ends_off(part)
        g.cap(mesh, g.ring(*shape, segs, -1.2 * MM)[0], z * MM, in_mm(uv_under), CAN, "under", down=True, sel=sel)


def bump(mesh, x, y, z, r, h, n, sel):
    """Low dome on the lid."""
    rings = [[(x + q * math.cos(2 * math.pi * k / n), y + q * math.sin(2 * math.pi * k / n), z + e) for k in range(n)]
             for q, e in ((r, 0), (r * .62, h * .72), (r * .25, h))]
    for a, b in zip(rings, rings[1:]):
        for k in range(n):
            q = [a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]]
            add(mesh, q, [uv_top(p[0], p[1]) for p in q], CAN, "top", sel)
    for k in range(1, n - 1):
        q = [rings[-1][0], rings[-1][k], rings[-1][k + 1]]
        add(mesh, q, [uv_top(p[0], p[1]) for p in q], CAN, "top", sel)


def bar(mesh, x, prof, sel):
    """A bar along X with a convex cross-section, given as (y, z), counter-clockwise as seen from +X."""
    n = len(prof)
    for i in range(n):
        (y0, z0), (y1, z1) = prof[i], prof[(i + 1) % n]
        q = [(x[0], y0, z0), (x[1], y0, z0), (x[1], y1, z1), (x[0], y1, z1)]
        q = q if normal(q) @ np.array((0, z1 - z0, y0 - y1)) > 0 else q[::-1]
        add(mesh, q, uv_metal(q, normal(q), i), CAN, "metal", sel)
    for e in (0, 1):
        for i in range(1, n - 1):
            q = [(x[e], *prof[0]), (x[e], *prof[i]), (x[e], *prof[i + 1])]
            q = q if e else q[::-1]
            add(mesh, q, uv_metal(q, normal(q), 9), CAN, "metal", sel)


def plate_half(can):
    """Half width of the latch plate."""
    return CANS[can]["body"][1] / 2 - 20


def fittings(mesh, detail, can, sel, moving):
    """Handle, latch, hinge and seal. moving: the parts get their bones."""
    bx, by, bz = (v / 2 if i < 2 else v for i, v in enumerate(CANS[can]["body"]))
    lx, ly, top = CANS[can]["lid"][0] / 2, CANS[can]["lid"][1] / 2, CANS[can]["lid"][2]
    n = {0: 8, 1: 6, 2: 4, 3: 3}[detail]
    own = (lambda *b: (*sel, *b)) if moving else (lambda *b: sel)

    # handle: a thick strap along the middle of the lid, held by a wire loop and a clamp at each end
    z = CANS[can]["size"][2]
    bar(mesh, (-GRIP, GRIP), [(-9, top + 1.2), (9, top + 1.2), (9.5, z - 2.2), (6.5, z), (-6.5, z), (-9.5, z - 2.2)] if detail < 2 else
        [(-9, top + 1.2), (9, top + 1.2), (9, z), (-9, z)], own("handle"))
    if detail > 2:                                      # far away: strap, clamps and the latch. The game wants every bone up to the packs
        for i, s in enumerate((-1, 1)):
            q = [(s * (PIVOT - 12), -9, top + 3), (s * (PIVOT + 10), -9, top + 3), (s * (PIVOT + 10), 9, top + 3), (s * (PIVOT - 12), 9, top + 3)][::s]
            add(mesh, q, uv_metal(q, (0, 0, 1), i), CAN, "metal", own(f"handle_{i + 1}"))
        p = plate_half(can)
        q = [(bx + 5, -p, bz - 105), (bx + 5, p, bz - 105), (bx + 5, p, bz - 20), (bx + 5, -p, bz - 20)]
        add(mesh, q, uv_metal(q, (1, 0, 0), 5), CAN, "metal", own("latch"))
        return
    for i, s in enumerate((-1, 1)):
        if detail > 1:
            q = [(s * (PIVOT - 26), -11, top + 3), (s * (PIVOT - 12), -11, top + 3), (s * (PIVOT - 12), 11, top + 3), (s * (PIVOT - 26), 11, top + 3)][::s]
            add(mesh, q, uv_metal(q, (0, 0, 1), i), CAN, "metal", own(f"handle_{i + 1}"))
        else:
            a, b = s * PIVOT, s * (PIVOT - REACH)
            tube(mesh, [(a, 0, top + 2.8), (a, -11.5, top + 2.8), (b, -11.5, top + 2.8), (b, 11.5, top + 2.8), (a, 11.5, top + 2.8), (a, .1, top + 2.8)], 1.7, n - 2, own(f"handle_{i + 1}"))
            bar(mesh, sorted((s * (PIVOT + 9), s * (PIVOT + 15))), [(-8.5, top), (8.5, top), (8.5, top + 1.2), (-8.5, top + 1.2)], own("lid"))
        bar(mesh, sorted((s * (PIVOT - 12), s * (PIVOT + 10))), [(-8.5, top), (8.5, top), (8.5, top + 4.4), (6.5, top + 5.6), (-6.5, top + 5.6), (-8.5, top + 4.4)], own("lid"))

    # hinge at -X: a strip on the lid, one on the body, the knuckles between them
    if detail < 2:
        box(mesh, (-lx + 2, -lx + 24), (-ly + 8, ly - 8), (top, top + 1.2), own("lid"), skip=("-z",))
        if detail < 1:
            for k in range(5):
                y = (k - 2) * (ly - 14) / 2
                box(mesh, (-lx + 14, -lx + 17), (y - 1.5, y + 1.5), (top + 1.2, top + 1.8), own("lid"), skip=("-z",))
        w = by - 10
        box(mesh, (-bx - 1.4, -bx), (-w, w), (bz - 36, bz - 11), sel, skip=("+x",))
        for k in range(5):
            y0, y1 = -w + k * w * .4, -w + (k + 1) * w * .4 - 1.5
            tube(mesh, [(-lx - 1.9, y0, bz - 9), (-lx - 1.9, y1, bz - 9)], 2.2, n - 2, own("lid") if k % 2 else sel)
            box(mesh, (-lx - 1, -bx), (y0, y1), (bz - 11, bz - 8) if k % 2 == 0 else (bz - 8, bz - 3), own("lid") if k % 2 else sel)

    # front at +X: the latch hangs on the lid by two wires and hooks under a ridge on the body
    p, a = plate_half(can), own("latch")
    box(mesh, (bx, bx + 2.2), (-p, p), (bz - 35, bz - 15), sel, skip=("-x",))
    q = [[(bx + 2.2, -p, bz - 18), (bx + 2.2, p, bz - 18), (bx + 6.3, p, bz - 27), (bx + 6.3, -p, bz - 27)],
         [(bx + 6.3, -p, bz - 27), (bx + 6.3, p, bz - 27), (bx + 2.2, p, bz - 31), (bx + 2.2, -p, bz - 31)]]
    for i, f in enumerate(q):
        f = f if normal(f)[0] > 0 else f[::-1]
        add(mesh, f, uv_metal(f, normal(f), i), CAN, "metal", sel)
    for s in (-1, 1):                                   # its open ends
        f = [(bx + 2.2, s * p, bz - 18), (bx + 6.3, s * p, bz - 27), (bx + 2.2, s * p, bz - 31)]
        f = f if normal(f)[1] * s > 0 else f[::-1]
        add(mesh, f, uv_metal(f, normal(f), 3), CAN, "metal", sel)
    x, foot, t = (bx + 5, bx + 6.6), bz - 101, p * .62
    box(mesh, x, (-p, p), (foot, bz - 36), a)
    box(mesh, x, (-t, t), (foot - 9, foot), a, skip=("+z",))
    if detail < 2:
        for s in (-1, 1):
            box(mesh, (bx + 1, bx + 5), sorted((s * p, s * (p - 1.5))), (foot + 6, bz - 40), a, skip=("+x",))
            tube(mesh, [(lx - 5, s * (p - 5), top - 9.5), (lx - 2, s * (p + 3.5), top - 9.5), (bx + 5.5, s * (p + 3.5), bz - 24), (bx + 5.5, s * (p + 3.5), bz - 60),
                        (bx + 3.5, s * (p - 2), bz - 64)], 1.8, n - 2, a)
        hole = [(bx + 6.8, 6 * math.cos(k * math.pi / 4), bz - 68 + 5 * math.sin(k * math.pi / 4)) for k in range(8)]
        add(mesh, hole[:4] + [], [uv_floor(k, k % 2) for k in range(4)], CAN, "metal", a)
        add(mesh, [hole[0], hole[3], hole[4], hole[7]], [uv_floor(k, k % 2) for k in range(4)], CAN, "metal", a)
        add(mesh, hole[4:], [uv_floor(k, k % 2) for k in range(4)], CAN, "metal", a)
        # wire loop on the body for carrying it upright
        low = bz - 139
        tube(mesh, [(bx + 1.9, -t - 4, foot + 12), (bx + 1.9, -t - 4, foot - 4), (bx + 4, -t - 3, low), (bx + 4, t + 3, low), (bx + 1.9, t + 4, foot - 4), (bx + 1.9, t + 4, foot + 12)],
             1.9, n - 2, sel)
    if moving and detail < 2:                           # wire and lead seal between plate and loop
        s = ("camo", "seal")
        tube(mesh, [(bx + 6.6, t - 6, foot - 6), (bx + 9, t - 2, foot - 14), (bx + 7, t, foot - 24), (bx + 4, t - 4, low - 1)], .7, 3, s)
        box(mesh, (bx + 5.5, bx + 8.5), (t - 5, t + 4), (foot - 29, foot - 20), s, part="lead")


def lining(mesh, can, segs):
    """The body from inside, with the rim the rubber seal sits on."""
    lx, ly, lz = CANS[can]["body"]
    shape = (lx / 2 * MM, ly / 2 * MM, CORNER * MM)

    def wall(u, v, half):
        return g.px(CAN, 648 + u * .85, 560 - v * .85)
    g.lathe(mesh, [(-WALL * MM, FLOOR * MM, 0), (-WALL * MM, lz * MM, lz * MM), (1 * MM, lz * MM, lz * MM + .002)], segs, in_mm(wall), CAN,
            "inside", inward=True, shape=shape, sel=("camo",))
    g.cap(mesh, g.ring(*shape, segs, -WALL * MM)[0], FLOOR * MM, in_mm(uv_floor), CAN, "inside", sel=("camo",))


# --- packs ----------------------------------------------------------------------------------
GAP = 3                             # mm between the sides in the texture


def pack_px(size):
    sx, sy, sz = size
    return min(1016 / (2 * (sx + sy) + 4 * GAP), 504 / (sz + sy + 2 * GAP))


def pack_origins(size):
    """Upper left corner of each side in the texture, in mm. patch: free space for slings and links."""
    sx, sy, sz = size
    return {"-y": (0, 0), "+x": (sx + GAP, 0), "+y": (sx + sy + 2 * GAP, 0), "-x": (2 * sx + sy + 3 * GAP, 0),
            "+z": (0, sz + GAP), "-z": (sx + GAP, sz + GAP), "patch": (2 * (sx + GAP), sz + GAP)}


def pack_local(size, side, p):
    """Position on a side as seen from outside, from its middle: right, down from the upper edge."""
    x, y, z = p
    sx, sy, sz = size
    return {"-y": (x + sx / 2, sz - z), "+y": (sx / 2 - x, sz - z), "+x": (y + sy / 2, sz - z), "-x": (sy / 2 - y, sz - z),
            "+z": (x + sx / 2, sy / 2 - y), "-z": (x + sx / 2, y + sy / 2)}[side]


def uv_pack(size, side, p):
    o, s, q = pack_origins(size)[side], pack_px(size), pack_local(size, side, p)
    return g.px(PACK, 4 + (o[0] + q[0]) * s, 4 + (o[1] + q[1]) * s)


def uv_patch(size, u, v):
    o, s = pack_origins(size)["patch"], pack_px(size)
    return g.px(PACK, 4 + (o[0] + u) * s, 4 + (o[1] + v) * s)


def side_of(pts):
    n = normal(pts)
    k = int(np.abs(n).argmax())
    return ("-" if n[k] < 0 else "+") + "xyz"[k]


def carton(size, detail, bottom, r=1.2, prof=None, sx=None):
    """A box with softened edges. prof: offset and height, from the bottom up."""
    hx, hy, h = size[0] / 2, size[1] / 2, size[2]
    m, out = Mesh(), Mesh()
    if prof is None or detail > 1:
        prof = [(0, 0), (0, h - 1), (-1, h)] if detail < 1 else [(0, 0), (0, h)]
        if bottom and detail < 1:
            prof = [(-1, 0), (0, 1)] + prof[1:]
    shape = (hx * MM, hy * MM, r * MM)
    if detail < 2:
        g.lathe(m, [(o * MM, z * MM, 0) for o, z in prof], 1, lambda u, v, half: (0, 0), PACK, "pack", shape=shape)
        g.cap(m, g.ring(*shape, 1, prof[-1][0] * MM)[0], h * MM, lambda x, y: (0, 0), PACK, "pack")
        if bottom:
            g.cap(m, g.ring(*shape, 1, prof[0][0] * MM)[0], 0, lambda x, y: (0, 0), PACK, "pack", down=True)
    else:
        q = [(-hx, -hy), (hx, -hy), (hx, hy), (-hx, hy)]
        for i in range(4):
            a, b = q[i], q[(i + 1) % 4]
            add(m, [(*a, 0), (*b, 0), (*b, h), (*a, h)], [(0, 0)] * 4, PACK, "pack")
        add(m, [(*p, h) for p in q], [(0, 0)] * 4, PACK, "pack")
        if bottom:
            add(m, [(*p, 0) for p in q[::-1]], [(0, 0)] * 4, PACK, "pack")
    for f in m.faces:
        pts = [p / MM for p in f["p"]]
        side = side_of(pts)
        flat = [(max(-hx, min(hx, p[0])), max(-hy, min(hy, p[1])), p[2]) for p in pts]
        add(out, pts, [uv_pack(size, side, p) for p in flat], PACK, "pack")
    return out


def sheet(mesh, size, rows, patch=None):
    """Quads between rows of points. A patch gives them the cloth of the sling."""
    for a, b in zip(rows, rows[1:]):
        for i in range(len(a) - 1):
            q = [a[i], a[i + 1], b[i + 1], b[i]]
            add(mesh, q, patch(q) if patch else [uv_pack(size, side_of(q), p) for p in q], PACK, "pack")


def sling(mesh, size, z, y0, y1, width, detail, x=0.0, lift=5.0):
    """Cloth strap that lies loosely over the top."""
    n = {0: 10, 1: 5}.get(detail, 0)
    if not n:
        return
    line = []
    for i in range(n + 1):
        t = i / n
        line.append((x + 3 * math.sin(t * 7), y0 + (y1 - y0) * t, z + .5 + lift * (math.sin(math.pi * t) ** .6) * (.75 + .25 * math.sin(t * 9))))
    lo = [(p[0] - width / 2, p[1], p[2]) for p in line]
    hi = [(p[0] + width / 2, p[1], p[2]) for p in line]
    span = min(abs(y1 - y0), size[1] - 8)
    for i in range(n):
        q = [lo[i], hi[i], hi[i + 1], lo[i + 1]]
        uv = [uv_patch(size, 2 + v * (width - 4) if width < 2 * size[1] - 12 else 2, 2 + u * span * .9 if span * .9 < size[1] - 4 else 2)
              for u, v in ((i / n, 0), (i / n, 1), ((i + 1) / n, 1), ((i + 1) / n, 0))]
        add(mesh, q, uv, PACK, "pack")
        add(mesh, [(a, b, c - .5) for a, b, c in q[::-1]], uv[::-1], PACK, "pack")


def bandoleer(size, detail, bottom, seed):
    """Folded cloth with four pockets, each with a carton of clips in it."""
    sx, sy, sz = size
    m, rnd = Mesh(), random.Random(seed)
    if detail > 2:
        return carton(size, detail, bottom)
    ny, nz = {0: (14, 12), 1: (8, 6), 2: (4, 3)}[detail]
    lean = rnd.uniform(-1, 1)

    def half(y, z):
        """Half thickness: pockets bulge, the seams between them and the edges are pinched."""
        a, b = y / (sy / 2), z / sz
        edge = min(1, (1 - abs(a)) * 7) ** .5 * min(1, max(0, (1 - b)) * 9 + .28) ** .5 * min(1, b * 14 + .6) ** .5
        seam = 1 - .30 * math.exp(-(a / .07) ** 2) - .20 * math.exp(-((b - .5) / .05) ** 2)
        return max(2.0, (sx / 2 - 1.2) * edge * seam)

    def at(s, i, k):
        y, z = (i / ny - .5) * (sy - 2), k / nz * (sz - 6)
        sag = 1.0 * math.sin(i * 1.7 + seed) * (k / nz) if detail < 2 else 0
        return s * half(y, z) + lean * .5 * k / nz, y, z + (sag if k == nz else 0)
    for s in (-1, 1):
        for k in range(nz):
            for i in range(ny):
                q = [at(s, i, k), at(s, i + 1, k), at(s, i + 1, k + 1), at(s, i, k + 1)]
                q = q if s > 0 else q[::-1]
                side = "+x" if s > 0 else "-x"
                add(m, q, [uv_pack(size, side, p) for p in q], PACK, "pack")
    for k in range(nz):                                 # narrow sides
        for i, side in ((0, "-y"), (ny, "+y")):
            q = [at(-1, i, k), at(1, i, k), at(1, i, k + 1), at(-1, i, k + 1)]
            q = q if i == 0 else q[::-1]
            add(m, q, [uv_pack(size, side, p) for p in q], PACK, "pack")
    for i in range(ny):
        q = [at(-1, i, nz), at(1, i, nz), at(1, i + 1, nz), at(-1, i + 1, nz)]
        add(m, q, [uv_pack(size, "+z", p) for p in q], PACK, "pack")
        if bottom:
            q = [at(-1, i, 0), at(-1, i + 1, 0), at(1, i + 1, 0), at(1, i, 0)]
            add(m, q, [uv_pack(size, "-z", p) for p in q], PACK, "pack")
    sling(m, size, sz - 6, -sy * .40, sy * .38, 24, detail, lift=6 + rnd.uniform(-1, 1))
    return m


CART = (225, 138.4, 21.8)           # texture layout of the belt: rows of cartridges and a patch of steel


def uv_round(tracer, s, v):
    return g.px(PACK, 12 + s * 6.5, (8 if not tracer else 136) + v * 120)


def uv_link(u, v):
    return g.px(PACK, 12 + u % 140 * 6, 270 + v % 36 * 6)


def cartridge(mesh, detail, x, z, tracer, link, whole, sel):
    """.50 BMG along Y, tip at +Y. link: 1 = joined to the next one at +X, -1 = at -X, 0 = the last one."""
    prof = {0: [(0, 10.2), (2.2, 10.2), (3.4, 8.7), (5.2, 10.2), (76, 9.3), (83.5, 7.1), (108, 6.6), (126, 4.2), (138.4, .7)],
            1: [(0, 10.2), (76, 9.3), (84, 7.1), (108, 6.5), (138.4, .8)]}.get(detail, [(0, 10.2), (78, 9.2), (138.4, .8)])
    n = {0: 5, 1: 4, 2: 3, 3: 2}[detail]
    a0, a1 = (0, 360) if whole else (-25, 205)
    n = n * 2 if whole else n

    def at(s, r, k):
        a = math.radians(a0 + (a1 - a0) * k / n)
        return (x + r * math.cos(a), s - 69.2, z + r * math.sin(a)), uv_round(tracer, s, abs((2 * k / n) % 2 - 1) if whole else k / n)

    def quad(q):
        add(mesh, [i[0] for i in q[::-1]], [i[1] for i in q[::-1]], PACK, "pack", sel)
    for (s0, r0), (s1, r1) in zip(prof, prof[1:]):
        for k in range(n):
            quad([at(s0, r0, k), at(s0, r0, k + 1), at(s1, r1, k + 1), at(s1, r1, k)])
    for k in range(1, n - (1 if whole else 0)):
        c = [at(0, 10.2, j) for j in (0, k, k + 1)]
        quad([(p, uv_round(tracer, .5 + i, .5)) for i, (p, _) in enumerate(c)][::-1])
    if detail > 1:
        return
    for s0, s1 in ((24, 38), (50, 64)):                 # M9 link: two loops around the case
        for k in range(n):
            a, b, c, d = (at(s, 10.75, j)[0] for s, j in ((s0, k), (s0, k + 1), (s1, k + 1), (s1, k)))
            add(mesh, [d, c, b, a], [uv_link(20 * i, 10 + 3 * j) for i, j in ((.7, k), (.7, k + 1), (0, k + 1), (0, k))], PACK, "pack", sel)
    if link:                                            # and the bridge to the neighbour
        x0, x1 = sorted((x + link * 5, x + link * 17.5))
        q = [(x0, 38 - 69.2 - 2, z + 9.6), (x1, 38 - 69.2 - 2, z + 9.6), (x1, 52 - 69.2, z + 9.6), (x0, 52 - 69.2, z + 9.6)]
        uv = [uv_link(60 + u, 4 + v) for u, v in ((0, 0), (12, 0), (12, 14), (0, 14))]
        add(mesh, q, uv, PACK, "pack", sel)


def single(caliber, detail=0, bottom=True, seed=1):
    """One pack, standing on the ground in its own coordinates."""
    p = PACKING[caliber]
    size, kind, m = p["size"], p["kind"], Mesh()
    if kind == "bandoleer":
        return bandoleer(size, detail, bottom, seed)
    if kind == "plastic":                               # box of the M249: lid with a lip, clip at the end
        h = size[2]
        m = carton(size, detail, bottom, r=5, prof=[(-1.5, 0), (-1.5, h - 26), (0, h - 24), (0, h - 3), (-2.5, h)] if detail < 1 else [(-1, 0), (-1, h - 25), (0, h - 24), (0, h)])
        if detail < 1:
            hx = size[0] / 2
            for z0, z1, x1 in ((h - 58, h - 27, .2),):
                q = [(hx - 1.4, -12, z0), (hx - 1.4, 12, z0), (hx + x1, 12, z1), (hx + x1, -12, z1)]
                add(m, q, [uv_pack(size, "+x", v) for v in q], PACK, "pack")
        return m
    if kind == "belt":
        for i in range(10):
            cartridge(m, detail, 22 * (i - 4.5), 10.75, i % 5 == 4, 1 if i < 9 else 0, True, ())
        return m
    m = carton(size, detail, bottom)
    if kind == "belted":
        sling(m, size, size[2], -size[1] * .47, size[1] * .47, 30, detail, x=8, lift=5)
    return m


def turned(p, size, turn, spin):
    x, y, z = p
    if turn == 1:
        x, y = -y, x
    elif turn == 2:
        x, z = size[2] / 2 - z, x + size[0] / 2
    return (-x, -y, z) if spin else (x, y, z)


def contents(mesh, detail, caliber):
    p, rnd = PACKING[caliber], random.Random(7)
    if p["kind"] == "belt":
        for i, (x, z) in enumerate(BELT):
            step = BELT[i + 1][0] - x if i < 99 else 0
            link = 0 if abs(step) < 15 or i % 10 == 9 else (1 if step > 0 else -1)
            cartridge(mesh, detail, x, FLOOR + 10.6 + z, i % 5 == 4, link, False, (f"pack_{i // 10 + 1}",))
        return
    for i, (x, y, z, turn) in enumerate(order(caliber)):
        low = p["kind"] in ("bandoleer", "plastic") or detail
        one = single(caliber, detail if low else 0, turn == 2, seed=i + 1)
        spin = rnd.random() < .5 and p["kind"] != "bandoleer"
        jx, jy = rnd.uniform(-.15, .15), rnd.uniform(-.8, .8) if p["kind"] in ("carton", "bandoleer") else 0
        for f in one.faces:
            q = [turned(v / MM, p["size"], turn, spin) for v in f["p"]]
            add(mesh, [(v[0] + x + jx, v[1] + y + jy, v[2] + z + FLOOR) for v in q], f["uv"], PACK, "pack", (f"pack_{i + 1}",))


# --- whole models ---------------------------------------------------------------------------
def can(caliber, detail=0):
    """Closed and latched, with everything in it. The animations open and empty it."""
    kind, m = PACKING[caliber]["can"], Mesh()
    segs = shell(m, detail, kind)
    lid(m, detail, kind, segs, ("camo", "lid"))
    lining(m, kind, segs)
    contents(m, detail, caliber)
    fittings(m, detail, kind, ("camo",), True)
    return m


def closed(kind, detail):
    """Only what is seen from outside, for the crate."""
    m = Mesh()
    segs = shell(m, detail, kind, ("can",), ("can_label",))
    lid(m, detail, kind, segs, ("can",), inner=False)
    fittings(m, max(1, detail), kind, ("can",), False)
    return m


def turns(caliber):
    """Moving parts: bone, first and second point of its axis, angle in radians. Same direction for all.
    The strap of the handle doesn't turn, it is lifted from the first point to the second: angle None."""
    k = CANS[PACKING[caliber]["can"]]
    bz, (lx, _, top) = k["body"][2], k["lid"]
    lx, z = lx / 2, top + 2.8
    return {"lid": ((-lx - 1.9, 50, bz - 9), (-lx - 1.9, -50, bz - 9), OPEN),
            "latch": ((lx - 3, 50, top - 9.5), (lx - 3, -50, top - 9.5), LATCH),
            "handle": ((0, 0, z), (0, 0, z + REACH * math.sin(LOOP)), None),
            "handle_1": ((-PIVOT, 12, z), (-PIVOT, -12, z), LOOP),
            "handle_2": ((PIVOT, -12, z), (PIVOT, 12, z), LOOP)}


def points(caliber):
    p, k = PACKING[caliber], CANS[PACKING[caliber]["can"]]
    lz, x, z = k["size"][2], k["body"][0] / 2, k["body"][2]
    out = {"action": (0, 0, lz), "lid": (0, 0, k["lid"][2]), "latch": (x + 6, 0, z - 68),
           "handle": (0, 0, lz - 3), "handle_1": (-PIVOT, 0, lz - 3), "handle_2": (PIVOT, 0, lz - 3), "seal": (x + 7, plate_half(p["can"]) * .62, z - 125)}
    for b, (a, e, _) in turns(caliber).items():
        out[b + "_axis"], out[b + "_axis_end"] = a, e
    for i, (x, y, z, turn) in enumerate(order(caliber)):
        out[f"pack_{i + 1}"] = (x, y, FLOOR + z + outer(p["size"], turn)[2])
    return {n: tuple(c * MM for c in v) for n, v in out.items()}


def block(x, y, z, sel):
    """Closed block for the invisible LODs."""
    m = Mesh()
    box(m, x, y, z, sel)
    for f in m.faces:
        f["mat"] = ""
    return m


def walls(hx, hy, z0, z1, t, lid_=None):
    """Shadow of an open box: floor, four walls and the lid as closed blocks, so that no light is lost inside."""
    out = Mesh()
    spec = [((-hx, hx), (-hy, hy), (z0, z0 + t)), ((-hx, hx), (-hy, -hy + t), (z0 + t, z1)), ((-hx, hx), (hy - t, hy), (z0 + t, z1)),
            ((-hx, -hx + t), (-hy + t, hy - t), (z0 + t, z1)), ((hx - t, hx), (-hy + t, hy - t), (z0 + t, z1))]
    for i, (x, y, z) in enumerate(spec):
        out.faces += block(x, y, z, (f"Component{i + 1:02d}",)).faces
    if lid_:
        out.faces += block((-hx, hx), (-hy, hy), lid_, ("Component06", "lid")).faces
    return out


def shadow(caliber):
    k = CANS[PACKING[caliber]["can"]]
    bx, by, bz = k["body"]
    return walls(bx / 2 - .8, by / 2 - .8, 2.5, bz - 3, 3.5, (bz - 1, k["lid"][2] - 1))


def rotate(p, a, b, angle):
    """Turn a point around the axis from a to b, right-handed. Points as arrays, all in the same unit."""
    a, b = np.array(a, float), np.array(b, float)
    d = (b - a) / np.linalg.norm(b - a)
    v = p - a
    return a + v * math.cos(angle) + np.cross(d, v) * math.sin(angle) + d * (d @ v) * (1 - math.cos(angle))


def pose(mesh, moves, hide=()):
    """The model as the animations would show it. moves: (selections, axis start, axis end, angle), children first.
    A tuple (share,) instead of the angle moves that share of the way from start to end."""
    out = Mesh()
    for f in mesh.faces:
        if set(hide) & set(f["sel"]):
            continue
        f = dict(f)
        for sels, a, b, angle in moves:
            if set(sels) & set(f["sel"]):
                a_, b_ = np.array(a) * MM, np.array(b) * MM
                f["p"] = [p + (b_ - a_) * angle[0] for p in f["p"]] if isinstance(angle, tuple) else [rotate(p, a_, b_, angle) for p in f["p"]]
        out.faces.append(f)
    return out


def opened(mesh, caliber, lid_=1.0, latch=1.0, handle=0.0, hide=("seal",)):
    t = turns(caliber)
    moves = [((b,), *t[b][:2], (share,) if t[b][2] is None else t[b][2] * share)
             for b, share in (("handle", handle), ("handle_1", handle), ("handle_2", handle), ("latch", latch))]
    return pose(mesh, moves + [(("lid", "handle", "handle_1", "handle_2", "latch"), *t["lid"][:2], t["lid"][2] * lid_)], hide)

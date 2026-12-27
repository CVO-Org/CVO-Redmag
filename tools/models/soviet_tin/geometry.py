"""Parametric geometry of the Soviet ammo tin. Units: metres, Z up, X = long axis.

Every face carries a texture-space position (tp) and normal (tn), so textures can be
painted from the undeformed shape: the bent lid is painted as if it were still flat.
"""
import math
import random

import numpy as np

MM = 0.001

# Outer size, including the rolled rim. See README.md for where the numbers come from.
LENGTH, WIDTH, HEIGHT = 365 * MM, 160 * MM, 120 * MM
RIM = 2.6 * MM                      # how far the rim stands out from the wall
HX, HY = LENGTH / 2 - RIM, WIDTH / 2 - RIM
CORNER = 34 * MM
PANEL_Z = 115.5 * MM                # lid panel, recessed below the rim
PANEL_OFF = -1.6 * MM
LIP = 2.5 * MM                      # ragged edge left where the lid was cut
PACKET = (75 * MM, 54.5 * MM, 55.5 * MM)    # the packet the paper texture is painted for
FLOOR_Z = 2.5 * MM

# How each caliber is packed, in mm. Heights and layouts follow the photos in issue #16.
#   height   of the tin (the models are built 120 high and then lowered). All use the same standard tin
#   total    rounds in the tin, has to match the count on the label
#   rounds   rounds in one packet
#   kind     0 = folded waxed paper, 1 = cardboard box, 2 = loose cartridges, a "packet" is a handful of them
#   size     a single packet
#   items    x, y, size x, size y, layer of each packet in the tin, and its height if it differs from size
#   round_g  weight of one cartridge in grams
def _grid(layer, middle=6):
    """Three rows along the tin; the middle one can hold fewer, wider packets."""
    out = [(50 * (i - 2.5), y, 49.8, 50.2, layer) for i in range(6) for y in (-50.4, 50.4)]
    pitch = 50 if middle == 6 else 55
    return out + [(pitch * (i - (middle - 1) / 2), 0, pitch - .4, 50.2, layer) for i in range(middle)]


ROUND = 147                         # 12.7x108: length of a cartridge
ROUNDS = [(19.8 * (i - 7.5), layer, 1 if (i + layer) % 2 else -1) for layer in range(4, -1, -1) for i in range(16)]


def _boxes(nx, ny, layers, px, py, sx, sy):
    return [(px * (i - (nx - 1) / 2), py * (j - (ny - 1) / 2), sx, sy, k) for k in range(layers) for i in range(nx) for j in range(ny)]


PACKING = {
    "762x54": dict(
        height=102, total=440, rounds=20, kind=0, size=(51, 39, 93), label="762x54_lps", round_g=22.7,
        items=[(39 * (i - 3.5), s * (48 if i in (0, 7) else 50.2), 38.8, 46 if i in (0, 7) else 51, 0)
               for i in range(8) for s in (-1, 1)]
        + [(55 * (i - 2.5), 0, 54.5, 48.5, 0) for i in range(6)]),
    "545x39": dict(
        height=102, total=1080, rounds=30, kind=0, size=(49.8, 50.2, 46.5), label="545x39_ps", round_g=10.75,
        items=_grid(1) + _grid(0)),
    "762x39": dict(
        height=102, total=700, rounds=20, kind=1, size=(49.8, 50.2, 46.5), label="762x39_ps", round_g=16.3,
        items=_grid(1, 5) + _grid(0)),
    "9x18": dict(
        height=102, total=1280, rounds=16, kind=1, size=(81.8, 27.3, 22.4), label="9x18_pst", round_g=10.0,
        items=_boxes(4, 5, 4, 82, 27.5, 81.8, 27.3)),
    "9x19": dict(
        height=102, total=1088, rounds=34, kind=1, size=(171.8, 30.9, 22.4), label="9x19_ps", round_g=9.5,
        items=_boxes(2, 4, 4, 172, 31.1, 171.8, 30.9)),
    # two rows of flat boxes, four more stand on edge between them
    "9x39": dict(
        height=102, total=520, rounds=10, kind=1, size=(55.8, 55.8, 23), label="9x39_sp5", round_g=23.0,
        items=_boxes(6, 2, 4, 56, 80, 55.8, 55.8) + [(56 * (i - 1.5), 0, 55.8, 23.4, 0, 55.8) for i in range(4)]),
    "9x39_sp6": dict(
        height=102, total=400, rounds=10, kind=1, size=(55.8, 55.8, 23), label="9x39_sp6", round_g=23.0,
        items=_boxes(5, 2, 4, 56, 80, 55.8, 55.8)),
    "127x108": dict(
        height=102, total=80, rounds=5, kind=2, size=(109, 147, 21.8), label="127x108_b32", round_g=134.0,
        items=[(ROUNDS[i][0], 0, 98, 147, ROUNDS[i][1]) for i in range(0, 80, 5)]),
}
TIN_KG = 1.5                        # with paper and knife

BODY, LABEL, INNER, WOOD, CRATE, TAPE = "body", "label", "inner", "wood", "crate", "tape"
TEX_SIZE = {BODY: (1024, 1024), LABEL: (1024, 512), INNER: (1024, 1024), WOOD: (1024, 1024), CRATE: (1024, 1024),
            TAPE: (1024, 256)}
LABEL_PX = 2750                     # px per metre on the lid


class Mesh:
    def __init__(self):
        self.faces = []             # dicts: p, uv, tp, mat, part, sel

    def add(self, p, uv, mat, part, tp=None, sel=()):
        p = [np.array(a, float) for a in p]
        tp = p if tp is None else [np.array(a, float) for a in tp]
        keep = [i for i in range(len(p)) if np.linalg.norm(p[i] - p[i - 1]) > 1e-6]
        if len(keep) < 3 or np.linalg.norm(face_normal([p[i] for i in keep])) < 1e-10:
            return
        self.faces.append(dict(p=[p[i] for i in keep], uv=[uv[i] for i in keep],
                               tp=[tp[i] for i in keep], mat=mat, part=part, sel=tuple(sel)))

    def tris(self):
        return sum(len(f["p"]) - 2 for f in self.faces)


def face_normal(p):
    n = np.zeros(3)
    for i in range(1, len(p) - 1):
        n += np.cross(p[i] - p[0], p[i + 1] - p[0])
    return n                        # length = 2 * area


def ring(hx, hy, r, segs, off=0.0, mids=True, lsub=0):
    """Rounded rectangle, counter-clockwise from (-hx, 0). Returns points and arc position."""
    pts, u = [], []
    arc = math.pi * r / 2
    straight_x, straight_y = 2 * (hx - r), hy - r

    def put(x, y, s):
        pts.append((x, y))
        u.append(s)

    s = 0.0
    if mids:
        put(-hx - off, 0, 0)
    s += straight_y
    for c, (cx, cy, a0) in enumerate([(-hx + r, -hy + r, math.pi), (hx - r, -hy + r, 1.5 * math.pi),
                                      (hx - r, hy - r, 0), (-hx + r, hy - r, 0.5 * math.pi)]):
        for i in range(segs + 1):
            a = a0 + math.pi / 2 * i / segs
            put(cx + (r + off) * math.cos(a), cy + (r + off) * math.sin(a), s + arc * i / segs)
        s += arc
        if c in (0, 2):
            x0, y0 = pts[-1]
            for i in range(1, lsub + 1):
                t = i / (lsub + 1)
                put(x0 + (straight_x if c == 0 else -straight_x) * t, y0, s + straight_x * t)
            s += straight_x
        elif c == 1:
            if mids:
                put(hx + off, 0, s + straight_y)
            s += 2 * straight_y
    return pts, u, s + (straight_y if mids else 0)


def lathe(mesh, profile, segs, uvf, mat, part, inward=False, shape=(HX, HY, CORNER), sel=()):
    """Skin a profile of (offset, z, v) around the rounded rectangle."""
    rings = [ring(*shape, segs, off) for off, _, _ in profile]
    pts0, u, total = rings[0]
    n = len(pts0)
    for k in range(len(profile) - 1):
        for i in range(n):
            j = (i + 1) % n
            u0, u1 = u[i], (total if j == 0 else u[j])
            quad = [(*rings[k][0][i], profile[k][1]), (*rings[k][0][j], profile[k][1]),
                    (*rings[k + 1][0][j], profile[k + 1][1]), (*rings[k + 1][0][i], profile[k + 1][1])]
            half = 0 if (u0 + u1) / 2 < total / 2 else 1
            v0, v1 = profile[k][2], profile[k + 1][2]
            uv = [uvf(a - half * total / 2, b, half) for a, b in ((u0, v0), (u1, v0), (u1, v1), (u0, v1))]
            if inward:
                quad, uv = quad[::-1], uv[::-1]
            mesh.add(quad, uv, mat, part, sel=sel)


def cap(mesh, pts, z, uvf, mat, part, down=False, sel=()):
    """Fill a ring that starts at (-hx, 0) and is symmetric about the X axis."""
    n = len(pts)
    a = pts[:n // 2 + 1]
    b = [pts[0]] + pts[:n // 2 - 1:-1]
    for i in range(n // 2):
        poly = [a[i], a[i + 1], b[i + 1], b[i]]
        if down:
            poly = poly[::-1]
        mesh.add([(*p, z) for p in poly], [uvf(*p) for p in poly], mat, part, sel=sel)


# --- UV layouts (pixels, top-left origin, normalised at the end) ----------------------------
def px(mat, x, y):
    w, h = TEX_SIZE[mat]
    return x / w, y / h


def uv_wall(u, v, half):            # 2 px/mm, v is measured upwards from the bottom centre edge
    return px(BODY, 14 + u * 2000, 10 + half * 258 + 246 - v * 2000)


def uv_rim(u, v, half):
    return px(BODY, 14 + u * 2000, 530 + half * 72 + 60 - v * 4000)


def uv_bottom(x, y):
    return px(BODY, 512 + x * 2000, 850 + y * 2000)


def uv_label(x, y):
    return px(LABEL, 512 + x * LABEL_PX, 256 - y * LABEL_PX)


def uv_inner_wall(u, v, half):
    return px(INNER, 10 + half * 506 + u * 1000, 600 + 120 - v * 1000)


def uv_floor(x, y):
    return px(INNER, 200 + x * 1000, 860 - y * 1000)


def uv_flap(x, y):                  # underside of the lid
    return px(INNER, 710 + x * 1500, 880 + y * 1500)


def uv_round(s, v):                 # cartridge: s along it in mm, v around its visible half
    return px(INNER, 20 + s * 2.5, 948 + v * 68)


def uv_bare(u, v):                  # freshly cut steel
    return px(BODY, 20 + (u * 2000) % 100, 700 + (v * 2000) % 300)


def uv_packet_wall(variant):
    def f(u, v, half):              # both halves side by side, 3 px/mm
        return px(INNER, 12 + half * 400 + u * 3000, 8 + variant * 188 + 170 - v * 3000)
    return f


def uv_packet_cap(slot):
    def f(x, y):
        return px(INNER, 125 + slot * 240 + x * 3000, 478 - y * 3000)
    return f


# --- parts ----------------------------------------------------------------------------------
def shell(mesh, detail):
    segs = {0: 6, 1: 4, 2: 2, 3: 1}[detail]
    wall = {
        0: [(-7, 0), (-2, 1.6), (0, 6.5), (0, 113.2)],
        1: [(-6, 0), (0, 5), (0, 113.2)],
        2: [(-3, 0), (0, 3), (0, 113.2)],
        3: [(0, 0), (0, 113.2)],
    }[detail]
    rim = {
        0: [(0, 113.2), (2.1, 114.3), (2.6, 116.8), (2.1, 119.3), (0.9, 120), (-0.5, 119.5), (-1.6, 115.5)],
        1: [(0, 113.2), (2.6, 115), (2.4, 119.6), (0, 119.8), (-1.6, 115.5)],
        2: [(0, 113.2), (2.6, 115), (2.0, 120), (-1.6, 115.5)],
        3: [(0, 113.2), (2.0, 115.5), (-1.6, 115.5)],
    }[detail]

    def with_v(profile):
        out, v = [], 0.0
        for i, (o, z) in enumerate(profile):
            if i:
                v += math.dist((o, z), profile[i - 1])
            out.append((o * MM, z * MM, v * MM))
        return out

    wall, rim = with_v(wall), with_v(rim)
    lathe(mesh, wall, segs, uv_wall, BODY, "wall", sel=("camo",))
    lathe(mesh, rim, segs, uv_rim, BODY, "rim", sel=("camo",))
    cap(mesh, ring(HX, HY, CORNER, segs, wall[0][0])[0], 0, uv_bottom, BODY, "bottom", down=True, sel=("camo",))
    return segs


def lower(mesh, caliber):
    """Shorten the 120 mm tin to the height of the caliber. tp stays, so all share their textures."""
    dz = HEIGHT - PACKING[caliber]["height"] * MM
    for f in mesh.faces:
        f["p"] = [p - (0, 0, dz) if p[2] > HEIGHT / 2 else p for p in f["p"]]


def sealed_tin(detail=0, caliber="762x54"):
    m = Mesh()
    segs = shell(m, detail)
    cap(m, ring(HX, HY, CORNER, segs, PANEL_OFF)[0], PANEL_Z, uv_label, LABEL, "lid", sel=("label",))
    lower(m, caliber)
    return m


def pack_order(caliber):
    """The packets in the order they are taken: top layer first, then along the tin. pack_1 is the first."""
    return sorted(PACKING[caliber]["items"], key=lambda i: (-i[4], i[0], i[1]))


def pack_points(caliber):
    """Middle of the top of each packet, for the memory LOD."""
    if PACKING[caliber]["kind"] == 2:       # over those of the five cartridges that lie on top
        out = {}
        for n in range(0, len(ROUNDS), 5):
            top = max(r[1] for r in ROUNDS[n:n + 5])
            xs = [r[0] for r in ROUNDS[n:n + 5] if r[1] == top]
            out[f"pack_{n // 5 + 1}"] = (sum(xs) / len(xs) * MM, 0, FLOOR_Z + (top * 17.7 + 21.8) * MM)
        return out
    h = PACKING[caliber]["size"][2]
    return {f"pack_{n + 1}": (i[0] * MM, i[1] * MM, FLOOR_Z + (i[5] if len(i) > 5 else (i[4] + 1) * h) * MM)
            for n, i in enumerate(pack_order(caliber))}


def packets(mesh, detail, caliber):
    """Every packet is a selection of its own, pack_1 to pack_N, so that they can be taken one by one."""
    pack = PACKING[caliber]
    assert len(pack["items"]) * pack["rounds"] == pack["total"], caliber
    if pack["kind"] == 2:
        return loose(mesh, detail)
    rnd, h = random.Random(7), pack["size"][2]
    highest = max(i[4] for i in pack["items"])
    for n, (x, y, sx, sy, layer, *own) in enumerate(pack_order(caliber)):
        up = rnd.uniform(0, .6) * MM if layer == highest else 0
        packet(mesh, detail, ((x + rnd.uniform(-.3, .3)) * MM, (y + rnd.uniform(-.2, .2)) * MM, FLOOR_Z + layer * h * MM + up),
               rnd.uniform(-.014, .014) + math.pi * rnd.randint(0, 1), pack["kind"],
               [v * MM for v in (sx / 2, sy / 2, *(own or [h]))], f"pack_{n + 1}", look=rnd.randint(0, 1))


def cartridge(mesh, detail, x, z, way, sel, whole=False):
    """12.7x108 lying along Y. way: 1 or -1, where the bullet points. In the tin only the upper part is built."""
    prof = {0: [(0, 10.9), (84, 9.4), (92, 7), (106, 6.9), (126, 5.3), (147, .8)], 1: [(0, 10.9), (84, 9.4), (93, 7), (120, 6), (147, .8)],
            2: [(0, 10.9), (86, 9.2), (106, 6.9), (147, .8)], 3: [(0, 10.9), (88, 9), (147, .8)]}[detail]
    n = {0: 6, 1: 4, 2: 3, 3: 2}[detail]
    a0, a1 = (0, 360) if whole else (-25, 205)
    n = n * 2 if whole else n

    def at(s, r, k):
        a = math.radians(a0 + (a1 - a0) * k / n)
        return ((x + r * math.cos(a)) * MM, way * (s - ROUND / 2) * MM, (z + r * math.sin(a)) * MM), \
            uv_round(s, abs((2 * k / n) % 2 - 1) if whole else k / n), (s * MM, r * math.cos(a) * MM, r * math.sin(a) * MM)

    def add(q):
        q = q if way < 0 else q[::-1]
        mesh.add([i[0] for i in q], [i[1] for i in q], INNER, "round", tp=[i[2] for i in q], sel=sel)
    for (s0, r0), (s1, r1) in zip(prof, prof[1:]):
        for k in range(n):
            add([at(s0, r0, k), at(s0, r0, k + 1), at(s1, r1, k + 1), at(s1, r1, k)])
    for k in range(1, n - (1 if whole else 0)):         # base
        c = [at(0, 10.9, j) for j in (0, k + 1, k)]
        add([(p, uv_round(1 + i, .5), t_) for i, (p, _, t_) in enumerate(c)])


def loose(mesh, detail):
    """Five layers of 12.7 mm cartridges, head to tail, with cardboard between them. Taken five at a time."""
    rnd, side = random.Random(9), uv_packet_wall(1)
    for i, (x, layer, way) in enumerate(ROUNDS):
        sel = (f"pack_{i // 5 + 1}",)
        cartridge(mesh, detail, x + rnd.uniform(-.2, .2), FLOOR_Z / MM + 10.9 + layer * 17.7, way, sel)
        if i % 16 == 15 and layer:          # the sheet below goes with the last cartridge on it
            z = FLOOR_Z / MM + 10.9 + (layer - 1) * 17.7 + 11.2         # lies on the rims of the next layer
            line = [(-158, 58), (-147, 74), (147, 74), (158, 58)]       # x, half width: corners cut off
            for (x0, w0), (x1, w1) in zip(line, line[1:]):
                q = [(x0, -w0), (x1, -w1), (x1, w1), (x0, w0)]
                uv = [side(.005 + (a + 158) / 316 * .09, .003 + (b + 74) / 148 * .047, 0) for a, b in q]
                mesh.add([(a * MM, b * MM, z * MM) for a, b in q], uv, INNER, "sheet", sel=sel)


def packet(mesh, detail, pos, turn, kind, size=None, sel=None, bottom=False, look=0):
    """One packet. kind: see PACKING. look: which of the two painted tops it shows."""
    lx, ly, lz = PACKET
    hx, hy, h = (lx / 2, ly / 2, lz) if size is None else size
    r = 2.5 * MM if detail < 1 or bottom else 0.6 * MM
    prof = [(-1.5 * MM, 0), (0, 1.5 * MM), (0, h - 2 * MM), (-2 * MM, h)] if bottom else \
        [(0, 0), (0, h - 2 * MM), (-2 * MM, h)] if detail < 1 else [(0, 0), (0, h)]
    part = "packet%d" % kind
    local = Mesh()
    if detail >= 2 and not bottom:      # far away: a plain box
        top, side = uv_packet_cap(kind + 2 * look), uv_packet_wall(kind)
        q = [(-hx, -hy), (hx, -hy), (hx, hy), (-hx, hy)]
        local.add([(*p, h) for p in q], [top(math.copysign(lx / 2.1, p[0]), math.copysign(ly / 2.1, p[1])) for p in q], INNER, part)
        for i in range(4):
            a, b = q[i], q[(i + 1) % 4]
            local.add([(*a, 0), (*b, 0), (*b, h), (*a, h)],
                      [side(u, v, 0) for u, v in ((.04, 0), (.09, 0), (.09, lz), (.04, lz))], INNER, part)
        return place(mesh, local, turn, pos, sel, part)
    _, _, total = ring(hx, hy, r, 1)
    _, _, nominal_total = ring(lx / 2, ly / 2, 2.5 * MM, 1)
    uvw = uv_packet_wall(kind)
    lathe(local, [(o, z, min(z / h, 1) * lz) for o, z in prof], 1,
          lambda u, v, half: uvw(u * nominal_total / total, v, half), INNER, part, shape=(hx, hy, r))
    top, under = uv_packet_cap(kind + 2 * look), uv_packet_cap(kind + 2)
    cap(local, ring(hx, hy, r, 1, prof[-1][0])[0], h,
        lambda x, y: top(x * lx / 2 / hx, y * ly / 2 / hy), INNER, part)
    if bottom:
        cap(local, ring(hx, hy, r, 1, prof[0][0])[0], 0,
            lambda x, y: under(x * lx / 2 / hx, y * ly / 2 / hy), INNER, part, down=True)
    place(mesh, local, turn, pos, sel, part)


def place(mesh, local, turn, pos, sel, part):
    c, s = math.cos(turn), math.sin(turn)
    for f in local.faces:
        moved = [(c * p[0] - s * p[1] + pos[0], s * p[0] + c * p[1] + pos[1], p[2] + pos[2]) for p in f["p"]]
        mesh.add(moved, f["uv"], INNER, part, tp=f["p"], sel=("camo",) if sel is None else (sel,))


def open_tin(detail=0, caliber="762x54"):
    """The lid is cut on three sides. Modelled as it is transported: folded down and taped.
    The animations open the flap and hide the tape."""
    import closure
    m = Mesh()
    segs = shell(m, detail)
    nx = closure.FLAP_COLUMNS[detail]
    outer, u, total = ring(HX, HY, CORNER, segs, PANEL_OFF, lsub=nx)
    amp = .8 * MM if detail < 2 else 0
    cut = closure.outline(segs, nx, amp)
    n = len(outer)
    # the paint has chipped off along the cut
    edge = [tuple(o + (c - o) * (.45 + .25 * math.sin(i * 2.3)) for o, c in zip(outer[i], cut[i])) for i in range(n)]
    for i in range(n):
        j = (i + 1) % n
        u1 = total if j == 0 else u[j]
        half = 0 if (u[i] + u1) / 2 < total / 2 else 1
        z = PANEL_Z - .6 * MM
        uv = [uv_rim(a - half * total / 2, v * MM, half) for a, v in ((u[i], 12), (u1, 12), (u1, 14.5), (u[i], 14.5))]
        poly = [(*outer[i], PANEL_Z), (*outer[j], PANEL_Z), (*edge[j], z), (*edge[i], z)]
        bare = [(*edge[i], z), (*edge[j], z), (*cut[j], PANEL_Z - 1.2 * MM), (*cut[i], PANEL_Z - 1.2 * MM)]
        buv = [uv_bare(.01 + .012 * (i % 3) + a, .01 * (i % 14) + b) for a, b in ((0, 0), (.01, 0), (.01, .002), (0, .002))]
        for tri in ((0, 1, 2), (0, 2, 3)):
            m.add([poly[k] for k in tri], [uv[k] for k in tri], BODY, "lip", sel=("camo",))
            m.add([bare[k] for k in tri], [buv[k] for k in tri], BODY, "lip", sel=("camo",))
    lathe(m, [(-4.2 * MM, 2 * MM, 0), (-1.2 * MM, 6.8 * MM, 5.6 * MM), (-1.2 * MM, PANEL_Z - .3 * MM, 114 * MM)],
          segs, uv_inner_wall, INNER, "inside", inward=True, sel=("inner",))
    cap(m, ring(HX, HY, CORNER, segs, -4.2 * MM)[0], 2 * MM, uv_floor, INNER, "inside", sel=("inner",))
    closure.flap(m, detail, segs, nx, amp)
    lower(m, caliber)
    packets(m, detail, caliber)
    closure.tape(m, detail, PACKING[caliber]["height"])
    # the bone of the shadow block has to be in every LOD: a tiny face inside the bottom
    m.add([(0, 0, MM), (0, 2 * MM, MM), (2 * MM, 0, MM)], [uv_bottom(0, 0)] * 3, BODY, "bottom", sel=("camo", "shade"))
    return m


def single_packet(detail=0, caliber="762x54"):
    m = Mesh()
    lx, ly, lz = PACKING[caliber]["size"]
    if PACKING[caliber]["kind"] == 2:
        for i in range(5):
            cartridge(m, detail, 21.8 * (i - 2), 10.9, 1, ("camo",), whole=True)
        return m
    packet(m, detail, (0, 0, 0), 0, PACKING[caliber]["kind"], [v * MM for v in (lx / 2, ly / 2, lz)], bottom=True)
    return m


def prism(hx, hy, r, z0, z1, segs=1):
    """Closed convex block for the geometry and shadow LODs of the tins."""
    m = Mesh()
    pts, _, _ = ring(hx, hy, r, segs, mids=False)
    n = len(pts)
    for i in range(n):
        j = (i + 1) % n
        m.add([(*pts[i], z0), (*pts[j], z0), (*pts[j], z1), (*pts[i], z1)], [(0, 0)] * 4, "", "")
    for i in range(1, n - 1):
        m.add([(*pts[0], z1), (*pts[i], z1), (*pts[i + 1], z1)], [(0, 0)] * 3, "", "")
        m.add([(*pts[0], z0), (*pts[i + 1], z0), (*pts[i], z0)], [(0, 0)] * 3, "", "")
    return m


def tube(profile, segs=2):
    """Closed ring within the thickness of the tin's wall, for the shadow of an open tin.
    profile: (z, offset outside, offset inside) from the bottom to the top."""
    m = Mesh()
    a, b = ([[(*p, z) for p in ring(HX, HY, CORNER, segs, row[k], mids=False)[0]] for z, *row in profile] for k in (0, 1))
    n = len(a[0])
    for i in range(n):
        j = (i + 1) % n
        quads = [[a[-1][i], a[-1][j], b[-1][j], b[-1][i]], [a[0][j], a[0][i], b[0][i], b[0][j]]]
        for k in range(len(profile) - 1):
            quads += [[a[k][i], a[k][j], a[k + 1][j], a[k + 1][i]], [b[k][j], b[k][i], b[k + 1][i], b[k + 1][j]]]
        for quad in quads:
            m.add(quad, [(0, 0)] * 4, "", "")
    return m


def corner_normals(mesh, limit=45):
    """Smooth normals per face corner, split where faces meet at more than the limit."""
    fn = [face_normal(f["p"]) for f in mesh.faces]
    unit = [n / (np.linalg.norm(n) or 1) for n in fn]
    at = {}
    for fi, f in enumerate(mesh.faces):
        for p in f["p"]:
            at.setdefault(tuple(np.round(p, 6)), []).append(fi)
    c, out = math.cos(math.radians(limit)), []
    for fi, f in enumerate(mesh.faces):
        row = []
        for p in f["p"]:
            s = sum(fn[k] for k in at[tuple(np.round(p, 6))] if unit[k] @ unit[fi] > c)
            row.append(s / np.linalg.norm(s))
        out.append(row)
    return out

"""What closes an opened tin again: the lid as a flap, and tape. Units as in geometry.py."""
import math

import numpy as np

import geometry as g
from geometry import BODY, CORNER, HEIGHT, HX, HY, INNER, LABEL, LIP, MM, PANEL_OFF, PANEL_Z, TAPE

HINGE_X, HINGE_Z = HX + PANEL_OFF - LIP, PANEL_Z - 1.2 * MM
GAP = .7 * MM                       # cut between the lip and the flap
FLAP_COLUMNS = {0: 27, 1: 13, 2: 9, 3: 7}       # every LOD needs points in each section of the flap
# The lid rolls open in a curve: a chain of sections, each a bone that hangs on the one before.
SECTIONS = (0, 18, 40, 70, 110, 160, 215, 270)      # mm from the hinge where each one starts
SLOPES = (12, 35, 60, 72, 80, 92, 112, 135)         # their angle to the closed lid when open, in degrees
BENDS = [math.radians(b - a) for a, b in zip((0, *SLOPES), SLOPES)]
BONES = [f"flap_{i + 1}" for i in range(len(SECTIONS))]
TOP, THICK = 1.6 * MM, 1.0 * MM     # a lid that was bent open never sits quite flush again


def outline(segs, nx, amp, gap=0.0):
    """The ragged cut around the lid; straight along the hinge, which is one of the short sides."""
    pts, _, _ = g.ring(HX, HY, CORNER, segs, PANEL_OFF - LIP - gap, lsub=nx)
    hinge = HINGE_X - (.05 * MM if gap else 0)      # the flap has points of its own there: it can be hidden
    n, out = len(pts), []
    for x, y in pts:
        if abs(y) <= HY - CORNER + 1e-9 and x > 0:
            out.append((hinge, y))
        else:
            # a can opener bites its way along: small teeth, on a line that wanders a little
            bite = 1 - (amp * (1.5 if len(out) % 2 else -1.5) + .4 * amp * math.sin(x * 97 + y * 61)) / math.hypot(x, y)
            slip = amp * math.sin(x * 811 + y * 1370)
            out.append((x + slip, y * bite) if abs(y) > HY - CORNER / 2 else (x * bite, y * bite))
    (x0, y0), (x1, y1) = out[n - 1], out[1]     # middle of the other short side: on the line between its neighbours
    out[0] = (x0 + y0 / (y0 - y1) * (x1 - x0), 0.0)
    return out


def dents(x, y):
    """How far the lid is bent up, in metres. It was cut, torn open and pushed down again; the tape holds one spot."""
    s, y = (HINGE_X - x) / MM, y / MM       # s: distance from the hinge, 0 to 352
    edge = min(abs(y) / 73, 1)

    def fold(at, slant, width, height):     # a buckle across the lid
        return height * max(0, 1 - abs(s + slant * y - at) / width)
    up = fold(80, .30, 42, 5) + fold(178, -.45, 55, 7.5) + fold(262, .35, 38, 4.5)
    up += edge ** 2 * (1.8 + 1.8 * math.sin(s / 15 + (1.3 if y > 0 else 0)))
    up += max(0, s - 285) / 67 * max(0, abs(y) - 26) / 47 * (9 if y > 0 else 5)      # corners at the free end
    taped = min(max((s - 270) / 32, 0), 1) * min(max((46 - abs(y)) / 16, 0), 1)
    return up * (1 - taped) * min(max((s - 6) / 40, 0), 1) * MM


def flap(mesh, detail, segs, nx, amp, inset=0.0):
    """The cut lid, folded down. It turns around the short edge at +X. inset: a slightly smaller body for the shadow."""
    def z(x, y, under=False):
        t = min(max((HINGE_X - .05 * MM - x) / (12 * MM), 0), 1)
        skin = inset * .25 if not under else THICK - inset * .25
        return HINGE_Z + t * (PANEL_Z + TOP - HINGE_Z - skin) + (dents(x, y) if detail < 3 else 0)

    pts = outline(segs, nx, amp, GAP + inset)
    n = len(pts)
    low, high = pts[:n // 2 + 1], [pts[0]] + pts[:n // 2 - 1:-1]
    steps = {0: 7, 1: 3, 2: 2, 3: 1}[detail]

    def column(i):
        a, b = low[i], high[i]
        tooth = 1.7 * amp if i == 1 else 0          # the free end is cut as well
        return [(a[0] + (b[0] - a[0]) * r / steps + (tooth * (-1) ** r if 0 < r < steps else 0), a[1] + (b[1] - a[1]) * r / steps)
                for r in range(steps + 1)]

    for i in range(1, n // 2):
        c0, c1 = column(i), column(i + 1)
        for k in range(steps):
            quad = (c0[k], c1[k], c1[k + 1], c0[k + 1])
            for tri in ((0, 1, 2), (0, 2, 3)):
                p = [quad[j] for j in tri]
                mesh.add([(*q, z(*q)) for q in p], [g.uv_label(*q) for q in p], LABEL, "lid",
                         tp=[(*q, PANEL_Z) for q in p], sel=("label", "flap"))
                p = p[::-1]
                mesh.add([(*q, z(*q, True)) for q in p], [g.uv_flap(*q) for q in p], INNER, "under",
                         tp=[(*q, PANEL_Z) for q in p], sel=("inner", "flap"))
    rim = pts[1:] + column(1)[::-1][1:]
    for i, (a, b) in enumerate(zip(rim, rim[1:])):          # bare cut edge
        if min(a[0], b[0]) < HINGE_X - .06 * MM:
            u = .01 * (i % 14)
            uv = [g.uv_bare(*q) for q in ((u % .03, u), (u % .03 + .01, u), (u % .03 + .01, u + .001), (u % .03, u + .001))]
            top = 0 if inset or detail > 1 else .5 * MM     # meets the bare band below
            quad = [(*a, z(*a, True)), (*b, z(*b, True)), (*b, z(*b) + top), (*a, z(*a) + top)]
            for tri in ((0, 1, 2), (0, 2, 3)):
                mesh.add([quad[k] for k in tri], [uv[k] for k in tri], BODY, "lip", sel=("camo", "flap"))
    if inset or detail > 1:
        return
    def lift(q):
        return (*q, z(*q) + .5 * MM)

    # A thin band where the opener took the paint off. Its inner points lie on the lid's own triangles.
    inner = []
    for i, a in enumerate(rim):
        j = i + 1 if i + 1 <= n // 2 else n - i - 1     # column; the free end comes after both long sides
        if i >= n - 1:
            to = [column(2)[steps - (i - n + 2)]]
        elif j == 1:
            to = [column(2)[0 if i == 0 else -1], column(1)[1 if i == 0 else -2]]
        else:
            to = [column(j)[1 if i + 1 <= n // 2 else -2]]
        a = lift(a)
        way = [sum(lift(q)[k] - a[k] for q in to) for k in range(3)]
        w = (.5 + 1.3 * abs(math.sin(i * 2.1))) * MM / (math.hypot(way[0], way[1]) or 1)
        inner.append(tuple(a[k] + way[k] * w for k in range(3)))
    inner[-1] = inner[0]
    for i in range(len(rim) - 1):
        quad = (lift(rim[i]), lift(rim[i + 1]), inner[i + 1], inner[i])
        if max(q[0] for q in quad) > HINGE_X - 4 * MM:
            continue
        uv = [g.uv_bare(.012 * (i % 3) + a, .01 * (i % 14) + b) for a, b in ((0, 0), (.01, 0), (.01, .002), (0, .002))]
        for tri in ((0, 1, 2), (0, 2, 3)):
            mesh.add([quad[k] for k in tri], [uv[k] for k in tri], BODY, "lip", sel=("camo", "flap"))


def tape(mesh, detail, h):
    """One strip at the free end of the flap: from the end wall over the rim onto the lid."""
    half, off = HX / MM, .5
    path = [(half + .1 + off, h - 52), (half + .1 + off, h - 8), (half + 2.7 + off, h - 4.6), (half + 2.4 + off, h - .6),
            (half + .9, h + off), (half - 1.2, h - .3 + off), (half - 11, h - 1.9 + off), (half - 30, h - 1.9 + off), (half - 47, h - 1.9 + off)]
    if detail > 1:
        path = [path[i] for i in (0, 2, 4, 6, 8)]
    across = 6 if detail == 0 else 1
    run = [0.0]
    for a, b in zip(path, path[1:]):
        run.append(run[-1] + math.dist(a, b))

    def at(i, k):
        ragged = 1.6 * math.sin(k * 2.7 + i) if i in (0, len(path) - 1) and across > 1 else 0
        x, z = path[i]
        x, z = (x, z + ragged) if i == 0 else (x + ragged, z)
        y = 48 * (.5 - k / across) + .05 * (run[i] - run[-1] / 2)       # a little askew
        return (-x * MM, y * MM, z * MM), (run[i] / 256, (6 + k / across * 192) / 256)
    for i in range(len(path) - 1):
        for k in range(across):
            quad = [at(i, k), at(i, k + 1), at(i + 1, k + 1), at(i + 1, k)]
            mesh.add([q[0] for q in quad], [q[1] for q in quad], TAPE, "tape", sel=("camo_tape", "tape"))


def section(x):
    """The bone that moves a point of the flap. Points on a joint belong to the section before it."""
    s = (HINGE_X - x) / MM
    return max(i for i, start in enumerate(SECTIONS) if i == 0 or s > start)


def axes(dz):
    """The joints, seen from the side: x, z."""
    return [(HINGE_X - s * MM, (PANEL_Z + TOP - THICK / 2 if s > 12 else HINGE_Z) - dz) for s in SECTIONS]


def points(caliber):
    h = g.PACKING[caliber]["height"] * MM
    dz = HEIGHT - h
    out = {}
    for name, (x, z) in zip(BONES, axes(dz)):
        out.update({name: (x, 0, z), name + "_axis": (x, -.05, z), name + "_axis_end": (x, .05, z)})
    return {**out, "tape": (-HX, 0, h),
            "shade": (0, 0, h / 2)}         # only there because every LOD needs the first bones


def shadow(caliber):
    """Closed: a full block. Open: only the walls, so that the sun reaches the inside, and the flap."""
    h = g.PACKING[caliber]["height"] * MM
    out, lid = g.Mesh(), g.Mesh()
    flap(lid, 0, 6, FLAP_COLUMNS[0], .8 * MM, 1.2 * MM)
    g.lower(lid, caliber)
    x, y = g.LENGTH / 2 - 4 * MM, g.WIDTH / 2 - 4 * MM
    # the foot follows the rounded edge down below the floor, or a low sun shines through under the wall
    wall = g.tube([(1.8 * MM, -2.6 * MM, -3.6 * MM), (7 * MM, -.3 * MM, -1 * MM), (h - 7 * MM, -.3 * MM, -1 * MM)])
    for block, sel in ((wall, ()), (g.prism(x, y, CORNER, 4 * MM, h - 10 * MM), ("shade",)), (lid, ("flap",))):
        for f in block.faces:
            f["sel"], f["mat"] = sel, ""
        out.faces += block.faces
    return out


def pose(mesh, caliber, opened=0.0, hide=()):
    """The tin as the animations would show it, for previews."""
    joints = axes(HEIGHT - g.PACKING[caliber]["height"] * MM)
    out = g.Mesh()

    def bent(p):
        x, y, z = p
        for i in range(section(p[0]), -1, -1):      # from the tip back to the hinge, like the skeleton
            (ax, az), a = joints[i], BENDS[i] * opened
            c, s = math.cos(a), math.sin(a)
            x, z = ax + (x - ax) * c + (z - az) * s, az - (x - ax) * s + (z - az) * c
        return np.array((x, y, z))
    for f in mesh.faces:
        if set(hide) & set(f["sel"]):
            continue
        f = dict(f)
        if "flap" in f["sel"]:
            f["p"] = [bent(p) for p in f["p"]]
        out.faces.append(f)
    return out

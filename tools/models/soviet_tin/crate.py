"""Wooden crate for two tins, with a lid that opens. Sizes in mm, scaled when added.

Overall 488 x 353 x 151 for the 7.62x54R crate, as listed for 880 rounds.
"""
import math
import random

import geometry as g
from geometry import CRATE, MM, WOOD, Mesh

L, W = 414, 353                     # body without cleats and handles
BOARD, SKID, SHEET, BATTEN = 14, 12, 8, 15
CLEAT, HANDLE = 25, 12
FRONT_PX, LID_PX = 2.35, 1.85       # px per mm in the crate texture
GAP = 4                             # tins to lid
OPEN = 1.92                         # lid angle in radians


def heights(caliber):
    base = SKID + SHEET
    top = base + g.PACKING[caliber]["height"] + GAP
    return base, top


def uv_front(x, down):
    return g.px(CRATE, 512 + x * FRONT_PX, 8 + down * FRONT_PX)


def uv_lid(x, y):
    return g.px(CRATE, 512 + x * LID_PX, 660 - y * LID_PX)


class Builder:
    def __init__(self):
        self.mesh, self.rnd = Mesh(), random.Random(5)

    def face(self, pts, uv, mat, sel):
        if mat == WOOD:                 # only the lettering changes with the label
            sel = tuple("camo" if s == "camo_label" else s for s in sel)
        self.mesh.add([[c * MM for c in p] for p in pts], uv, mat, "crate", sel=sel)

    def extrude(self, profile, axis, a0, a1, grain, sel, special=None, steel=False, mat=WOOD):
        """Extrude a convex profile, given counter-clockwise in the other two axes, along an axis.
        special: function(normal axis, sign, points) -> None, "skip", "inside" or a list of UVs."""
        o = [(1, 2), (2, 0), (0, 1)][axis]

        def at(p, a):
            q = [0, 0, 0]
            q[axis], q[o[0]], q[o[1]] = a, p[0], p[1]
            return q
        faces = []
        n = len(profile)
        for i in range(n):
            p, q = profile[i], profile[(i + 1) % n]
            faces.append([at(p, a0), at(q, a0), at(q, a1), at(p, a1)])
        for a, pts in ((a1, profile), (a0, profile[::-1])):
            pts = [at(p, a) for p in pts]
            for i in range(1, len(pts) - 1, 2):
                faces.append([pts[0], *pts[i:i + 3]])
        for f in faces:
            nrm = g.face_normal([g.np.array(p, float) for p in f])
            k = int(abs(nrm).argmax())
            kind = special(k, 1 if nrm[k] > 0 else -1, f) if special else None
            if kind == "skip":
                continue
            if isinstance(kind, list):
                self.face(f, kind, CRATE, sel)
                continue
            u, v = [i for i in range(3) if i != k]
            if grain == v:
                u, v = v, u
            us, vs = [p[u] for p in f], [p[v] for p in f]
            u0, v0, du, dv = min(us), min(vs), max(us) - min(us), max(vs) - min(vs)
            if steel:
                x, y, s = self.rnd.uniform(0, max(0, 1000 - du * 2)), 964, min(2, 56 / max(dv, 1), 1020 / max(du, 1))
            elif k == grain:
                x, y, s = self.rnd.uniform(0, max(0, 1000 - du * 2)), 899, min(2, 58 / max(dv, 1), 1000 / max(du, 1))
            elif kind == "inside" or dv > 270 or du > 500:
                x, y, s = self.rnd.uniform(2, max(3, 1020 - du)), 563, min(1, 328 / dv)
            else:
                x, y, s = self.rnd.uniform(2, max(3, 1020 - du * 2)), self.rnd.uniform(2, max(3, 555 - dv * 2)), 2
            self.face(f, [g.px(WOOD, x + (p[u] - u0) * s, y + (p[v] - v0) * s) for p in f], mat, sel)

    def box(self, x, y, z, grain, sel, **kw):
        self.extrude([(y[0], z[0]), (y[1], z[0]), (y[1], z[1]), (y[0], z[1])], 0, x[0], x[1], grain, sel, **kw)


def crate(detail=0, caliber="762x54", tins=True):
    b = Builder()
    base, top = heights(caliber)
    hl, hw = L / 2, W / 2
    wood_, lid = ("camo",), ("camo", "lid")
    fine = detail < 2

    # long sides carry the label
    for s in (-1, 1):
        def outer(k, sign, f, s=s):
            if k == 1 and sign == s:
                return [uv_front(-s * p[0], top - p[2]) for p in f]
            return "inside" if k == 1 else "skip" if k == 2 and sign < 0 else None
        y = sorted((s * hw, s * (hw - BOARD)))
        b.box((-hl, hl), y, (base, top), 0, ("camo_label",), special=outer)
        x = sorted((s * hl, s * (hl - BOARD)))
        b.box(x, (-hw + BOARD, hw - BOARD), (base, top), 1, wood_,
              special=lambda k, sign, f, s=s: "skip" if k == 1 or (k == 2 and sign < 0) else "inside" if k == 0 and sign != s else None)
    b.box((-hl, hl), (-hw, hw), (SKID, base), 0, wood_, special=lambda k, sign, f: "inside" if k == 2 else None)

    c = 9 if fine else 0            # sawn-off corners

    def bar(half, z0, z1, down=False):
        if not c:
            return [(-half, z0), (half, z0), (half, z1), (-half, z1)]
        if down:
            return [(-half + c, z0), (half - c, z0), (half, z0 + c * .6), (half, z1), (-half, z1), (-half, z0 + c * .6)]
        return [(-half, z0), (half, z0), (half, z1 - c * .6), (half - c, z1), (-half + c, z1), (-half, z1 - c * .6)]
    if detail < 3:
        for x in (-88, 88):
            b.extrude(bar(hw - 2, 0, SKID, True), 0, x - 20, x + 20, 1, wood_)
    # cleats and handles on the short sides
    for s in (-1, 1):
        x0, x1, z0 = hl, hl + CLEAT, SKID
        z1 = top + SHEET + 5 if s > 0 else top - 1      # lower at the hinges, so that the lid can swing
        prof = [(x0, z0), (x1 - c, z0), (x1, z0 + c * 1.4), (x1, z1 - c * 1.4), (x1 - c, z1), (x0, z1)] if c else \
            [(x0, z0), (x1, z0), (x1, z1), (x0, z1)]
        if s < 0:
            prof = [(-x, z) for x, z in prof][::-1]
        prof = [(z, x) for x, z in prof][::-1]                  # the extrusion along Y wants (z, x)
        for y in (-hw, hw - 45):
            b.extrude(prof, 1, y, y + 45, 2, wood_)
        mid = (base + top) / 2 - 6
        x = sorted((s * (hl + CLEAT), s * (hl + CLEAT + HANDLE)))
        b.box(x, (-hw + 2, hw - 2), (mid - 23, mid + 23), 1, wood_)

    # lid
    def lid_face(k, sign, f):
        if k == 2:
            return [uv_lid(p[0], p[1]) for p in f] if sign > 0 else "inside"
    b.box((-hl, hl), (-hw, hw), (top, top + SHEET), 0, ("camo_label", "lid"), special=lid_face)
    for x in (-131, 131):
        b.extrude(bar(hw - 1, top + SHEET, top + SHEET + BATTEN), 0, x - 20.5, x + 20.5, 1, lid)
    z = top + SHEET
    if fine:
        for y in (-95, 95):                                     # hinges
            b.box((-hl - 1.5, -hl + 32), (y - 12, y + 12), (z, z + 1.6), 0, lid, steel=True)
        b.box((hl - 34, hl + 1.5), (-15, 15), (z, z + 1.6), 0, lid, steel=True)         # clasp

    # steel strap around the middle
    if detail < 3:
        s = 1.2
        strap = ("strap",)
        b.box((-11, 11), (-hw - s, -hw), (SKID - s, z + s), 2, strap, steel=True)
        b.box((-11, 11), (hw, hw + s), (SKID - s, z + s), 2, strap, steel=True)
        b.box((-11, 11), (-hw, hw), (z, z + s), 1, strap, steel=True)
        b.box((-11, 11), (-hw, hw), (SKID - s, SKID), 1, strap, steel=True)
        if fine:
            b.box((-12.5, 12.5), (-30, 22), (z + s, z + s + 1.4), 1, strap, steel=True)

    if tins:
        for i, y in enumerate((-81, 81)):
            tin = g.sealed_tin(min(detail + 1, 3), caliber)
            for f in tin.faces:
                if f["part"] == "bottom":
                    continue
                p = [q + (0, y * MM, base * MM + .5 * MM) for q in f["p"]]
                sel = ("tin_label",) if f["mat"] == g.LABEL else ("tin",)
                b.mesh.add(p, f["uv"], f["mat"], "tin", tp=f["tp"], sel=(*sel, f"tin_{i + 1}"))
    return b.mesh


def blocks(caliber):
    """Convex blocks for the geometry LODs: floor, four walls, lid."""
    base, top = heights(caliber)
    hl, hw, out = L / 2, W / 2, Builder()
    spec = [((-hl, hl), (-hw, hw), (0, base), ()),
            ((-hl, hl), (-hw, -hw + BOARD), (base, top), ()), ((-hl, hl), (hw - BOARD, hw), (base, top), ()),
            ((-hl - CLEAT - HANDLE, -hl + BOARD), (-hw + BOARD, hw - BOARD), (base, top), ()),
            ((hl - BOARD, hl + CLEAT + HANDLE), (-hw + BOARD, hw - BOARD), (base, top), ()),
            ((-hl, hl), (-hw, hw), (top, top + SHEET + BATTEN), ("lid",))]
    for i, (x, y, z, sel) in enumerate(spec):
        out.box(x, y, z, 0, (f"Component{i + 1:02d}", *sel), mat="")
    return out.mesh


def shadow(caliber):
    """Floor, four walls and the lid as closed blocks inside the boards, so that the sun reaches the inside."""
    base, top = heights(caliber)
    out = Builder()
    x, y, t, floor = L / 2 - 3, W / 2 - 3, BOARD - 6, base - 3
    spec = [((-x, x), (-y, y), (3, floor)), ((-x, x), (-y, t - y), (floor, top - 3)), ((-x, x), (y - t, y), (floor, top - 3)),
            ((-x, t - x), (t - y, y - t), (floor, top - 3)), ((x - t, x), (t - y, y - t), (floor, top - 3))]
    for i, block in enumerate(spec):
        out.box(*block, 0, (f"Component{i + 1:02d}",), mat="")
    out.box((-L / 2 + 3, L / 2 - 3), (-W / 2 + 3, W / 2 - 3), (top + 1, top + SHEET - 2), 0, ("lid",), mat="")
    return out.mesh


def points(caliber):
    base, top = heights(caliber)
    p = {
        "lid_axis": (-L / 2, 50, top), "lid_axis_end": (-L / 2, -50, top),
        "lid": (L / 2, 0, top + SHEET), "tin_1": (0, -81, top - GAP), "tin_2": (0, 81, top - GAP), "strap": (0, -W / 2, top),
        "action": (0, 0, top + SHEET),
        "handle_1": (-L / 2 - CLEAT, 0, (base + top) / 2), "handle_2": (L / 2 + CLEAT, 0, (base + top) / 2),
    }
    return {k: tuple(c * MM for c in v) for k, v in p.items()}


def pose(mesh, caliber, lid=0.0, hide=()):
    """The crate as the animations would show it, for previews."""
    _, top = heights(caliber)
    out, c, s = Mesh(), math.cos(lid), math.sin(lid)
    for f in mesh.faces:
        if set(hide) & set(f["sel"]):
            continue
        f = dict(f)
        if "lid" in f["sel"]:
            q = []
            for x, y, z in f["p"]:
                dx, dz = x + L / 2 * MM, z - top * MM
                q.append(g.np.array((dx * c - dz * s - L / 2 * MM, y, dx * s + dz * c + top * MM)))
            f["p"] = q
        out.faces.append(f)
    return out

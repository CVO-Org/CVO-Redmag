"""Wirebound plywood box for two M2A1 or four M19A1 cans, held together by four steel wires that are also the hinges.

368 x 324 x 212 mm for two M2A1, the handbook has 14.53 x 12.75 x 8 and 14.5 x 12.75 x 8 3/8 inches.
X runs across the cans, their latches look at -Y. There the front folds down, the lid is hinged at +Y.
Floor, lid, front and back each carry a batten at both ends. Closed, these make the frames around the recessed ends.
"""
import can as n
import geometry as g
from can import MM
from crate import Builder
from geometry import CRATE, WOOD

PLY, FRAME, DEPTH, UPRIGHT = 6.5, 24, 21, 36        # plywood; battens: width and depth of the frame, width of the inner ones
OPEN, FRONT = 1.95, 1.571                           # angles in radians
PX = 1.8                                            # px per mm in the texture, see also paint.py
# upper left corner of each picture in the texture
SHEET = {"front": (4, 4), "lid": (4, 404), "back": (812, 4), "end": (812, 404), "plain": (1384, 404), "edge": (812, 790)}
PLAIN, EDGE = (650, 610), (556, 14)                 # size of the unprinted plywood and of the cut edge, in px


def size(caliber):
    p = n.PACKING[caliber]
    lx, ly, lz = n.CANS[p["can"]]["size"]
    return p["crate"] * ly + 63, lx + 25.5, lz + 21.5


def heights(caliber):
    return PLY, size(caliber)[2] - PLY              # upper side of the floor, underside of the lid


def spots(caliber):
    """Where the cans stand."""
    p = n.PACKING[caliber]
    w = n.CANS[p["can"]]["size"][1] + 1.5
    return [w * (i - (p["crate"] - 1) / 2) for i in range(p["crate"])]


def uv(sheet, right, down):
    x, y = SHEET[sheet]
    return g.px(CRATE, x + right * PX, y + down * PX)


def ply(b, x, y, z, sel, outside=None):
    """A sheet of plywood. outside: (axis, sign, function from a point to its place in the printed picture)."""
    thin = min(range(3), key=lambda k: (x, y, z)[k][1] - (x, y, z)[k][0])

    def paint(k, sign, f):
        if k == thin:
            if outside and sign == outside[1]:
                return [outside[2](p) for p in f]
            u, v, (w, h), at = *[i for i in range(3) if i != k], PLAIN, SHEET["plain"]
        else:                                       # cut edge: the layers run along it
            u, v, (w, h), at = 3 - k - thin, thin, EDGE, SHEET["edge"]
        us, vs = [p[u] for p in f], [p[v] for p in f]
        s, t = min(PX, w / (max(us) - min(us))), min(PX, h / (max(vs) - min(vs)))
        return [g.px(CRATE, at[0] + (p[u] - min(us)) * s, at[1] + (p[v] - min(vs)) * t) for p in f]
    b.box(x, y, z, 0, ("camo_label", *sel), special=paint)


def wire(b, line, sel, r=1.4, sides=5):
    """A bent steel wire, with the steel of the wood texture."""
    part = g.Mesh()
    n.tube(part, line, r, sides, sel)
    for f in part.faces:
        q = [p / MM for p in f["p"]]
        k = max(range(3), key=lambda i: max(p[i] for p in q) - min(p[i] for p in q))
        lo = min(p[k] for p in q)
        b.face(q, [g.px(WOOD, 60 + (p[k] - lo) * 2, 970 + 40 * (i // 2 % 2)) for i, p in enumerate(q)], WOOD, sel)


def crate(caliber, detail=0, cans=True):
    b = Builder()
    L, W, H = size(caliber)
    base, top = heights(caliber)
    hl, hw = L / 2, W / 2
    fine = detail < 2

    ply(b, (-hl, hl), (-hw, hw), (0, base), ())
    ply(b, (-hl, hl), (-hw, hw), (top, H), ("lid",), (2, 1, lambda p: uv("lid", p[0] + hl, hw - p[1])))
    ply(b, (-hl, hl), (-hw, -hw + PLY), (base, top), ("front",), (1, -1, lambda p: uv("front", p[0] + hl, top - p[2])))
    ply(b, (-hl, hl), (hw - PLY, hw), (base, top), (), (1, 1, lambda p: uv("back", hl - p[0], top - p[2])))
    iw = hw - PLY                                   # inside of front and back
    for s in (-1, 1):
        x = sorted((s * (hl - DEPTH), s * (hl - DEPTH - PLY)))
        ply(b, x, (-iw, iw), (base, top), (), (0, s, lambda p, s=s: uv("end", s * p[1] + iw, top - p[2])))
        x = sorted((s * hl, s * (hl - DEPTH)))
        if detail > 2:                              # far away: one block, the recess doesn't show
            continue
        m = FRAME                                   # mitred frame, one side on each sheet
        for prof, grain, sel in (
                ([(-iw, base), (iw, base), (iw - m, base + m), (-iw + m, base + m)], 1, ()),
                ([(-iw + m, top - m), (iw - m, top - m), (iw, top), (-iw, top)], 1, ("lid",)),
                ([(-iw, base), (-iw + m, base + m), (-iw + m, top - m), (-iw, top)], 2, ("front",)),
                ([(iw - m, base + m), (iw, base), (iw, top), (iw - m, top - m)], 2, ())):
            b.extrude(prof, 0, *x, grain, ("camo", *sel))
        if fine:                                    # uprights on the end itself, a little lower than the frame
            x = sorted((s * (hl - 4), s * (hl - DEPTH)))
            for t in (-1, 1):
                y = sorted((t * (iw - m - .5), t * (iw - m - UPRIGHT)))
                b.box(x, y, (base + m + .5, top - m - .5), 2, ("camo",))

    # wires: one piece on each sheet, stapled, and twisted together at the upper front edge
    if detail < 3:
        r, d = 1.4, 1.2
        for x in (-hl + 8, -hl / 3, hl / 3, hl - 8):
            for sel, y, z in (((), (-hw, hw), None), (("lid",), (-hw - d, hw + d), H + d), (("lid",), hw + d, (top, H + d)), (("front",), -hw - d, (1, top - 14)), ((), hw + d, (0, top))):
                if z is None:                       # under the floor nobody sees it
                    continue
                line = [(x, y[0], z), (x, y[1], z)] if isinstance(y, tuple) else [(x, y, z[0]), (x, y, z[1])]
                if fine:
                    wire(b, line, ("camo", *sel), r)
                else:
                    a, c = line
                    b.box((x - r, x + r), sorted((a[1], c[1])) if a[1] != c[1] else (a[1] - d, a[1] + d), sorted((a[2], c[2])) if a[2] != c[2] else (a[2] - d, a[2] + d),
                          1 if a[1] != c[1] else 2, ("camo", *sel), steel=True)
            if fine:
                y, sel = -hw - d, ("camo", "wire")
                wire(b, [(x, y, top - 16), (x - 5, y - 2.5, top - 30), (x - 4, y - 3.5, top - 40), (x + 4, y - 3.5, top - 40), (x + 5, y - 2.5, top - 30), (x, y - 1.5, top - 12)], sel)
                wire(b, [(x, y, H + d), (x + 1, y - 2, H - 6), (x - 1, y - 2.5, top - 14), (x - 7, y - 3, top - 17), (x - 12, y - 2, top - 8), (x - 14, y, H + d + .5), (x - 11, -hw + 26, H + d + .8)], sel)
        if detail < 1:
            for x in (-hl + 8, -hl / 3, hl / 3, hl - 8):
                for i in range(6):                  # staples
                    y = -hw + W * (i + .7) / 6.4
                    b.box((x - 4, x + 4), (y - .7, y + .7), (H, H + 2 * d + .9), 0, ("camo", "lid"), steel=True)
                for i in range(4):
                    z = 18 + (top - 60) * i / 3
                    b.box((x - 4, x + 4), (-hw - 2 * d - .9, -hw), (z - .7, z + .7), 0, ("camo", "front"), steel=True)
                    b.box((x - 4, x + 4), (hw, hw + 2 * d + .9), (z - .7, z + .7), 0, ("camo",), steel=True)

    if cans:
        one = n.closed(n.PACKING[caliber]["can"], min(detail + 1, 3))
        for i, x in enumerate(spots(caliber)):
            for f in one.faces:                     # a quarter turn, the latch looks at the front
                if f["part"] != "bottom":
                    b.mesh.add([(q[1] + x * MM, -q[0], q[2] + (base + .5) * MM) for q in f["p"]], f["uv"], f["mat"], "can", tp=f["tp"], sel=(*f["sel"], f"can_{i + 1}"))
    return b.mesh


def blocks(caliber):
    """Convex blocks for the geometry LODs: floor, four walls, lid."""
    L, W, H = size(caliber)
    base, top = heights(caliber)
    hl, hw, t, out = L / 2, W / 2, DEPTH + PLY, g.Mesh()
    for i, (x, y, z, sel) in enumerate((
            ((-hl, hl), (-hw, hw), (0, base), ()), ((-hl, hl), (-hw, -hw + PLY), (base, top), ("front",)), ((-hl, hl), (hw - PLY, hw), (base, top), ()),
            ((-hl, -hl + t), (-hw + PLY, hw - PLY), (base, top), ()), ((hl - t, hl), (-hw + PLY, hw - PLY), (base, top), ()),
            ((-hl, hl), (-hw, hw), (top, H), ("lid",)))):
        out.faces += n.block(x, y, z, (f"Component{i + 1:02d}", *sel)).faces
    return out


def shadow(caliber):
    """A little smaller than the sheets. The ends are as thin as their plywood, so that the recess stays lit."""
    L, W, H = size(caliber)
    base, top = heights(caliber)
    hl, hw, e, t, out = L / 2 - 2, W / 2, 1.2, DEPTH + 1.2, g.Mesh()
    for i, (x, y, z, sel) in enumerate((
            ((-hl, hl), (-hw + e, hw - e), (e, base - e), ()), ((-hl, hl), (-hw + e, -hw + PLY - e), (base + 1, top - 1), ("front",)),
            ((-hl, hl), (hw - PLY + e, hw - e), (base + 1, top - 1), ()),
            ((-L / 2 + t, -L / 2 + t + PLY - 2 * e), (-hw + PLY, hw - PLY), (base, top - 1), ()),
            ((L / 2 - t - PLY + 2 * e, L / 2 - t), (-hw + PLY, hw - PLY), (base, top - 1), ()),
            ((-hl, hl), (-hw + e, hw - e), (top + e, H - e), ("lid",)))):
        out.faces += n.block(x, y, z, (f"Component{i + 1:02d}", *sel)).faces
    return out


def turns(caliber):
    """Moving parts as in can.turns."""
    W, (_, top) = size(caliber)[1], heights(caliber)
    return {"lid": ((50, W / 2, top), (-50, W / 2, top), OPEN), "front": ((-50, -W / 2 - 3, 0), (50, -W / 2 - 3, 0), FRONT)}


def points(caliber):
    L, W, H = size(caliber)
    top = heights(caliber)[1]
    p = {"action": (0, 0, H), "lid": (0, -W / 2, top), "front": (0, -W / 2, H / 2), "wire": (0, -W / 2, top),
         "handle_1": (-L / 2, 0, H / 2), "handle_2": (L / 2, 0, H / 2)}
    for b, (a, e, _) in turns(caliber).items():
        p[b + "_axis"], p[b + "_axis_end"] = a, e
    p.update({f"can_{i + 1}": (x, 0, top - 4) for i, x in enumerate(spots(caliber))})
    return {k: tuple(c * MM for c in v) for k, v in p.items()}


def opened(mesh, caliber, lid=1.0, front=1.0, hide=("wire",)):
    t = turns(caliber)
    return n.pose(mesh, [(("lid",), *t["lid"][:2], OPEN * lid), (("front",), *t["front"][:2], FRONT * front)], hide)

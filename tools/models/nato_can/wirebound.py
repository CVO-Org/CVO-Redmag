"""Wire-bound box for two M2A1 or four M19A1 cans. Thin boards, held together by steel wires that are also the hinge.

368 x 325 x 213 mm for two M2A1, the handbook has 14.53 x 12.75 x 8 and 14.5 x 12.75 x 8 3/8 inches.
"""
import can as n
import geometry as g
from can import MM
from crate import Builder
from geometry import CRATE

FLOOR, BOARD, LID, BATTEN, CLEAT = 8, 5, 5, 6.5, 19
FRONT_PX, LID_PX = 1.9, 1.5         # px per mm in the texture
OPEN = 1.95


def size(caliber):
    p = n.PACKING[caliber]
    lx, ly, lz = n.CANS[p["can"]]["size"]
    return lx + 62, p["crate"] * ly + 15, lz + 22.5


def heights(caliber):
    h = size(caliber)[2]
    return FLOOR, h - BATTEN - LID          # floor, underside of the lid


def spots(caliber):
    """Where the cans stand."""
    p = n.PACKING[caliber]
    w = n.CANS[p["can"]]["size"][1] + 1
    return [w * (i - (p["crate"] - 1) / 2) for i in range(p["crate"])]


def uv_front(x, down):
    return g.px(CRATE, 512 + x * FRONT_PX, 4 + down * FRONT_PX)


def uv_lid(x, y):
    return g.px(CRATE, 512 + x * LID_PX, 716 - y * LID_PX)


def crate(caliber, detail=0, cans=True):
    b = Builder()
    L, W, H = size(caliber)
    base, top = heights(caliber)
    hl, hw = L / 2, W / 2
    wood, fine = ("camo",), detail < 2
    face = ("camo_label",)

    # long sides: three thin boards with gaps
    edges = [0, top * .335, top * .67, top] if detail < 3 else [0, top]
    for s in (-1, 1):
        def outer(k, sign, f, s=s):
            if k == 1:
                return [uv_front(-s * p[0], top - p[2]) for p in f] if sign == s else "inside"
        y = sorted((s * hw, s * (hw - BOARD)))
        for i in range(len(edges) - 1):
            b.box((-hl, hl), y, (edges[i] + (1.5 if i else 0), edges[i + 1] - (1.5 if i < len(edges) - 2 else 0)), 0, face, special=outer)
        # short sides, set in a little, behind them the frame of battens
        x = sorted((s * (hl - 4), s * (hl - 4 - BOARD)))
        for i in range(len(edges) - 1):
            b.box(x, (-hw + BOARD, hw - BOARD), (edges[i] + (1.5 if i else 0), edges[i + 1] - (1.5 if i < len(edges) - 2 else 0)), 1, wood,
                  special=lambda k, sign, f, s=s: "inside" if k == 0 and sign != s else None)
        if fine:
            x = sorted((s * (hl - 4 - BOARD), s * (hl - 4 - BOARD - CLEAT)))
            for y in ((-hw + BOARD, -hw + BOARD + CLEAT), (hw - BOARD - CLEAT, hw - BOARD)):
                b.box(x, y, (base, top - 1), 2, wood)
            b.box(x, (-hw + BOARD + CLEAT, hw - BOARD - CLEAT), (base, base + CLEAT), 1, wood)
            b.box(x, (-hw + BOARD + CLEAT, hw - BOARD - CLEAT), (top - 1 - CLEAT, top - 1), 1, wood)
    b.box((-hl + 9, hl - 9), (-hw + BOARD, hw - BOARD), (1, base), 0, wood, special=lambda k, sign, f: "inside" if k == 2 else None)

    # lid: boards, two battens across
    def lid_face(k, sign, f):
        if k == 2:
            return [uv_lid(p[0], p[1]) for p in f] if sign > 0 else "inside"
    rows = [-hw, -hw / 2, 0, hw / 2, hw] if detail < 3 else [-hw, hw]
    for i in range(len(rows) - 1):
        b.box((-hl, hl), (rows[i] + (1.2 if i else 0), rows[i + 1] - (1.2 if i < len(rows) - 2 else 0)), (top, top + LID), 0, ("camo_label", "lid"), special=lid_face)
    if detail < 3:
        for x in (-hl + 13, hl - 13):
            b.box((x - 11, x + 11), (-hw + 1, hw - 1), (top + LID, top + LID + BATTEN), 1, ("camo", "lid"))

    # wires: around the body, over the lid, twisted together at the front
    if detail < 3:
        r = 1.8
        for x in (-hl + 13, -hl / 3, hl / 3, hl - 13):
            up = top + LID + (BATTEN if abs(x) > hl - 20 else 0)
            for s in (-1, 1):
                b.box((x - .9, x + .9), sorted((s * hw, s * (hw + r))), (0, top), 2, wood, steel=True)
            b.box((x - .9, x + .9), (-hw - r, hw + r), (up, up + r), 1, ("camo", "lid"), steel=True)
            b.box((x - .9, x + .9), (-hw - r, -hw), (top, up), 2, ("camo", "lid"), steel=True)
            b.box((x - .9, x + .9), (hw, hw + r), (top, up), 2, ("camo", "lid"), steel=True)
            if fine:
                b.box((x - 1.9, x + 1.9), (-hw - r - 3.4, -hw - r), (top - 20, top + 4), 2, ("camo", "wire"), steel=True)
                b.box((x - 4, x + 4), (-hw - r - 2.4, -hw - r), (top - 24, top - 20), 2, ("camo", "wire"), steel=True)

    if cans:
        kind = n.PACKING[caliber]["can"]
        one = n.closed(kind, min(detail + 1, 3))
        for i, y in enumerate(spots(caliber)):
            for f in one.faces:
                if f["part"] != "bottom":
                    b.mesh.add([q + (0, y * MM, (base + .5) * MM) for q in f["p"]], f["uv"], f["mat"], "can", tp=f["tp"], sel=(*f["sel"], f"can_{i + 1}"))
    return b.mesh


def blocks(caliber):
    """Convex blocks for the geometry LODs: floor, four walls, lid."""
    L, W, H = size(caliber)
    base, top = heights(caliber)
    hl, hw, out = L / 2, W / 2, g.Mesh()
    for i, (x, y, z, sel) in enumerate((
            ((-hl, hl), (-hw, hw), (0, base), ()), ((-hl, hl), (-hw, -hw + BOARD), (base, top), ()), ((-hl, hl), (hw - BOARD, hw), (base, top), ()),
            ((-hl, -hl + 28), (-hw + BOARD, hw - BOARD), (base, top), ()), ((hl - 28, hl), (-hw + BOARD, hw - BOARD), (base, top), ()),
            ((-hl, hl), (-hw, hw), (top, H), ("lid",)))):
        out.faces += n.block(x, y, z, (f"Component{i + 1:02d}", *sel)).faces
    return out


def shadow(caliber):
    L, W, _ = size(caliber)
    _, top = heights(caliber)
    return n.walls(L / 2 - 5, W / 2 - 1.5, 2.5, top - 2, 6, (top + 1, top + LID - 1))


def axis(caliber):
    W, (_, top) = size(caliber)[1], heights(caliber)
    return (50, W / 2, top), (-50, W / 2, top)


def points(caliber):
    L, W, H = size(caliber)
    base, top = heights(caliber)
    a, e = axis(caliber)
    p = {"action": (0, 0, H), "lid": (0, -W / 2, top), "lid_axis": a, "lid_axis_end": e, "wire": (0, -W / 2, top),
         "handle_1": (-L / 2, 0, H / 2), "handle_2": (L / 2, 0, H / 2)}
    p.update({f"can_{i + 1}": (0, y, top - 4) for i, y in enumerate(spots(caliber))})
    return {k: tuple(c * MM for c in v) for k, v in p.items()}


def opened(mesh, caliber, lid=1.0, hide=("wire",)):
    return n.pose(mesh, [(("lid",), *axis(caliber), OPEN * lid)], hide)

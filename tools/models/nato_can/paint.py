"""Procedural textures of the NATO ammo cans. Uses the noise and helpers of ../soviet_tin/textures.py.

The lettering is an own stroke font; no photo is used as a source. Lot numbers are made up.
"""
import can as n
import numpy as np
import textures as t
import wirebound as w
from geometry import CRATE, MM, TEX_SIZE
from textures import fbm, mix, smooth

OLIVE = np.array([.282, .300, .200]), np.array([.238, .256, .168])
YELLOW, BLACK, WHITE = np.array([.80, .62, .13]), np.array([.07, .068, .06]), np.array([.80, .79, .72])

# --- plain block letters: the digits are those of the stencil without the bridges
_L = {
    "A": (3, [[(0, 0), (1.5, 6), (3, 0)], [(.5, 2), (2.5, 2)]]),
    "B": (3, [[(0, 0), (0, 6), (2, 6), (3, 5), (3, 4), (2, 3.1), (0, 3.1)], [(2, 3.1), (3, 2.2), (3, 1), (2, 0), (0, 0)]]),
    "C": (3, [[(3, 5), (2, 6), (1, 6), (0, 5), (0, 1), (1, 0), (2, 0), (3, 1)]]),
    "D": (3, [[(0, 0), (0, 6), (2, 6), (3, 5), (3, 1), (2, 0), (0, 0)]]),
    "E": (2.7, [[(2.7, 6), (0, 6), (0, 0), (2.7, 0)], [(0, 3.1), (2.3, 3.1)]]),
    "F": (2.7, [[(2.7, 6), (0, 6), (0, 0)], [(0, 3.1), (2.3, 3.1)]]),
    "G": (3, [[(3, 5), (2, 6), (1, 6), (0, 5), (0, 1), (1, 0), (2, 0), (3, 1), (3, 2.8), (1.7, 2.8)]]),
    "H": (3, [[(0, 0), (0, 6)], [(3, 0), (3, 6)], [(0, 3), (3, 3)]]),
    "I": (.6, [[(.3, 0), (.3, 6)]]),
    "K": (3, [[(0, 0), (0, 6)], [(3, 6), (0, 2.6)], [(1, 3.7), (3, 0)]]),
    "L": (2.6, [[(0, 6), (0, 0), (2.6, 0)]]),
    "M": (3.6, [[(0, 0), (0, 6), (1.8, 2.4), (3.6, 6), (3.6, 0)]]),
    "N": (3, [[(0, 0), (0, 6), (3, 0), (3, 6)]]),
    "O": (3, [[(0, 1), (0, 5), (1, 6), (2, 6), (3, 5), (3, 1), (2, 0), (1, 0), (0, 1)]]),
    "P": (3, [[(0, 0), (0, 6), (2, 6), (3, 5), (3, 3.7), (2, 2.8), (0, 2.8)]]),
    "R": (3, [[(0, 0), (0, 6), (2, 6), (3, 5), (3, 3.7), (2, 2.8), (0, 2.8)], [(1.7, 2.8), (3, 0)]]),
    "S": (3, [[(3, 5), (2, 6), (1, 6), (0, 5), (0, 4), (1, 3.2), (2, 2.8), (3, 2), (3, 1), (2, 0), (1, 0), (0, 1)]]),
    "T": (3, [[(0, 6), (3, 6)], [(1.5, 6), (1.5, 0)]]),
    "U": (3, [[(0, 6), (0, 1), (1, 0), (2, 0), (3, 1), (3, 6)]]),
    "V": (3, [[(0, 6), (1.5, 0), (3, 6)]]),
    "W": (4, [[(0, 6), (1, 0), (2, 4), (3, 0), (4, 6)]]),
    "X": (3, [[(0, 0), (3, 6)], [(0, 6), (3, 0)]]),
    "Y": (3, [[(0, 6), (1.5, 3), (3, 6)], [(1.5, 3), (1.5, 0)]]),
    "/": (2, [[(0, 0), (2, 6)]]),
    ",": (.6, [[(.4, .2), (0, -1.1)]]),
    "@": (4.4, []),                 # room for the NATO sign, see lines()
}
FONT = {**{k: (v[0], v[1], []) for k, v in t.FONT.items() if ord(k) < 128}, **{k: (*v, []) for k, v in _L.items()}}

# cans: the four lines on both long sides, @ stands for the NATO sign;  pack: lines on a pack;  look: colour of cartons and print
LABELS = {
    "556x45": ("840 CRTG 5.56MM", "BALL @ M855", "10 ROUND CLIPS", "RM-94K012-003"),
    "556x45_link": ("800 CRTG 5.56MM", "4 M855 @ 1 M856", "LINKED M27", "RM-96C007-011"),
    "762x51_link": ("200 CRTG 7.62MM", "4 M80 @ 1 M62", "LINKED M13", "RM-89F021-007"),
    "762x51_lr": ("460 CRTG 7.62MM", "M118 @ LR", "20 ROUND CARTONS", "RM-03H002-001"),
    "127x99": ("100 CRTG CAL .50", "4 M33 @ 1 M17", "LINKED M9", "RM-91B034-002"),
    "9x19": ("1000 CRTG 9MM", "BALL @ M882", "50 ROUND CARTONS", "RM-98D015-004"),
    "12ga": ("160 SHELLS 12 GAGE", "00 BUCK", "5 ROUND CARTONS", "RM-01K003-002"),
    "65x39": ("720 CRTG 6.5X39MM", "BALL", "30 ROUND CARTONS", "RM-35A018-006"),
}
PACK_TEXT = {
    "556x45": ("120 CARTRIDGES", "5.56MM BALL M855", "10-RD CLIPS", "RM-94K012-003"),
    "556x45_link": ("200 CARTRIDGES", "5.56MM LINKED", "4 M855  1 M856", "RM-96C007-011"),
    "762x51_link": ("100 CARTRIDGES", "7.62MM LINKED M13", "4 M80  1 M62", "RM-89F021-007"),
    "762x51_lr": ("20 CARTRIDGES", "7.62MM M118 LR", "RM-03H002-001"),
    "9x19": ("50 CARTRIDGES", "9MM BALL M882", "RM-98D015-004"),
    "12ga": ("5 SHELLS 12 GAGE", "00 BUCK", "RM-01K003-002"),
    "65x39": ("30 CARTRIDGES", "6.5X39MM BALL", "RM-35A018-006"),
}
BOARD = {"762x51_lr": np.array([.74, .72, .65]), "9x19": np.array([.62, .50, .35]), "12ga": np.array([.66, .57, .40]),
         "65x39": np.array([.50, .47, .34]), "762x51_link": np.array([.55, .44, .30])}


def lines(mask, X, Y, rows, x, y, width, gap=1.55, centre=False, weight=.92):
    """Rows of text from the top down, squeezed until they are no wider than width. rows: (text, size)."""
    for text, size in rows:
        size = min(size, size * width / t.text_width(text, size, FONT))
        y -= size
        left = x - (t.text_width(text, size, FONT) / 2 if centre else 0)
        t.draw_text(mask, X, Y, text, left, y, size, weight, FONT)
        if "@" in text:
            before = text.split("@")[0]
            nato(mask, X, Y, left + t.text_width(before, size, FONT) + (t.TRACK + 2.2) * size / 6, y + size / 2, size * .52)
        y -= size * (gap - 1)


def nato(mask, X, Y, x, y, r):
    """The sign for interchangeable NATO ammunition: a cross in a circle."""
    d, k, a = np.hypot(X - x, Y - y), r * .15, min(.4, r * .06)
    m = smooth(k + a, k - a, np.abs(d - r))
    m = np.maximum(m, (d < r) * np.maximum(smooth(k + a, k - a, np.abs(X - x)), smooth(k + a, k - a, np.abs(Y - y))))
    np.maximum(mask, m, out=mask)


def can_side(caliber):
    """Plain long side with the yellow print. Both sides of the can show it."""
    k = n.CANS[n.PACKING[caliber]["can"]]
    bx, by, bz = k["body"]
    tw, th = TEX_SIZE[n.SIDE]
    X, Z = np.meshgrid((np.arange(tw) + .5 - 512) / n.SIDE_PX, (506 - np.arange(th) - .5) / n.SIDE_PX)
    P = np.stack([X * MM, np.full(X.shape, -by / 2 * MM), Z * MM], -1)
    dx, edge = bx / 2 - np.abs(X), np.minimum(bx / 2 - np.abs(X), np.minimum(Z, bz - Z))
    wear = .15 + .17 * smooth(7, 0, Z) + .13 * smooth(10, 2, dx)
    dirt = .24 + .55 * smooth(38, 0, Z)
    streaks = fbm(np.stack([P[..., 0], P[..., 1], P[..., 2] * .06], -1), 7, 71, 3)
    col, spec, gloss, chips = t.painted(P, wear, dirt + .4 * smooth(.55, .8, streaks), paint=OLIVE)
    s = np.clip(t.scratches(X, Z - bz / 2, 70, 5, (bx / 2, bz / 2)), 0, 1)
    ink = np.zeros(X.shape)
    big = 12.5 if by > 100 else 11.5
    lines(ink, X, Z, [(row, big) for row in LABELS[caliber]], 0, bz - 47, bx - 110, 1.62, centre=True, weight=.86)
    worn = smooth(.16, .40, fbm(P, 2.2, 51, 3) + .25 * (fbm(P, 40, 53, 2) - .35))
    col = mix(col, YELLOW * (.88 + .2 * fbm(P, 3, 57, 2))[..., None], ink * (.55 + .45 * worn) * (1 - chips) * (1 - .7 * s) * .93)
    col = mix(col, mix(col * 1.25, t.STEEL * .8, .35), s * .5)
    col = col * (1 - .14 * smooth(bz - 26, bz - 18, Z))[..., None]              # shade under the skirt of the lid
    height = .7 * fbm(P, 75, 41, 2) + .05 * fbm(P, 6, 43, 3) - .06 * chips - .04 * s
    return col, t.normal_map(height, n.SIDE_PX), t.smdi(spec, gloss)


def can_body(kind):
    """Ends, lid, bottom, inside and a patch for the fittings."""
    caliber = next(c for c, p in n.PACKING.items() if p["can"] == kind)
    k = n.CANS[kind]
    bx, by, bz = k["body"]
    m = n.can(caliber, 0)
    m.faces = [f for f in m.faces if f["part"] not in ("metal", "lead")]
    P, N, part = t.raster([m], n.CAN)
    h, wd = part.shape
    px_, py = np.meshgrid(np.arange(wd) + .5, np.arange(h) + .5)
    metal = (px_ > 602) & (py < 324)
    P[metal] = np.stack([px_ / 2 * MM, py / 2 * MM, np.full(px_.shape, 1.7)], -1)[metal]
    x, y, z = (P[..., i] / MM for i in range(3))
    wall, skirt, top, bottom = (part == i for i in ("wall", "skirt", "top", "bottom"))
    inside = (part == "inside") | (part == "under")
    lx, ly, lt = k["lid"]
    tedge = np.minimum(lx / 2 - np.abs(x), ly / 2 - np.abs(y))
    wear = np.where(wall, .16 + .20 * smooth(8, 0, z) + .12 * smooth(4, 12, np.abs(y) - by / 2 + 14), .22)
    wear = np.where(skirt, .26, np.where(top, .19 + .14 * smooth(6, 0, tedge), np.where(bottom, .28, wear)))
    wear = np.where(metal, .26, np.where(inside, .05, wear))
    dirt = np.where(wall, .28 + .5 * smooth(40, 0, z), np.where(top, .34 + .3 * smooth(14, 3, tedge), .42))
    dirt = np.where(inside, .15, np.where(metal, .45, dirt))
    col, spec, gloss, chips = t.painted(P, wear, dirt, paint=OLIVE)
    s = np.where(top, t.scratches(x, y, 80, 8, (lx / 2, ly / 2)), 0) + np.where(bottom, t.scratches(x, y, 80, 6, (bx / 2, by / 2)), 0)
    s = np.clip(s, 0, 1)
    col = mix(col, mix(col * 1.25, t.STEEL * .8, .35), s * .55)
    depth = np.where(part == "inside", smooth(bz, 0, z), 0)
    col = col * np.where(inside, .92 - .55 * depth, 1)[..., None]
    # rubber seal around the underside of the lid
    under = part == "under"
    e2 = np.minimum(lx / 2 - 1.2 - np.abs(x), ly / 2 - 1.2 - np.abs(y))
    rubber = under & (e2 > .8) & (e2 < 9)
    col[rubber] = (np.array([.085, .083, .08]) * (.8 + .4 * fbm(P, 5, 88, 3))[..., None])[rubber]
    spec, gloss = np.where(rubber, .08, spec), np.where(rubber, .3, gloss)
    spec = np.where(inside & ~rubber, spec * .7, spec) * (1 - .3 * s) + .15 * s
    height = .7 * fbm(P, 75, 41, 2) + .05 * fbm(P, 6, 43, 3) - .06 * chips - .04 * s
    # type pressed into the end with the hinge, seen from there Y runs to the left
    stamp, back = np.zeros(part.shape), wall & (x < -bx / 2 + 2)
    lines(stamp, -y, z, ((kind.upper(), 12), ("98", 12)), 0, 72, 60, 1.5, centre=True, weight=1.0)
    height = height + np.where(back, 1.1 * stamp, 0)
    col = np.where(back[..., None], col * (1 - .10 * stamp)[..., None], col)
    height = height + np.where(under, 1.2 * smooth(9.6, 8.6, e2), 0)
    nrm = t.normal_map(height, 2.0)
    nrm[skirt | (part == "") & ~metal] = (.5, .5, 1)
    col[(part == "") & ~metal] = OLIVE[1]
    return col, nrm, t.smdi(spec, gloss)


# --- packs ----------------------------------------------------------------------------------
def cloth(P, X, Y):
    """Olive cotton: X, Y in mm on the surface."""
    weave = .5 + .25 * np.sin(X * 2 * np.pi / 1.3) + .25 * np.sin(Y * 2 * np.pi / 1.3)
    col = mix(np.array([.385, .375, .235]), np.array([.315, .315, .185]), smooth(.3, .7, fbm(P, 45, 501, 4)))
    col = col * (.88 + .10 * weave + .14 * fbm(P, 2, 503, 2))[..., None]
    fold = smooth(.05, 0, np.abs(fbm(P, 26, 505, 3) - .5))
    col = mix(col, col * .72, fold * .55)
    return col, 1.2 * fbm(P, 22, 507, 3) - .7 * fold + .10 * weave


def pack(caliber):
    p = n.PACKING[caliber]
    if p["kind"] == "belt":
        return belt()
    size, kind = p["size"], p["kind"]
    s = n.pack_px(size)
    tw, th = TEX_SIZE[n.PACK]
    U, V = np.meshgrid((np.arange(tw) - 3.5) / s, (np.arange(th) - 3.5) / s)
    org = n.pack_origins(size)
    dims = {"-y": (size[0], size[2]), "+y": (size[0], size[2]), "+x": (size[1], size[2]), "-x": (size[1], size[2]),
            "+z": size[:2], "-z": size[:2]}
    col, height, ink = np.zeros((th, tw, 3)), np.zeros((th, tw)), np.zeros((th, tw))
    spec, gloss = np.full((th, tw), .06), np.full((th, tw), .2)
    # the print goes on the largest sides and on top
    text = [(line, (11, 11, 8, 8)[min(i, 3)]) for i, line in enumerate(PACK_TEXT[caliber])]
    if len(text) == 3:
        text = [(a, b) for (a, _), b in zip(text, (11, 11, 8))]
    big = max(d[0] * d[1] for d in dims.values())
    for i, (side, (sw, sh)) in enumerate(dims.items()):
        u, v = U - org[side][0], V - org[side][1]
        m = (u > -n.GAP / 2) & (u < sw + n.GAP / 2) & (v > -n.GAP / 2) & (v < sh + n.GAP / 2)
        X, Y = u - sw / 2, sh / 2 - v                   # right, up from the middle
        P = np.stack([X * MM, Y * MM, np.full(X.shape, i * .31)], -1)
        edge = np.minimum(sw / 2 - np.abs(X), sh / 2 - np.abs(Y))
        if kind == "bandoleer":
            c, hh = cloth(P, X, Y)
            if side in "+x-x":                          # seams between the four pockets, stitched twice
                seam = np.minimum(np.abs(X), np.abs(Y))
                stitch = np.maximum(smooth(.7, .3, np.abs(np.abs(X) - 3.2)) * (np.mod(Y, 3.4) < 2.2), smooth(.7, .3, np.abs(np.abs(Y) - 3.2)) * (np.mod(X, 3.4) < 2.2))
                c = c * (1 - .40 * smooth(6, 0, seam))[..., None]
                c = mix(c, np.array([.50, .47, .30]), stitch * .6)
                hh = hh - 1.5 * smooth(5, 0, seam)
            c = c * (1 - .30 * smooth(6, 0, edge))[..., None]
        elif kind == "plastic":
            grain = fbm(P, .9, 511, 2)
            c = mix(np.array([.205, .220, .130]), np.array([.180, .195, .115]), smooth(.3, .7, fbm(P, 40, 513, 3))) * (.92 + .14 * grain)[..., None]
            hh = .06 * grain
            if side not in ("+z", "-z"):                # ribs and the gap below the lid
                rib = smooth(1.6, .8, np.abs(np.mod(X + 9, 18) - 9)) * ((v > 34) & (v < sh - 8)) * (np.abs(X) > sw * .30)
                gap = smooth(.8, .2, np.abs(v - 25))
                hh = hh + 1.0 * rib - .8 * gap
                c = mix(c * (1 + .12 * rib)[..., None], c * .35, gap)
            else:
                hh = hh + .9 * smooth(5, 8, edge)
                c = c * (1 - .22 * smooth(1.5, .2, np.abs(edge - 6)))[..., None]
            scuff = smooth(.62, .82, fbm(P, 9, 515, 5)) + .7 * smooth(3, 0, edge) * smooth(.4, .65, fbm(P, 6, 517, 3))
            c = mix(c, np.array([.36, .37, .27]), np.clip(scuff, 0, 1) * .5)
            spec[m], gloss[m] = .22, .42
        else:
            base = BOARD.get(caliber, BOARD["9x19"])
            c = base * (.93 + .12 * fbm(P, 1.3, 521, 2) + .08 * fbm(P, 30, 523, 3))[..., None]
            c = mix(c, base * .78, smooth(.66, .80, fbm(P, .8, 525, 2)) * .45)
            c = mix(c, c * .80, smooth(.55, .78, fbm(P, 18, 527, 5)) * .6)
            c = mix(c, base * 1.14, smooth(1.6, .3, edge) * smooth(.35, .6, fbm(P, 5, 529, 3)) * .8)
            flap = np.zeros(X.shape)
            if side in ("+z", "-z"):                    # tongue of the lid
                a, b, e = (X, Y, sh) if sw >= sh else (Y, X, sw)
                flap = smooth(.7, .1, np.abs(b - e / 2 + 3.2))
                if kind == "belted":                    # two flaps meet in the middle
                    flap = np.maximum(flap, smooth(.8, .2, np.abs(b)))
            c = mix(c, c * .45, flap * .8) * (1 - .20 * smooth(3, 0, edge))[..., None]
            hh = .5 * fbm(P, 40, 531, 2) - .35 * flap
        col[m], height[m] = c[m], hh[m]
        # print
        area = sw * sh > big * .72 or side == "+z"
        if area and not (kind == "bandoleer" and side == "+z") and side != "-z":
            tx, ty, w_, h_ = (X, Y, sw, sh) if sw >= sh or min(sw, sh) > 60 else (Y, -X, sh, sw)
            layer = np.zeros(X.shape)
            rows = text if h_ > 40 else text[:2] if h_ > 26 else text[:1] if h_ < 23 else text[:2]
            need = sum(b * 1.55 for _, b in rows)
            k = min(1.0, (h_ - 8) / need, 1.0)
            cy = 0
            if kind == "bandoleer":                     # in one pocket, clear of the seams
                w_, h_, cy = w_ / 2 - 6, h_ / 2, h_ / 4
                tx = tx + w_ / 2 + 3
                k = min(1, (h_ - 14) / need)
            if kind == "plastic" and side != "+z":
                w_, cy = w_ * .62, -8
            lines(layer, tx, ty, [(a, b * k) for a, b in rows], 0, cy + need * k / 2 - 1, w_ - 9, centre=True)
            ink[m] = np.maximum(ink, layer)[m]
    u, v = U - org["patch"][0], V - org["patch"][1]     # sling
    m = (u > -n.GAP / 2) & (v > -n.GAP / 2)
    if kind in ("bandoleer", "belted"):
        P = np.stack([u * MM, v * MM, np.full(u.shape, 2.9)], -1)
        c, hh = cloth(P, u, v)
        col[m], height[m] = c[m], hh[m]
    Q = np.stack([U * MM, V * MM, np.full(U.shape, .7)], -1)
    fade = .60 + .40 * smooth(.22, .45, fbm(Q, 2.0, 541, 3))
    col = mix(col, YELLOW if kind == "plastic" else BLACK, ink * fade * .9)
    return col, t.normal_map(height, s), t.smdi(spec, gloss)


def belt():
    """Two rows of .50 cartridges, ball and tracer, and phosphated steel for the links."""
    tw, th = TEX_SIZE[n.PACK]
    X, Y = np.meshgrid(np.arange(tw) + .5, np.arange(th) + .5)
    s, tracer = (X - 12) / 6.5, Y > 130
    P = np.stack([X / 6.5 * MM, Y / 6.5 * MM, np.zeros(X.shape)], -1)
    brass = np.array([.66, .49, .22]) * (.82 + .30 * fbm(P, 12, 401, 4))[..., None]
    brass = mix(brass, np.array([.34, .24, .12]), smooth(.55, .75, fbm(P, 9, 403, 5)) * .25)
    anneal = smooth(70, 80, s) * smooth(104, 96, s)     # annealed neck
    brass = mix(brass, np.array([.42, .30, .20]), anneal * .35)
    copper = np.array([.62, .37, .22]) * (.86 + .24 * fbm(P, 7, 405, 3))[..., None]
    col = mix(brass, copper, smooth(98.7, 99.3, s))
    col = mix(col, np.array([.09, .07, .05]), np.maximum(smooth(1, .3, np.abs(s - 99)), smooth(1.6, .8, np.abs(s - 3.6))) * .75)
    col = mix(col, np.array([.27, .12, .07]), smooth(122.5, 123.2, s) * tracer)                      # brown tip: tracer M17
    steel = Y > 262
    link = np.array([.17, .17, .165]) * (.75 + .5 * fbm(P, 6, 551, 4))[..., None]
    link = mix(link, t.STEEL * .7, smooth(.66, .80, fbm(P, 3, 553, 4)) * .5)
    col[steel] = link[steel]
    spec, gloss = np.where(steel, .25, .40), np.where(steel, .32, .30)
    spec = np.where((s > 122.5) & tracer & ~steel, .2, spec)
    return col, t.normal_map(.08 * fbm(P, 5, 555, 3), 6.5), t.smdi(spec, gloss)


# --- crate ----------------------------------------------------------------------------------
def plywood(X, Y, seed):
    """Rotary-cut softwood, grain along X: the growth rings are cut flat and run in long flames. X, Y in mm."""
    P = np.stack([X * MM, Y * MM, np.full(X.shape, seed * .37)], -1)
    rnd = np.random.default_rng(seed)
    long = P * (.16, 1, 1)
    h = 11 * fbm(long, 95, seed, 3) + 1.2 * fbm(long, 14, seed + 1, 2)
    knot = np.zeros(X.shape)
    for kx, ky in ((60, 440), (395, 260), (560, 190), (900, 270), (1010, 470), (980, 520)):     # clear of the lettering
        size = rnd.uniform(4, 7)
        d = np.hypot((X - kx) * .8, Y - ky)
        h = h + 1.6 * np.exp(-(np.hypot((X - kx) * .3, Y - ky) / (size * 3)) ** 2)
        knot = np.maximum(knot, smooth(size + 1, size - 1, d))
    f = h % 1
    late = smooth(.30, .88, f) * smooth(1.0, .93, f)                        # soft on one side of the ring, sharp on the other
    fibre = fbm(P * (.04, 1, 1), 1.2, seed + 5, 3)
    col = mix(np.array([.800, .680, .465]), np.array([.640, .440, .215]), late * .72)
    col = col * (.86 + .24 * fibre)[..., None]
    col = mix(col, np.array([.62, .55, .43]), .10 + .30 * smooth(.45, .75, fbm(P, 90, seed + 9, 3)))
    col = mix(col, np.array([.36, .19, .08]), knot * .75)
    return P, col, .10 * late + .16 * fibre


def crate(caliber, kg):
    """The printed sheets, unprinted plywood for the inside and the cut edge. The places are in wirebound.SHEET."""
    tw, th = TEX_SIZE[CRATE]
    p = n.PACKING[caliber]
    L, W, H = w.size(caliber)
    base, top = w.heights(caliber)
    px_, py = np.meshgrid(np.arange(tw) + .5, np.arange(th) + .5)
    U, V = px_ / w.PX, py / w.PX
    P, col, height = plywood(U, V, 61)
    col = t.aged(P, col, 61, .8)
    ink = np.zeros(U.shape)
    first, second, third, lot = LABELS[caliber]
    unit = first.split(" ", 1)[1]                       # CRTG 5.56MM
    word, bore = unit.split(" ", 1)
    total = p["crate"] * p["total"]

    def place(sheet, width, down):
        """Position on a sheet: right of its middle, up from its lower edge. Also what belongs to it."""
        x0, y0 = w.SHEET[sheet]
        X, Y = (px_ - x0) / w.PX - width / 2, down - (py - y0) / w.PX
        return X, Y, (np.abs(X) < width / 2 + 2) & (Y > -2) & (Y < down + 2)
    h = top - base
    third_ = L / 3                                      # the inner wires cut the sheet into three fields
    X, Y, m = place("front", L, top)
    f = np.zeros(U.shape)
    d = np.hypot(X + third_, Y - h * .52)
    np.maximum(f, smooth(1.3, .7, np.abs(d - 21)), out=f)                      # UN packaging sign
    lines(f, X, Y, (("U", 13), ("N", 13)), -third_, h * .52 + 15.5, 20, 1.35, centre=True, weight=1.0)
    lines(f, X, Y, (("4C1/Y54/S", 13), ("USA/DOD", 13)), 0, h * .52 + 16, third_ - 22, 1.6, centre=True)
    lines(f, X, Y, ((f"{kg} KG", 13),), third_ - 4, h * .52 + 6, third_ - 40, centre=True)
    ink = np.where(m, f, ink)

    X, Y, m = place("back", L, top)
    f = np.zeros(U.shape)
    y, a = top - 26, third_ - 16
    for x, rows in ((-third_, ((f"{total}", 17), (word, 17), (f"WT {kg} KG", 12))), (0, ((bore, 17), (second.replace("@ ", ""), 17), (third, 12))),
                    (third_ - 2, (("LOT", 13), (lot, 13), (f"{p['crate']} CANS", 12)))):
        lines(f, X, Y, rows, x, y, a - (10 if x > 0 else 0), 1.9, centre=True)
    if caliber not in ("12ga", "65x39"):
        nato(f, X, Y, third_ - 2, 44, 12)
    ink = np.where(m, f, ink)

    X, Y, m = place("lid", L, W)                        # reads along the wires, from the hinge side of the lid to the front
    f = np.zeros(U.shape)
    lines(f, Y - W / 2, -X, (("CARTRIDGES, SMALL ARMS", 15), ("UN 0012", 15)), -W / 2 + 34, 22, W - 60, 1.8)
    ink = np.where(m, f, ink)

    iw = 2 * (W / 2 - w.PLY)
    X, Y, m = place("end", iw, top)
    f = np.zeros(U.shape)
    rows = [(f"{total} {word}", 14), (bore, 14), (second.replace("@ ", ""), 11), ("LOT " + lot, 11)]
    lines(f, X, Y, rows, 0, top - w.FRAME - 16, iw - 2 * (w.FRAME + w.UPRIGHT) - 12, 1.65, centre=True)
    ink = np.where(m, f, ink)

    fade = .60 + .40 * smooth(.20, .45, fbm(P, 2.4, 51, 3) + .3 * (fbm(P, 45, 53, 2) - .4))
    col = mix(col, BLACK, ink * fade * .88)
    for sheet, width, down in (("front", L, top), ("back", L, top), ("lid", L, W), ("end", iw, top)):
        X, Y, m = place(sheet, width, down)
        edge = np.minimum(width / 2 - np.abs(X), np.minimum(Y, down - Y))
        dark = smooth(7, 0, edge) * smooth(.3, .6, fbm(P, 9, 55, 3)) * .7
        if sheet == "end":                              # dust and shade in the corners of the recess
            dark = np.maximum(dark, .45 * smooth(w.FRAME + 14, w.FRAME, np.minimum(edge, width / 2 - np.abs(X) - w.UPRIGHT)))
        else:                                           # wires leave rust on the wood
            for x in (-L / 2 + 8, -L / 6, L / 6, L / 2 - 8):
                col = mix(col, np.array([.36, .22, .12]), m * smooth(3.5, 0, np.abs(X - x)) * smooth(.4, .7, fbm(P, 12, 67, 3)) * .6)
        col = mix(col, col * .62, m * dark)
    # cut edge: five layers, every other one end grain
    x0, y0 = w.SHEET["edge"]
    m = (py > y0 - 6) & (py < y0 + 20) & (px_ > x0 - 6) & (px_ < x0 + 566)
    layer = np.floor((py - y0) / (12 / 5)) % 2
    c = mix(np.array([.70, .56, .36]), np.array([.40, .27, .15]), layer * .8) * (.75 + .5 * fbm(P * (.3, 1, 1), 5, 71, 3))[..., None]
    col, height = np.where(m[..., None], c, col), np.where(m, 0, height)
    return col, t.normal_map(height, w.PX), t.smdi(np.full(U.shape, .08), np.full(U.shape, .22))

"""Procedural textures. Everything is painted from 3D positions, so UV seams don't show.

The stencil lettering is an own stroke font; no photo is used as a source.
"""
import struct
import zlib

import numpy as np

from geometry import BODY, HX, HY, INNER, LABEL, LABEL_PX, MM, PACKET, PANEL_OFF, TEX_SIZE, CORNER, face_normal


def write_png(path, img):
    img = (np.clip(img, 0, 1) * 255 + 0.5).astype(np.uint8)
    h, w, c = img.shape
    raw = b"".join(b"\0" + img[y].tobytes() for y in range(h))

    def chunk(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, {3: 2, 4: 6}[c], 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


# --- noise ----------------------------------------------------------------------------------
def value_noise(p, seed):
    i = np.floor(p).astype(np.int64)
    f = p - i
    f = f * f * (3 - 2 * f)
    out = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                h = ((i[..., 0] + dx) * 374761393 + (i[..., 1] + dy) * 668265263
                     + (i[..., 2] + dz) * 2147483647 + seed * 144665) & 0xFFFFFFFF
                h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
                h = (h ^ (h >> 16)) & 0xFFFF
                w = np.where(dx, f[..., 0], 1 - f[..., 0]) * np.where(dy, f[..., 1], 1 - f[..., 1]) \
                    * np.where(dz, f[..., 2], 1 - f[..., 2])
                out = out + w * h / 65535
    return out


def fbm(p, scale_mm, seed, octaves=4):
    p, total, amp, norm = p / (scale_mm * MM), 0, 1, 0
    for o in range(octaves):
        total = total + amp * value_noise(p * 2 ** o + 100, seed + o * 17)
        norm += amp
        amp *= 0.5
    return total / norm


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def mix(a, b, t):
    t = t[..., None] if np.ndim(t) == np.ndim(a) - 1 or np.ndim(a) == 1 else t
    return np.asarray(a) * (1 - t) + np.asarray(b) * t


# --- bake maps: texel -> position on the model ----------------------------------------------
def raster(meshes, mat):
    w, h = TEX_SIZE[mat]
    pos, part = np.zeros((h, w, 3)), np.full((h, w), "", dtype=object)
    nrm = np.zeros((h, w, 3))
    for mesh in meshes:
        for f in mesh.faces:
            if f["mat"] != mat:
                continue
            n = face_normal(f["tp"])
            n = n / (np.linalg.norm(n) or 1)
            uv = np.array(f["uv"]) * (w, h) - 0.5
            for k in range(1, len(uv) - 1):
                a, b, c = uv[0], uv[k], uv[k + 1]
                det = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
                if abs(det) < 1e-9:
                    continue
                lo = np.maximum(np.floor(np.min([a, b, c], 0)).astype(int) - 1, 0)
                hi = np.minimum(np.ceil(np.max([a, b, c], 0)).astype(int) + 2, (w, h))
                X, Y = np.meshgrid(np.arange(lo[0], hi[0]), np.arange(lo[1], hi[1]))
                s = ((X - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (Y - a[1])) / det
                t = ((b[0] - a[0]) * (Y - a[1]) - (X - a[0]) * (b[1] - a[1])) / det
                m = (s >= -1e-3) & (t >= -1e-3) & (s + t <= 1.001)
                P = f["tp"][0] + s[..., None] * (f["tp"][k] - f["tp"][0]) + t[..., None] * (f["tp"][k + 1] - f["tp"][0])
                pos[Y[m], X[m]], nrm[Y[m], X[m]], part[Y[m], X[m]] = P[m], n, f["part"]
    # bleed over the island borders so mip maps stay clean
    for _ in range(10):
        empty = part == ""
        for ax, d in ((0, 1), (0, -1), (1, 1), (1, -1)):
            src = np.roll(part, d, ax)
            m = empty & (part == "") & (src != "")
            pos[m], nrm[m], part[m] = np.roll(pos, d, ax)[m], np.roll(nrm, d, ax)[m], src[m]
    return pos, nrm, part


def rounded_rect_dist(x, y, hx, hy, r):
    """Distance to the outline, positive inside."""
    qx, qy = np.abs(x) - hx + r, np.abs(y) - hy + r
    return r - np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) - np.minimum(np.maximum(qx, qy), 0)


def normal_map(height, strength):
    """height in mm, strength in px per mm. DirectX style green channel."""
    gy, gx = np.gradient(height * strength)
    n = np.stack([-gx, -gy, np.ones_like(gx)], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    return n * 0.5 + 0.5


# --- stencil font ---------------------------------------------------------------------------
# Glyphs on a grid 6 units high: (advance width, polylines, bridges cut out as x0 y0 x1 y1).
O_ = [(0, 1), (0, 5), (1, 6), (2, 6), (3, 5), (3, 1), (2, 0), (1, 0), (0, 1)]
MID = [(1.28, 5.2, 1.72, 6.8), (1.28, -.8, 1.72, .8)]
FONT = {
    "0": (3, [O_], MID),
    "1": (1.6, [[(1.3, 0), (1.3, 6), (.1, 4.7)]], []),
    "2": (3, [[(0, 4.8), (0, 5), (1, 6), (2, 6), (3, 5), (3, 4), (0, 0), (3, 0)]], [(-.8, .75, 2, 1.15)]),
    "3": (3, [[(0, 5), (1, 6), (2, 6), (3, 5), (3, 4), (2, 3.1), (1, 3.1)], [(2, 3.1), (3, 2.2), (3, 1), (2, 0), (1, 0), (0, 1)]],
          [(2.3, 2.2, 3.6, 2.5)]),
    "4": (3, [[(3, 1.6), (0, 1.6), (2.2, 6), (2.2, 0)]], [(1.35, .9, 1.75, 2.4)]),
    "5": (3, [[(3, 6), (0, 6), (0, 3.5), (2, 3.5), (3, 2.6), (3, 1), (2, 0), (1, 0), (0, 1)]], [(.65, 2.9, 1.05, 6.8)]),
    "6": (3, [[(3, 5), (2, 6), (1, 6), (0, 5), (0, 1), (1, 0), (2, 0), (3, 1), (3, 2.6), (2, 3.5), (0, 3.5)]],
          [(1.28, -.8, 1.72, 4.2)]),
    "7": (3, [[(0, 6), (3, 6), (1, 0)]], [(1.95, 5.3, 2.35, 6.8)]),
    "8": (3, [[(1, 3.1), (0, 4), (0, 5), (1, 6), (2, 6), (3, 5), (3, 4), (2, 3.1), (1, 3.1), (0, 2.2), (0, 1), (1, 0), (2, 0),
               (3, 1), (3, 2.2), (2, 3.1)]], [(1.28, -.8, 1.72, 6.8)]),
    "9": (3, [[(0, 1), (1, 0), (2, 0), (3, 1), (3, 5), (2, 6), (1, 6), (0, 5), (0, 3.4), (1, 2.5), (3, 2.5)]],
          [(1.28, 1.8, 1.72, 6.8)]),
    "А": (3, [[(0, 0), (1.5, 6), (3, 0)], [(.5, 2), (2.5, 2)]], [(1.28, 1.3, 1.72, 2.7)]),
    "Б": (3, [[(2.8, 6), (0, 6), (0, 0), (2, 0), (3, 1), (3, 2.5), (2, 3.4), (0, 3.4)]], [(.65, -.8, 1.05, 6.8)]),
    "В": (3, [[(0, 0), (0, 6), (2, 6), (3, 5), (3, 4), (2, 3.1), (0, 3.1)], [(2, 3.1), (3, 2.2), (3, 1), (2, 0), (0, 0)]],
          [(.65, -.8, 1.05, 6.8)]),
    "Г": (2.6, [[(0, 0), (0, 6), (2.6, 6)]], [(.65, 5.2, 1.05, 6.8)]),
    "Е": (2.7, [[(2.7, 6), (0, 6), (0, 0), (2.7, 0)], [(0, 3.1), (2.3, 3.1)]], [(.65, -.8, 1.05, 6.8)]),
    "Ж": (4, [[(2, 0), (2, 6)], [(0, 6), (1.6, 3), (0, 0)], [(4, 6), (2.4, 3), (4, 0)]], [(1.2, 2, 1.5, 4), (2.5, 2, 2.8, 4)]),
    "И": (3, [[(0, 6), (0, 0), (3, 6), (3, 0)]], [(.6, .2, .95, 2.4), (2.05, 3.6, 2.4, 5.8)]),
    "Й": (3, [[(0, 6), (0, 0), (3, 6), (3, 0)], [(1, 7.3), (2, 7.3)]], [(.6, .2, .95, 2.4), (2.05, 3.6, 2.4, 5.8)]),
    "К": (3, [[(0, 0), (0, 6)], [(3, 6), (.6, 3), (3, 0)]], [(.5, 2, .85, 4)]),
    "Л": (3, [[(0, 0), (.9, 6), (3, 6), (3, 0)]], [(1.75, 5.2, 2.15, 6.8)]),
    "Н": (3, [[(0, 0), (0, 6)], [(3, 0), (3, 6)], [(0, 3), (3, 3)]], [(1.28, 2.2, 1.72, 3.8)]),
    "П": (3, [[(0, 0), (0, 6), (3, 6), (3, 0)]], [(.65, 5.2, 1.05, 6.8)]),
    "Р": (3, [[(0, 0), (0, 6), (2, 6), (3, 5), (3, 3.7), (2, 2.8), (0, 2.8)]], [(.65, 2, 1.05, 6.8)]),
    "С": (3, [[(3, 5), (2, 6), (1, 6), (0, 5), (0, 1), (1, 0), (2, 0), (3, 1)]], [(-.8, 2.8, .8, 3.2)]),
    "Т": (3, [[(0, 6), (3, 6)], [(1.5, 6), (1.5, 0)]], [(.8, 4.95, 2.2, 5.3)]),
    "О": (3, [O_], MID),
    "У": (3, [[(0, 6), (0, 4), (1, 3), (3, 3)], [(3, 6), (3, 1), (2, 0), (.4, 0)]], [(1.6, 2.2, 2, 3.8)]),
    "Ф": (3.6, [[(1.8, -.2), (1.8, 6.2)], [(.8, 1.4), (0, 2.2), (0, 3.9), (.8, 4.8), (2.8, 4.8), (3.6, 3.9), (3.6, 2.2), (2.8, 1.4), (.8, 1.4)]],
          [(1.05, .8, 1.35, 5.4), (2.25, .8, 2.55, 5.4)]),
    "Х": (3, [[(0, 0), (3, 6)], [(0, 6), (3, 0)]], [(1.28, 1.6, 1.72, 4.4)]),
    "Ш": (3.6, [[(0, 6), (0, 0), (3.6, 0), (3.6, 6)], [(1.8, 6), (1.8, 0)]], [(.6, -.8, 1, .8), (2.6, -.8, 3, .8)]),
    "-": (1.6, [[(.1, 3), (1.5, 3)]], []),
    ",": (.5, [[(.3, .1), (0, -1)]], []),
    ".": (.4, [[(.1, 0), (.3, 0)]], []),
    " ": (1.8, [], []),
}
TRACK = 1.35


def text_width(text, size, font=FONT):
    return (sum(font[c][0] for c in text) + TRACK * (len(text) - 1)) * size / 6


def draw_text(mask, X, Y, text, x, y, size, weight=0.98, font=FONT):
    """mask: coverage. X/Y: texel positions in mm. x, y: left end of the baseline. size: cap height in mm."""
    unit, half, aa = size / 6, weight * size / 12, 0.45
    for ch in text:
        adv, lines, cuts = font[ch]
        gx, gy = X - x, Y - y
        box = (gx > -2 * unit) & (gx < (adv + 2) * unit) & (gy > -2 * unit) & (gy < 8.5 * unit)
        gx, gy = gx[box], gy[box]
        cov = np.zeros(gx.shape)
        for line in lines:
            for (x0, y0), (x1, y1) in zip(line, line[1:]):
                a, d = np.array([x0, y0]) * unit, np.array([x1 - x0, y1 - y0]) * unit
                length = np.hypot(*d)
                d = d / length
                along = (gx - a[0]) * d[0] + (gy - a[1]) * d[1]
                across = np.abs(-(gx - a[0]) * d[1] + (gy - a[1]) * d[0])
                end = np.maximum(-along, along - length)
                dist = np.where(end > 0, np.hypot(end, across) * .5 + np.maximum(end, across) * .5, across)
                cov = np.maximum(cov, smooth(aa, -aa, dist - half))
        for x0, y0, x1, y1 in cuts:
            d = np.maximum(np.maximum(x0 * unit - gx, gx - x1 * unit), np.maximum(y0 * unit - gy, gy - y1 * unit))
            cov *= smooth(-aa, aa, d)
        mask[box] = np.maximum(mask[box], cov)
        x += (adv + TRACK) * unit
    return x


# Lot numbers are made up. Lines: caliber, small tail, extra line, lot, powder, year, plant, count.
LABELS = {
    "762x54_lps": ("7", ",62", "ЛПС", "ГЖ", "", "Р14-83-207", "ВТ", "21", "83", "С", "440"),
    "762x54_sniper": ("7", ",62", "ПС", "ГЖ", "СНАЙПЕРСКИЕ", "К03-91", "ВТ", "2", "91", "Т", "440"),
    "762x39_ps": ("7", ",62", "ПС", "ГС", "ОБР.43", "Н31-76-22", "ВУФЛ", "18", "75", "С", "700"),
    "545x39_ps": ("5", ",45", "ПС", "ГС", "", "Н07-84-316", "СФ033", "36", "84", "Б", "1080"),
    "9x18_pst": ("9", "", "ПСТ", "ГЖ", "", "Т29-87-41", "П-125", "5", "87", "С", "1280"),
    "9x19_ps": ("9", "Х19", "ПС", "ГС", "", "Т12-06-18", "П-125", "2", "06", "К", "1088"),
    "9x39_sp5": ("9", ",0", "СП5", "ГС", "СНАЙПЕРСКИЕ", "К41-98", "П-45", "7", "98", "Р", "520"),
    "9x39_sp6": ("9", ",0", "СП6", "ГС", "", "К12-03", "П-45", "1", "02", "Р", "400"),
    "127x108_b32": ("12", ",7", "Б-32", "ГЖ", "", "Л46-85-9", "ВТ", "12", "85", "К", "80"),
}


def powder_mark(m, X, Y, spec, right, row, size):
    """Powder type, lot over year and plant, ending at x = right."""
    powder, num, den, plant = spec[6:10]
    s = size / 18
    fw = max(text_width(num, 11 * s), text_width(den, 11 * s))
    x = right - text_width(powder, size) - text_width(plant, size) - fw - 11 * s
    draw_text(m, X, Y, powder, x, row, size)
    fx = x + text_width(powder, size) + 5 * s
    draw_text(m, X, Y, num, fx + (fw - text_width(num, 11 * s)) / 2, row + 11.5 * s, 11 * s, 1.05)
    draw_text(m, X, Y, den, fx + (fw - text_width(den, 11 * s)) / 2, row - 6 * s, 11 * s, 1.05)
    bar = np.maximum(np.abs(X - fx - fw / 2) - fw / 2 - 1.5, np.abs(Y - row - 8.3 * s) - .8)
    m = np.maximum(m, smooth(.4, -.4, bar))
    draw_text(m, X, Y, plant, fx + fw + 6 * s, row, size)
    return m


def stencil(X, Y, spec):
    big, small, bullet, case, extra, lot, powder, num, den, plant, count = spec
    model = extra if extra.startswith("ОБР") else ""        # stands to the right of the caliber
    extra = "" if model else extra
    m = np.zeros(X.shape)
    top = 20 if extra else 13
    w = text_width(big, 34) + 4 + text_width(small, 18) + 5 + text_width(bullet, 34) + 6 + text_width(case, 18)
    x = -w / 2 - (34 if model else 8)
    x = draw_text(m, X, Y, big, x, top, 34, .92) - 3
    x = draw_text(m, X, Y, small, x, top, 18, 1.05) + (1 if small == ",62" else 5)
    x = draw_text(m, X, Y, bullet, x, top, 34, .92)
    draw_text(m, X, Y, case, x, top, 18, 1.05)
    if bullet == "СП6":             # black bar: armour piercing
        bar = (np.abs(X + 8) < 62) & (Y > .5) & (Y < 6.5)
        m[bar] = 1
    if model:
        draw_text(m, X, Y, model, 118 - text_width(model, 18), top + 4, 18)
    if extra:
        draw_text(m, X, Y, extra, -text_width(extra, 18) / 2, -7, 18)
    row = -34 if extra else -19
    draw_text(m, X, Y, lot, -132, row, 18)
    m = powder_mark(m, X, Y, spec, 118, row, 18)
    row = -62 if extra else -50
    x = -(text_width(count, 14) + 8 + text_width("ШТ.", 10)) / 2
    x = draw_text(m, X, Y, count, x, row, 14) + 3
    draw_text(m, X, Y, "ШТ.", x, row, 10, 1.1)
    return m


# --- materials ------------------------------------------------------------------------------
PAINT_A, PAINT_B = np.array([.455, .385, .195]), np.array([.385, .300, .130])
STEEL, RUST, DIRT = np.array([.56, .54, .49]), np.array([.30, .17, .085]), np.array([.27, .235, .175])


def painted(P, wear, dirt, seed=0, paint=(PAINT_A, PAINT_B)):
    """Olive ochre lacquer. wear, dirt: 0..1 likelihood maps."""
    col = mix(*paint, smooth(.3, .7, fbm(P, 90, 1 + seed, 3)))
    col = col * (0.93 + 0.14 * fbm(P, 9, 5 + seed, 4))[..., None]
    chips = smooth(.02, .07, wear - fbm(P, 5.5, 9 + seed, 4))
    ring_ = smooth(-.05, .03, wear - fbm(P, 5.5, 9 + seed, 4)) * (1 - chips)
    rust = smooth(.45, .62, fbm(P, 14, 13 + seed, 4))
    d = np.clip(dirt * smooth(.25, .75, fbm(P, 22, 21 + seed, 5)) * 1.3, 0, 1)
    col = mix(col, DIRT, d * .75)
    col = mix(col, col * .62, ring_ * .8)
    col = mix(col, mix(STEEL * .85, RUST, rust), chips)
    spec = .34 * (1 - .75 * d) * (0.8 + .4 * fbm(P, 30, 31 + seed, 3)) * (1 - chips) + chips * (.6 - .5 * rust)
    gloss = .52 * (1 - .5 * d) * (1 - chips) + chips * (.5 - .25 * rust)
    return col, spec, gloss, chips


def smdi(spec, gloss):
    return np.stack([np.ones_like(spec), spec, gloss], -1)


def scratches(X, Y, count, seed, span, width=.22):
    rnd, out = np.random.default_rng(seed), np.zeros(X.shape)
    for _ in range(count):
        cx, cy = rnd.uniform(-span[0], span[0]), rnd.uniform(-span[1], span[1])
        a, length = rnd.normal(0, .5) + (rnd.random() < .2) * 1.3, rnd.uniform(6, 45)
        along = (X - cx) * np.cos(a) + (Y - cy) * np.sin(a)
        across = -(X - cx) * np.sin(a) + (Y - cy) * np.cos(a) + .0012 * along ** 2 * rnd.uniform(-1, 1)
        out = np.maximum(out, smooth(width * 1.8, width * .4, np.abs(across)) * smooth(length / 2, length / 3, np.abs(along))
                         * rnd.uniform(.25, .9))
    return out


def body(maps):
    P, N, part = maps
    x, y, z = (P[..., i] / MM for i in range(3))
    wall, rim, bottom = part == "wall", part == "rim", part == "bottom"
    corner = smooth(4, 20, np.minimum(np.abs(x) - (HX - CORNER) / MM + 6, np.abs(y) - (HY - CORNER) / MM + 6))
    wear = np.where(rim, .30 + .22 * smooth(116, 120, z), .16 + .24 * smooth(9, 0, z) + .09 * corner)
    wear = np.where(bottom, .27, wear)
    dirt = np.where(wall, .30 + .55 * smooth(45, 0, z) + .35 * smooth(104, 113, z), .55)
    streaks = fbm(np.stack([P[..., 0], P[..., 1], P[..., 2] * .06], -1), 7, 71, 3)
    dirt = dirt + np.where(wall, .5 * smooth(.55, .8, streaks), 0)
    col, spec, gloss, chips = painted(P, wear, dirt)
    side = np.where(np.abs(N[..., 1]) > .5, x, y * 1.7)
    s = np.where(wall, scratches(side, z - 60, 60, 5, (180, 60)), 0) + np.where(bottom, scratches(x, y, 90, 6, (180, 78)), 0)
    s = np.clip(s, 0, 1)
    col = mix(col, mix(col * 1.25, STEEL * .8, .35), s * .6)
    occl = np.where(wall, 1 - .35 * smooth(106, 114, z) - .12 * smooth(10, 0, z), 1)
    col = col * occl[..., None]
    height = np.where(wall | bottom, 1.1 * fbm(P, 75, 41, 2) + .05 * fbm(P, 6, 43, 3), 0) - .06 * chips - .04 * s
    n = normal_map(height, 2.0)
    n[rim | (part == "")] = (.5, .5, 1)
    col[part == ""] = PAINT_B
    spec = spec * (1 - .3 * s) + .15 * s
    # patch of freshly cut steel, see uv_bare
    px_, py = np.meshgrid(np.arange(part.shape[1]), np.arange(part.shape[0]))
    m = (px_ < 135) & (py > 690) & (py < 1015)
    Q = np.stack([px_ * MM / 2, py * MM / 2, px_ * 0.], -1)
    col[m] = (np.array([.60, .59, .56]) * (.78 + .34 * fbm(Q, 3, 45, 3))[..., None])[m]
    spec[m], gloss[m] = .8, .6
    return col, n, smdi(spec, gloss)


def label(maps, spec_):
    P, _, part = maps
    h, w = part.shape
    # continue the lid over the whole texture, so there is nothing to bleed
    X, Y = np.meshgrid((np.arange(w) + .5 - 512) / LABEL_PX, (256 - np.arange(h) - .5) / LABEL_PX)
    P = np.stack([X, Y, np.full(X.shape, .1155)], -1)
    x, y = X / MM, Y / MM
    edge = rounded_rect_dist(x, y, (HX + PANEL_OFF) / MM, (HY + PANEL_OFF) / MM, (CORNER + PANEL_OFF) / MM)
    wear = .17 + .10 * smooth(5, 0, edge)
    dirt = .32 + .65 * smooth(14, 0, edge)
    col, spec, gloss, chips = painted(P, wear, dirt)
    s = np.clip(scratches(x, y, 70, 11, (175, 75)), 0, 1)
    ink = stencil(x, y, spec_)
    spray = smooth(.18, .42, fbm(P, 2.2, 51, 3) + .22 * (fbm(P, 40, 53, 2) - .35))
    ink = ink * (.62 + .38 * spray) * (1 - chips) * (1 - .75 * s)
    col = mix(col, np.array([.085, .078, .065]), ink * .90)
    col = mix(col, mix(col * 1.25, STEEL * .8, .35), s * .6)
    col = col * (1 - .40 * smooth(5, 0, edge))[..., None]
    # shallow stiffening step pressed into the lid
    height = .8 * smooth(9, 13, edge) + .7 * fbm(P, 80, 61, 2) + .05 * fbm(P, 6, 63, 3) - .06 * chips - .04 * s
    return col, normal_map(height, LABEL_PX * MM), smdi(spec, gloss)     # shared by all labels: no ink in it


def facets(P, seed, folds=26):
    """Crumpled paper: straight folds with random directions. Returns height in mm and the fold lines."""
    rnd = np.random.default_rng(seed)
    height, lines = np.zeros(P.shape[:-1]), np.zeros(P.shape[:-1])
    warp = np.stack([fbm(P, 30, seed + k, 2) - .5 for k in range(3)], -1) * 9 * MM
    for k in range(folds):
        d = rnd.normal(size=3)
        d /= np.linalg.norm(d)
        dist = np.abs(((P + warp) @ d) / MM - rnd.uniform(-40, 40))
        local = smooth(.48, .64, fbm(P, 24, seed + 200 + k * 3, 1))     # a fold only runs for a while
        height += np.maximum(0, 1 - dist / 7) * local * rnd.choice([-1, 1]) * .8
        lines = np.maximum(lines, smooth(.5, .05, dist) * local)
    return height, lines


def inner(maps):
    P, N, part = maps
    x, y, z = (P[..., i] / MM for i in range(3))
    lid = part == "under"
    inside = (part == "inside") | lid
    # bare lacquered steel
    metal = np.array([.47, .44, .36]) * (.82 + .36 * fbm(P, 16, 81, 5))[..., None]
    metal = mix(metal, RUST * 1.2, smooth(.60, .80, fbm(P, 11, 83, 6)) * .45)
    depth = np.where(inside & (np.abs(N[..., 2]) < .5), smooth(118, 10, z), np.where(z < 10, 1, 0))
    metal = metal * (1 - .60 * depth)[..., None] * np.where(lid, 1.12, 1)[..., None]
    # waxed kraft paper: x runs along the cartridges, the folded ends are at +-x
    lx, ly, lz = (a / MM for a in PACKET)
    Q = P + np.where(z < 10, .5, 0)[..., None] * (np.abs(N[..., 2:3]) > .7)     # the second top looks different
    # waxed kraft: pale brown, slightly translucent stains, crumpled into straight-edged facets
    paper = mix(np.array([.735, .640, .500]), np.array([.670, .565, .420]), smooth(.3, .7, fbm(Q, 45, 91, 3)))
    fibre = fbm(Q, .9, 93, 2)
    paper = paper * (.95 + .10 * fibre)[..., None]
    wax = smooth(.50, .66, fbm(Q, 26, 95, 5))
    paper = mix(paper, paper * np.array([.88, .84, .76]), wax * .7)
    crumple, crease = facets(Q, 97)
    top = np.abs(N[..., 2]) > .7
    card = part == "packet1"
    side = np.where(np.abs(N[..., 0]) > .7, y, x)
    # paper: the ends are folded like an envelope and held by one staple
    a, b = x / (lx / 2), y / (ly / 2) * np.where(z < 10, -1, 1)
    w = .10 * (fbm(Q, 16, 90, 2) - .5)
    flap = smooth(.02, -.02, np.abs(a + w) * .92 - (b + .42 + w))                       # the last flap, pointed
    under = smooth(.02, -.02, np.abs(a) - np.abs(b) - w)
    line = np.maximum(smooth(.035, .005, np.abs(np.abs(a + w) * .92 - (b + .42 + w))),
                      .6 * (1 - flap) * smooth(.03, .005, np.abs(np.abs(a) - np.abs(b) - w)))
    staple = smooth(.65, .35, np.abs(y + 1 + .22 * x)) * smooth(7.5, 7, np.abs(x + 1))
    line, flap = np.where(top, line, 0), np.where(top, .8 * flap + .35 * under, 0)
    seam = np.where(top, 0, smooth(.6, .1, np.abs(side - 9)) * (np.abs(N[..., 0]) > .7))
    staple = np.where(top & ~card, staple, 0)
    edge = np.where(top, np.minimum(lx / 2 - np.abs(x), ly / 2 - np.abs(y)), np.minimum(z, lz - z))
    paper = mix(paper, paper * 1.16, crease * .5)
    paper = mix(paper, paper * .62, np.maximum(line, seam * .7) * .7)
    paper = mix(paper, np.array([.20, .18, .16]), staple * .85)
    # cardboard box of 7.62x39: grey-beige, smooth, a tongue tucked in on one side
    board = np.array([.665, .615, .535]) * (.92 + .13 * fbm(P, 1.3, 191, 2) + .06 * fbm(P, 25, 193, 3))[..., None]
    board = mix(board, board * .80, smooth(.66, .80, fbm(P, .8, 195, 2)) * .5)
    tuck = np.where(top, smooth(.8, .1, np.abs(y - ly / 2 + 4 - .0022 * x ** 2)), 0)
    board = mix(board, board * .5, tuck * .8)
    paper = mix(paper, board, card.astype(float))
    paper = mix(paper, paper * 1.12, smooth(3, .5, edge) * .5)
    paper = paper * np.where(top, 1 - .30 * smooth(3.5, 0, edge), .50 + .50 * smooth(0, lz, z))[..., None]
    height = np.where(inside, .7 * fbm(P, 60, 85, 3), np.where(
        card, .5 * fbm(P, 40, 98, 2) - .3 * tuck, .9 * flap + .9 * crumple + .8 * fbm(Q, 30, 96, 2) + .3 * seam + .4 * staple))
    n = normal_map(height, np.where(inside, 1.0, 3.0))
    col = mix(paper, metal, inside.astype(float))
    # 12.7 mm cartridge: x runs from the base to the tip. B-32: black tip, red ring
    r = part == "round"
    brass = np.array([.62, .46, .22]) * (.80 + .32 * fbm(P, 12, 401, 4))[..., None]
    brass = mix(brass, np.array([.33, .24, .13]), smooth(.55, .75, fbm(P, 9, 403, 5)) * .22)
    shell = mix(brass, np.array([.66, .40, .24]) * (.85 + .25 * fbm(P, 7, 405, 3))[..., None], smooth(105.5, 106.5, x))
    shell = mix(shell, np.array([.09, .07, .05]), np.maximum(smooth(1, .3, np.abs(x - 106)), smooth(1, .4, np.abs(x - 4))) * .8)
    shell = mix(shell, np.array([.50, .07, .05]), smooth(127.5, 128.5, x))
    shell = mix(shell, np.array([.06, .06, .06]), smooth(133.5, 134.5, x))
    col = mix(col, shell, r.astype(float))
    n[r] = (.5, .5, 1)
    col[part == ""], n[part == ""] = (.45, .34, .2), (.5, .5, 1)
    spec, gloss = np.where(inside, .30 * (1 - depth * .6), .10 + .16 * wax), np.where(inside, .45, .30 + .15 * wax)
    return col, n, smdi(np.where(r, np.where(x > 127, .2, .55), spec), np.where(r, .55, gloss))


def tape():
    """Cloth tape. Repeats along the picture."""
    w, h = TEX_SIZE["tape"]
    X, Y = np.meshgrid(np.arange(w) + .5, np.arange(h) + .5)
    a = X / w * 2 * np.pi
    ring_ = lambda r: np.stack([np.cos(a) * r * MM, np.sin(a) * r * MM, Y / 4 * MM], -1)      # noise without a seam
    P = ring_(256 / 2 / np.pi)
    weave = .5 + .25 * np.sin(X * 2 * np.pi / 8) + .25 * np.sin(Y * 2 * np.pi / 8)
    folds = np.abs(fbm(P * (1, 1, .35), 26, 303, 3) - .5)
    crease = smooth(.035, .0, folds)
    edge = np.minimum(np.abs(Y - 6), np.abs(Y - 198)) / 4
    col = mix(np.array([.40, .41, .38]), np.array([.31, .32, .29]), smooth(.3, .7, fbm(P, 30, 301, 4)))
    col = col * (.93 + .10 * weave)[..., None]
    col = mix(col, col * 1.35, crease * .5)
    col = mix(col, np.array([.22, .19, .14]), (.55 * smooth(3, 0, edge) + .35 * smooth(.5, .75, fbm(P, 14, 305, 5)))[..., None][..., 0])
    height, spec, gloss = 1.0 * crease + .12 * weave + .8 * fbm(P, 22, 307, 3), .26 - .1 * crease, np.full(X.shape, .42)
    return col, normal_map(height, 2.2), smdi(spec, gloss)


# --- crate ----------------------------------------------------------------------------------
def pine(X, Y, seed, knots=3, span=(500, 300)):
    """Sawn pine, grain along X. X, Y in mm. Returns colour, height and the knots."""
    P = np.stack([X * MM, Y * MM, np.full(X.shape, seed * .37)], -1)
    rnd = np.random.default_rng(seed)
    long = P * (.12, 1, 1)
    t_ = Y + 26 * (fbm(long, 45, seed, 3) - .5)
    knot = np.zeros(X.shape)
    for _ in range(knots):
        kx, ky, r = rnd.uniform(0, span[0]), rnd.uniform(0, span[1]), rnd.uniform(3, 7)
        d = np.hypot((X - kx) * .75, Y - ky)
        t_ = t_ + np.sign(Y - ky) * -9 * np.exp(-(d / (r * 3)) ** 2)
        knot = np.maximum(knot, smooth(r + .8, r - .8, d))
    # growth rings of uneven width: bend the coordinate before the sine
    t_ = t_ + 30 * (fbm(long * (.5, 1, 1), 38, seed + 3, 3) - .5)
    rings = (.5 + .5 * np.sin(t_ * 2 * np.pi / 8.5)) ** 2.2 * (.25 + .75 * smooth(.35, .65, fbm(long, 24, seed + 7, 2)))
    fibre = fbm(P * (.05, 1, 1), 1.1, seed + 5, 3)
    col = mix(np.array([.800, .665, .435]), np.array([.650, .455, .225]), rings * .50)
    col = col * (.88 + .22 * fibre)[..., None]
    col = mix(col, np.array([.33, .185, .085]), knot * .85)
    return P, col, .12 * rings + .14 * fibre, knot


def aged(P, col, seed, amount=1.0):
    """Handling dirt and grey weathering."""
    grime = smooth(.50, .76, fbm(P, 60, seed + 11, 5)) * amount
    col = mix(col, np.array([.36, .315, .25]), grime * .55)
    marks = smooth(.60, .85, fbm(P * (.35, 1, 1), 9, seed + 13, 6)) * amount
    return mix(col, np.array([.24, .20, .155]), marks * .45)


def wood():
    """Trim sheet: planks, inside of the crate, end grain, steel. Rows as in crate.py."""
    w, h = TEX_SIZE["wood"]
    X, Y = np.meshgrid(np.arange(w) + .5, np.arange(h) + .5)
    P, col, height, _ = pine(X / 2, Y / 2, 21, 7, (512, 280))
    col, power = aged(P, col, 21), np.full(X.shape, 2.0)
    spec, gloss = np.full(X.shape, .10), np.full(X.shape, .25)
    m = (Y >= 560) & (Y < 896)
    P, c, hh, _ = pine(X, Y, 23, 4, (1024, 900))
    c = aged(P, c, 23, .6) * .74
    col[m], height[m], power[m] = c[m], hh[m], 1.0
    m = (Y >= 896) & (Y < 960)
    P = np.stack([X / 2 * MM, Y / 2 * MM, X * 0], -1)
    arcs = .5 + .5 * np.sin(np.hypot(X / 2 - 60 * np.round(X / 120), Y / 2 - 395) * 2 * np.pi / 4)
    c = mix(np.array([.60, .45, .27]), np.array([.40, .27, .145]), arcs * .7) * (.8 + .4 * fbm(P, 1.2, 25, 3))[..., None]
    col[m], height[m] = aged(P, c, 27)[m], (.2 * arcs)[m]
    m = Y >= 960
    rust = smooth(.42, .66, fbm(P, 13, 31, 5))
    c = mix(np.array([.235, .235, .245]), RUST * 1.15, rust * .8) * (.8 + .4 * fbm(P, 3, 33, 3))[..., None]
    col[m], height[m], spec[m], gloss[m] = c[m], (.1 * fbm(P, 3, 35, 3))[m], (.42 - .32 * rust)[m], (.5 - .25 * rust)[m]
    return col, normal_map(height, power), smdi(spec, gloss)


def crate_label(caliber_spec, total, kg):
    """Front board (upper part) and the hardboard lid (lower part)."""
    from crate import FRONT_PX, LID_PX, L, W
    w, h = TEX_SIZE["crate"]
    px_, py = np.meshgrid(np.arange(w) + .5, np.arange(h) + .5)
    # front: y is measured down from the upper edge
    X, Y = (px_ - 512) / FRONT_PX, (8 - py) / FRONT_PX
    P, col, height, _ = pine(X + 300, -Y, 41, 4, (600, 125))
    col = aged(P, col, 41, .8)
    from_end = L / 2 - np.abs(X)
    joint = smooth(14.4, 13.8, from_end) * (np.mod(-Y, 26) > 13)
    joint = joint * smooth(0, .5, np.minimum(np.mod(-Y, 13), 13 - np.mod(-Y, 13)))
    gap = smooth(14.9, 14.3, from_end) * (1 - smooth(0, .8, np.minimum(np.mod(-Y, 13), 13 - np.mod(-Y, 13))))
    col = mix(col, np.array([.47, .315, .165]) * (.75 + .5 * fbm(P, 1.2, 43, 2))[..., None], joint * .85)
    col = mix(col, np.array([.13, .10, .07]), np.maximum(gap, smooth(.5, .1, np.abs(from_end - 14.2))) * .7)
    big, small, bullet, case, extra, lot = caliber_spec[:6]
    model = extra if extra.startswith("ОБР") else ""
    ink = np.zeros(X.shape)
    top = -48 if model else -56
    x = -185 if len(big) < 2 else -192
    cap = 36 if len(big) < 2 else 31                        # has to end before the strap
    x = draw_text(ink, X, Y, big, x, top, cap, .92) - 3
    x = draw_text(ink, X, Y, small, x, top, 19, 1.05) + (1 if small == ",62" else 5)
    x = draw_text(ink, X, Y, bullet, x, top, cap, .92)
    draw_text(ink, X, Y, case, x, top, 19, 1.05)
    if bullet == "СП6":
        ink[(X > -185) & (X < x) & (Y > -67) & (Y < -61)] = 1
    if model:
        draw_text(ink, X, Y, model, -162, -72, 17)
    x = draw_text(ink, X, Y, str(total), -150, -93, 14) + 3
    draw_text(ink, X, Y, "ШТ.", x, -93, 10, 1.1)
    draw_text(ink, X, Y, lot, 112 - text_width(lot, 18) / 2, -45, 18)
    ink = powder_mark(ink, X, Y, caliber_spec, 178, -84, 18)
    # lid: hardboard with the hazard triangle
    U, V = (px_ - 512) / LID_PX, (660 - py) / LID_PX
    lid = py > 320
    R = np.stack([U * MM, V * MM, np.full(U.shape, .9)], -1)
    board = mix(np.array([.640, .515, .345]), np.array([.560, .435, .275]), smooth(.3, .7, fbm(R, 70, 45, 4)))
    board = aged(R, board * (.93 + .14 * fbm(R, 1.4, 47, 2))[..., None], 47, .7)
    col[lid], height[lid] = board[lid], (.10 * fbm(R, 2, 49, 3) + .5 * fbm(R, 90, 48, 2))[lid]
    mark = np.zeros(U.shape)
    tri = np.array([(-62, -40), (18, 0), (-62, 40)])
    for i in range(3):
        a, b = tri[i], tri[(i + 1) % 3]
        d = (b - a) / np.hypot(*(b - a))
        along, across = (U - a[0]) * d[0] + (V - a[1]) * d[1], np.abs(-(U - a[0]) * d[1] + (V - a[1]) * d[0])
        n = np.hypot(*(b - a))
        mark = np.maximum(mark, smooth(1.7, 1.1, across) * smooth(-1, 0, along) * smooth(n + 1, n, along)
                          * smooth(4, 5, np.abs(along - n / 2)))
    # these two are read from the short side
    draw_text(mark, -V, U, "2", -8, -52, 24)
    text = f"{kg} КГ"
    draw_text(mark, -V, U, text, 44, 24, 17)
    ink = np.where(lid, mark, ink)
    Q = np.where(lid[..., None], R, P)
    fade = .55 + .45 * smooth(.20, .45, fbm(Q, 2.4, 51, 3) + .3 * (fbm(Q, 45, 53, 2) - .4))
    col = mix(col, np.array([.085, .078, .07]), ink * fade * .9)
    rim_ = np.where(lid, np.minimum(L / 2 - np.abs(U), W / 2 - np.abs(V)), np.minimum(from_end, -Y))
    col = mix(col, col * .70, smooth(7, 0, rim_) * smooth(.3, .6, fbm(Q, 9, 55, 3)))
    return col, normal_map(height, np.where(lid, LID_PX, FRONT_PX)), smdi(np.full(X.shape, .10), np.full(X.shape, .25))

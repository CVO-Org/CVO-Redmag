"""Minimal writer for Arma's editable P3D format (MLOD)."""
import re
import struct

import numpy as np

import closure
from geometry import corner_normals, face_normal

SHADOW_VOLUME = 1.0e4
GEOMETRY, MEMORY = 1.0e13, 1.0e15
VIEW_GEOMETRY, FIRE_GEOMETRY = 6.0e15, 7.0e15
MOVING = re.compile(r"lid|strap|tape|flap|shade|latch|handle|seal|wire|front|(tin|can|pack|handle)_\d+")


def arma(v):
    return float(v[0]), float(v[2]), float(v[1])        # Z up -> Y up


def tag(name, data):
    return b"\x01" + name.encode() + b"\0" + struct.pack("<I", len(data)) + data


def lod(resolution, mesh=None, materials=None, props=None, mass=None, component=None, points=None,
        penetration="", all_sharp=False, solid=False):
    """materials: material key -> (texture, rvmat). solid: made of closed blocks, told apart by their selections. points: loose points without faces, a list or name -> point."""
    index, pts, normals, faces, uvs, selections = {}, [], [], b"", b"", {}

    def point(p, block=()):
        key = (block, *np.round(p, 6))
        if key not in index:
            index[key] = len(pts)
            pts.append(p)
        return index[key]

    polys = mesh.faces if mesh else []
    corner = corner_normals(mesh, 1 if all_sharp else 45) if mesh else []
    if all_sharp:       # shadow volume: the game draws broken shadows from anything but triangles
        cut = [(f, ns, (0, k, k + 1)) for f, ns in zip(polys, corner) for k in range(1, len(f["p"]) - 1)]
        polys = [{**f, "p": [f["p"][i] for i in t], "uv": [f["uv"][i] for i in t]} for f, _, t in cut]
        corner = [[ns[i] for i in t] for _, ns, t in cut]
    edges, count = {}, 0
    for f, ns in zip(polys, corner):
        assert len(f["p"]) in (3, 4)
        # parts that move on their own share no points, or one would drag the other along
        own = f["sel"] if solid else tuple(s for s in f["sel"] if MOVING.fullmatch(s))
        ids = [point(p, own) for p in f["p"]]
        faces += struct.pack("<I", len(ids))
        for k in range(4):
            if k < len(ids):
                # stored normals point inwards
                normals.append(tuple(-c for c in arma(ns[k])))
                faces += struct.pack("<IIff", ids[k], len(normals) - 1, *f["uv"][k])
                uvs += struct.pack("<ff", *f["uv"][k])
            else:
                faces += struct.pack("<IIff", 0, 0, 0, 0)
        texture, rvmat = (materials or {}).get(f["mat"], ("", penetration))
        faces += struct.pack("<I", 0) + texture.encode() + b"\0" + rvmat.encode() + b"\0"
        n = face_normal(f["p"])
        n = n / np.linalg.norm(n)
        for k in range(len(ids)):
            edges.setdefault(frozenset((ids[k], ids[k - 1])), []).append(n)
        for s in f["sel"] if not component else (component,):
            sel = selections.setdefault(s, (set(), set()))
            sel[0].update(ids)
            sel[1].add(count)
        if "flap" in f["sel"] and not component:        # each point hangs on one bone only
            for i, p in zip(ids, f["p"]):
                selections.setdefault(closure.BONES[closure.section(p[0])], (set(), set()))[0].add(i)
        count += 1
    for p in points or []:
        i = point(np.array(points[p] if isinstance(points, dict) else p, float))
        if isinstance(points, dict):
            selections[p] = ({i}, set())

    out = b"P3DM" + struct.pack("<6I", 28, 256, len(pts), len(normals), count, 0)
    out += b"".join(struct.pack("<3fI", *arma(p), 0) for p in pts)
    out += b"".join(struct.pack("<3f", *n) for n in normals)
    out += faces + b"TAGG"
    limit = np.cos(np.radians(45))
    sharp = [e for e, n in edges.items() if len(e) == 2 and (all_sharp or len(n) != 2 or n[0] @ n[1] <= limit)]
    if sharp:
        out += tag("#SharpEdges#", b"".join(struct.pack("<II", *sorted(e)) for e in sharp))
    for name, (vs, fs) in sorted(selections.items()):
        out += tag(name, bytes(1 if i in vs else 0 for i in range(len(pts)))
                   + bytes(1 if i in fs else 0 for i in range(count)))
    for k, v in (props or {}).items():
        out += tag("#Property#", k.encode().ljust(64, b"\0") + v.encode().ljust(64, b"\0"))
    if mass:
        out += tag("#Mass#", struct.pack("<f", mass / len(pts)) * len(pts))
    out += tag("#UVSet#", struct.pack("<I", 0) + uvs)
    return out + tag("#EndOfFile#", b"") + struct.pack("<f", resolution)


def write(path, lods):
    with open(path, "wb") as f:
        f.write(b"MLOD" + struct.pack("<II", 257, len(lods)) + b"".join(lods))

"""Turns a closed triangle mesh into boxes on the simulation grid.

openEMS's own polyhedron test fills this frame with stray plastic, so the frame is
voxelized here instead: a cell is plastic when its center lies inside the surface.
"""
import numpy as np


def read_ply(path):
    with open(path) as f:
        lines = f.read().splitlines()
    nv = int(next(l for l in lines if l.startswith('element vertex')).split()[2])
    nf = int(next(l for l in lines if l.startswith('element face')).split()[2])
    start = lines.index('end_header') + 1
    verts = np.array([l.split() for l in lines[start:start + nv]], dtype=float)
    faces = np.array([l.split()[1:4] for l in lines[start + nv:start + nv + nf]], dtype=int)
    return verts, faces


def mesh_volume(verts, faces):
    p = verts[faces]
    return abs(np.einsum('ij,ij->i', p[:, 0], np.cross(p[:, 1], p[:, 2])).sum()) / 6


def occupancy(verts, faces, x, y, z):
    """Boolean [nx-1, ny-1, nz-1]: which cells of the grid lines x, y, z have their center inside."""
    # A tiny irrational offset keeps the test rays off the triangle edges
    xc = (x[:-1] + x[1:]) / 2 + 1.2345e-5
    yc = (y[:-1] + y[1:]) / 2 + 2.3456e-5
    zc = (z[:-1] + z[1:]) / 2
    tri = verts[faces]
    hits = {}
    lo = tri[:, :, :2].min(axis=1)
    hi = tri[:, :, :2].max(axis=1)
    i0 = np.searchsorted(xc, lo[:, 0]); i1 = np.searchsorted(xc, hi[:, 0])
    j0 = np.searchsorted(yc, lo[:, 1]); j1 = np.searchsorted(yc, hi[:, 1])
    for t in np.nonzero((i1 > i0) & (j1 > j0))[0]:
        a, b, c = tri[t]
        det = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
        if det == 0:
            continue  # Vertical or zero-area triangle: a vertical ray does not cross it
        px, py = np.meshgrid(xc[i0[t]:i1[t]], yc[j0[t]:j1[t]], indexing='ij')
        u = ((px - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (py - a[1])) / det
        v = ((b[0] - a[0]) * (py - a[1]) - (px - a[0]) * (b[1] - a[1])) / det
        inside = (u >= 0) & (v >= 0) & (u + v <= 1)
        zz = a[2] + u * (b[2] - a[2]) + v * (c[2] - a[2])
        for ii, jj in zip(*np.nonzero(inside)):
            hits.setdefault((i0[t] + ii, j0[t] + jj), []).append(zz[ii, jj])
    occ = np.zeros((len(xc), len(yc), len(zc)), dtype=bool)
    odd = 0
    for (i, j), zs in hits.items():
        zs = sorted(zs)
        if len(zs) % 2:
            odd += 1
            continue
        for k in range(0, len(zs), 2):
            occ[i, j, (zc > zs[k]) & (zc < zs[k + 1])] = True
    return occ, odd


def boxes(occ, x, y, z):
    """Merges the occupied cells into boxes: runs along X, then equal runs along Y, then along Z."""
    layers = []
    for k in range(occ.shape[2]):
        open_rects = {}  # (i0, i1) -> j0 of the rectangle still growing
        rects = set()
        for j in range(occ.shape[1] + 1):
            runs = set()
            if j < occ.shape[1]:
                row = np.concatenate([[False], occ[:, j, k], [False]])
                edges = np.nonzero(row[1:] != row[:-1])[0]
                runs = {(int(edges[m]), int(edges[m + 1])) for m in range(0, len(edges), 2)}
            for run in list(open_rects):
                if run not in runs:
                    rects.add((run[0], run[1], open_rects.pop(run), j))
            for run in runs:
                open_rects.setdefault(run, j)
        layers.append(rects)
    out = []
    growing = {}  # rect -> k0
    for k in range(len(layers) + 1):
        current = layers[k] if k < len(layers) else set()
        for rect in list(growing):
            if rect not in current:
                k0 = growing.pop(rect)
                out.append(([x[rect[0]], y[rect[2]], z[k0]], [x[rect[1]], y[rect[3]], z[k]]))
        for rect in current:
            growing.setdefault(rect, k)
    return out


def cell_volume(occ, x, y, z):
    return float((occ * np.diff(x)[:, None, None] * np.diff(y)[None, :, None] * np.diff(z)[None, None, :]).sum())


def core(occ, wall_cells, bottom_cells, top_cells):
    """The cells a slicer fills with sparse infill: those behind the walls and the top and bottom skins.

    A cell is core when every cell within wall_cells sideways, bottom_cells below and
    top_cells above it is plastic too.
    """
    padded = np.pad(occ, max(wall_cells, bottom_cells, top_cells), constant_values=False)
    m = max(wall_cells, bottom_cells, top_cells)
    inner = padded.copy()
    nx, ny, nz = occ.shape
    for di in range(-wall_cells, wall_cells + 1):
        for dj in range(-wall_cells, wall_cells + 1):
            if di * di + dj * dj > (wall_cells + 0.5) ** 2:
                continue
            inner[m:m + nx, m:m + ny, m:m + nz] &= padded[m + di:m + di + nx, m + dj:m + dj + ny, m:m + nz]
    for dk in range(-bottom_cells, top_cells + 1):
        inner[m:m + nx, m:m + ny, m:m + nz] &= padded[m:m + nx, m:m + ny, m + dk:m + dk + nz]
    return inner[m:m + nx, m:m + ny, m:m + nz]

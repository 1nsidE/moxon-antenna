"""openEMS model of the printed Moxon antenna: frame, cap, RG316 coax and SMA plug, with or without a sleeve balun.

Usage:
    python antenna_sim.py GEOMDIR OUTDIR --len 58 [--open-y 16] [--down] [--engine cpu]

GEOMDIR holds frame.off, feedpoint_cap.off and geom.json exported from the SCAD preset, and sma_cover.off
when the handle end is split.
--len 0 leaves the sleeve out. The sleeve is a tube over the FEP jacket, open towards the
feedpoint at --open-y and shorted to the braid --len mm further down.

It needs only the CSXCAD Python module and the openEMS executable. The round coax is modelled as
a square one with the same impedance: the braid is 2a wide, the sleeve 2b, one cell apart.
"""
import argparse
import json
import pathlib
import subprocess
import sys
import time

import numpy as np
from CSXCAD import ContinuousStructure
from CSXCAD.SmoothMeshLines import SmoothMeshLines

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import voxelize  # noqa: E402

C0 = 299792458.0
EPS0 = 8.8541878128e-12
F0_HZ = 869e6
FC_HZ = 300e6

# Equivalent-impedance square cross-section for RG316 braid + FEP jacket (mm)
BRAID_HALF_WIDTH = 0.835
SLEEVE_HALF_WIDTH = 1.10
# Half-side of a square wire equivalent to 1.3 mm round wire (r / 0.59 / 2)
WIRE_HALF_SIDE = 0.65 / 0.59 / 2
BOX_GROW = 1e-3

# Metal surface across the -X tips (--floor): distances on the shared mesh, and its place (mm)
FLOOR_DISTANCES = [20, 50, 100, 200]
FLOOR_HALF_SIZE = 125
FLOOR_CENTER_Y = -20

# Y coordinates (mm) for exterior common-mode current probes along the spine/handle
COMMON_MODE_Y = [14, 8, 0, -10, -18, -30, -40, -48, -54, -60, -66, -72]


def parse_args():
    parser = argparse.ArgumentParser()
    parser.add_argument('geomdir', type=pathlib.Path)
    parser.add_argument('outdir', type=pathlib.Path)
    parser.add_argument('--len', type=float, default=0)
    parser.add_argument('--open-y', type=float, help='default: where the feedpoint ramp starts')
    parser.add_argument('--down', action='store_true', help='200 mm of cable hanging on from the SMA plug')
    parser.add_argument('--fep', type=float, default=2.1, help='permittivity between braid and sleeve')
    parser.add_argument(
        '--loss', type=float, default=0.015,
        help='loss tangent in the sleeve; includes the copper loss of the thin line',
    )
    parser.add_argument('--eps', type=float, default=2.6)
    parser.add_argument('--tand', type=float, default=0.012)
    parser.add_argument('--infill', type=float, default=0.15)
    parser.add_argument('--res', type=float, default=1.1, help='coarse cell in the antenna, mm')
    parser.add_argument('--bare', action='store_true', help='wire only in free space: no frame, coax or plug')
    parser.add_argument('--refine', type=float, default=1, help='divides every cell size that is not fixed by the coax')
    parser.add_argument('--gap-cells', type=int, default=1, help='cells across the 0.27 mm between braid and sleeve')
    parser.add_argument('--margin', type=float, default=1, help='scales the air around the antenna')
    parser.add_argument(
        '--env', choices=['free', 'cable', 'grip', 'tip', 'plate'],
        help=(
            'surroundings, all on one shared mesh: nothing, 200 mm of cable on the plug, '
            'a hand around the handle, a hand 20 mm beside the element tips, a metal plate 30 mm below'
        ),
    )
    parser.add_argument(
        '--floor', type=float,
        help=(
            'metal surface of 250 x 250 mm across the -X tips, this far from the plastic (mm), as below an antenna '
            'mounted upright; 0 leaves it out but keeps the mesh, for comparison'
        ),
    )
    parser.add_argument('--steps', type=int, default=150000)
    parser.add_argument('--end', type=float, default=1e-5)
    parser.add_argument('--engine', default='cpu')
    parser.add_argument('--tag', default='')
    parser.add_argument('--setup-only', action='store_true')
    return parser.parse_args()


def dielectric_kappa(eps_r, tand):
    """Equivalent conductivity kappa (S/m) at F0_HZ for loss tangent tand."""
    return tand * 2 * np.pi * F0_HZ * EPS0 * eps_r


def snap_to_grid(lines, value):
    """Return the grid line coordinate nearest to value."""
    return float(lines[np.argmin(np.abs(lines - value))])


def place_sma_cover(verts, geom):
    """Undo sma_cover_printable(): stand-up covers are turned back, older ones were only shifted."""
    if geom.get('sma_cover_upright'):
        verts = np.column_stack([-verts[:, 2], verts[:, 1], verts[:, 0]])
    return verts + [geom['sma_cover_x'], geom['h_end_y'], geom['sma_cover_z']]


def read_off_mesh(path):
    """Read an ASCII OFF triangle/polygon mesh and fan-triangulate faces."""
    lines = path.read_text().splitlines()
    num_verts, num_faces = (int(v) for v in lines[1].split()[:2])
    verts = np.array([line.split()[:3] for line in lines[2:2 + num_verts]], float)
    tris = []
    for line in lines[2 + num_verts:2 + num_verts + num_faces]:
        parts = [int(x) for x in line.split()]
        indices = parts[1:1 + parts[0]]
        for k in range(1, len(indices) - 1):
            tris.append((indices[0], indices[k], indices[k + 1]))
    return verts, np.array(tris)


def load_or_build_plastic_cache(geomdir, geom, voxel_step):
    """Voxelize frame + feedpoint cap once on a uniform fine grid and cache as .npz."""
    cache_path = geomdir / f'plastic_{voxel_step}.npz'
    if not cache_path.exists():
        frame_verts, frame_tris = read_off_mesh(geomdir / 'frame.off')
        cap_verts, cap_tris = read_off_mesh(geomdir / 'feedpoint_cap.off')
        # Undo feedpoint_cap_printable()'s 180-deg X flip and shift to seat the cap on the frame
        cap_verts = np.c_[
            cap_verts[:, 0],
            geom['cap_center_y'] - cap_verts[:, 1],
            geom['cap_top_z'] - cap_verts[:, 2],
        ]
        fine_grid = [
            np.arange(
                min(frame_verts[:, axis].min(), cap_verts[:, axis].min()) - 1,
                max(frame_verts[:, axis].max(), cap_verts[:, axis].max()) + 1,
                voxel_step,
            )
            for axis in range(3)
        ]
        if geom.get('has_sma_cover'):
            # The cover never overlaps the frame, so it simply joins it
            cover_verts, cover_tris = read_off_mesh(geomdir / 'sma_cover.off')
            cover_verts = place_sma_cover(cover_verts, geom)
            frame_tris = np.r_[frame_tris, cover_tris + len(frame_verts)]
            frame_verts = np.r_[frame_verts, cover_verts]
        frame_occ, frame_odd = voxelize.occupancy(frame_verts, frame_tris, *fine_grid)
        cap_occ, cap_odd = voxelize.occupancy(cap_verts, cap_tris, *fine_grid)
        print('cap overlapping the frame: %.2f mm3' % ((frame_occ & cap_occ).sum() * voxel_step**3))

        infill_core = voxelize.core(
            frame_occ,
            round(0.9 / voxel_step),
            round(0.6 / voxel_step),
            round(1.0 / voxel_step),
        )
        print(
            'frame %.0f mm3 (model %.0f), cap %.1f (model %.1f), unresolved %d %d'
            % (
                frame_occ.sum() * voxel_step**3,
                voxelize.mesh_volume(frame_verts, frame_tris),
                cap_occ.sum() * voxel_step**3,
                voxelize.mesh_volume(cap_verts, cap_tris),
                frame_odd,
                cap_odd,
            )
        )
        # Material code: 0 = air, 1 = solid shell/cap, 2 = sparse infill core
        material_map = (frame_occ | cap_occ).astype(np.int8) + (infill_core & ~cap_occ)
        np.savez_compressed(
            cache_path,
            m=material_map,
            x=fine_grid[0],
            y=fine_grid[1],
            z=fine_grid[2],
        )
    return np.load(cache_path)


def build_axis_lines(must_lines, fine_zones, lo, hi, coarse_step):
    """Keep `must_lines` exactly, refine within `fine_zones`, and smooth with `coarse_step`."""
    kept = sorted({lo, hi, *must_lines})
    for z0, z1, step in fine_zones:
        for val in np.arange(z0, z1 + step / 2, step):
            if lo < val < hi and min(abs(val - q) for q in kept) > 0.6 * step:
                kept.append(val)
    return np.array(SmoothMeshLines(sorted(kept), coarse_step, 1.35))


def floor_x(geom, distance):
    """X of a metal surface this far outside the plastic at the -X tips."""
    return -geom['A'] / 2 - 4.5 - distance


def build_mesh(geom, args, short_y):
    """Construct the 3D graded FDTD grid (in mm) aligned to wire, coax, sleeve, and cap."""
    A, B, C, _D, E = (geom[k] for k in 'ABCDE')
    wire_z = geom['wire_z']
    coax_z = geom['coax_z']
    a, b = BRAID_HALF_WIDTH, SLEEVE_HALF_WIDTH
    base = WIRE_HALF_SIDE

    wire_band = 3.0
    fine_step = base / args.refine
    coarse_step = args.res / args.refine
    tip_driver_y = E / 2 - B
    tip_reflector_y = E / 2 - B - C

    def wire_lines(center):
        return [center - base, center, center + base]

    gap_mid_offsets = [
        sign * (a + (b - a) * k / args.gap_cells)
        for k in range(1, args.gap_cells)
        for sign in (-1, 1)
    ]

    x_must = [
        *gap_mid_offsets, -b, -a, -base, 0, base, a, b, -1.65, 1.65,
        *wire_lines(-A / 2), *wire_lines(A / 2),
    ]
    x_zones = [
        (-A / 2 - wire_band, -A / 2 + wire_band, fine_step),
        (A / 2 - wire_band, A / 2 + wire_band, fine_step),
        (-6, 6, fine_step),
    ]

    y_must = wire_lines(-E / 2) + wire_lines(E / 2) + [tip_driver_y, tip_reflector_y, args.open_y]
    y_zones = [
        (-E / 2 - wire_band, -E / 2 + wire_band, fine_step),
        (E / 2 - wire_band, E / 2 + wire_band, fine_step),
    ]
    if args.len:
        y_must += [short_y]
        y_zones += [
            (args.open_y - 2.2, args.open_y + 2.2, fine_step),
            (short_y - 1.7, short_y + 1.7, fine_step),
        ]
    if geom.get('has_sma_cover'):
        # Resolve the gap between the plug's collar and its ferrule
        x_must += [geom['collar_x'], geom['ferrule_x'], geom['ferrule_x'] + geom['ferrule_len']]
        x_zones += [(geom['collar_x'] - 1.5, geom['collar_x'] + 3.5, fine_step)]
        y_zones += [(geom['h_end_y'] - 3.5, geom['h_end_y'] + 3.5, fine_step)]
    x_core = build_axis_lines(x_must, x_zones, -A / 2 - 6, A / 2 + 6, coarse_step)
    y_core = build_axis_lines(y_must, y_zones, geom['h_end_y'] - 6, E / 2 + 6, coarse_step)

    z_must = [
        *(coax_z + offset for offset in gap_mid_offsets),
        coax_z - b, coax_z - a, coax_z - a / 2, coax_z, coax_z + a / 2, coax_z + a, coax_z + b,
        *wire_lines(wire_z),
        0, geom['cap_ceiling_z'], geom['cap_top_z'],
    ]
    z_core = build_axis_lines(z_must, [(-1, 8.5, 0.6 / args.refine)], -2, 10, coarse_step)

    air_max_res = C0 / (F0_HZ + FC_HZ) / 1e-3 / 20
    air_margin = args.margin * C0 / F0_HZ / 1e-3 / 4 + 9 * air_max_res
    cable_end_y = geom['h_end_y'] - 188
    y_lo = cable_end_y if (args.down or args.env) else y_core[0]

    hand_tip_x = A / 2 + 20  # Near face of the hand beside the element tips
    if args.env:
        env_x = [*np.arange(hand_tip_x, hand_tip_x + 40.1, 2.5)]
        env_z = [*np.arange(-30, -2, 2.5), *np.arange(12.5, 35.1, 2.5)]
    else:
        env_x, env_z = [], []

    env_y = []
    x_lo, y_hi, z_lo, z_hi = -A / 2 - 6, E / 2 + 6, -2, 10
    if args.floor is not None:
        env_x += [floor_x(geom, distance) for distance in FLOOR_DISTANCES]
        y_lo, y_hi = FLOOR_CENTER_Y - FLOOR_HALF_SIZE, FLOOR_CENTER_Y + FLOOR_HALF_SIZE
        z_lo, z_hi = -FLOOR_HALF_SIZE, FLOOR_HALF_SIZE
        env_y, env_z = [y_lo, y_hi], [z_lo, z_hi]
        x_lo = floor_x(geom, max(FLOOR_DISTANCES))

    X = np.array(SmoothMeshLines([*env_x, x_lo - air_margin, *x_core, A / 2 + 6 + air_margin], air_max_res, 1.35))
    Y = np.array(
        SmoothMeshLines(
            [y_lo - air_margin, *env_y, *([cable_end_y] if (args.down or args.env) else []), *y_core, y_hi + air_margin],
            air_max_res,
            1.35,
        )
    )
    Z = np.array(SmoothMeshLines([*env_z, z_lo - air_margin, *z_core, z_hi + air_margin], air_max_res, 1.35))
    return X, Y, Z, hand_tip_x, cable_end_y


def add_plastic(csx, plastic_cache, voxel_step, grid_axes, args):
    """Map cached fine plastic voxels onto the simulation grid and add merged boxes."""
    petg = csx.AddMaterial('petg', epsilon=args.eps, kappa=dielectric_kappa(args.eps, args.tand))
    sparse = csx.AddMaterial(
        'petg_infill',
        epsilon=1 + args.infill * (args.eps - 1),
        kappa=dielectric_kappa(args.eps, args.tand) * args.infill,
    )

    sub_grid = []
    lookup_indices = []
    for axis_lines, axis_name in zip(grid_axes, 'xyz'):
        cache_lines = plastic_cache[axis_name]
        clipped = axis_lines[(axis_lines > cache_lines[0]) & (axis_lines < cache_lines[-1])]
        sub_grid.append(clipped)
        centers = (clipped[1:] + clipped[:-1]) / 2
        idx = np.clip((centers - cache_lines[0]) // voxel_step, 0, len(cache_lines) - 2).astype(int)
        lookup_indices.append(idx)

    material_grid = plastic_cache['m'][np.ix_(*lookup_indices)]
    cell_volumes = (
        np.diff(sub_grid[0])[:, None, None]
        * np.diff(sub_grid[1])[None, :, None]
        * np.diff(sub_grid[2])
    )
    print(
        'plastic on the grid %.0f mm3, of it infill %.0f; fine voxels %.0f and %.0f'
        % (
            float(((material_grid > 0) * cell_volumes).sum()),
            float(((material_grid == 2) * cell_volumes).sum()),
            (plastic_cache['m'] > 0).sum() * voxel_step**3,
            (plastic_cache['m'] == 2).sum() * voxel_step**3,
        )
    )

    if not args.bare:
        for material, code in ((petg, 1), (sparse, 2)):
            for start, stop in voxelize.boxes(material_grid == code, *sub_grid):
                material.AddBox(start, stop, priority=1)


def add_metal_box(metal, x0, x1, y0, y1, z0, z1, priority=10):
    """Add a PEC box grown slightly so boundary mesh lines are included."""
    metal.AddBox(
        [min(x0, x1) - BOX_GROW, min(y0, y1) - BOX_GROW, min(z0, z1) - BOX_GROW],
        [max(x0, x1) + BOX_GROW, max(y0, y1) + BOX_GROW, max(z0, z1) + BOX_GROW],
        priority=priority,
    )


def add_antenna_and_coax(csx, geom, grid_axes, ramp_y, cable_end_y, args):
    """Add the Moxon antenna wire and (unless --bare) the coax braid, SMA plug, and hanging cable."""
    X, Y, Z = grid_axes
    A, B, C, _D, E = (geom[k] for k in 'ABCDE')
    wire_z = geom['wire_z']
    coax_z = geom['coax_z']
    bend = geom['bend']
    base = WIRE_HALF_SIDE
    tip_driver_y = E / 2 - B
    tip_reflector_y = E / 2 - B - C

    metal = csx.AddMetal('metal')

    def add_wire_box(x0, x1, y0, y1):
        add_metal_box(metal, x0, x1, y0, y1, wire_z - base, wire_z + base)

    def add_wire_bend(sign_x, center_x, center_y, start_deg, stop_deg):
        for angle in np.radians(np.linspace(start_deg, stop_deg, 25)):
            px = sign_x * (center_x + bend * np.cos(angle))
            py = center_y + bend * np.sin(angle)
            add_wire_box(
                snap_to_grid(X, px - base),
                snap_to_grid(X, px + base),
                snap_to_grid(Y, py - base),
                snap_to_grid(Y, py + base),
            )

    # Driver halves, corner bends, tails, and reflector
    for sign_x in (1, -1):
        add_wire_box(sign_x * base, sign_x * (A / 2 - bend), E / 2 - base, E / 2 + base)
        add_wire_bend(sign_x, A / 2 - bend, E / 2 - bend, 0, 90)
        add_wire_box(sign_x * A / 2 - base, sign_x * A / 2 + base, E / 2 - bend, tip_driver_y)
        add_wire_box(sign_x * A / 2 - base, sign_x * A / 2 + base, tip_reflector_y, -E / 2 + bend)
        add_wire_bend(sign_x, A / 2 - bend, -E / 2 + bend, -90, 0)
    add_wire_box(-A / 2 + bend, A / 2 - bend, -E / 2 - base, -E / 2 + base)

    hb_start_snapped = snap_to_grid(Y, geom['hb_start_y'])
    if args.bare:
        return hb_start_snapped

    # Coax braid: straight run along the spine, S-curve up the feedpoint ramp, pigtail to -X driver
    a = BRAID_HALF_WIDTH
    top_y = snap_to_grid(Y, E / 2 - 2)
    hb_start = geom['hb_start_y']
    hb_radius = geom['hb_r']
    plug_end_x = geom['h_tip_x'] - 12

    add_metal_box(metal, -a, a, hb_start_snapped, ramp_y, coax_z - a, coax_z + a)
    ramp_ys = Y[(Y >= snap_to_grid(Y, ramp_y)) & (Y <= top_y)]
    add_metal_box(metal, -a, a, ramp_y, ramp_ys[0], coax_z - a, coax_z + a)
    for y0, y1 in zip(ramp_ys[:-1], ramp_ys[1:]):
        t = np.clip(((y0 + y1) / 2 - ramp_y) / 6, 0, 1)
        center_z = coax_z + (wire_z - coax_z) * t * t * (3 - 2 * t)
        add_metal_box(metal, -a, a, y0, y1, snap_to_grid(Z, center_z - a), snap_to_grid(Z, center_z + a))
    add_metal_box(metal, -a, -base, top_y, E / 2, wire_z, wire_z + base)

    def add_snapped_cube(cx, cy, cz, half_size=1.0):
        bounds = [
            (snap_to_grid(axis, val - half_size), snap_to_grid(axis, val + half_size))
            for axis, val in ((X, cx), (Y, cy), (Z, cz))
        ]
        add_metal_box(metal, *bounds[0], *bounds[1], *bounds[2])

    # Coax around the 90-degree handle bend and up to the SMA port
    for angle in np.radians(np.linspace(0, -90, 90)):
        add_snapped_cube(-hb_radius + hb_radius * np.cos(angle), hb_start + hb_radius * np.sin(angle), coax_z)
    for t in np.linspace(0, 1, 40):
        add_snapped_cube(
            -hb_radius + t * (geom['sma_port_end_x'] + hb_radius),
            geom['h_end_y'],
            coax_z + t * (geom['sma_z'] - coax_z),
        )

    # SMA plug body + mating connector (6.5 mm dia)
    def add_plug_cylinder(x0, x1, radius):
        metal.AddCylinder([x0, geom['h_end_y'], geom['sma_z']], [x1, geom['h_end_y'], geom['sma_z']], radius, priority=10)

    if geom.get('has_sma_cover'):
        ferrule_end = geom['ferrule_x'] + geom['ferrule_len']
        add_plug_cylinder(geom['collar_x'], plug_end_x, 3.25)
        add_plug_cylinder(geom['collar_x'], ferrule_end, geom['neck_dia'] / 2)
        add_plug_cylinder(geom['ferrule_x'], ferrule_end, geom['ferrule_dia'] / 2)
    else:
        add_plug_cylinder(geom['sma_port_end_x'] + 1, plug_end_x, 3.25)

    if args.down:
        cable_x = plug_end_x + 1.5
        add_metal_box(
            metal,
            snap_to_grid(X, cable_x - 1),
            snap_to_grid(X, cable_x + 1),
            cable_end_y,
            geom['h_end_y'],
            snap_to_grid(Z, geom['sma_z'] - 1),
            snap_to_grid(Z, geom['sma_z'] + 1),
        )

    return hb_start_snapped


def add_surroundings(csx, geom, hand_tip_x, env, floor=None):
    """Add optional environmental perturbation (hand phantom or metal plate)."""
    if env in ('grip', 'tip'):
        # Hand tissue model (phone test hand): eps_r = 30, sigma = 0.6 S/m
        hand = csx.AddMaterial('hand', epsilon=30, kappa=0.6)
        if env == 'tip':
            hand.AddBox([hand_tip_x, -30, -30], [hand_tip_x + 40, 30, 35], priority=0)
        else:
            # 40 mm of the straight handle, 20 mm thick, touching the plastic all round
            half_w, thick, y0, y1 = 5.3, geom['thick'], -75, -35
            hand_slabs = (
                ([-half_w - 20, y0, -20], [-half_w, y1, thick + 20]),
                ([half_w, y0, -20], [half_w + 20, y1, thick + 20]),
                ([-half_w, y0, -20], [half_w, y1, 0]),
                ([-half_w, y0, thick], [half_w, y1, thick + 20]),
            )
            for start, stop in hand_slabs:
                hand.AddBox(start, stop, priority=0)
    if floor:
        x = floor_x(geom, floor)
        csx.AddMetal('floor').AddBox(
            [x, FLOOR_CENTER_Y - FLOOR_HALF_SIZE, -FLOOR_HALF_SIZE],
            [x, FLOOR_CENTER_Y + FLOOR_HALF_SIZE, FLOOR_HALF_SIZE],
            priority=10,
        )
    if env == 'plate':
        csx.AddMetal('plate').AddBox([-100, -75, -30], [100, 75, -30], priority=10)


def add_probe(csx, name, p_type, start, stop, norm_dir=None):
    kwargs = {'p_type': p_type} if norm_dir is None else {'p_type': p_type, 'norm_dir': norm_dir}
    csx.AddProbe(name, **kwargs).AddBox(start, stop)


def add_jacket_and_sleeve(csx, geom, Y, hb_start_snapped, ramp_y, short_y, args):
    """Add the RG316 FEP jacket, optional bazooka sleeve tube, and internal sleeve V/I probes."""
    coax_z = geom['coax_z']
    a, b = BRAID_HALF_WIDTH, SLEEVE_HALF_WIDTH

    jacket = csx.AddMaterial('fep', epsilon=2.1, kappa=dielectric_kappa(2.1, 0.0007))
    if not args.bare:
        jacket.AddBox([-b, hb_start_snapped, coax_z - b], [b, ramp_y, coax_z + b], priority=4)

    if not args.len:
        return None

    line_dielectric = csx.AddMaterial('fep_line', epsilon=args.fep, kappa=dielectric_kappa(args.fep, args.loss))
    line_dielectric.AddBox([-b, short_y, coax_z - b], [b, args.open_y, coax_z + b], priority=5)

    sleeve = csx.AddMetal('sleeve')
    for sign in (-1, 1):
        # Zero-thickness PEC walls aligned to the mesh lines
        sleeve.AddBox([sign * b, short_y, coax_z - b], [sign * b, args.open_y, coax_z + b], priority=10)
        sleeve.AddBox([-b, short_y, coax_z + sign * b], [b, args.open_y, coax_z + sign * b], priority=10)
    # Shorting end cap joining sleeve to braid
    sleeve.AddBox([-b, short_y, coax_z - b], [b, short_y, coax_z + b], priority=10)

    # Internal transmission-line voltage and current probes 3 cells inside the open end
    ref_y = Y[np.argmin(np.abs(Y - args.open_y)) - 3]
    ref_idx = int(np.argmin(np.abs(Y - ref_y)))
    gap_mid = (a + b) / 2
    add_probe(csx, 'gap_u', 0, [a, ref_y, coax_z], [b, ref_y, coax_z])
    for probe_name, probe_y in (
        ('gap_i1', (Y[ref_idx - 1] + Y[ref_idx]) / 2),
        ('gap_i2', (Y[ref_idx] + Y[ref_idx + 1]) / 2),
    ):
        add_probe(csx, probe_name, 1, [-gap_mid, probe_y, coax_z - gap_mid], [gap_mid, probe_y, coax_z + gap_mid], 1)
    return ref_y


def add_common_mode_probes(csx, geom):
    """Add exterior current probes along the spine/handle and at the SMA plug."""
    E = geom['E']
    coax_z = geom['coax_z']
    for idx, y_pos in enumerate(COMMON_MODE_Y):
        z_top = coax_z + (1.7 if abs(y_pos + E / 2) > 4 else 1.35)
        add_probe(csx, f'cm{idx}', 1, [-1.7, y_pos, coax_z - 1.7], [1.7, y_pos, z_top], 1)

    plug_probe_x = geom['sma_port_end_x'] - 5
    add_probe(
        csx,
        'cm_plug',
        1,
        [plug_probe_x, geom['h_end_y'] - 5, geom['sma_z'] - 5],
        [plug_probe_x, geom['h_end_y'] + 5, geom['sma_z'] + 5],
        0,
    )


def add_feed_port(csx, geom):
    """Add the 50-ohm lumped feedport across the driver gap and current probes on both driver arms."""
    E = geom['E']
    wire_z = geom['wire_z']
    base = WIRE_HALF_SIDE

    port_lo = [-base, E / 2 - base, wire_z]
    port_hi = [base, E / 2 + base, wire_z]
    csx.AddLumpedElement('R', R=50, ny='x', caps=True).AddBox(port_lo, port_hi, priority=5)
    csx.AddExcitation('exc', exc_type=0, exc_val=[-1, 0, 0]).AddBox(port_lo, port_hi, priority=5)
    csx.AddProbe('ut', p_type=0, weight=-1).AddBox([-base, E / 2, wire_z], [base, E / 2, wire_z])
    csx.AddProbe('it', p_type=1, norm_dir=0).AddBox([0, port_lo[1], wire_z], [0, port_hi[1], wire_z])

    for probe_name, x_pos in (('arm_l', -5), ('arm_r', 5)):
        add_probe(csx, probe_name, 1, [x_pos, E / 2 - 1.2, wire_z - 1.2], [x_pos, E / 2 + 1.2, wire_z + 1.2], 0)


def add_field_dumps(csx, geom, grid_axes):
    """Add frequency-domain NF2FF surface dumps and a wire-plane E-field slice."""
    X, Y, Z = grid_axes
    A, E = geom['A'], geom['E']
    wire_z = geom['wire_z']

    box_lo = [float(axis[10]) for axis in (X, Y, Z)]
    box_hi = [float(axis[-11]) for axis in (X, Y, Z)]
    ff_freqs = np.unique([*range(820, 921, 10), 863, 869, 873]) * 1e6

    for dump_name, dump_type in (('nf2ff_E', 10), ('nf2ff_H', 11)):
        dump = csx.AddDump(
            dump_name,
            dump_type=dump_type,
            dump_mode=1,
            file_type=1,
            frequency=[float(f) for f in ff_freqs],
        )
        for axis in range(3):
            for coord in (box_lo[axis], box_hi[axis]):
                start, stop = list(box_lo), list(box_hi)
                start[axis] = stop[axis] = coord
                dump.AddBox(start, stop)

    csx.AddDump('E_plane', dump_type=10, dump_mode=2, file_type=1, frequency=[F0_HZ]).AddBox(
        [-A / 2 - 40, geom['h_end_y'] - 30, wire_z],
        [A / 2 + 40, E / 2 + 60, wire_z],
    )
    return box_lo, box_hi, ff_freqs


def write_simulation_files(csx, run_dir, args, run_name, ref_y, box_lo, box_hi, ff_freqs):
    """Write csx.xml, openEMS sim.xml, and metadata info.json."""
    csx_path = run_dir / 'csx.xml'
    csx.Write2XML(str(csx_path))
    csx_text = csx_path.read_text()
    csx_body = csx_text[csx_text.index('<ContinuousStructure'):csx_text.index('</ContinuousStructure>') + 22]

    bc_attrs = ' '.join(f'{axis}{side}="PML_8"' for axis in 'xyz' for side in ('min', 'max'))
    sim_xml = (
        f'<?xml version="1.0"?>\n'
        f'<openEMS><FDTD NumberOfTimesteps="{args.steps}" endCriteria="{args.end}" f_max="{F0_HZ + FC_HZ}">'
        f'<Excitation Type="0" f0="{F0_HZ}" fc="{FC_HZ}"/><BoundaryCond {bc_attrs}/></FDTD>\n'
        f'{csx_body}</openEMS>\n'
    )
    (run_dir / 'sim.xml').write_text(sim_xml)

    info = dict(
        vars(args),
        geomdir=str(args.geomdir),
        outdir=str(args.outdir),
        name=run_name,
        ref=None if ref_y is None else float(ref_y),
        ycm=COMMON_MODE_Y,
        lo=box_lo,
        hi=box_hi,
        ff=[float(f) for f in ff_freqs],
    )
    (run_dir / 'info.json').write_text(json.dumps(info))


def main():
    args = parse_args()
    args.down = args.down or args.env == 'cable'
    geom = json.loads((args.geomdir / 'geom.json').read_text())
    if args.floor and args.floor not in FLOOR_DISTANCES:
        sys.exit(f'--floor must be 0 or one of {FLOOR_DISTANCES}')

    ramp_y = round(geom['E'] / 2 - 0.7 - 6, 2)  # Foot of the 6 mm feedpoint ramp
    if args.open_y is None:
        args.open_y = round(ramp_y - 0.33, 2)

    run_name = (
        ('bare' if args.bare else f"L{args.len:g}{'_down' if args.down else ''}")
        + (f'_r{args.refine:g}' if args.refine != 1 else '')
        + (f'_{args.env}' if args.env else '')
        + (f'_floor{args.floor:g}' if args.floor is not None else '')
        + args.tag
    )
    run_dir = args.outdir / run_name
    run_dir.mkdir(parents=True, exist_ok=True)
    short_y = args.open_y - args.len

    voxel_step = 0.25 if args.refine == 1 else 0.125
    plastic_cache = load_or_build_plastic_cache(args.geomdir, geom, voxel_step)

    X, Y, Z, hand_tip_x, cable_end_y = build_mesh(geom, args, short_y)
    csx = ContinuousStructure()
    mesh = csx.GetGrid()
    mesh.SetDeltaUnit(1e-3)
    for axis_name, axis_lines in zip('xyz', (X, Y, Z)):
        mesh.AddLine(axis_name, axis_lines)

    add_plastic(csx, plastic_cache, voxel_step, (X, Y, Z), args)
    hb_start_snapped = add_antenna_and_coax(csx, geom, (X, Y, Z), ramp_y, cable_end_y, args)
    add_surroundings(csx, geom, hand_tip_x, args.env, args.floor)
    ref_y = add_jacket_and_sleeve(csx, geom, Y, hb_start_snapped, ramp_y, short_y, args)
    add_common_mode_probes(csx, geom)
    add_feed_port(csx, geom)
    box_lo, box_hi, ff_freqs = add_field_dumps(csx, geom, (X, Y, Z))

    write_simulation_files(csx, run_dir, args, run_name, ref_y, box_lo, box_hi, ff_freqs)
    print(
        run_name,
        'mesh', len(X), len(Y), len(Z),
        '%.2f M cells' % (len(X) * len(Y) * len(Z) / 1e6),
        'min cell', [round(float(np.diff(axis).min()), 3) for axis in (X, Y, Z)],
        flush=True,
    )

    if args.setup_only:
        sys.exit()

    t0 = time.time()
    with open(run_dir / 'log.txt', 'w') as log:
        rc = subprocess.run(
            ['openEMS', 'sim.xml', f'--engine={args.engine}', '-v'],
            cwd=run_dir,
            stdout=log,
            stderr=subprocess.STDOUT,
        ).returncode
    print(run_name, 'rc', rc, 'in %.0f s' % (time.time() - t0))
    log_lines = (run_dir / 'log.txt').read_text().splitlines()
    highlights = [
        line for line in log_lines
        if 'end-criteria' in line.lower() or 'Speed:' in line[:8] or 'arning' in line or 'rror' in line
    ]
    print('\n'.join(highlights)[-1500:])


if __name__ == '__main__':
    main()

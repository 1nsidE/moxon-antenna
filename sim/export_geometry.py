"""Renders the 869mhz preset frame to STL and saves the wire geometry for the simulation."""
import json, re, subprocess, sys, pathlib
here = pathlib.Path(__file__).parent
root = here.parent
openscad = r"E:\OpenSCAD-2026.10.22-x86-64\openscad.exe"
probe = pathlib.Path(sys.argv[1])
preset = json.load(open(root / 'moxon-frame_v3.json'))['parameterSets']['869mhz']
variants = {'u': {'frame_width': '9', 'rail_width': '1.5'}, 'p': {},
            'c': {'frame_width': '9', 'rail_width': '1.5', 'correction_factor': '1.047'},
            'f': {'frame_width': '9', 'rail_width': '1.5', 'correction_factor': '1.05'},
            'g': {'frame_width': '9', 'rail_width': '1.5', 'correction_factor': '1.05', 'handle_base_length': '20'},
            'h': {'frame_width': '9', 'rail_width': '1.5', 'correction_factor': '1.047', 'handle_base_length': '20'}}
# The current design with the feedpoint cap; "name:factor" on the command line adds a retuned one
cap_design = {'frame_width': '9', 'rail_width': '1.5'}
variants['k'] = dict(cap_design)
only = []
for arg in sys.argv[2:]:
    name, _, factor = arg.partition(':')
    only.append(name)
    if factor:
        variants[name] = {**cap_design, 'correction_factor': factor}


def off_to_ply(off, ply, place=None):
    """place = (center_y, top_z) puts the cap, exported lying on its top, back onto the frame."""
    lines = off.read_text().splitlines()
    assert lines[0].strip() == 'OFF'
    nv, nf = (int(v) for v in lines[1].split()[:2])
    verts = [l.split()[:3] for l in lines[2:2 + nv]]
    if place:
        # Undoes the half turn about X and the shift that feedpoint_cap_printable() applies
        verts = [[x, repr(place[0] - float(y)), repr(place[1] - float(z))] for x, y, z in verts]
    faces = []
    for l in lines[2 + nv:2 + nv + nf]:
        t = l.split(); n = int(t[0]); idx = t[1:1 + n]  # Colours may follow the indices
        for k in range(1, n - 1):  # Fan, in case a face is not a triangle
            faces.append((idx[0], idx[k], idx[k + 1]))
    edges = {}
    for f in faces:
        for a, b in ((f[0], f[1]), (f[1], f[2]), (f[2], f[0])):
            edges[(a, b)] = edges.get((a, b), 0) + 1
    open_edges = sum(1 for (a, b), c in edges.items() if c != 1 or edges.get((b, a), 0) != 1)
    print(ply.name, 'vertices', nv, 'triangles', len(faces), 'open edges', open_edges)
    with open(ply, 'w') as out:
        header = ['ply', 'format ascii 1.0', 'element vertex %d' % nv, 'property double x', 'property double y',
                  'property double z', 'element face %d' % len(faces), 'property list uchar int vertex_indices', 'end_header']
        lines = header + [' '.join(v) for v in verts] + ['3 ' + ' '.join(f) for f in faces]
        out.write('\n'.join(lines) + '\n')


for name, overrides in variants.items():
    if only and name not in only:
        continue
    values = {**preset, **overrides}
    args = []
    for k, v in values.items():
        try:
            float(v)
        except ValueError:
            v = v if v in ('true', 'false') else f'"{v}"'
        args += ['-D', f'{k}={v}']
    # OFF keeps the shared vertices, so the surface stays closed. (OpenSCAD's STL rounds to
    # single precision and loses that; openEMS then fills the mesh with stray plastic.)
    off = here / f'frame_{name}.off'
    r = subprocess.run([openscad, '--backend=manifold', *args, '-o', str(off), str(probe)],
                       capture_output=True, text=True)
    off_to_ply(off, here / f'frame_{name}.ply')
    log = r.stdout + r.stderr
    geom = re.search(r'SIM(\{.*\})', log).group(1)
    (here / f'geom_{name}.json').write_text(geom)
    g = json.loads(geom)
    if name not in ('u', 'p', 'c', 'f', 'g', 'h'):  # Those were exported before the cap existed
        off = here / f'cap_{name}.off'
        subprocess.run([openscad, '--backend=manifold', *args, '-D', 'part="feedpoint_cap"', '-o', str(off), str(probe)],
                       capture_output=True, text=True)
        off_to_ply(off, here / f'cap_{name}.ply', place=(g['cap_center_y'], g['cap_top_z']))
    print(name, geom)
    print([l for l in log.splitlines() if 'WARN' in l.upper()])

"""Local geometry and export API for the FM-1 configurator."""
from concurrent.futures import ThreadPoolExecutor
from functools import lru_cache
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from io import BytesIO, StringIO
from pathlib import Path
from tempfile import TemporaryDirectory
from threading import Lock
from xml.etree import ElementTree as ET
from zipfile import ZipFile, ZIP_DEFLATED
from urllib.parse import parse_qs, urlsplit
import argparse
import base64
import csv
import io
import json
import math
import mimetypes
import re
import subprocess
import sys

import numpy as np
import trimesh

ROOT = Path(__file__).resolve().parents[1]
DESIGN = ROOT / 'designs' / 'case.scad'
PARTS = ('tray','frame','keyboard_insert','transport_lid','bezel','grille','knob','port_cover','tilt_stand','tilt_foot','phone_drawer','drawer_stop')
KNOB_SOCKETS = {'knob_6.13': 'master', 'knob_6.17': 'encoder'}
SAMPLES = ('front_tray_sample','front_frame_sample','rear_tray_sample','rear_frame_sample','tray_sample','frame_sample','rail_sample','port_sample','corner_sample','lid_sample','lid_rail_sample','speaker_sample')
LIMITS = {
    'wall': (2, 3.2, 2.7), 'fit': (.2, .65, .35), 'slide': (.2, .45, .25),
    'roof': (1.4, 2.6, 1.8), 'headroom': (1, 15, 5), 'lid_overlap': (8, 15, 10), 'edge_radius': (.3, 1.5, .7),
    'knob_wall': (1.05, 1.65, 1.35), 'knob_extra': (.8, 3.2, .95),
    'knob_fit': (-.4, .3, -.15), 'knob_texture_angle': (5, 25, 10), 'knurl_angle': (20, 60, 40), 'grille_pitch': (2.8, 4.8, 4.2),
    'grille_opening': (1.3, 3.5, 3.0),
    'bezel_corner': (4, 9, 5.7), 'bezel_press': (.05, .3, .1),
}
CHOICES = {
    'phone_drawer': ('included', 'rear', 'omitted'),
    'tilt_feet': ('included', 'print_in_place', 'omitted'),
    'keyboard_cover': ('included', 'omitted'),
    'knob_pattern': ('fluted', 'diagonal', 'knurled', 'smooth'),
    'bezel_shape': ('rounded', 'cloud', 'bubble'),
    'bezel_badge': ('none', 'blank', 'engraved'),
    'knob_shape': ('cylinder', 'tapered', 'mushroom', 'pedal', 'pointer', 'metal_cap', 'slotted', 'chicken', 'amp_skirt', 'knurled_barrel', 'graduated', 'mw_fine_knurl', 'mw_hex_nut', 'mw_mini_chicken_head', 'mw_6_flute_synth', 'mw_tapered_turret', 'mw_two_tier_step', 'mw_8_point_star', 'mw_12_tooth_cog', 'mw_asymmetric_d_cut', 'mw_octa_faceted_crown'),
    'knob_socket': ('profile', 'encoder', 'master'),
    'knob_mark': ('none', 'side_tab', 'side_groove', 'side_empty', 'triangle', 'dot', 'top_disc', 'radial_line', 'top_ridge', 'top_dots'),
    'grille_style': ('perforated', 'mesh', 'closed', 'pip', 'bezel'),
}
DEFAULTS = {k:v[2] for k,v in LIMITS.items()}
DEFAULTS.update({key: choices[0] for key, choices in CHOICES.items()})
DEFAULTS['bezel_label'] = ''
PALETTE = dict(zip(PARTS, ('#34444b','#516467','#84aba0','#6e9592','#edba6f','#597670','#e58e64','#6e9592','#34444b','#70b7a3','#4d9a8e','#bb773f')))
PALETTE['knob_marker'] = '#fdf2c6'
LOCK = Lock()


def has_marker(options):
    return options['knob_mark'] not in ('none', 'side_empty')


def has_drawer(options):
    return options.get('tilt_feet') in ('included', 'print_in_place') and options.get('phone_drawer') in ('included', 'rear')


def part_selection(names, options):
    for name in names:
        if name == 'keyboard_insert' and options.get('keyboard_cover') == 'omitted':
            continue
        if name in ('tilt_stand', 'tilt_foot') and options.get('tilt_feet') == 'omitted':
            continue
        if name == 'tilt_foot' and options.get('tilt_feet') == 'print_in_place':
            continue
        if name in ('phone_drawer', 'drawer_stop') and not has_drawer(options):
            continue
        yield name


def profile(overrides=None):
    defaults = json.loads((ROOT/'profile.json').read_text())
    overrides = overrides or {}
    if set(overrides)-set(defaults):
        raise ValueError('Unknown FM-1 profile field.')

    def validate(value, template):
        if isinstance(template, list):
            return (isinstance(value, list) and len(value) == len(template)
                    and all(validate(v, t) for v, t in zip(value, template)))
        return type(value) in (int, float) and math.isfinite(value) and abs(value) <= 250

    if not all(validate(v, defaults[k]) for k, v in overrides.items()):
        raise ValueError('Invalid FM-1 profile field or dimension.')
    p = defaults | overrides
    for key in ('body_w','body_d','body_h','corner','foot_h','foot_d','master_bore_d','encoder_bore_d','knob_d','knob_h','port_w','key_h','button_h'):
        if p[key] <= 0:
            raise ValueError(f'{key}: dimension must be positive.')
    if not 0 <= p['port_bottom'] < p['body_h']:
        raise ValueError('Check the rear cutout height.')
    if min(*p['glass'], *p['display'], *p['keyboard'][2:], p['speaker'][2]) <= 0:
        raise ValueError('Opening dimensions must be positive.')
    return p


def settings(data):
    if not isinstance(data,dict) or set(data)-{'options','colors','profile'} or any(not isinstance(v,dict) for v in data.values()):
        raise ValueError('Invalid configuration format.')
    overrides = data.get('options', {}).copy()
    overrides.pop('lid_layout', None)  # Existing variants now use the one-piece lid.
    overrides.pop('bezel_pattern', None)  # Earlier variants used surface texture.
    for key in ('knob_mount', 'shaft_d', 'shaft_flat', 'shaft_depth', 'shaft_fit'):
        overrides.pop(key, None)
    old_shape = overrides.get('bezel_shape')
    if old_shape in ('square','octagonal','soft','custom'):
        overrides['bezel_shape'] = 'rounded'
        if old_shape == 'soft':
            overrides['bezel_corner'] = 7.5
        elif old_shape == 'custom' and type(overrides.get('bezel_corner')) in (float,int):
            overrides['bezel_corner'] = max(4, overrides['bezel_corner'])
    o = DEFAULTS | overrides
    color_overrides = data.get('colors', {}).copy()
    for old, new in (('keys_lid', 'keyboard_insert'), ('panel_lid', 'transport_lid')):
        if old in color_overrides:
            color_overrides.setdefault(new, color_overrides.pop(old))
    colors = PALETTE | color_overrides
    if set(o)!=set(DEFAULTS) or set(colors)!=set(PALETTE):
        raise ValueError('Unknown parameter.')
    for k,(low,high,_) in LIMITS.items():
        if type(o[k]) not in (int,float) or not low <= o[k] <= high:
            raise ValueError(f'{k} outside range {low}–{high}')
    label = o['bezel_label']
    if not isinstance(label,str) or not re.fullmatch(r'[A-Za-z0-9 -]{0,6}',label):
        raise ValueError('Use up to six letters, digits, spaces or hyphens for the badge.')
    o['bezel_label'] = label.strip().upper()
    if any(o[key] not in choices for key, choices in CHOICES.items()):
        raise ValueError('Unknown style.')
    if o['grille_style'] not in ('closed','bezel') and o['grille_pitch'] - o['grille_opening'] < .79:
        raise ValueError('Leave at least 0.8 mm between speaker cover holes.')
    if not all(isinstance(c,str) and re.fullmatch('#[a-fA-F0-9]{6}',c) for c in colors.values()):
        raise ValueError('Invalid color.')
    return o, colors


@lru_cache(maxsize=96)
def mesh(part, config, source_timestamp):
    params = json.loads(config)
    params.pop('split_y', None)
    args = ['openscad','--export-format','asciistl','-o','-']
    for k,v in (params | {'part':part}).items():
        args.extend(['-D', k+'='+json.dumps(v,separators=(',',':'))])
    run = subprocess.run(args+[str(DESIGN)],capture_output=True,timeout=100)
    stderr = run.stderr.decode('utf-8', errors='replace')
    if run.returncode or 'ERROR:' in stderr or not run.stdout:
        raise ValueError(f'OpenSCAD ({part}): '+stderr[-900:])
    m = trimesh.load_mesh(BytesIO(run.stdout), file_type='stl')
    expected_bodies = len(params['port_plugs']) if part=='port_visual' else 2 if part == 'grille' and params.get('grille_style') == 'pip' else 1
    if part == 'tilt_stand' and params.get('tilt_feet') == 'print_in_place':
        expected_bodies = 3
    if part=='knob_marker' and params['knob_mark']=='top_dots':
        expected_bodies = 3
    if not m.is_volume:
        clean_faces(m)
    if not m.is_volume or m.body_count != expected_bodies:
        context = f" ({params['knob_shape']}, {params['knob_mark']}, {params['knob_pattern']})" if part.startswith('knob') else ''
        raise ValueError(f'{part}{context}: mesh failed validation')
    return m


def tilt_parameters(p, o):
    drawer = has_drawer(o)
    y = p['body_d']-(9 if drawer else 12)
    z = -9.9 if drawer else -8.4
    base = 20.8 if drawer else 12.8
    toe = 36.5 if drawer else 25
    contact_y = -o['wall']-o['fit']+4
    angle = math.degrees(math.atan2(toe-z-base, y-contact_y))
    x = p['body_w']/2-22
    socket_offset = p['body_w']/2 + o['wall'] + o['fit'] - 1.675 - 8.5
    return dict(tilt_pivot_x=x, tilt_pivot_y=y, tilt_pivot_z=z, tilt_toe=toe,
                tilt_angle=angle, drawer_stop_offset=socket_offset)


def geometry(o,p,names):
    def build(name):
        params = p | {k:v for k,v in o.items() if (not k.endswith('_pattern') and k not in ('knob_texture_angle','knurl_angle')) or name.startswith('knob')}
        socket = KNOB_SOCKETS.get(name.removesuffix('_mono'))
        if socket:
            params.update(knob_socket=socket, knob_fit=DEFAULTS['knob_fit'])
            name = 'knob_mono' if name.endswith('_mono') else 'knob'
        if not name.startswith('knob'):
            params.pop('knob_shape')
            if not (name.startswith('transport_lid') or name == 'lid_sample'):
                params.pop('knob_mark')
            elif params['knob_mark'] not in ('top_ridge','top_dots'):
                params.pop('knob_mark')
        if name not in ('bezel', 'frame', 'rail_sample'):
            for key in ('bezel_shape', 'bezel_badge', 'bezel_corner'):
                params.pop(key)
        if name != 'bezel':
            params.pop('bezel_label')
        if name in ('tilt_stand','tilt_foot','phone_drawer'):
            params.update(tilt_parameters(p, o))
        return mesh(name,json.dumps(params,sort_keys=True),DESIGN.stat().st_mtime_ns)
    with ThreadPoolExecutor(max_workers=3) as pool:
        return dict(zip(names,pool.map(build,names)))


def knob_rotation(o):
    angle = 0 if o['knob_mark'] in ('top_ridge','top_dots') else math.pi
    return trimesh.transformations.rotation_matrix(angle,[1,0,0])


def clean_faces(mesh):
    mesh.update_faces(mesh.nondegenerate_faces())
    mesh.update_faces(mesh.unique_faces())
    mesh.remove_unreferenced_vertices()


def export_mesh(name, mesh):
    # Match STL precision before cleaning triangles affected by the origin shift.
    mesh.vertices = mesh.vertices.astype(np.float32).astype(np.float64)
    mesh.merge_vertices()
    clean_faces(mesh)
    if not mesh.is_volume:
        raise ValueError(f'{name}: print mesh failed validation')
    return mesh


def print_pose(name,m,o):
    m=m.copy()
    if name=='knob' or name in KNOB_SOCKETS:
        m.apply_transform(knob_rotation(o))
    elif name in ('bezel', 'frame', 'frame_sample', 'front_frame_sample', 'rear_frame_sample', 'rail_sample'):
        m.apply_transform(trimesh.transformations.rotation_matrix(math.pi,[1,0,0]))
    elif name=='tilt_foot':
        m.apply_transform(trimesh.transformations.rotation_matrix(math.pi/2,[0,1,0]))
    elif name=='port_cover':
        m.apply_transform(trimesh.transformations.rotation_matrix(-math.pi/2,[1,0,0]))
    elif name.startswith('transport_lid') or name in ('keyboard_insert', 'lid_sample'):
        m.apply_transform(trimesh.transformations.rotation_matrix(math.pi,[1,0,0]))
    m.apply_translation(-m.bounds[0])
    return export_mesh(name,m)


def fullspectrum_lid(o, p, texture):
    name = 'transport_lid'
    lid = print_pose(name, geometry(o, p, (name,))[name], o)
    flat = (lid.vertices[lid.faces, 2] < 1e-5).all(axis=1)
    if not flat.any():
        raise ValueError('No flat outer face found on the lid.')
    xy = lid.vertices[:, :2]
    face_xy = xy[lid.faces[flat].ravel()]
    uv = .05 + .90 * (xy - face_xy.min(axis=0)) / np.ptp(face_xy, axis=0)
    # The outside is viewed from below in print pose, with the front at high Y.
    uv[:, 1] = 1 - uv[:, 1]
    obj = StringIO()
    obj.write('mtllib transport_lid.mtl\no transport_lid\nusemtl Lid\n')
    np.savetxt(obj, lid.vertices, fmt='v %.9g %.9g %.9g')
    np.savetxt(obj, uv, fmt='vt %.9g %.9g')
    obj.write('vt 0.01 0.01\nvt 0.04 0.01\nvt 0.01 0.04\n')
    background = range(len(uv)+1, len(uv)+4)
    for face, outer in zip(lid.faces + 1, flat):
        indices = face if outer else background
        obj.write('f ' + ' '.join(f'{v}/{t}' for v,t in zip(face, indices)) + '\n')
    result = BytesIO()
    with ZipFile(result, 'w', ZIP_DEFLATED) as archive:
        archive.write(ROOT/'LICENSE','LICENSE')
        archive.writestr('transport_lid.obj', obj.getvalue())
        archive.writestr('transport_lid.mtl', 'newmtl Lid\nKd 1 1 1\nmap_Kd transport_lid.png\n')
        archive.writestr('transport_lid.png', texture)
    return result.getvalue()


def three_mf(items, markers):
    model=ET.Element('model',unit='millimeter',xmlns='http://schemas.microsoft.com/3dmanufacturing/core/2015/02')
    ET.SubElement(model,'metadata',name='LicenseTerms').text=(ROOT/'LICENSE').read_text(encoding='utf-8')
    resources=ET.SubElement(model,'resources')
    base=ET.SubElement(resources,'basematerials',id='1')
    build=ET.SubElement(model,'build')
    offset=0
    gap=5
    plate_width=max(206, *(m.extents[0]+.1 for _,m,_,_ in items))
    next_id = 2

    def add_mesh(name, m, color):
        nonlocal next_id
        obj_id = str(next_id)
        next_id += 1
        index = str(len(base))
        ET.SubElement(base,'base',name=name,displaycolor=color.upper())
        obj=ET.SubElement(resources,'object',id=obj_id,name=name,type='model',pid='1',pindex=index)
        shape=ET.SubElement(obj,'mesh')
        vertices=ET.SubElement(shape,'vertices')
        triangles=ET.SubElement(shape,'triangles')
        for xyz in m.vertices:
            ET.SubElement(vertices,'vertex',dict(zip('xyz',(f'{v:.9g}' for v in xyz))))
        for face in m.faces:
            ET.SubElement(triangles,'triangle',dict(zip(('v1','v2','v3'),map(str,face))))
        return obj_id

    for name,m,color,count in items:
        obj_id = add_mesh(name, m, color)
        bounds = m.bounds
        if name in markers:
            insert, accent = markers[name]
            insert_id = add_mesh('knob_marker', insert, accent)
            group = ET.SubElement(resources, 'object', id=str(next_id), name=name, type='model')
            components = ET.SubElement(group, 'components')
            for child in (obj_id, insert_id):
                ET.SubElement(components, 'component', objectid=child)
            obj_id = str(next_id)
            next_id += 1
            bounds = np.array([np.minimum(bounds[0], insert.bounds[0]),
                               np.maximum(bounds[1], insert.bounds[1])])
        width, depth, _ = bounds[1]-bounds[0]
        columns=max(1, int((plate_width+gap)/(width+gap)))
        for j in range(count):
            x=(j%columns)*(width+gap)
            y=offset+(j//columns)*(depth+gap)
            ET.SubElement(build,'item',objectid=obj_id,transform=f'1 0 0 0 1 0 0 0 1 {x:.4f} {y:.4f} 0')
        offset+=math.ceil(count/columns)*(depth+gap)
    out=BytesIO()
    with ZipFile(out,'w',ZIP_DEFLATED) as z:
        z.writestr('3D/3dmodel.model',ET.tostring(model,encoding='utf-8',xml_declaration=True))
        z.writestr('_rels/.rels','<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="r" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel" Target="/3D/3dmodel.model"/></Relationships>')
        z.writestr('[Content_Types].xml','<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/></Types>')
    return out.getvalue()


def export_name(name, p):
    socket = KNOB_SOCKETS.get(name)
    if socket is None:
        return name
    diameter = p[socket+'_bore_d']
    if p['master_bore_d'] == p['encoder_bore_d']:
        return f'knob_{socket}_{diameter}'
    return f'knob_{diameter}'


def package(o,colors,p,samples=False):
    names = SAMPLES+('bezel','keyboard_insert','grille','port_cover') if samples else tuple(n for n in PARTS if n!='knob')
    names = tuple(part_selection(names, o)) + tuple(KNOB_SOCKETS)
    marked = has_marker(o)
    marker_parts = ('knob_marker', *(n+'_mono' for n in KNOB_SOCKETS)) if marked else ()
    meshes=geometry(o | {'knob_socket':'encoder'},p,names + marker_parts)
    poses={n:print_pose(n,meshes[n],o) for n in names}
    markers = {}
    if marked:
        rotation = knob_rotation(o)
        insert = meshes['knob_marker'].copy().apply_transform(rotation)
        for n in KNOB_SOCKETS:
            base_part = meshes[n].copy().apply_transform(rotation)
            shift = -np.minimum(base_part.bounds[0], insert.bounds[0])
            poses[n] = export_mesh(n,base_part.apply_translation(shift))
            markers[n] = (export_mesh('knob_marker',insert.copy().apply_translation(shift)), colors['knob_marker'])
    groups=[[n] for n in names] if samples else [['tray'],['frame'],['keyboard_insert','transport_lid','port_cover'],['bezel','grille',*KNOB_SOCKETS]]
    if not samples:
        groups.extend([name] for name in ('tilt_stand','tilt_foot','phone_drawer','drawer_stop') if name in names)
        groups = [list(part_selection(group, o)) for group in groups]
    out=BytesIO()
    bom=io.StringIO()
    rows=csv.writer(bom)
    rows.writerow(('part','quantity','color','plate'))
    with ZipFile(out,'w',ZIP_DEFLATED) as z:
        for i,group in enumerate(groups,1):
            items=[]
            for n in group:
                count=len(p['knobs']) if n in KNOB_SOCKETS and not samples else 2 if n=='tilt_foot' or (n=='drawer_stop' and o['phone_drawer']=='rear') else 1
                color=colors.get('knob' if n in KNOB_SOCKETS else n,colors['frame'] if n.startswith(('frame','rail')) else colors['tray'])
                label=export_name(n,p)
                items.append((label,poses[n],color,count))
                rows.writerow((label,count,color,i))
                z.writestr(f'STL/{label}.stl',poses[n].export(file_type='stl'))
                if n in markers:
                    marker, accent = markers[n]
                    z.writestr(f'STL/{label}_marker.stl', marker.export(file_type='stl'))
                    z.writestr(f'STL/{label}_mono.stl', print_pose(n,meshes[n+'_mono'],o).export(file_type='stl'))
                    rows.writerow((label+'_marker',count,accent,i))
            z.writestr(f'3MF/{i:02d}-{"-".join(export_name(n,p) for n in group)}.3mf',three_mf(items, {export_name(n,p):m for n,m in markers.items()}))
        z.writestr('kolory.csv',bom.getvalue())
        z.writestr('wariant.json',json.dumps(dict(options=o,colors=colors,profile=p),indent=2))
        z.writestr('profile.json',json.dumps(p,indent=2))
        z.write(DESIGN,'case.scad')
        z.write(ROOT/'LICENSE','LICENSE')
        guides = ROOT / 'docs' / 'en'
        z.write(guides / 'print-package.md', 'README.md')
        for name in ('slicers.md', 'assembly.md', 'testing.md'):
            z.write(guides / name, name)
    return out.getvalue()


def scene(o,p):
    names = tuple(part_selection(PARTS, o))+('device','screen_glass','port_visual')
    if o['tilt_feet'] == 'print_in_place':
        names += ('tilt_foot',)
    meshes=geometry(o,p,names + (('knob_marker',) if has_marker(o) else ()))
    if o['tilt_feet'] == 'print_in_place':
        meshes['tilt_stand'] = max(meshes['tilt_stand'].split(), key=lambda m: m.volume)
    z=max(4.35 if o['grille_style']=='pip' else 2.55,p['foot_h']+.9)+p['body_h']
    if o['grille_style']=='pip':
        housing, rotor = sorted(meshes['grille'].split(),key=lambda m:m.volume,reverse=True)
        meshes['grille']=housing
        meshes['grille_rotor']=rotor
    tilt = tilt_parameters(p, o)
    foot_offsets = [[s*tilt['tilt_pivot_x'],tilt['tilt_pivot_y'],tilt['tilt_pivot_z']] for s in (-1,1)]
    rear_depth = min(91, p['body_d']-5.5)
    rear_drawer = o['phone_drawer'] == 'rear'
    stop_y = p['body_d']-1.5-rear_depth+12 if rear_drawer else 16.1
    rear_travel = rear_depth-16
    lock_offset = [meshes['phone_drawer'].extents[0]/2-12,
                   p['body_d']+.5-rear_travel, -18.5] if rear_drawer and 'phone_drawer' in meshes else None
    drawer_motion = {'rearTravel': rear_travel} if rear_drawer else {'socketOffset': tilt['drawer_stop_offset']}
    return {n:{'vertices':m.vertices.round(4).tolist(),'faces':m.faces.tolist(),
               'offsets':[[x,y,z] for x,y in p['knobs']] if n in ('knob','knob_marker')
               else foot_offsets if n=='tilt_foot'
               else [[0,stop_y,-18.5]] if n=='drawer_stop' else [[0,0,0]],
               **({'tilt': tilt['tilt_angle']} if n=='tilt_foot' else {}),
               **(drawer_motion if n=='phone_drawer' else {}),
               **({'lockOffset': lock_offset} if n=='drawer_stop' and rear_drawer else {}),
               'bounds':m.bounds.round(4).tolist(),
               **({'pivot':p['speaker'][:2]} if n=='grille_rotor' else {})} for n,m in meshes.items()}


class Handler(BaseHTTPRequestHandler):
    def send(self,data,kind,code=200,filename=None):
        self.send_response(code)
        self.send_header('Content-Type',kind)
        self.send_header('Content-Length',str(len(data)))
        if filename:
            self.send_header('Content-Disposition',f'attachment; filename="{filename}"')
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        assets={'/':'index.html','/app.js':'app.js','/style.css':'style.css','/translations.js':'translations.js'}
        path=urlsplit(self.path).path
        if path=='/LICENSE':
            self.send((ROOT/'LICENSE').read_bytes(),'text/plain; charset=utf-8')
        elif path=='/defaults':
            self.send(json.dumps(dict(options=DEFAULTS,colors=PALETTE,limits=LIMITS,choices=CHOICES,profile=profile())).encode(),'application/json')
        elif path in assets:
            f=ROOT/'web'/assets[path]
            self.send(f.read_bytes(),mimetypes.guess_type(str(f))[0]+'; charset=utf-8')
        else:
            self.send_error(404)

    def do_POST(self):
        route=urlsplit(self.path)
        if route.path not in ('/scene','/export','/samples','/project','/fullspectrum-lid'):
            return self.send_error(404)
        try:
            size=int(self.headers.get('Content-Length','0'))
            artwork = route.path == '/fullspectrum-lid'
            if artwork and parse_qs(route.query).get('printer') != ['U1']:
                raise ValueError('FullSpectrum lid export is available only for Snapmaker U1.')
            if not 0<size<=(6*1024*1024 if artwork else 8192) or self.headers.get_content_type()!='application/json':
                raise ValueError('Expected a JSON configuration.')
            config=json.loads(self.rfile.read(size))
            if artwork:
                if not isinstance(config, dict) or not isinstance(config.get('texture'), str):
                    raise ValueError('Expected a PNG lid texture.')
                texture = base64.b64decode(config.pop('texture'), validate=True)
                if not texture.startswith(b'\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x04\x00\x00\x00\x04\x00'):
                    raise ValueError('Expected a 1024 × 1024 PNG lid texture.')
            o,colors=settings(config)
            p=profile(config.get('profile',{}))
            filename=None
            with LOCK:
                if route.path=='/scene':
                    data=json.dumps(scene(o,p),separators=(',',':')).encode()
                    mime='application/json'
                elif artwork:
                    data = fullspectrum_lid(o, p, texture)
                    mime = 'application/zip'
                    filename = 'FM1-U1-FullSpectrum-lid.zip'
                elif route.path=='/project':
                    from printer_projects import build_projects
                    query=parse_qs(route.query)
                    printer,material,bundle=(query.get(key,[''])[0] for key in ('printer','material','bundle'))
                    with TemporaryDirectory(prefix='fm1-web-export-') as folder:
                        output,=build_projects(printer,material,o,p,Path(folder),bundle=bundle)
                        data=output.read_bytes()
                        filename=output.name
                    mime='application/vnd.ms-package.3dmanufacturing-3dmodel+xml'
                else:
                    data=package(o,colors,p,route.path=='/samples')
                    mime='application/zip'
            self.send(data,mime,filename=filename)
        except (ValueError,TypeError,KeyError,ImportError,RuntimeError,AssertionError,subprocess.TimeoutExpired,OSError) as exc:
            self.send(str(exc).encode(),'text/plain; charset=utf-8',400)


if __name__=='__main__':
    # Share the geometry cache with the native project exporter.
    sys.modules['generator']=sys.modules[__name__]
    parser=argparse.ArgumentParser()
    parser.add_argument('--host',default='127.0.0.1',help='Address to bind the web server to')
    parser.add_argument('--port',type=int,default=18766)
    parser.add_argument('--export',type=Path,help='Write a ZIP instead of starting the server')
    parser.add_argument('--config',type=Path,help='JSON variant with options, colors and profile')
    parser.add_argument('--samples',action='store_true',help='Export fit samples')
    args=parser.parse_args()
    if args.export:
        config=json.loads(args.config.read_text()) if args.config else {}
        o,colors=settings(config)
        data=package(o,colors,profile(config.get('profile',{})),args.samples)
        args.export.write_bytes(data)
        raise SystemExit(0)
    server=ThreadingHTTPServer((args.host,args.port),Handler)
    print(f'FM-1 configurator: http://{args.host}:{server.server_port}/',flush=True)
    server.serve_forever()

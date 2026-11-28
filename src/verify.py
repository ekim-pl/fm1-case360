"""Check the nominal assembly, plug clearance and each archived model."""
import argparse
import json
from itertools import combinations
from math import dist, radians
from io import BytesIO
from pathlib import Path
from xml.etree import ElementTree as ET
from zipfile import ZipFile

import numpy as np
import trimesh

from generator import CHOICES, DEFAULTS, KNOB_SOCKETS, PARTS, geometry, has_marker, print_pose, profile, settings, tilt_parameters


def verify_drawer_foot_clearance():
    p = profile()
    for mode in ('included', 'print_in_place'):
        options = DEFAULTS | {'phone_drawer': 'included', 'tilt_feet': mode}
        meshes = geometry(options, p, ('phone_drawer', 'tilt_foot'))
        drawer, foot = meshes['phone_drawer'], meshes['tilt_foot']
        tilt = tilt_parameters(p, options)
        assert tilt['tilt_toe'] == 36.5
        drawer_positions = [drawer.copy().apply_translation([step*tilt['drawer_stop_offset']/5, 0, 0])
                            for step in range(-10, 11)]
        for side in (-1, 1):
            offset = [side*tilt['tilt_pivot_x'], tilt['tilt_pivot_y'], tilt['tilt_pivot_z']]
            for angle in range(0, 91, 5):
                deployed = foot.copy().apply_transform(trimesh.transformations.rotation_matrix(radians(angle), [1, 0, 0]))
                deployed.apply_translation(offset)
                for position, shifted_drawer in zip(range(-10, 11), drawer_positions):
                    # Fold both feet while the closed side passes a hinge.
                    if angle and abs(position) in (1, 9):
                        continue
                    overlap = trimesh.boolean.intersection([shifted_drawer, deployed], engine='manifold')
                    assert overlap.is_empty or abs(overlap.volume) < .0001, (mode, side, angle, position)


def verify_drawer_stop():
    p = profile()
    meshes = geometry(DEFAULTS, p, ('tilt_stand', 'phone_drawer', 'drawer_stop'))
    stand, drawer, stop = (meshes[n] for n in ('tilt_stand', 'phone_drawer', 'drawer_stop'))
    offset = tilt_parameters(p, DEFAULTS)['drawer_stop_offset']

    def overlap(a, b):
        common = trimesh.boolean.intersection([a, b], engine='manifold')
        return 0 if common.is_empty else abs(common.volume)

    def mounted(x):
        return stop.copy().apply_translation([x, 16.1, -18.5])

    for socket in (-1, 0, 1):
        assert overlap(drawer, mounted(socket*offset)) < .001
        assert overlap(drawer, mounted(socket*offset).apply_translation([0, 0, -.35])) > .1
        for pin_position in np.linspace(-offset, offset, 5):
            travel = pin_position-socket*offset
            assert overlap(stand, drawer.copy().apply_translation([travel, 0, 0])) < .001
            assert overlap(stand, mounted(pin_position)) < .001
    for side in (-1, 1):
        assert overlap(stand, mounted(side*(offset+.5))) > .1


def verify_rear_drawer():
    p = profile()
    for mode in ('included', 'print_in_place'):
        options = DEFAULTS | {'phone_drawer': 'rear', 'tilt_feet': mode}
        meshes = geometry(options, p, ('tilt_stand', 'phone_drawer', 'drawer_stop', 'tilt_foot'))
        drawer, stand, stop, foot = (meshes[n] for n in ('phone_drawer', 'tilt_stand', 'drawer_stop', 'tilt_foot'))
        tilt = tilt_parameters(p, options)
        assert np.allclose(drawer.extents, (80.1, 91, 3.2), atol=.005)
        speaker_access_r = p['speaker'][2]/2 + 1.35 + 2*options['slide']
        web_x = p['speaker'][0] + speaker_access_r + 1
        web = trimesh.creation.box([.5, 4, 3]).apply_translation([web_x, p['speaker'][1], -14.5])
        assert trimesh.boolean.intersection([stand, web], engine='manifold').volume > 5.99
        assert drawer.bounds[1, 0] < tilt['tilt_pivot_x']-foot.extents[0]/2
        travel_limit = 75
        travel_stop = stop.copy().apply_translation([0, 16, -18.5])
        for travel in np.linspace(0, travel_limit, 16):
            for part in (drawer, travel_stop):
                moved = part.copy().apply_translation([0, travel, 0])
                common = trimesh.boolean.intersection([stand, moved], engine='manifold')
                assert common.is_empty or abs(common.volume) < .001, (mode, travel)
        for travel in (-.5, travel_limit+.5):
            moved = travel_stop.copy().apply_translation([0, travel, 0])
            assert trimesh.boolean.intersection([stand, moved], engine='manifold').volume > .1
        for travel, release_direction in ((0, 1), (travel_limit, -1)):
            lock = stop.copy().apply_translation([drawer.extents[0]/2-12, 22+travel, -18.5])
            moved_drawer = drawer.copy().apply_translation([0, travel, 0])
            for part in (moved_drawer, stand):
                common = trimesh.boolean.intersection([part, lock], engine='manifold')
                assert common.is_empty or abs(common.volume) < .001
            lock.apply_translation([0, release_direction*.8, 0])
            assert trimesh.boolean.intersection([stand, lock], engine='manifold').volume > .1
        housing = max(stand.split(), key=lambda mesh: mesh.volume)
        skirt_bounds = trimesh.creation.box([p['body_w']+20, p['body_d']+20, 8])
        skirt_bounds.apply_translation([0, p['body_d']/2, -16.8])
        skirt = trimesh.boolean.intersection([housing, skirt_bounds], engine='manifold')
        for side in (-1, 1):
            offset = [side*tilt['tilt_pivot_x'], tilt['tilt_pivot_y'], tilt['tilt_pivot_z']]
            for angle in range(0, 91, 5):
                rotated = foot.copy().apply_transform(trimesh.transformations.rotation_matrix(radians(angle), [1, 0, 0]))
                rotated.apply_translation(offset)
                common = trimesh.boolean.intersection([skirt, rotated], engine='manifold')
                assert common.is_empty or abs(common.volume) < .001, (mode, side, angle)


def verify_tilt_support_plane():
    p = profile()
    for mode in ('included', 'print_in_place'):
        for drawer in ('included', 'rear', 'omitted'):
            options = DEFAULTS | {'tilt_feet': mode, 'phone_drawer': drawer}
            meshes = geometry(options, p, ('tilt_stand', 'tilt_foot'))
            tilt = tilt_parameters(p, options)
            on_table = trimesh.transformations.rotation_matrix(radians(tilt['tilt_angle']), [1, 0, 0])
            stand = meshes['tilt_stand'].copy().apply_transform(on_table)
            floor = stand.bounds[0, 2]
            bevel = stand.vertices[np.abs(stand.vertices[:, 2]-floor) < .005]
            assert np.ptp(bevel[:, 0]) > p['body_w']/2 and np.ptp(bevel[:, 1]) > 6
            for side in (-1, 1):
                foot = meshes['tilt_foot'].copy()
                foot.apply_transform(trimesh.transformations.rotation_matrix(radians(90), [1, 0, 0]))
                foot.apply_translation([side*tilt['tilt_pivot_x'], tilt['tilt_pivot_y'], tilt['tilt_pivot_z']])
                foot.apply_transform(on_table)
                assert abs(foot.bounds[0, 2]-floor) < .005, (mode, drawer, side)


def verify_front_joint():
    parts = ('front_tray_sample', 'front_frame_sample', 'lid_rail_sample', 'lid_sample')
    for wall, slide in ((2, .2), (2.7, .25), (3.2, .45)):
        options = DEFAULTS | {'wall': wall, 'slide': slide}
        tray, frame, rail, lid = geometry(options, profile(), parts).values()
        for seat, part in ((tray, frame), (rail, lid)):
            assert trimesh.boolean.intersection([seat, part], engine='manifold').volume < .006
            lifted = part.copy().apply_translation([0, 0, .85])
            assert trimesh.boolean.intersection([seat, lifted], engine='manifold').volume > .015


def verify_flat_face():
    for shape in ('rounded', 'cloud', 'bubble'):
        options = DEFAULTS | {'bezel_shape': shape, 'bezel_badge': 'engraved', 'bezel_label': 'FM1'}
        tray, frame, bezel, lid = geometry(options, profile(), ('tray','frame','bezel','transport_lid')).values()
        assert np.allclose([tray.bounds[1, 2], bezel.bounds[1, 2]], frame.bounds[1, 2])
        for a, b in ((tray, frame), (tray, lid), (frame, lid), (frame, bezel)):
            assert trimesh.boolean.intersection([a, b], engine='manifold').volume < .02
        for name, mesh in (('frame', frame), ('bezel', bezel), ('transport_lid', lid)):
            print_pose(name, mesh, options)


def verify_assembly(style):
    p = profile()
    options = DEFAULTS | {'grille_style': style}
    if style == 'pip':
        options['slide'] = .35
    meshes = geometry(options, p, tuple(n for n in PARTS if n != 'drawer_stop') + ('device', 'screen_glass'))
    knob = meshes.pop('knob')
    folding_foot = meshes.pop('tilt_foot')
    tilt = tilt_parameters(p, options)
    for side in (-1, 1):
        offset = [side*tilt['tilt_pivot_x'], tilt['tilt_pivot_y'], tilt['tilt_pivot_z']]
        meshes[f'tilt-foot-{side}'] = folding_foot.copy().apply_translation(offset)
    floor = 3.8 if style == 'pip' else 2
    body_z = max(floor + .55, p['foot_h'] + .9)
    for i, (x, y) in enumerate(p['knobs']):
        meshes[f'knob-{i}'] = knob.copy().apply_translation([x, y, body_z + p['body_h']])
    if 'phone_drawer' in meshes:
        for name, point in (('tray', [0,40,1]), ('tilt_stand', [0,8.6,-19.4])):
            probe = trimesh.creation.box([.12, .12, .12]).apply_translation(point)
            remaining = trimesh.boolean.intersection([probe, meshes[name]], engine='manifold')
            assert remaining.volume > .0016, point
    # Probe each outward tooth and the exterior skin in front of its pocket.
    deck = body_z + p['body_h'] + .25
    wall, fit = options['wall'], options['fit']
    sites = [(x, -fit-wall, 1) for x in range(-60, 61, 20)]
    straight_end = p['body_w']/2 - p['corner']
    spans = [(-straight_end, p['port_x'] - p['port_w']/2, 2),
             (p['port_x'] + p['port_w']/2, straight_end, 4)]
    for start, end, count in spans:
        sites.extend((start + (i+.5)*(end-start)/count, p['body_d']+fit+wall, -1)
                     for i in range(count))
    probes = [([x, y + inward*wall*.54, deck - 3.15], [x, y + inward*.65, deck - 3.15])
              for x, y, inward in sites]
    half_width = p['body_w']/2 + fit + wall
    probes += [([s*(half_width - 1.08), y, deck - 3.15], [s*(half_width - .09), y, deck - 3.15])
               for s in (-1, 1) for y in (14, 30, 46.5, 63, 79)]
    for tooth_point, skin_point in probes:
        tooth = trimesh.creation.box([.12, .12, .12]).apply_translation(tooth_point)
        skin = trimesh.creation.box([.12, .12, .12]).apply_translation(skin_point)
        assert trimesh.boolean.intersection([tooth, meshes['frame']], engine='manifold').volume > .0016, tooth_point
        assert trimesh.boolean.intersection([tooth, meshes['tray']], engine='manifold').volume < .0001, tooth_point
        assert trimesh.boolean.intersection([skin, meshes['tray']], engine='manifold').volume > .0016, skin_point

    for (left, a), (right, b) in combinations(meshes.items(), 2):
        if left == 'device' and right.startswith('knob-'):
            continue  # Three small internal ribs intentionally grip the factory knob.
        if np.any(np.minimum(a.bounds[1], b.bounds[1]) - np.maximum(a.bounds[0], b.bounds[0]) < .0001):
            continue
        overlap = trimesh.boolean.intersection([a, b], engine='manifold')
        if (left, right) == ('tray', 'tilt_stand'):
            # The four side ribs are the only intentional press-fit contacts.
            contacts = [contact for contact in overlap.split() if contact.volume > 1e-6]
            assert len(contacts) == 4, (style, left, right, len(contacts))
            for contact in contacts:
                assert contact.volume > .1
                assert np.max(abs(abs(contact.bounds[:, 0]) - half_width)) < .09
                assert np.all((contact.bounds[:, 2] > 1) & (contact.bounds[:, 2] < 3.7))
        elif (left, right) == ('tray', 'port_cover'):
            # Two friction bumps per side press into the bay walls.
            edges = [p['port_x'] - p['port_w']/2, p['port_x'] + p['port_w']/2]
            contacts = sorted(overlap.split(), key=lambda m: m.bounds[0, 0])
            assert len(contacts) == 4
            for edge, contact in zip(np.repeat(edges, 2), contacts):
                assert contact.volume > .004
                assert np.max(abs(contact.bounds[:, 0] - edge)) < .13
        else:
            assert overlap.volume < .02, (style, left, right, overlap.volume)

    tray, cover = meshes['tray'], meshes['port_cover']
    released = meshes['tilt_stand'].copy().apply_translation([0, 0, -4])
    assert trimesh.boolean.intersection([tray, released], engine='manifold').volume < .01
    assert abs(tray.bounds[1, 1] - cover.bounds[1, 1]) < .001
    for travel in (.8, 2, 5):
        moved = cover.copy().apply_translation([0, travel, 0])
        overlap = trimesh.boolean.intersection([moved, tray], engine='manifold')
        assert overlap.volume < .12, (style, 'rear cover removal', travel)
    pushed = cover.copy().apply_translation([0, -.2, 0])
    assert trimesh.boolean.intersection([pushed, tray], engine='manifold').volume > 1

    for x, z, width, height in p['port_plugs']:
        plug = trimesh.creation.box([width, 14, height])
        plug.apply_translation([x, p['body_d'] + 7 - .01, body_z + z])
        for name in ('tray', 'frame'):
            overlap = trimesh.boolean.intersection([plug, meshes[name]], engine='manifold')
            assert overlap.volume < .001, (style, 'port', x, name, overlap.volume)

    if style == 'pip':
        ring, rotor = sorted(meshes['grille'].split(), key=lambda m: m.volume, reverse=True)
        assert ring.is_volume and rotor.is_volume
        for angle in range(0, 181, 15):
            turn = trimesh.transformations.rotation_matrix(
                np.deg2rad(angle), [0, 0, 1], [*p['speaker'][:2], 0])
            overlap = trimesh.boolean.intersection(
                [ring, rotor.copy().apply_transform(turn)], engine='manifold')
            assert overlap.volume < .001, (style, angle, overlap.volume)
        assert rotor.extents[0] > 2 * (p['speaker'][2] / 2 - 3.55 - .82 + options['slide'] + .18)
    else:
        grille = meshes['grille']

        def bayonet_overlap(angle, drop=0):
            turn = trimesh.transformations.rotation_matrix(
                np.deg2rad(angle - 90), [0, 0, 1], [*p['speaker'][:2], 0])
            moved = grille.copy().apply_transform(turn).apply_translation([0, 0, -drop])
            return trimesh.boolean.intersection([tray, moved], engine='manifold').volume

        access_depth = 6
        for drop in np.arange(0, access_depth + .5, .5):
            assert bayonet_overlap(0, drop) < .02, (style, 'bayonet insertion', drop)
        for angle in range(0, 91, 5):
            assert bayonet_overlap(angle) < .02, (style, 'bayonet turn', angle)
        assert bayonet_overlap(90, 1) > 2, (style, 'bayonet retention')
        assert bayonet_overlap(95) > .5, (style, 'bayonet stop')
    print(f'{style}: złożenie i cztery rezerwy wtyków OK')


def verify_knob_sweeps():
    p = profile()
    pitch = min(dist(a, b) for a, b in combinations(p['knobs'], 2))
    for shape in CHOICES['knob_shape']:
        mark = 'side_tab' if shape == 'chicken' else 'radial_line'
        options, _ = settings({'options': {'knob_shape': shape, 'knob_mark': mark}})
        names = ('knob', 'knob_marker', 'knob_mono') if has_marker(options) else ('knob',)
        meshes = geometry(options, p, names)
        vertices = np.concatenate([m.vertices for m in meshes.values()])
        radial = np.linalg.norm(vertices[:, :2], axis=1)
        frame_radius = (p['knob_d'] + options['knob_fit']) / 2 + options['knob_wall'] + 1.475
        low_band = radial[vertices[:, 2] <= 1.65]
        assert low_band.max() <= frame_radius - .45, shape
        clearance = pitch - 2 * radial.max()
        assert clearance >= 1.599, (shape, clearance)
        for mesh in meshes.values():
            print_pose('knob', mesh, options)
        print(f'{shape}: {clearance:.2f} mm between full-turn envelopes')


def verify_zip(path):
    with ZipFile(path) as package:
        options = json.loads(package.read('wariant.json'))['options']
        errors = package.testzip()
        assert errors is None, errors
        names = set(package.namelist())
        if 'STL/knob.stl' not in names:
            assert {f'STL/{knob}.stl' for knob in KNOB_SOCKETS} <= names
        for name in sorted(names):
            if name.endswith('.stl'):
                m = trimesh.load_mesh(BytesIO(package.read(name)), file_type='stl')
                expected = 2 if name.endswith('/grille.stl') and options['grille_style']=='pip' else 1
                if name.endswith('/tilt_stand.stl') and options.get('tilt_feet') == 'print_in_place':
                    expected = 3
                marker_part = name.startswith('STL/knob') and name.endswith('_marker.stl')
                if marker_part and options.get('knob_mark') == 'top_dots':
                    expected = 3
                assert m.is_volume and m.body_count == expected
                assert np.all(m.bounds[0] >= -.001)
                if not marker_part and name[:-4]+'_marker.stl' not in names:
                    assert np.allclose(m.bounds[0], [0, 0, 0], atol=.001)
                print(f'  {name} {m.extents.round(2).tolist()} mm, {expected} brył(y), siatka zamknięta')
            if not name.endswith('.3mf'):
                continue
            with ZipFile(BytesIO(package.read(name))) as plate:
                model = ET.fromstring(plate.read('3D/3dmodel.model'))
            ns = {'m': model.tag.split('}')[0].lstrip('{')}
            assert model.get('unit') == 'millimeter'
            objs = {obj.get('id'): obj for obj in model.findall('m:resources/m:object', ns)}
            build = model.findall('m:build/m:item', ns)
            assert build
            if name.endswith('-tilt_foot.3mf'):
                assert len(build) == 2
            if 'knob' in name and 'bezel' in name and 'grille' in name:
                assert len(build) == (10 if 'STL/knob.stl' in names else 18)
            def vertices(obj):
                children = obj.findall('m:components/m:component', ns)
                if children:
                    assert len(children) == 2
                    assert {objs[c.get('objectid')].get('name') for c in children} == {obj.get('name'), 'knob_marker'}
                    return np.concatenate([vertices(objs[c.get('objectid')]) for c in children])
                return np.array([[float(v.get(dim)) for dim in 'xyz']
                                 for v in obj.findall('m:mesh/m:vertices/m:vertex', ns)])

            bounds = []
            for item in build:
                points = vertices(objs[item.get('objectid')])
                location = np.array(item.get('transform').split()[-3:], dtype=float)
                bounds.append([points.min(axis=0) + location, points.max(axis=0) + location])
            assert max(np.max(bounds, axis=(0, 1))) < 220
            for a, b in combinations(bounds, 2):
                assert np.any(np.minimum(a[1], b[1]) - np.maximum(a[0], b[0]) <= 0), name
            print(f'  {name}, {len(build)} instancji na płycie')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('archives', type=Path, nargs='*')
    parser.add_argument('--assembly', action='store_true', help='Wymaga pakietu manifold3d')
    parser.add_argument('--knobs', action='store_true', help='Check one marked print per knob shape and rotational clearance')
    args = parser.parse_args()
    if args.knobs:
        verify_knob_sweeps()
    if args.assembly:
        verify_front_joint()
        verify_flat_face()
        verify_drawer_foot_clearance()
        verify_drawer_stop()
        verify_rear_drawer()
        verify_tilt_support_plane()
        for style in ('perforated', 'pip'):
            verify_assembly(style)
    for path in args.archives:
        print(path.name)
        verify_zip(path)

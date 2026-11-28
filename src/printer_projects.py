"""Prepare material-specific 3MF projects without slicing."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory
from zipfile import ZipFile
from xml.etree import ElementTree as ET

from generator import KNOB_SOCKETS, SAMPLES, export_name, geometry, has_marker, part_selection, print_pose, profile, settings
from slicer_profiles import configuration, resolve_profile


MACHINES = {
    'generic-orca': ('orca', 'Custom', 'MyMarlin 0.4 nozzle', 250),
    'S1': ('orca', 'Anycubic', 'Anycubic Kobra S1 0.4 nozzle', 250),
    'U1-orca': ('orca', 'Snapmaker', 'Snapmaker U1 (0.4 nozzle)', 270),
    'Artisan-orca': ('orca', 'Snapmaker', 'Snapmaker Artisan (0.4 nozzle)', 400),
    'S1-next': ('anycubic', 'Anycubic', 'Anycubic Kobra S1 0.4 nozzle', 250),
    'U1': ('snapmaker', 'Snapmaker', 'Snapmaker U1 (0.4 nozzle)', 270),
    'Artisan': ('snapmaker', 'Snapmaker', 'Snapmaker Artisan (0.4 nozzle)', 400),
}
PROJECTS = {
    'Przymiarki': (('Fit samples', SAMPLES + ('bezel','keyboard_insert','grille','port_cover',*KNOB_SOCKETS)),),
    'Komplet': (('01 Tray', ('tray',)), ('02 Faceplate', ('frame',)),
                ('03 Lid and accessories', ('transport_lid','keyboard_insert','port_cover','bezel','grille')),
                ('04 Detachable stand', ('tilt_stand',)),
                ('05 Folding feet', ('tilt_foot','tilt_foot')),
                ('06 Phone drawer', ('phone_drawer','drawer_stop')),
                *((f'Knobs {name.removeprefix("knob_")} mm', (name,)*8) for name in KNOB_SOCKETS)),
}


def apply_process(profile_data, material):
    profile_data.update(layer_height='0.2', wall_loops='4', top_shell_layers='4',
                        bottom_shell_layers='4', enable_support='0',
                        sparse_infill_density='20%' if material == 'PLA' else '25%')
    speeds = (45, 70) if material == 'PLA' else (38, 58)
    for key, speed in zip(('outer_wall_speed','inner_wall_speed'),speeds):
        original = profile_data.get(key)
        profile_data[key] = [str(speed)]*len(original) if isinstance(original,list) else str(speed)


def shelf_layout(entries, paths, extents, bed):
    x = y = 12.
    height = 0.
    items = []
    for name in sorted(entries, key=lambda part:-extents[part][1]):
        w,d,_ = extents[name]
        if x+w>bed-12:
            x=12.
            y+=height+7
            height=0.
        if x+w>bed-12 or y+d>bed-12:
            raise ValueError(f'{name} does not fit this project layout')
        items.append({'path':str(paths[name]),'count':1,'filaments':[1],
                      'pos_x':[float(x)],'pos_y':[float(y)],'pos_z':[0]})
        x+=w+7
        height=max(height,d)
    return items


def build_projects(printer, material, opts, p, destination, *, bundle=None, slicer=None):
    if printer not in MACHINES or material not in ('PLA','PETG'):
        raise ValueError('Choose a supported printer and material.')
    if bundle is not None and bundle not in PROJECTS:
        raise ValueError('Choose fit samples or the complete model.')
    projects = PROJECTS if bundle is None else {bundle: PROJECTS[bundle]}
    projects = {key: [(f'Knobs {KNOB_SOCKETS[items[0]]} {p[KNOB_SOCKETS[items[0]]+"_bore_d"]} mm' if items[0] in KNOB_SOCKETS else name, tuple(part_selection(items, opts))) for name, items in plates]
                for key, plates in projects.items()}
    projects = {key: [(name, items) for name, items in plates if items]
                for key, plates in projects.items()}
    if opts.get('phone_drawer') == 'rear':
        projects = {key: [(name, (*items, 'drawer_stop') if 'drawer_stop' in items else items)
                          for name, items in plates] for key, plates in projects.items()}
    backend, vendor, machine, bed = MACHINES[printer]
    backend_spec=configuration()['backends'][backend]
    system_profiles=Path(backend_spec['config']).expanduser()/'system'
    presets=Path(backend_spec.get('system_profiles',system_profiles)).expanduser()
    filament_vendor, filament_name = {
        'orca': ('OrcaFilamentLibrary', f'Generic {material} @System'),
        'anycubic': (vendor, f'Anycubic {material} @{machine}'),
        'snapmaker': (vendor, f'Generic {material}'),
    }[backend]
    process = {'generic-orca':'0.20mm Standard @MyMarlin',
               'U1-orca':'0.20 Standard @Snapmaker U1 (0.4 nozzle)'}.get(printer, f'0.20mm Standard @{machine}')
    if printer in ('Artisan-orca', 'Artisan'):
        process = f'0.20 Standard @{machine}'
        filament_vendor = vendor
        filament_name = (f'Snapmaker Dual {material}' if backend == 'orca'
                         else f'Snapmaker {material} @Dual')
    files={'machine':(vendor,machine), 'process':(vendor,process),
           'filament':(filament_vendor,filament_name)}
    executable = slicer or backend_spec['executable']
    candidate = Path(executable).expanduser()
    if not candidate.is_file() and shutil.which(str(executable)):
        candidate = Path(shutil.which(str(executable)))
    if not candidate.is_file() or not os.access(candidate,os.X_OK):
        raise ValueError(f'Slicer for {printer} is unavailable. Configure its executable in .local-config.json.')
    exe=str(candidate.resolve())
    outputs=[]
    with TemporaryDirectory(prefix='fm1-project-', dir=destination.parent) as scratch:
        scratch=Path(scratch)
        profile_files={}
        for kind,(profile_vendor,name) in files.items():
            values,_=resolve_profile(presets/profile_vendor/kind/(name+'.json'),backend_spec,kind)
            if kind=='process':
                process_name=f'FM1 Case 360 {material} 0.20 {printer}'
                values.update(name=process_name, print_settings_id=process_name)
                apply_process(values,material)
                if printer == 'U1':
                    # The Snapmaker CLI expects fields omitted by its system process presets.
                    defaults = {'brim_type':'no_brim', 'curr_bed_type':'Textured PEI Plate',
                                'nozzle_diameter':['0.4']*4, 'support_remove_small_overhang':'1'}
                    values = defaults | values
            if kind=='filament' and values.get('filament_type')!=[material]:
                raise ValueError(f'Expected a {material} filament preset')
            path=scratch/f'{kind}.json'
            path.write_text(json.dumps(values))
            profile_files[kind]=path

        names=dict.fromkeys(n for plates in projects.values() for _,items in plates for n in items)
        marked = has_marker(opts)
        sources = {name: name+'_mono' if marked and name in KNOB_SOCKETS else name for name in names}
        parts=geometry(opts | {'knob_socket':'encoder'},p,tuple(sources.values()))
        paths,extents={},{}
        for name,source in sources.items():
            pose=print_pose(name,parts[source],opts)
            paths[name]=scratch/(export_name(name,p)+'.stl')
            extents[name]=pose.extents
            pose.export(paths[name])
        for project,plates in projects.items():
            # Anycubic Slicer Next crashes in CLI mode when a plate has a name.
            plan={'plates':[{'plate_name':name if backend != 'anycubic' else '', 'need_arrange':False,
                             'objects':shelf_layout(items,paths,extents,bed)}
                            for name,items in plates]}
            plan_path=scratch/'plan.json'
            plan_path.write_text(json.dumps(plan))
            target=scratch/f'FM1-Case360-{printer}-{material}-{project}.3mf'
            cli=[exe,'--datadir',str(scratch/'config')]
            env=os.environ|{'APPIMAGE_EXTRACT_AND_RUN':'1'}
            result=subprocess.run(cli+['--load-settings',f"{profile_files['machine']};{profile_files['process']}",
                '--load-filaments',str(profile_files['filament']),'--load-assemble-list',str(plan_path),
                '--export-3mf',str(target)],cwd=scratch,env=env,capture_output=True,text=True,timeout=90)
            if result.returncode:
                raise RuntimeError((result.stdout+result.stderr)[-2200:].strip() or f'Slicer failed for {printer} (exit {result.returncode}).')
            with ZipFile(target) as archive:
                if archive.testzip() is not None:
                    raise RuntimeError('The slicer returned an invalid 3MF archive.')
                model=ET.fromstring(archive.read('Metadata/model_settings.config'))
                counts=[len(pl.findall('model_instance')) for pl in model.findall('plate')]
                if counts!=[len(items) for _,items in plates]:
                    raise RuntimeError('The 3MF is missing one or more parts.')
                cfg=json.loads(archive.read('Metadata/project_settings.config'))
                if cfg['printer_settings_id']!=machine or cfg['filament_type']!=[material]:
                    raise RuntimeError('The slicer returned an unexpected printer or material profile.')
            result=subprocess.run(cli+['--allow-newer-file','--info',str(target)],cwd=scratch,
                                  env=env,capture_output=True,text=True,timeout=90)
            if result.returncode:
                raise RuntimeError((result.stdout+result.stderr)[-2200:].strip() or f'Slicer could not reopen the 3MF (exit {result.returncode}).')
            if result.stdout.count('manifold = yes')!=sum(len(items) for _,items in plates):
                raise RuntimeError('One or more parts failed mesh validation in the slicer.')
            outputs.append(target.replace(destination/target.name))
    return outputs


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('printer', choices=MACHINES)
    parser.add_argument('material', choices=('PLA','PETG'))
    parser.add_argument('destination',type=Path)
    parser.add_argument('--slicer',help='Path to the slicer executable or AppImage')
    parser.add_argument('--config',type=Path,help='Variant JSON exported by the Case 360 generator')
    args=parser.parse_args()
    args.config=json.loads(args.config.read_text()) if args.config else {}
    args.destination=args.destination.resolve()
    args.destination.mkdir(parents=True,exist_ok=True)
    opts,_=settings(args.config)
    p=profile(args.config.get('profile',{}))
    for output in build_projects(args.printer,args.material,opts,p,args.destination,slicer=args.slicer):
        print(output.name,flush=True)

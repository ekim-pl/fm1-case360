"""Render current Case 360 geometry as product views from the local generator."""
from pathlib import Path
from urllib.request import Request, urlopen
import argparse
import json
import sys

import bpy
from mathutils import Vector


OUT = Path(__file__).resolve().parents[1] / "visualizations"
API = "http://127.0.0.1:18766"
OPTIONS = {
    "knob_shape": "amp_skirt",
    "knob_pattern": "fluted",
    "knob_mark": "top_disc",
    "bezel_shape": "cloud",
    "bezel_badge": "engraved",
    "bezel_label": "FM1",
    "grille_style": "mesh",
}
COLORS = {
    "tray": "#F0E8DA",
    "frame": "#485F87",
    "keyboard_insert": "#2E4266",
    "transport_lid": "#34485F",
    "bezel": "#87A3D4",
    "grille": "#263B59",
    "knob": "#18293D",
    "knob_marker": "#D7A150",
    "port_cover": "#7391BC",
}
PARTS = {
    "play": {"tray", "frame", "device", "screen_glass", "bezel", "grille", "knob", "knob_marker", "port_visual"},
    "transport": {"tray", "frame", "device", "screen_glass", "bezel", "grille", "knob", "knob_marker", "transport_lid", "keyboard_insert", "port_visual"},
    "rear": {"tray", "frame", "device", "screen_glass", "bezel", "grille", "knob", "knob_marker", "transport_lid", "keyboard_insert", "port_visual"},
    "underside": {"tray", "frame", "device", "screen_glass", "bezel", "grille", "knob", "knob_marker", "port_visual"},
    "exploded": {"tray", "frame", "device", "screen_glass", "bezel", "grille", "knob", "knob_marker", "transport_lid", "keyboard_insert", "port_visual"},
}


def get_scene():
    defaults = json.load(urlopen(API + "/defaults", timeout=20))
    defaults["options"].update(OPTIONS)
    defaults["colors"].update(COLORS)
    config = {key: defaults[key] for key in ("options", "colors", "profile")}
    request = Request(
        API + "/scene",
        data=json.dumps(config).encode(),
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    with urlopen(request, timeout=180) as response:
        return json.load(response), config["profile"]


def srgb_component(value):
    value = int(value, 16) / 255
    return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4


def make_material(name, hex_color, roughness=0.32, metallic=0.04):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*[srgb_component(hex_color[i:i + 2]) for i in (1, 3, 5)], 1)
    mat.use_nodes = True
    shader = next(node for node in mat.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    shader.inputs["Base Color"].default_value = mat.diffuse_color
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metallic
    if "Coat Weight" in shader.inputs:
        shader.inputs["Coat Weight"].default_value = 0.15
    return mat


def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for block in bpy.data.materials:
        bpy.data.materials.remove(block)
    for block in bpy.data.meshes:
        if block.users == 0:
            bpy.data.meshes.remove(block)


def build_meshes(data, profile, colors):
    material = {
        "tray": make_material("Case • warm ivory", colors["tray"]),
        "frame": make_material("Faceplate • slate blue", colors["frame"]),
        "keyboard_insert": make_material("Keyboard cover • midnight blue", colors["keyboard_insert"]),
        "transport_lid": make_material("Transport cover • warm ivory", colors["transport_lid"]),
        "bezel": make_material("Screen bezel • periwinkle", colors["bezel"]),
        "grille": make_material("Speaker grille • navy", colors["grille"], 0.48),
        "knob": make_material("Knobs • dark anodized", colors["knob"], 0.26, 0.18),
        "knob_marker": make_material("Knob markers • brass", colors["knob_marker"], 0.25, 0.38),
        "port_cover": make_material("Port cover • blue", colors["port_cover"]),
        "device": make_material("FM‑1 • ivory", "#EEE8DC", 0.38),
        "device_keys": make_material("FM‑1 keys • blue", "#586C96", 0.32),
        "device_feet": make_material("Rubber feet", "#25272B", 0.78),
        "screen_glass": make_material("Display glass", "#11151E", 0.19, 0.08),
        "port_visual": make_material("Rear connectors", "#171D25", 0.27, 0.22),
    }
    center_y = (data["tray"]["bounds"][0][1] + data["tray"]["bounds"][1][1]) / 2
    keyboard = profile["keyboard"]
    buttons = profile["buttons"]
    base = max(2.55, profile["foot_h"] + 0.9)
    body_top = base + profile["body_h"]
    objects = {name: [] for name in data}

    for name, part in data.items():
        offsets = part["offsets"]
        for index, source_offset in enumerate(offsets):
            mesh = bpy.data.meshes.new(f"{name}_{index + 1:02d}_mesh")
            mesh.from_pydata(part["vertices"], [], part["faces"])
            mesh.update()
            obj = bpy.data.objects.new(f"{name}_{index + 1:02d}", mesh)
            bpy.context.collection.objects.link(obj)
            obj["fm1_part"] = name
            if name == "device":
                for mat in (material["device"], material["device_keys"], material["device_feet"]):
                    mesh.materials.append(mat)
                for polygon in mesh.polygons:
                    c = polygon.center
                    if c.z < base - 0.35:
                        polygon.material_index = 2
                    elif c.z > body_top + 0.15 and (
                        abs(c.x - keyboard[0]) < keyboard[2] / 2 + 1
                        and keyboard[1] - keyboard[3] / 2 - 4 < c.y < keyboard[1] + keyboard[3] / 2 + 4
                        or any(abs(c.x - b[0]) < b[2] / 2 + 1 and abs(c.y - b[1]) < b[3] / 2 + 1 for b in buttons)
                    ):
                        polygon.material_index = 1
                    else:
                        polygon.material_index = 0
            else:
                mesh.materials.append(material[name])
            for polygon in mesh.polygons:
                polygon.use_smooth = True

            x, y, z = source_offset
            obj["fm1_base_location"] = (x, y - center_y, z - 15)
            obj.location = obj["fm1_base_location"]
            objects[name].append(obj)
    return objects


def look_at(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat("-Z", "Y").to_euler()


def setup_world():
    scene = bpy.context.scene
    scene.unit_settings.system = "METRIC"
    scene.unit_settings.length_unit = "MILLIMETERS"
    scene.unit_settings.scale_length = 0.001
    engines = [item.identifier for item in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    engine = next((name for name in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE", "CYCLES") if name in engines), None)
    if engine is None:
        raise RuntimeError(f"No supported Blender render engine found: {engines}")
    try:
        scene.render.engine = engine
    except TypeError as error:
        raise RuntimeError(f"Could not select render engine {engine}: {error}") from error
    if engine.startswith("BLENDER_EEVEE") and hasattr(scene, "eevee"):
        scene.eevee.taa_render_samples = 48
    elif engine == "CYCLES":
        scene.cycles.samples = 24
    scene.render.resolution_x = 1600
    scene.render.resolution_y = 1200
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGB"
    scene.render.film_transparent = False
    scene.view_settings.view_transform = "AgX"
    scene.render.image_settings.compression = 90
    looks = [item.identifier for item in bpy.types.ColorManagedViewSettings.bl_rna.properties["look"].enum_items]
    if "AgX - Medium High Contrast" in looks:
        scene.view_settings.look = "AgX - Medium High Contrast"
    world = bpy.data.worlds.new("Soft cool studio")
    scene.world = world
    world.use_nodes = True
    background = next(node for node in world.node_tree.nodes if node.type == "BACKGROUND")
    background.inputs["Color"].default_value = (0.73, 0.78, 0.86, 1)
    background.inputs["Strength"].default_value = 0.8
    scene.render.filepath = str(OUT)


def area_light(name, location, target, power, size, color):
    data = bpy.data.lights.new(name, "AREA")
    data.energy = power
    data.shape = "DISK"
    data.size = size
    data.color = color
    obj = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(obj)
    obj.location = location
    look_at(obj, target)
    return obj


def set_lighting(target, underside=False):
    for obj in [o for o in bpy.context.scene.objects if o.type == "LIGHT"]:
        bpy.data.objects.remove(obj, do_unlink=True)
    if underside:
        area_light("Key • underside", (130, -80, -180), target, 1000, 150, (0.79, 0.86, 1.0))
        area_light("Fill • underside", (-160, 80, -100), target, 780, 190, (1.0, 0.82, 0.62))
        area_light("Rim • underside", (0, 180, -45), target, 900, 120, (0.72, 0.82, 1.0))
    else:
        area_light("Key • softbox", (140, -115, 235), target, 1250, 180, (1.0, 0.88, 0.73))
        area_light("Fill • softbox", (-165, -5, 120), target, 900, 200, (0.73, 0.83, 1.0))
        area_light("Rim • edge", (0, 150, 185), target, 1100, 145, (0.82, 0.88, 1.0))


def add_camera(name, target, direction, scale):
    data = bpy.data.cameras.new(name)
    data.type = "ORTHO"
    data.ortho_scale = scale
    camera = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(camera)
    direction = Vector(direction).normalized()
    camera.location = Vector(target) + direction * 370
    look_at(camera, target)
    bpy.context.scene.camera = camera
    return camera


def add_ground(z):
    bpy.ops.mesh.primitive_plane_add(size=700, location=(0, 0, z))
    ground = bpy.context.object
    ground.name = "Studio floor"
    ground.data.materials.append(make_material("Studio floor • pale grey", "#BBC7D4", 0.82))
    return ground


def render_view(objects, name, target, direction, scale, shown, floor_z=None, underside=False, exploded=False):
    scene = bpy.context.scene
    spread = {"tray": -18, "grille": -31, "grille_rotor": -31, "frame": 20,
              "knob": 31, "knob_marker": 31, "bezel": 36, "transport_lid": 72,
              "keyboard_insert": 42, "port_cover": 20}
    for part, instances in objects.items():
        for obj in instances:
            obj.hide_render = part not in shown
            x, y, z = obj["fm1_base_location"]
            fan = -34 if exploded and part == "keyboard_insert" else 22 if exploded and part == "transport_lid" else 34 if exploded and part == "port_cover" else 0
            extra_z = spread.get(part, 0) - 13 if exploded else 0
            obj.location = (x, y + fan, z + extra_z)
    for obj in [o for o in scene.objects if o.type in {"CAMERA", "MESH"} and o.name == "Studio floor"]:
        bpy.data.objects.remove(obj, do_unlink=True)
    if floor_z is not None:
        add_ground(floor_z)
    set_lighting(target, underside)
    add_camera(name + " camera", target, direction, scale)
    scene.render.filepath = str(OUT / f"{name}.png")
    bpy.ops.render.render(write_still=True)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--hide-device", action="store_true", help="Render the case without the FM-1")
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    OUT.mkdir(parents=True, exist_ok=True)
    data, profile = get_scene()
    clear_scene()
    setup_world()
    if args.hide_device:
        for name in ("device", "screen_glass", "port_visual"):
            data.pop(name, None)
    objects = build_meshes(data, profile, COLORS)
    target = (0, 0, 6)

    renders = [
        ("01-playing", target, (0.72, -1.45, 1.0), 260, PARTS["play"], -15.3, False, False),
        ("02-transport-cover", target, (0.42, -0.85, 1.8), 260, PARTS["transport"], -15.3, False, False),
        ("03-rear-ports-open", target, (-0.08, 1.6, 0.85), 245, PARTS["rear"], -15.3, False, False),
        ("04-underside-speaker", target, (0.35, -0.65, -1.9), 250, PARTS["underside"], None, True, False),
        ("05-exploded-parts", target, (0.72, -1.45, 0.9), 300, PARTS["exploded"], None, False, True),
        ("06-inside-tray", (0, 0, -1), (0.3, -0.55, 1.8), 245, {"tray", "grille"}, None, False, False),
        ("07-controls-detail", (-18, 13, 12), (0.72, -1.45, 0.85), 155, PARTS["play"], None, False, False),
    ]
    for name, view_target, direction, scale, shown, floor, underside, exploded in renders:
        render_view(objects, name, view_target, direction, scale, shown, floor, underside, exploded)

    bpy.context.scene.render.filepath = str(OUT / "FM1-Case360-visualizations")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "FM1-Case360-visualizations.blend"))
    print("Saved Case 360 visualization project and seven PNG renders to", OUT)


if __name__ == "__main__":
    main()

# FM-1 Case 360 visualizations

Seven 1600 × 1200 renders use meshes fetched from the running Case 360 generator. The example finish uses a warm ivory tray, blue faceplate, navy one-piece transport cover, cloud screen bezel with an engraved `FM1` badge, fluted amplifier-style knobs with brass markers, and a square speaker mesh.

| Image | View |
| --- | --- |
| `01-playing.png` | FM-1 installed for playing, with the controls exposed. |
| `02-transport-cover.png` | One-piece transport cover installed. |
| `03-rear-ports-open.png` | Rear connectors kept accessible with the transport cover on. |
| `04-underside-speaker.png` | Bottom speaker opening and grille. |
| `05-exploded-parts.png` | Exploded arrangement of the case and removable parts. |
| `06-inside-tray.png` | Tray interior and speaker seat, without the FM-1 body. |
| `07-controls-detail.png` | Close view of the knobs, display bezel, and buttons. |

The editable Blender scene is `FM1-Case360-visualizations.blend`. To regenerate the
renders, start the [configurator](../README.md#run-with-docker) on its default
port. Then run Blender from the project root.

```sh
/path/to/blender --background --factory-startup --python src/render.py
```

Append `-- --hide-device` to render the case without the instrument body,
screen glass, and rear connectors.

The script reads the generator API at `http://127.0.0.1:18766/` and overwrites
the PNGs and Blender scene in this directory.

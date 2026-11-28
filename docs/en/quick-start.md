# Configure and download your first case

1. Drag the model to rotate it. Use the view buttons to inspect the keyboard,
   transport lid, rear ports, underside and assembly. The cover toggles and
   **Turn knobs** slider let you check the preview.
2. Customize colors, profiles and accessories under **Finish and style**.
   Tune clearances under **Fit and dimensions**. To use your own measurements,
   edit the JSON in **FM-1 unit measurements** and click **Apply profile**.
   See [Measure your FM-1](measurements.md) for the profile fields.
3. Under **Print project**, select **Universal ZIP** and **Fit samples**,
   then click **Download**. Wait for OpenSCAD to generate the meshes. Print
   the samples, check their fit, tune your settings, then choose **Complete
   model** from the same panel.
4. Extract the ZIP. Keep `wariant.json` to reproduce your settings. Select that
   extracted file under **Load a saved variant** to restore them in the browser.

| ZIP entry | Purpose |
| --- | --- |
| `STL/` | Individual parts in starting print orientations. Use the quantities in the parts list. |
| `3MF/` | Geometry plates for import into a slicer. The number of plates depends on the selected accessories. |
| `kolory.csv` | Parts list with quantities, colors and plate numbers. |
| `wariant.json`, `profile.json` | Complete variant settings and the separate measurement profile. |
| `case.scad` | OpenSCAD source. Use the `part` field in Customizer to select a part. |
| `README.md` | Index of the enclosed printing guides. |

## Export from the terminal

```sh
./start --samples --export fit-samples.zip
./start --export case.zip
./start --config wariant.json --export my-variant.zip
./.venv/bin/python src/verify.py fit-samples.zip
```

## Troubleshooting

- If the extracted scripts lack execute permission, run `sh setup` and
  `sh start`.
- If setup reports a missing `venv` or `ensurepip`, install `python3-venv`
  and rerun `./setup`.
- If the page loads but geometry generation fails, run `openscad --version`
  in the same terminal. Fix the OpenSCAD installation or PATH if this fails.
- If the browser cannot display the scene, check WebGL and hardware
  acceleration, or use the terminal export.
- If a printer-specific 3MF export fails, check the slicer paths and presets in the [slicer guide](slicers.md). Universal ZIP also lets you assign printer presets in your slicer.

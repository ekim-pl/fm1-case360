# Configure the enclosure

## Configure and download

1. Drag the model to rotate it. Use the view buttons to inspect the keyboard,
   transport lid, rear ports, underside and assembly. The cover toggles and
   **Turn knobs** slider let you check the preview.
2. Customize colors, profiles and accessories under **Finish and style**.
   Tune clearances under **Fit and dimensions**. To use your own measurements,
   edit the JSON in **FM-1 unit measurements** and click **Apply profile**.
   See [Measure your FM-1](measure.html) for the profile fields.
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
| `README.md` | English project guide and assembly instructions. |

### Export from the terminal

```sh
./start --samples --export fit-samples.zip
./start --export case.zip
./start --config wariant.json --export my-variant.zip
./.venv/bin/python src/verify.py fit-samples.zip
```

### Troubleshooting

- If the extracted scripts lack execute permission, run `sh setup` and
  `sh start`.
- If setup reports a missing `venv` or `ensurepip`, install `python3-venv`
  and rerun `./setup`.
- If the page loads but geometry generation fails, run `openscad --version`
  in the same terminal. Fix the OpenSCAD installation or PATH if this fails.
- If the browser cannot display the scene, check WebGL and hardware
  acceleration, or use the terminal export.
- If a printer-specific 3MF export fails, check the slicer paths and presets
  below. Universal ZIP also lets you assign printer presets in your slicer.

### Folding feet

The **Folding feet** option exports a detachable `tilt_stand.stl` and two
recessed rear feet. Lower the assembled case into the stand's 6 mm collar
from above, as when fitting the transport lid to the opposite side. The
collar and base share one continuous outer wall. Four
friction ribs hold it in place. Pull the stand straight down to remove it.
The same tray fits both stand versions and can also be used on its own.
The stand adds 12.8 mm below the tray when the phone drawer is omitted.
With the feet deployed, the front bevel provides a bearing surface about
6 mm deep on the same plane as both foot tips. The bevel follows the angle
of each stand version.
The **Tilted** view shows the instrument with both feet deployed. On the stock
profile the angle is about 14° without a drawer and 16.5° with one.
**Underside** shows the folded position. The complete
print set includes two copies of the same foot. Choose **Omitted** for the
original tray depth.

For the **With feet** option, use one M3 × 22 mm socket-head screw and a
locknut per foot as the pivot.
With the phone drawer removed, place the foot between its mounts and align the
three holes. Feed the screw through the underside access slot from the center
of the stand toward the side. Fit the locknut from underneath and use a short
hex key to hold the screw. Tighten just enough to take up sideways play while
still allowing rotation, then install the phone drawer if included.
The printed spring clicks into either position. When the foot is deployed,
its heel transfers the load into a fixed stop in the stand. Lift the back of
the case before folding the feet. Use removable supports in the pockets, clear
the spring slots and the 3.3 mm pivot holes, and check the snap and stability
on the print before use.

Use the toe recesses to pull the feet out from below. With the instrument tray
lifted out of the stand, you can also push on the folded toes through the slots
in the top of the stand.

### Print-in-place feet

Choose **Print-in-place feet** to export the stand with both folding feet
captured on printed axles. The single `tilt_stand.stl` contains three separate
solids placed in their folded positions. Keep their relative positions when
slicing. This option works with either stand height. The phone drawer, if
selected, is printed separately.

The stand prints bottom-down. In the slicer, add removable supports beneath
the suspended feet and check that the supports stay clear of both axle bores
and detent gaps. The nominal radial and side clearances at each hinge are
0.40 mm. After printing, remove the supports and gently work each foot free
before loading the stand. Check the printed hinge and the deployed stop on
an unloaded prototype first.

### Phone drawer

The **Phone drawer** option adds 8 mm to the detachable stand. In the
stock profile, the drawer travels about 147 mm to either side with the stop
in the opposite socket, or about 74 mm in either direction from the middle
socket. Its rounded
opening clears the feet when stowed, fully extended, and through the middle
of its travel. Fold the feet before sliding the drawer past the closed side.
The **Tilted** view shows the feet deployed with the drawer stowed. The feet
project 36.5 mm from the hinge axis when deployed. The **Phone drawer** view
shows the extended drawer with both feet folded. A 4.8 mm lip flush with the
keyboard-side edge stops the phone from sliding when the case is tilted.

Slide the drawer in from either side and center it. Insert the printed
`drawer_stop.stl` from below and turn its grip 90° until it clicks into the
socket. Fit it in the left socket for full travel to the right, the right
socket for full travel to the left, or the middle socket for shorter travel
both ways. Reverse the quarter turn to take it out. The configurator's
**Phone drawer** view has a socket selector and travel slider.
Remove support material from the drawer channels before assembly. The drawer has matching vents over
the speaker in its stowed position. Export includes the drawer on its own
plate. Check the fit and the stability of the loaded drawer on a real print.

Choose **Flat rear-sliding drawer** for an approximately 80 × 91 mm shelf in
the stock bayonet-grille profile. The width leaves a solid web beside the
speaker opening. It extends 75 mm under the rear ports, leaving about 22.5 mm in the guides.
Its two rails run inside the hinge mounts so the feet can stay deployed
while the shelf moves. The rear pull recess opens from below, leaving the
top flat. Fit one quarter-turn `drawer_stop.stl` in the central socket as
the travel stop. At full extension, fit a second copy in the offset socket
from below. The second pin locks the shelf at either end of travel. Remove it before
sliding the shelf, then reinstall it in the same drawer socket at the other
end. The **Phone drawer** view snaps to the nearest endpoint when you enable
the lock.
Check the cable clearance and the balance with a phone at full extension.

## Knobs and bezel

- Choose a basic or pedal-style knob, or one of six profiles based on the references: metal cap, slotted grip, chicken-head pointer, amplifier skirt, fine-knurled barrel and graduated dial. Use **Two-tone top disc** for a contrasting cap or **Radial indicator line** for a colored pointer. The graduated dial has engraved scale ticks.
- Choose an exposed side tab, empty side groove, colored recessed side groove, flush triangle or dot, raised line, or three raised dots. With a colored marker the universal 3MF contains multipart knobs. When using STL, import the knob and its matching `_marker.stl` as parts of one object. For single-filament printing, use the matching `_mono.stl`.
- Each export includes the selected knob style with two nominal bores. Set `master_bore_d` and `encoder_bore_d` in **FM-1 unit measurements** and click **Apply profile**. The defaults are **6.13 mm** (`knob_6.13`, master) and **6.17 mm** (`knob_6.17`, encoder). Fit samples include one of each, and the full model includes a set of each. The **Knob socket** and **Knob fit** settings control the preview. Print a sample of each size to check the fit on your unit.
- All bezel outlines are smooth. Rounded, Cloud and Bubble use the same lower seat. Cloud has scalloped edges, and Bubble has more rounded corners. Press the bezel into its recess from above until its top is flush with the faceplate. The bezel, faceplate, and tray rim share the same top height. Use `rail_sample.stl` to check the fit.

The optional 23 × 7 mm logo badge can be left flat for a decal or custom CAD artwork, or engraved with up to six letters, digits, spaces or hyphens.

The **Turn knobs** slider rotates the preview through 360°. The generated
profiles and markers share a circular clearance envelope computed from the unit
profile. The stock layout leaves at least 1.6 mm between neighboring rotating
envelopes. The bottom band stays inside the faceplate opening. Actual travel
is set by the factory control.

## Covers, keyboard insert and speaker grille

Uncheck **Show FM-1** to hide the instrument body, glass, and rear
connectors from the configurator preview. In OpenSCAD, set `show_device=false`
for a case-only assembly view.

The transport lid has flush outside edges and four tabs that seat in recessed
pockets along the short sides of the tray. The detents retain the lid. Lift at the front finger
recess to access the controls and ports.
Use `front_tray_sample.stl` and `front_frame_sample.stl` to test the faceplate
clips. Use `lid_sample.stl` and `lid_rail_sample.stl` to test the lid tabs. The existing **Lid overlap** setting
controls the nested depth at one quarter of its configured value. A transverse
rib rests on the faceplate between the keyboard and the controls.

The keyboard insert uses four tapered pins with up to 2.65 mm diameter in
3 mm blind holes. Two long tapered rails enter the keyboard opening with
0.25 mm clearance from each adjacent straight edge. The front notch provides fingernail
access. The insert can stay installed under the transport lid. Select **Omitted**
under **Keyboard cover** to export a faceplate with a plain rim around the
keyboard opening and skip the insert in the preview and print packages.

| Speaker cover | Description |
| --- | --- |
| Open bezel | Ring with an open center. |
| Solid | Closes the outlet for greater attenuation. |
| Mesh | Regular grid with square openings. |
| Perforated | Round openings. This is the default. |
| Print-in-place shutter | Experimental variant with a deeper tray seat. The ring and rotating disc print together. Turning the disc 180° restricts the perforations. |

The open, solid, mesh and perforated covers share a three-tab bayonet.
Print the matching `speaker_sample.stl` and `grille.stl` from the samples package
to test the fit before printing the tray. The outer face of the grille lies
on the build plate. Inspect the tab overhangs in your slicer.

Start by printing the shutter insert alone. A guide clearance of 0.35 mm is
one starting point. Free the disc before installing it in the FM‑1. Keep
support material and brim out of the moving gap. Some sound can still pass
through the gap when the shutter is closed.

### Rear-port cover

The optional rear-port cover is a separate friction-fit part. Press it into the
rounded rear opening after unplugging the cables. The inner stops seat its
outer face flush with the rear wall. Use the recessed grip in the center to
remove the cover after lifting the transport lid. The generator's
**Rear ports** view starts with the bay exposed. Toggle **Rear-port cover** to
preview it installed and choose its color in **Finish and style**.

The STL is exported with its flat outer face down. The spare can be printed
from `port_cover.stl` by itself or fitted against `port_sample.stl` from the
fit samples. A three-sided rim guides the cover into the opening. Two small
bumps on each side of the rim hold it by friction. Print the cover and tray
sample together to check fit.

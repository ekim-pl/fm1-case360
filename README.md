# FM-1 Case 360

[![Docker Compose](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)](#run-with-docker)
[![OpenSCAD](https://img.shields.io/badge/CAD-OpenSCAD-F9D72C?logo=openscad&logoColor=black)](case.scad)
[![Export formats](https://img.shields.io/badge/Exports-STL%20%7C%203MF-536DFE)](#configure-and-download)

Case 360 is a prototype 3D-printable shell for the assembled M‑VAVE FM‑1. The
generator previews the tray, fixed faceplate, transport lid, separate keyboard
insert and accessories. It exports fit samples and full print sets. The stock
FM‑1 goes into the tray assembled. Audio, MIDI IN, USB‑C and the power switch
share a rear opening.

## Product visualizations

Seven new product renders and the editable Blender scene are in [`visualizations/`](visualizations/README.md).

## Run with Docker

### 1. Install and start Docker

On Windows or macOS, install and start Docker Desktop. On Linux, use Docker
Desktop or Docker Engine with the Docker Compose plugin. On Windows, select
Linux containers. The image targets `linux/amd64`. ARM hosts need amd64
emulation. The configurator requires a browser with WebGL support.
[Get Docker](https://docs.docker.com/get-started/get-docker/),
[install Compose](https://docs.docker.com/compose/install/).

Check that the Docker server is running and Compose is available.

```sh
docker version
docker compose version
```

### 2. Download the project from GitHub

Sign in to GitHub with an account that can access
[ekim-pl/fm1-case360](https://github.com/ekim-pl/fm1-case360). Choose one method.

- **ZIP.** Select **Code → Download ZIP**, extract the archive, and open a
  terminal in the extracted directory containing `compose.yaml`.
- **Git.** Clone the repository over HTTPS using your GitHub credentials.

  ```sh
  git clone https://github.com/ekim-pl/fm1-case360.git
  cd fm1-case360
  ```

- **GitHub CLI.** Sign in if needed, then clone the repository.
  [GitHub CLI reference](https://cli.github.com/manual/gh_repo_clone).

  ```sh
  gh auth login
  gh repo clone ekim-pl/fm1-case360
  cd fm1-case360
  ```

### 3. Build the image and open the configurator

Run Compose in the directory containing `compose.yaml`.

```sh
docker compose up --build
```

The first build requires internet access and can take a few minutes.
The image includes Python, OpenSCAD, OrcaSlicer 2.4.2 and Anycubic Slicer Next
2.0.0.6 for the Anycubic Kobra S1, and Snapmaker Orca 2.4.1 for the Snapmaker U1 and Artisan.
All three slicers supply PLA and PETG profiles for printer-specific exports.

When the terminal prints `FM-1 configurator`, open
[http://127.0.0.1:18766/](http://127.0.0.1:18766/). Compose publishes the port
on the local machine. Use **Print project** to download printer-specific 3MF
projects or a universal ZIP. See [Configure and download](#configure-and-download).

### Stop, update, and view logs

- Press `Ctrl+C` to stop the foreground process, or run `docker compose down`
  from the project directory to stop and remove the container.
- To run in the background, use `docker compose up --build -d`. Check the
  container with `docker compose ps` and view recent logs with
  `docker compose logs --tail=50 case360`.
- After updating with `git pull` or downloading a new ZIP, rerun
  `docker compose up --build` from the updated directory.
- If port 18766 is in use, set `FM1_PORT=18767` in a `.env` file next to
  `compose.yaml`, restart Compose, and open
  [http://127.0.0.1:18767/](http://127.0.0.1:18767/).

## Run natively on Linux

### Prerequisites

- A Linux computer with a terminal. The package commands below are for Debian
  and Ubuntu. Use Python 3.9 or newer with `venv` and OpenSCAD 2021.01 or newer
  available as `openscad` on PATH.
- A WebGL-capable browser. English is the default. The language selector also
  offers Polish and Simplified Chinese.
- The project source from GitHub. Use **Code → Download ZIP** and extract it,
  or copy the HTTPS URL from **Code** and pass it to `git clone`. Open a
  terminal in the project directory containing `setup` and `start`.
- For physical fit checks, have your FM‑1, the cables you plan to use and a
  caliper handy. Use a slicer for your printer to prepare the actual print.

### Install and run

```sh
sudo apt update
sudo apt install python3 python3-venv openscad
python3 --version
openscad --version
./setup
./start
```

`./setup` creates `.venv` and installs the Python dependencies from
`requirements.txt`. `./start` uses that environment automatically. Open
[http://127.0.0.1:18766/](http://127.0.0.1:18766/) and keep the terminal running.
Press `Ctrl+C` to stop. If the port is in use, run `./start --port 18767` and
open the URL shown in the terminal.

## Configure and download

1. Drag the model to rotate it. Use the view buttons to inspect the keyboard,
   transport lid, rear ports, underside and assembly. The cover toggles and
   **Turn knobs** slider let you check the preview.
2. Customize colors, profiles and accessories under **Finish and style**.
   Tune clearances under **Fit and dimensions**. To use your own measurements,
   edit the JSON in **FM-1 unit measurements** and click **Apply profile**.
   See [Measure your FM-1](#measure-your-fm-1) for the profile fields.
3. Under **Print project**, select **Universal ZIP** and **Fit samples**,
   then click **Download**. Wait for OpenSCAD to generate the meshes. Print
   the samples, check their fit, tune your settings, then choose **Complete
   model** from the same panel.
4. Extract the ZIP. Keep `wariant.json` to reproduce your settings. Select that
   extracted file under **Load a saved variant** to restore them in the browser.

| ZIP entry | Purpose |
| --- | --- |
| `STL/` | Individual parts in starting print orientations. Use the quantities in the parts list. |
| `3MF/` | Geometry plates for import into a slicer. The full set includes four plates. |
| `kolory.csv` | Parts list with quantities, colors and plate numbers. |
| `wariant.json`, `profile.json` | Complete variant settings and the separate measurement profile. |
| `case.scad` | OpenSCAD source. Use the `part` field in Customizer to select a part. |
| `README.md` | This guide. |

### Export from the terminal

```sh
./start --samples --export fit-samples.zip
./start --export case.zip
./start --config wariant.json --export my-variant.zip
./.venv/bin/python verify.py fit-samples.zip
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

Choose **Flat rear-sliding drawer** for an 88 × 91 mm shelf in the stock
profile. It extends 75 mm under the rear ports, leaving about 22.5 mm in the guides.
Its two rails run inside the hinge mounts so the feet can stay deployed
while the shelf moves. The rear pull recess opens from below, leaving the
top flat. Fit one quarter-turn `drawer_stop.stl` in the central socket as
the travel stop. At full extension, fit a second copy in the offset socket
from below. Its pin engages the stand to hold the shelf against sliding
back on an incline. Remove that second stop before retracting the shelf.
The **Phone drawer** view has a rear-travel slider and a full-extension lock.
Check the cable clearance and the balance with a phone at full extension.

## Knobs and bezel

- Choose a basic or pedal-style knob, or one of six profiles based on the references: metal cap, slotted grip, chicken-head pointer, amplifier skirt, fine-knurled barrel and graduated dial. Use **Two-tone top disc** for a contrasting cap or **Radial indicator line** for a colored pointer. The graduated dial has engraved scale ticks.
- Choose an exposed side tab, empty side groove, colored recessed side groove, flush triangle or dot, raised line, or three raised dots. With a colored marker the universal 3MF contains multipart knobs. When using STL, import the knob and its matching `_marker.stl` as parts of one object. For single-filament printing, use the matching `_mono.stl`.
- Each export includes the selected knob style with two nominal bores. Set `master_bore_d` and `encoder_bore_d` in **FM-1 unit measurements** and click **Apply profile**. The defaults are **6.13 mm** (`knob_6.13`, master) and **6.17 mm** (`knob_6.17`, encoder). Fit samples include one of each, and the full model includes a set of each. The **Knob socket** and **Knob fit** settings control the preview. Print a sample of each size to check the fit on your unit.
- All bezel outlines are smooth. Rounded, Cloud and Bubble use the same lower seat. Cloud has scalloped edges, and Bubble has a raised, domed outer lip. Press the bezel into the faceplate from above. Its flange rests on the faceplate. Tune the press-fit clearance with the cutout in `rail_sample.stl`. The consistent lower seat allows new visible outlines to be added in `bezel_flange()` in OpenSCAD.

The optional 23 × 7 mm logo badge can be left flat for a decal or custom CAD artwork, or engraved with up to six letters, digits, spaces or hyphens.

The **Turn knobs** slider rotates the preview through 360°. The generated
profiles and markers share a circular clearance envelope computed from the unit
profile. The stock layout leaves at least 1.6 mm between neighboring rotating
envelopes. The bottom band stays inside the faceplate opening. Actual travel
is set by the factory control.

## Covers, keyboard insert and speaker grille

The transport lid has a continuous skirt and supports that bear on the front
and rear edges of the fixed faceplate. Use `lid_sample.stl` and
`lid_rail_sample.stl` to check the fit of the skirt.
A transverse rib spans the lid from wall to wall and rests on the faceplate
between the keyboard and the controls. Lift the lid to access the ports.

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

## Export and print

Before printing a complete set, print fit samples. In your slicer, create an
empty project, select your printer and nozzle, then import one geometry 3MF
per plate. Assign filaments to objects using `kolory.csv`. If the importer
loses names or colors, use the named STL files and quantities from the CSV.
With a colored marker, the accessories plate can use four colors.
For raised top markers the knob is oriented bore-down. Check the bridge over
the bore in layer preview. For other marker types the top is on the bed.
Use the lid and bezel coupons to establish clearance and material flexibility.
A 0.4 mm nozzle, 0.20 mm layer height and PETG for flexible clips are useful
starting settings. The assembled model is approximately 171.8 × 105.3 × 33.0 mm
with default settings. Import at 100% scale. Check the available bed area, brim
margin, first layer and supports around the faceplate and latch overhangs.
The tray starts bottom-down, the transport lid top-down and the screen bezel
flange-down. Confirm printed fit, stock-knob retention and cable clearance on your
instrument before transport. Save the slicer project after assigning your
printer, process and filament.

The stock envelope and component positions come from the photo-calibrated
profile. Direct mount dimensions, overhang performance and fit on real hardware
require a physical test.

## Image mapping on the transport lid

In the configurator, choose **Snapmaker U1 · Snapmaker Orca** and pick an
image your browser can open (up to 20 MB). The package type switches to
**FullSpectrum lid artwork** and the 3D preview switches to **Transport** and shows
the image on the lid. Rotate the model to inspect it, then download the ZIP.
The configurator centers the
image on the flat exterior, preserves its proportions, and fills transparent
areas with the configured lid color. Extract the ZIP and keep the OBJ, MTL,
and PNG together. Open the OBJ in
[Snapmaker Orca FullSpectrum](https://github.com/ratdoux/OrcaSlicer-FullSpectrum/releases)
and import its material texture as an image map. Select the U1 profile and
assign the actual filaments in the slicer. Review the first-layer toolpaths
before saving a FullSpectrum 3MF project.

### Manual placement in FullSpectrum

Use the separate `transport_lid.stl` from the full export. With default
dimensions the lid is 171.2 × 106.2 mm overall, with a 1.8 mm roof. The flat
face is smaller because of the rounded perimeter. The export places the
outer face against the build plate.

1. Import the lid at 100% scale into a
   [Snapmaker Orca FullSpectrum build with Image Projection](https://github.com/ratdoux/OrcaSlicer-FullSpectrum/releases).
   Select the actual printer, nozzle and filaments.
2. Load a PNG or JPEG in **Image Projection** and select the outer face.
   If it is hidden by the plate, flip the lid for placement, then restore
   its flat outer face to the plate before slicing. Use a graphic with
   readable text or an asymmetric mark to check orientation from outside.
   Keep the image within the flat center and preserve its aspect ratio.
3. Start with a few solid colors and the **Normal Mix** mode. Slice and
   check the first layer from the outside. Verify that the image appears
   in the actual toolpaths, follows the intended orientation and leaves
   the rounded perimeter and inner ribs clear. Save the result as a
   FullSpectrum project 3MF to retain the editable image map.

Image Projection is experimental. A colored model preview alone does not
confirm that the horizontal first layer can reproduce the image. Deep
colors can cover underlying layers, so check each mix with the actual
filaments and the same print orientation. The nozzle and extrusion width
limit fine text and narrow features. More colors and fragmented regions can
add tool changes and print time. Start with a small flat coupon at the same
scale, roof thickness and face-down orientation before printing the full
lid. If mixed colors fail on the first layer, try solid physical filament
colors. Printing face-up requires a fresh support and surface-finish check.

## Printer- and material-specific 3MF projects

From this directory, run
`./.venv/bin/python printer_projects.py S1 PLA output`.
Choose `generic-orca` for OrcaSlicer’s generic Marlin printer (0.4 mm nozzle,
250 × 250 mm bed), `S1` for Kobra S1 with OrcaSlicer, `U1-orca` for Snapmaker U1
with OrcaSlicer, `S1-next` for Kobra S1 with Anycubic Slicer Next, and `U1` for
Snapmaker U1 with Snapmaker Orca. For Snapmaker Artisan, choose `Artisan-orca` with
OrcaSlicer or `Artisan` with Snapmaker Orca. Both use the Artisan 0.4 mm nozzle
preset, a 400 × 400 mm bed, and Snapmaker dual-extrusion PLA or PETG presets.
Verify the generic profile against your printer
before slicing. Choose `PLA` or `PETG`.
The other OrcaSlicer printer options use Generic PLA and Generic PETG from its filament library.
The command writes one fit-sample project and one multi-plate full project. Fit
samples use the same print orientations as their matching parts. Use
`--slicer path-to-executable` to select the slicer build and `--config wariant.json`
to use saved options. Projects are saved before slicing.

In the browser, **Print project** offers the printer and slicer combinations, PLA or PETG,
and a full set or fit samples. A printer selection produces one unsliced,
single-filament 3MF using the current case configuration and print orientation.
Choose **Universal ZIP** to download standard STL and geometry 3MF files
with the saved palette and variant. Docker uses the bundled slicers and
profiles automatically. For native Linux runs, machine-specific exports use
the slicer executables and profile directories from `.local-config.json`. Copy
`config.example.json` there and update the backend paths. This file is local to
the project and ignored by Git. Set `FM1_CASE360_CONFIG` to use another path.

For native Linux runs, open the slicer first to enable the 0.4 mm nozzle, 0.20 mm standard process
and PLA or PETG presets. The `executable` field in the local config points to
the executable slicer file. The `config` field points to the slicer
configuration directory. The exporter reads manufacturer and filament library
presets from its `system` directory. The Anycubic Slicer Next Linux package
provides its presets under `/usr/share/AnycubicSlicerNext/resources/profiles`.
Set `system_profiles` if the resources are installed elsewhere. Open the
exported project in the matching slicer, review the settings and slice it
before printing.

## Test fit and assemble

1. Fit the corner sample to the body. The rubber feet should drop into the
   blind pockets with light pressure. Four pads inside the full tray support
   the body. Try the rear-port sample with your actual cables and check access
   to the power switch. Test the faceplate and lid latches on the matching
   coupons before installing the instrument.
2. For a bayonet cover, remove the detachable stand if fitted, align the three
   tabs with the slots and insert the cover from underneath. Turn it clockwise
   by 90° to the stops. The two recessed grips accept a small flat tool if the
   feet make the cover hard to reach. Turn it back to the entry slots to remove
   it. For the print-in-place shutter, insert the ring from inside the tray so
   its flange is captured by the FM‑1. Four adhesive rubber feet about 2 mm
   high can maintain a gap under the tray.
3. Place the FM‑1 in the tray and snap the fixed faceplate down on all four sides. Seven clips along the keyboard edge, six along the rear (two left and four right of the ports), and five on each short side engage the matching pockets in the tray walls. Use the matching tray and faceplate revision. The tray/frame samples let you test each clip style separately.
   Press the screen bezel in from above until its flange rests on the faceplate.
4. Fit the knob samples with light pressure. Check knob rotation, button
   travel and screen visibility. Lower the keyboard insert into the opening
   with its four pins aligned, then lower the transport lid over the faceplate. Lift the lid
   straight up to remove it. See **Exploded** for the assembly order.

## Measure your FM-1

Measurements use millimeters. X is zero at the centerline and increases to
the right when looking down at the keyboard. Y starts at the front edge and
increases toward the ports. Measure Z for rear connectors from the flat
underside of the body, excluding the feet.

| Profile field | Measurement |
| --- | --- |
| `body_w`, `body_d`, `body_h`, `corner` | Maximum body dimensions excluding feet and knobs, plus the corner radius in plan view. |
| `feet`, `foot_d`, `foot_h` | Four XY centers, maximum foot diameter and foot height. |
| `knobs`, `knob_d`, `knob_h` | Eight XY axes, outside diameter of stock knobs and height above the body. |
| `screen`, `glass`, `display` | XY center, screen glass dimensions and active display dimensions. |
| `keyboard`, `buttons`, `key_h`, `button_h` | Keyboard area `[X, Y, width, depth]`, two button areas `[X, Y, width, depth, radius]`, and key and button heights above the body. |
| `speaker` | XY center and grille diameter. |
| `port_x`, `port_w`, `port_bottom`, `port_plugs` | Center, width and bottom edge height of the rear opening. Each plug clearance is `[X, Z, width, height]` in rear view. Check the overall opening width when changing plugs. |
| `split_y` | Legacy profile field retained for loading old variants. |

### Where the stock dimensions come from

| Dimensions | Basis |
| --- | --- |
| 161.5 × 96.5 mm body, 28.6 mm overall height, 27 keys and connector types | Manufacturer specifications. |
| Eight knob axes, keyboard outline, screen glass and button areas | Perspective-corrected top photo scaled to the nominal body footprint. Knob centers were measured at the base. The Les Audio 1:1 template served as a reference. |
| 18.7 mm body height, 7 mm knob height and 2.9 mm foot height | Estimated from the manufacturer’s rear photo and adjusted to the stated overall height. Verify vertical measurements with a caliper. |
| 13.6 mm foot diameter and speaker center near X −57.9 mm, Y 34.0 mm | Calibrated underside photo. The rear row of three screws provided a Y reference. The nominal pocket diameter with clearance is 14.3 mm. |
| Rear features near X −5.5, −18.2, −31.5 and −45.0 mm, and Z 9.4 mm above the body underside | Estimated from the rear photo after reversing its X axis. Plug widths and finger space at the power switch are clearance allowances. |
| 28.1 mm active TFT area, 9.0 mm corner radius and key and button heights | The corner radius comes from a unit photo. The active area and heights are estimates. |

The top and underside photos were rectified independently by extending the
body edges to their intersections at the corners. Typical measurement
uncertainty is about 0.5–1 mm, depending on shadows, edges and the height of
the photographed feature. Photo calibration changed the foot diameter from
11.8 mm to 13.6 mm, moved the foot centers farther apart along X and shifted
the speaker 1.4 mm left and 1.0 mm back. It also updated the keyboard, glass
and button outlines and the knob axes. Measure the knob cap’s inner
diameter, heights, active TFT area and plug cross-sections on your unit.

References include the manufacturer’s specifications and photos, the Les
Audio template and the Zande Creates CAD scan listing. [M‑VAVE FM‑1](https://www.m-vave.com/product?id=fm-1),
[Underside photo](https://www.m-vave.com/images/productInfo/fm-1-5.webp),
[Rear photo](https://www.m-vave.com/images/productInfo/fm-1-4.webp),
[Les Audio 1:1 template](https://les.audio/static/fm1/stock-skin.f67fb5cc71f4.pdf),
[Zande Creates CAD scan](https://grabcad.com/library/m-vave-fm-1-1).

## Verify exports

`./.venv/bin/python verify.py case.zip` checks that STL meshes are closed and
have positive volume and verifies the placement of parts on 3MF plates.
For assembly intersection checks, install the optional `manifold3d` package
with `./.venv/bin/python -m pip install manifold3d` and run
`./.venv/bin/python verify.py --assembly`.

Digital checks covered the nominal perforated and print-in-place designs,
clearance for the four rear features with the lid removed, and shutter
rotation in 15° increments through 180°. Previous `--info` checks in OrcaSlicer
2.4.2 and Snapmaker Orca 2.4.1 read the four default geometry plates and a
print-in-place accessories plate. Fit, latch behavior, material shrinkage
and acoustic attenuation require physical tests.

## Add a UI translation

Copy the `pl` or `zh` catalog in `web/translations.js` under a new BCP 47
language tag, translate the values, and add the same tag to the language
selector in `web/index.html`. Keep the English message keys. Missing strings
fall back to English. Static labels use `data-i18n` or `data-i18n-label`.
Dynamic labels use the same lookup via `t()`. File and API identifiers stay
stable across languages.

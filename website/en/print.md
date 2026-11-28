# Export, print and assemble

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
starting settings. The transport lid is flush with the tray’s approximately 168 × 103 mm
footprint at default settings. The detachable stand adds to the footprint. Import at 100% scale. Check the available bed area, brim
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
`./.venv/bin/python src/printer_projects.py S1 PLA output`.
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
   Press the screen bezel in from above until its top is flush with the faceplate.
4. Fit the knob samples with light pressure. Check knob rotation, button
   travel and screen visibility. Lower the keyboard insert into the opening
   with its four pins aligned, then press the transport lid into the tray rim.
   Use the front recess to lift it out. See **Exploded** for the assembly order.

## License and printed copies

Credit **FM-1 Case 360 by ekiM** when using or sharing the design. You may copy, modify and share files, and give prints away under the [project license](assets/LICENSE.txt). Include the license and credit with shared files, identify your changes, and credit the author on a gifted print, its packaging or an accompanying note. Paid prints, including individual parts, kits, print-on-demand orders and prints supplied at material cost, are forbidden.

When sharing a standalone printer-specific 3MF or an extracted STL, send a copy of the [license](assets/LICENSE.txt) with it.

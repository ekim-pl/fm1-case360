# Verify exports

`./.venv/bin/python src/verify.py case.zip` checks that STL meshes are closed and
have positive volume and verifies the placement of parts on 3MF plates.
For assembly intersection checks, install the optional `manifold3d` package
with `./.venv/bin/python -m pip install manifold3d` and run
`./.venv/bin/python src/verify.py --assembly`.

Digital checks covered the nominal perforated and print-in-place designs,
clearance for the four rear features with the lid removed, and shutter
rotation in 15° increments through 180°. Previous `--info` checks in OrcaSlicer
2.4.2 and Snapmaker Orca 2.4.1 read the four default geometry plates and a
print-in-place accessories plate. Fit, latch behavior, material shrinkage
and acoustic attenuation require physical tests.

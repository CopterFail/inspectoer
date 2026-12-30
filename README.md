# Inspectoer

A 3D-printed, twin-motor FPV airplane with a twin-boom tail, designed in [OpenSCAD](https://openscad.org/). The printed parts are joined by carbon tubes.

![Inspectoer 26](doc_files/inspectoer26.jpg)

| | |
|---|---|
| Wingspan | 1150 mm |
| Wing chord | 250 mm at the root, tapering to about 170 mm |
| Airfoils | SD6060 (wing), NACA 0012 (elevator) |
| Weight | about 1.2 to 1.3 kg including a 300 g battery |
| Control surfaces | 2 ailerons, 1 elevator (no rudder) |

## Printing

Ready-to-print files are in [stl_files/](stl_files/). [inspectoer.zip](inspectoer.zip) bundles the STLs that have a source in `scad_files/`, plus the overview images.

| Parts | Files | Walls | Infill | Top/bottom layers |
|---|---|---|---|---|
| Fuselage | `body_0` (rear) to `body_3` (nose) | 1 | 3 % | 2 |
| Fuselage covers | `hood_front`, `hood_mid`, `hood_bak` | 1 | 3 % | 2 |
| Wing | `wing_0` (root) to `wing_3` (tip), left and right | 1 | 3 % | 2 |
| Ailerons | `qruder_0`, `qruder_1`, left and right | 1 | 3 % | 2 |
| Horizontal tail and elevator | `hruder_0` to `hruder_5` | 1 | 3 % | 2 |
| Fins | `sruder_*` | 1 | 3 % | 2 |
| Motor mounts and plates | `motor_mount_*`, `motor_plate_*` | 2 | 10 % | 4 |
| Wing connectors | `wing_connect_*` | 2 | 10 % | 4 |
| Tail connectors | `hruder_connect_*` | 2 | 15 % | 4 |

Small parts such as cover hooks, the landing skid (`body_skid`) and the FPV plate are in the same folder.

Several parts need support or a particular orientation. See [doc_files/stl_list.ods](doc_files/stl_list.ods) for print notes, part weights and the center-of-gravity calculation.

## Other parts

- Front wing tube: 8 mm diameter, about 1000 mm long
- Rear wing tube: 6 mm diameter, 400 mm long
- 2 tail boom tubes: 8 mm diameter, about 440 mm long
- 8 fiberglass rods: 1.5 mm diameter, 500 mm long
- 2 motors, size 2807, 1500 kV (58 g each)
- 2 propellers, 7-inch two-blade (70x45x2); these work better than the 5-inch three-blade ones (50x55x3) tried first
- 3 servos: 2 for the ailerons, 1 for the elevator
- Flight controller, receiver, GPS, FPV camera and video transmitter
- Battery, about 300 g

The flight controller mount and FPV camera mount are not included in this repository.

**Before flying,** check the center of gravity. It should be 30 mm behind the leading edge at the wing root.

## Assembly overview

| Wing | Fuselage |
|---|---|
| ![Exploded wing](doc_files/explore_wing.png) | ![Exploded fuselage](doc_files/explore_fuse.png) |

![Complete plane](doc_files/complete_plane.png)

## Changing the design

You need:

- A recent OpenSCAD development snapshot; the makefile uses the Manifold backend
- The [BOSL2](https://github.com/BelfrySCAD/BOSL2) library in your OpenSCAD library folder
- `make` and `zip` to build everything at once

The main dimensions are at the top of [planelib/inspectoer.scad](planelib/inspectoer.scad). To view a part, open its file from `scad_files/`. To view the whole plane, open [doc_files/complete_plane.scad](doc_files/complete_plane.scad).

Build one part, or everything:

```sh
make stl_files/wing_0_right.stl
make
```

The makefile calls `openscad-nightly`. If your command has another name, pass it in:

```sh
make OPENSCAD=openscad
```

Good to know:

- **After editing `planelib/`, run `make -B`.** Make only tracks the files in `scad_files/` and `doc_files/`, so a plain `make` will not notice library changes.
- **`make clean` deletes all of `stl_files/`,** including `.3mf` files and a few STLs that have no source here and cannot be rebuilt. Use `git restore stl_files` to get the committed files back.
- Build output and errors go to `logfile.txt`.

## Repository layout

| Path | Contents |
|---|---|
| `planelib/` | Design library: dimensions, airfoils, wing, fuselage, tail, motor mounts |
| `scad_files/` | One small file per printable part |
| `stl_files/` | Exported parts |
| `doc_files/` | Images, their sources and the parts spreadsheet |

[planelib/fuselage2.scad](planelib/fuselage2.scad) is work in progress on a new fuselage and boom shape for the next version. The current printable parts do not use it. Older control surface designs are kept in `planelib/obsolete/`.

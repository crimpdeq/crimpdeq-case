# Crimpdeq 3D Case

OpenSCAD source files for the Crimpdeq 3D-printable enclosure (main body + lid), including assembly models and collision checks used in CI.

![Crimpdeq V4 case v4.1.0 model with the load cell, battery, PCB and slide switch](assets/case_v4.png)

*V4 case (`v4.1.0`), model*

![Crimpdeq V3 cases](assets/case_v3.jpg)

*V3 case*

![Crimpdeq V1 and V2 case](assets/case.jpg)

*V1 and V2 case*

The `main` branch holds the V4 case, for [PCB V4](https://github.com/crimpdeq/crimpdeq-pcb/releases/tag/v4.0.0). The latest release is
[`v4.1.0`](https://github.com/crimpdeq/crimpdeq-case/releases/tag/v4.1.0).

## Print the case

Download `case_main.stl` and `case_lid.stl` from the release that matches your PCB revision
(see [Compatibility](#compatibility)). Releases up to `v3.1.0` ship the STLs in assembly
orientation, so lay the lid on its outer face before slicing; later releases ship them in print
layout. From `v3.1.0`, releases also include `crimpdeq-case.3mf`, a Bambu Studio project with
both parts laid out and the [print settings](#build-the-bambu-studio-project) applied. The V3
and V4 parts need no support.

To assemble the case, follow the [Crimpdeq book](https://book.crimpdeq.com/assembly/crimpdeq/index.html).

Before printing the full V4 case, print the fit coupon: the front bands of both parts, up
to the LED windows, with the switch holder and knob slot, USB-C opening and cable pocket, PCB
column and guide ribs, front screw posts, LED windows and the lid lip. Check that the load cell's
front notches slide over the posts. Screw them together and check the fits on your printer.

```bash
openscad -D 'part="main"' -o /tmp/fit_coupon_main.stl case/fit_coupon.scad
openscad -D 'part="lid"' -o /tmp/fit_coupon_lid.stl case/fit_coupon.scad
```

In case `v4.1.0`, the switch body stands over the load cell's front edge, so assemble in this order: load cell,
dropped over the four screw posts in its edge notches, then the switch, battery, PCB with its
wires, and the lid. Solder the switch wires to its middle (common) lug and the upper one,
heat-shrink both joints and bend the wires toward the right front screw post, then drop the
switch in with its lower ear in the holder groove and the knob in the front-wall slot; check
with a multimeter which knob position turns it on. Lay the battery with its rear edge in line
with the fronts of the two rear screw posts and centered between them; the lid's chamfered
battery stops push it into place from up to 1.4 mm off along the load cell's width and 1.1 mm
along its length. Lower the lid straight down; it
must sit flush without force before the screws go in. Drive the screws with a hand
screwdriver and stop as soon as each head is flush; the countersunk heads snap off under more
torque.

## Compatibility

Use the case release in the row for your PCB revision. From V2 on, the case and PCB share the
major version; PCB V1 uses case `v0.4.0`.

| Case                                                                      | PCB                                                                    |
| ------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| [`v4.1.0`](https://github.com/crimpdeq/crimpdeq-case/releases/tag/v4.1.0) | V4 ([`v4.0.0`](https://github.com/crimpdeq/crimpdeq-pcb/releases/tag/v4.0.0)) |
| [`v3.2.0`](https://github.com/crimpdeq/crimpdeq-case/releases/tag/v3.2.0) | V3 ([`v3.0.0`](https://github.com/crimpdeq/crimpdeq-pcb/releases/tag/v3.0.0)) |
| [`v2.0.0`](https://github.com/crimpdeq/crimpdeq-case/releases/tag/v2.0.0) | V2 ([`v2.0.0`](https://github.com/crimpdeq/crimpdeq-pcb/releases/tag/v2.0.0)) |
| [`v0.4.0`](https://github.com/crimpdeq/crimpdeq-case/releases/tag/v0.4.0) | V1 ([`v1.0.1`](https://github.com/crimpdeq/crimpdeq-pcb/releases/tag/v1.0.1)) |

Earlier releases of the same major version take other parts: `v4.0.0` a KCD11 switch, and `v3.1.0`
a 2000 mAh battery, 10 × 34 × 50 mm, and M2.5×10 machine screws. The case for PCB V5
(pre-release) is not released yet; the V4 case does not fit it.

## Components

Parts for case `v4.1.0`:

- [PCB V4](https://github.com/crimpdeq/crimpdeq-pcb/releases/tag/v4.0.0), 17 × 31.5 mm
- 800 mAh 102530 LiPo battery, 10 × 25 × 30 mm with its protection board
- SS12F15VG4 slide switch (SPDT, 19.6 mm flange, 3 mm knob with 3.2 mm travel), wired as
  on/off
- Load cell from this [crane scale](https://www.aliexpress.com/item/1005002719645426.html)
- 4 × countersunk Phillips self-tapping screws sold as M2.5×10 (2.4 mm thread, 4.8 mm head, 10.3 mm overall)

## Design

The case is 87.0 × 50.5 × 26.3 mm (`v4.0.0`: 89.2 × 64.6 × 27.6 mm): flat front, rear and end walls with
45° chamfers, symmetric about both axes. Everything stacks over the load cell:

- The load cell goes in with its strain-gauge cover facing the floor and its wires toward the
  front. Four floor pads hold the plate 0.3 mm above the cover, and its wires run under the
  plate. The four screw posts rise from the floor through its edge notches and hold it in X
  and Y.
- The battery lies flat on the plate's bare top face, protection-board end forward. Its leads
  leave the middle of that end; if they leave off center, turn it over so they leave right of
  center. They turn right along its front to the lane beside the PCB column. Lid bars beside
  the board stop 0.3 mm above the battery: they keep it off the board's bottom parts without
  pressing it onto the load cell, which would shift the reading. Ribs on those bars hang down
  0.3 mm beside the battery and stop it along the axis it hangs on; chamfered at the bottom,
  they center it as the lid closes.
- The board sits over the battery, top side up and unrotated, so the ESP32 module, the USB-C
  connector and both LEDs face the lid. Its wire-pad end hangs 10.1 mm in front of the battery,
  so every wire reaches its pad from below with room for the solder joint.
- The screws sit in the load cell's notches, so the front and rear walls stand 5.25 mm outside
  its edges. The board's front edge sits at the front wall, so the board and the battery lie
  6.65 mm behind the load cell's front edge, and the 3.15 mm band in front of the load cell
  holds only the PCB column, the board guide ribs, the switch holder and the post webs.

Each eye stays reachable through an isolated vertical U-slot that runs out through the case end,
with 2.5 mm of clearance around the eye; on its inboard side it stays outside the battery bay
wall. The slot exits 18 mm from the eye center (`v4.0.0`: 19.5 mm). The slot walls are 2 mm thick,
thicker than the 1.6 mm shell, because the tall lid walls take carabiner strikes. The end walls carry a groove
for each lid slot-wall end, so the gap round it is a labyrinth.

The board rests on two fingers on a floor column in front of the load cell, on the bare strips between each wire-pad
column and the USB-C shell legs. The receptacle rises above the seam into a lid pocket, where
a pad presses the flat top of the USB-C shell, right above them, by a one-layer (0.1 mm)
preload. Ribs on the front wall beside the column guide the board's long edges, and
chamfered lid tabs behind its rear edge take USB-C insertion loads. The receptacle sits in a
front-wall opening that runs out through the top of the main body, so the board drops straight
in. A 13.65 × 7.8 mm overmold pocket lets a cable's molded overmold (up to the 12.85 × 7.0 mm
maximum in the USB Type-C plug dimensions update) reach within 0.3 mm of the receptacle face; it
runs out through the lid as a notch, widened by the lid's 0.3 mm seating play so the cable
clears it wherever the lid seats.

The slide switch stands upright behind the front wall, right of the right front screw post. Its
flange lies on the inner wall face and its knob slides vertically in a wall slot, standing 2.9 mm
proud of the front face. ON and OFF are engraved left of the slot, beside the knob's upper and
lower positions; the knob up joins the common lug to the wired upper lug. Its body and lugs stand 0.5 mm above the load cell; below them, its
lower ear reaches down in front of the load cell into a holder groove with a floor ledge, side
walls and a lip behind it. The knob slot runs out through the top of the main body, so the
switch drops in; a lid tab closes the slot above the knob, a lid rib backs the upper ear and the
lid stops it lifting. The tab runs right through a wider wall notch to a cheek beside the switch
body that joins the rib and the lid lip, so they print as one piece, not as slender pillars. Its wires bend toward the post and run left behind it and in front of the
battery's front stop rib to the SW pads. The column sits between the J3 and J4 wire-pad columns,
and lanes beside it, inside the guide ribs, carry the load-cell, battery and switch wires to
their pads.

The band behind the battery mirrors the board's front band. The battery ends over the load cell
at both ends, so lid ribs in front of its corners and a lid wall behind it, each 0.6 mm away,
more than the lid's seating play, stop it along Y. All its stops are on the lid, so a lid seated
off center carries the battery with it instead of pinching it. Every stop, and the lid slot walls
beside the battery, is chamfered 0.8 mm at the bottom on the battery side, so the closing lid
pushes a battery placed slightly off into place instead of landing on it. The fronts of the rear
screw posts mark where the battery's rear goes.

A 1.6 mm lip under the lid fits 0.3 mm inside the main walls at the four corners, along the
front and rear walls clear of the screw posts, the board and the switch, the chamfers and the
end walls beside the slot-wall grooves. Chamfered at its outer bottom edge, it centers the lid as it drops in, locates it
before the screws go in, and holds the unscrewed lid ends in line with the main body. The four
screws drive into posts that rise through the load cell's edge notches and merge into the
front and rear walls, each 5.25 mm inside the outer faces, as in V2. A 2.8 mm clear bore leaves
1.5 mm of post rim in the 5.8 mm posts. Their heads seat 0.1 mm below flush in lid
countersinks, and each screw forms its thread only over the 4 mm near its tip, in a 2.1 mm
pilot below a clear bore, so it takes little torque to drive. Every lid feature over the load
cell stops 0.6 mm above it.

The shell is 1.6 mm thick: four perimeters in the walls and eight layers in the floor and lid.
Both LEDs shine through 0.4 mm windows: their lid holes stop two layers short of the outer
face, which keeps chalk and dust off the board. Print the lid in a light PLA; black PLA blocks
the LEDs.

The ESP32 antenna sits over the battery, as in V3. The checks do not cover RF, fit or strength
on printed parts.

## Requirements

- `openscad` (CLI and/or GUI): CI and releases use the development snapshot pinned in `.github/actions/setup-openscad/action.yml`. The 2021.01 release also works, but takes minutes instead of seconds
- `bash`
- `python3`

## Quick Start

### Preview in OpenSCAD (GUI)

Open the main files directly:

```bash
openscad case/case_main.scad
openscad case/case_lid.scad
openscad case/assembly.scad
```

### Export STL files (CLI)

```bash
openscad -o case/case_main.stl case/case_main.scad
openscad -o case/case_lid.stl case/case_lid.scad
```

By default, both files export in assembly orientation:
- `case_main.scad`: main body in assembled orientation
- `case_lid.scad`: lid in assembled orientation

To export in print layout instead:

```bash
openscad -D 'print_layout=true' -o /tmp/case_main_print_layout.stl case/case_main.scad
openscad -D 'print_layout=true' -o /tmp/case_lid_print_layout.stl case/case_lid.scad
```

Print layout places:
- `case_main.scad`: upright with the floor on the build plate (`Z=0`)
- `case_lid.scad`: flipped so the outer top face is on the build plate (support-free)
- Neither part needs support

### Build the Bambu Studio project

```bash
python3 scripts/export-bambu-project.py
```

This writes `exports/crimpdeq-case.3mf` (gitignored): both parts in print
layout on one plate, set up for a Bambu Lab A1 with a 0.4 mm nozzle, Generic
PLA and the textured PEI plate. The script slices the plate to confirm it is
printable. If `bambu-studio` on `PATH` is a wrapper script, point
`BAMBU_STUDIO` at the real executable, for example
`BAMBU_STUDIO=/opt/bambustudio-bin/AppRun` on Arch.

| Setting | Value |
|---|---|
| Layer height | 0.2 mm |
| Walls | 5 (solid 1.6 mm shell and 2.0 mm slot walls) |
| Top/bottom layers | 5 (solid floor and lid) |
| Infill | 20% |
| Supports | None |
| Brim | None |

### Run collision checks

This validates expected contacts/clearances between the enclosure parts and the internal components, including load-cell pads and the screw posts in its notches, load-cell corner coverage, loaded and tilted carabiner clearance, vertical drop-in paths for the load cell, battery and PCB, lid clearance over a load cell resting 0.5 mm high, a lid that seats anywhere within its lip play and stops on its lip beyond it, no straight path from the carabiner slots into the bay, the battery's front, rear and side stops, their lead-in chamfers and hold-downs wherever the lid seats, the PCB fingers, edge guides and play, the USB-C shell clamp preload and its seat on the shell, the receptacle's lid pocket wherever the lid seats, lid rear stops that clear the board wherever the lid seats, the switch ear holders' stops and lid hold-down tab, switch, battery and load-cell wire routes to the cable pads, flush screw heads seated on the lid countersinks, screw pilot depth, a clear bore above each screw's short threaded length, a fully mated USB-C cable with its overmold seated in the front-wall pocket and clear of the lid wherever it seats, and separate lid view holes for the battery-status and RGB LEDs, closed by their windows and clear of the lid title.

```bash
bash scripts/check-collisions.sh
```

Useful overrides for faster/local runs:

```bash
CHECK_JOBS=4 OPENSCAD_RENDER_FN=24 bash scripts/check-collisions.sh
```

- `CHECK_JOBS`: number of OpenSCAD checks to run in parallel (defaults to up to 4 cores)
- `OPENSCAD_RENDER_FN`: tessellation used by collision checks only (defaults to `24`)

## Project Structure

- `case/case_main.scad`: main enclosure body
- `case/case_lid.scad`: lid
- `case/assembly.scad`: internal assembly (load cell, battery, PCB, switch), shared with the checks
- `case/placement.scad`: derived assembly coordinates and shared outlines
- `case/collision_check.scad`: geometry intersections used for automated collision checks
- `case/fit_coupon.scad`: front bands of both parts for a tolerance test print
- `case/dimensions.scad`: shared dimensions and clearances
- `scripts/check-collisions.sh`: CI/local collision validation script
- `scripts/export-bambu-project.py`: Bambu Studio project with the print settings

## CI and Releases

- `.github/workflows/cad_ci.yml`
  - Runs collision checks
  - Builds `case_main.stl` and `case_lid.stl` in print layout
  - Uploads STL artifacts for CI runs
- `.github/workflows/compat.yml`
  - Runs the collision checks weekly on OpenSCAD 2021.01
- `.github/workflows/release.yml`
  - Builds the release STL files in print layout and `crimpdeq-case.3mf` when a GitHub Release is created
  - Uploads them to the release assets

## License

The [Crimpdeq Non-Commercial Hardware License 1.0](LICENSE) lets you build,
modify and repair the hardware for non-commercial personal use, teaching
or research. You may pay a fabricator to make parts for your own build.
Share files for free with credit, identify changes and keep the same license.
Selling parts, kits or finished devices requires prior written permission.

Original Crimpdeq documentation and illustrations are licensed under
[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). Credit Crimpdeq, indicate changes and share
adaptations under the same license for non-commercial use. Third-party
material retains its own terms.

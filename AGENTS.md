# Agent Instructions

## Design source of truth

- Units are millimetres. Put physical envelopes and tunable clearances in `case/dimensions.scad`; put derived assembly coordinates in `case/placement.scad`.
- Do not duplicate component offsets in `case_main.scad`, `case_lid.scad`, `assembly.scad`, or `collision_check.scad`.

## Enclosure invariants

- The lid locates on its chamfered lip inside the main walls, not on the screws: keep `lid_lip_clear` no larger than the screws' play in their lid holes, and `lid_seat_play` equal to it.
- Keep the electronics bay closed: the main-body and lid slot walls must isolate both carabiner slots from the bay; any fit gap between them must be a labyrinth, never a straight slit. The lid slot-wall ends reach into end-wall grooves for that.
- Keep the plan symmetric about both axes, so the top view looks the same from the front and the rear: flat front, rear and end walls with 45 degree chamfers, and the screws mirrored. Derive every wall from the component envelopes in `case/placement.scad`; the front and rear walls stand `screw_edge_inset` outside the screw posts in the load cell's notches.
- Keep both load-cell eyes accessible through isolated vertical U-slots that open through each case end, with `eye_slot_clear` around each eye; the inboard edge stops at the battery bay wall. A 12 mm carabiner shank must fit centered in the 13.9 mm eye-ring bore and bearing on its outer side.
- The walls must enclose all four load-cell corners and clear the load cell. The screw posts rise through its four edge notches and retain it; only its floor pads may touch it.
- The load cell goes in with its strain-gauge cover facing the floor, and the battery lies flat on its bare top face. Nothing may press the battery onto the load cell: the lid hold-downs keep `battery_hold_down_clear` above it. Lid ribs in front of its corners and a lid wall behind it stop it along Y, `battery_end_stop_clear` away so the lid seats anywhere without pushing it. Every lid feature beside the battery is chamfered `battery_stop_chamfer` at the bottom on its battery side, so the closing lid pushes a battery placed slightly off into place; the fronts of the rear screw posts mark its rear. Lid ribs `battery_side_stop_clear` beside it stop it along X, the axis it hangs on; both are on the lid, so a lid seated off center carries the battery instead of pinching it.
- The USB-C connector must remain accessible through an aligned wall opening with enough clearance to insert a charging cable; a fully mated cable's overmold must reach within `usb_overmold_stop_gap` of the receptacle face.
- Both the battery-status LED and RGB LED must remain visible through separate, aligned lid holes, closed at the outer face by `led_window_t` windows that keep chalk and dust off the board.
- Keep each `Crimpdeq` title reading along Y between the carabiner slots, so it is horizontal when the device hangs from its eyes: centered on the bottom face and on the lid. The lid title stays `brand_led_clear` from the LED holes, so it never opens their windows.
- The SS12F15 slide switch stands upright behind the front wall right of the right front screw post, its body above the load cell: its knob must slide through an aligned wall slot clear of the USB-C pocket, the lower-ear holder in front of the load cell must stop it in X, Y and down, and the lid must close the slot above the knob, back the upper ear and stop the switch lifting wherever it seats.
- Fasteners are countersunk self-tapping screws sold as M2.5×10 (measured 2.4 mm thread, 4.8 mm head, 10.3 mm overall); re-measure the `screw_*` dimensions if they change. Heads seat flush in lid countersinks. Keep screw centers on the load-cell notch centers, aligned between main and lid, clear of the battery, at least `screw_edge_inset` inside every outer face, and with pilot holes deeper than the seated screw. Screws form their thread only over `screw_thread_len` near the tip, below a clear bore, so driving them cannot twist the heads off.
- Case supports may touch the PCB only inside the bare bottom-side windows in `case/dimensions.scad`, and the lid only the flat USB-C shell top; re-derive the windows, cable pads, component positions and stack heights from `crimpdeq-pcb`'s `dist/index/circuit.json` (`npm run build`), at the PCB release with this case's major version, whenever the board changes. The board sits top side up and unrotated, so a tscircuit offset (x, y) from the board center is case-local (x, y); never mirror or rotate it.
- Nothing in the main body may hang over the load cell or the battery: PCB supports stand on the floor in front of them, and the load cell, battery and board must drop in from above.
- Keep wire routes from the switch, the battery's front leads and the load-cell strain gauge to the cable pads open, checked with realistic bundle sizes, and leave room under every cable pad for its solder joint. Keep the switch wire lane between the right front screw post and the battery's front stop rib open. Re-measure `gauge_cover_*`, the `switch_*` envelope and the battery if those parts change.
- Keep internal supports chunky and fused to the floor or walls; no free-standing slender pillars. Lid features hanging below the seam, such as the switch tab and rib, must join a wall, rib or the lid lip, not stand alone.
- The main body prints as assembled, floor at Z=0; `print_layout=true` puts the lid's outer face on the bed.

## Validation

- Run the full check after substantive geometry or clearance changes:
  `CHECK_JOBS=4 OPENSCAD_RENDER_FN=24 bash scripts/check-collisions.sh`
- Use a timeout of 550 seconds for that command: it takes seconds on the snapshot, but minutes on OpenSCAD 2021.01.
- CI and releases use the OpenSCAD snapshot pinned in `.github/actions/setup-openscad`; update its version and SHA-256 together. `compat.yml` runs the check weekly on OpenSCAD 2021.01, so keep the design compatible with both.
- A deliberately empty OpenSCAD intersection exits non-zero; let `scripts/check-collisions.sh` interpret it. It runs OpenSCAD with `--hardwarnings` and rejects logged errors, because a warning or failed assertion can silently drop a probe and fake an empty result.
- The snapshot's Manifold backend keeps zero-thickness slivers where faces coincide: stop a probe expected to be empty 0.01 mm short of any face it would touch.
- Add collision modes in both `case/collision_check.scad` and `scripts/check-collisions.sh` when introducing a new fit invariant.
- Both exported STLs must contain exactly one connected component.
- Keep `scripts/check-collisions.sh` compatible with macOS Bash 3.2; do not use `wait -n`.

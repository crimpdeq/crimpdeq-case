//
// Main enclosure part (base body)
// - load-cell pads and notch pins
// - floor column carrying the PCB under the USB-C connector
// - screw pilots for the self-tapping screws, threaded only near the tip
// - front-wall USB-C opening, switch channel and knob slot
// - open carabiner U-slots
//

include <placement.scad>
use <assembly.scad>
use <case_lid.scad>

render_fn = is_undef(render_fn) ? 96 : render_fn;
$fn = render_fn;

/*** Enclosure parameters ***/
internal_feature_embed = 0.15; // overlap internal features into the shell for a fused STL

// Parameters
show_assembly = true;
show_lid_preview = true;
lid_preview_alpha = 0.8; // higher alpha = more opaque

/*** Derived placement ***/
thread_depth = screw_tip_depth + screw_thread_tip_clear;
notch_pin_d = notch_d - 2 * notch_pin_clear;

assert(thread_depth <= seam_z - floor_t,
    str("Screw pilot depth ", thread_depth, " mm does not fit the posts."));
assert(screw_thread_d < screw_d && screw_d < screw_shank_clear_d && screw_shank_clear_d <= screw_post_d - 3,
    "The screw must thread in the pilot, pass the clear bore and leave 1.5 mm of post rim.");
assert(shank_clear_depth > 0 && screw_thread_len >= 1.5 * screw_d && screw_thread_len <= 2 * screw_d,
    "The screw must thread 1.5 to 2 diameters below a clear bore: enough to hold the lid, short enough to strip before the screw snaps.");
assert(screw_x - screw_post_d / 2 > max([for (p = pcb_cable_pads) abs(p[0])]) + wire_d / 2 + 0.5,
    "The front screw posts must leave a lane beside the wire pads.");
assert(usb_x + usb_pocket_w / 2 < switch_x - switch_knob_slot_w / 2 - 1,
    "The switch knob slot must clear the USB-C pocket.");

module loadcell_pads() {
    for (x_sign = [-1, 1], y_sign = [-1, 1])
        box(x_sign * span(loadcell_pad_x, loadcell_pad_size[0] / 2),
            y_sign * span(loadcell_pad_y, loadcell_pad_size[1] / 2),
            [floor_top_z - internal_feature_embed, loadcell_bottom_z]);
}

// Floor pins in the four edge notches hold the plate in X and Y. They end
// flush with its top face, below the switch.
module notch_pins() {
    for (x_sign = [-1, 1], y_sign = [-1, 1])
        translate([x_sign * notch_x, y_sign * lc_W / 2, floor_top_z - internal_feature_embed])
            cylinder(d = notch_pin_d, h = loadcell_top_z - floor_top_z + internal_feature_embed);
}

// Floor column from the front wall to the battery front, which it stops, with
// the battery-lead recess in its rear end. It stays below the bottom parts;
// fingers on top carry the board on its bare support windows, inset by the
// board's play: pcb_guide_clear sideways and pcb_front_gap toward the rear.
// The lid clamps the board onto them through the USB-C shell, right above.
module pcb_column() {
    difference() {
        box(pcb_column_x, [inner_front_y - internal_feature_embed, battery_stop_front_y],
            [floor_top_z - internal_feature_embed, pcb_column_top_z]);
        box(battery_lead_recess[0], battery_lead_recess[1], battery_lead_recess[2]);
    }
    translate([0, pcb_y, 0])
        for (w = pcb_support_windows)
            box([w[0] + pcb_guide_clear, w[1] - pcb_guide_clear], [w[2], w[3] - pcb_front_gap],
                [pcb_column_top_z - internal_feature_embed, pcb_board_bottom_z]);
}

// The posts merge into the front and rear walls; the front posts' flat inner
// faces guide the board's long edges, and the rear ones mirror them.
module screw_posts() {
    guide_x = pcb_W / 2 + pcb_guide_clear;
    for (x_sign = [-1, 1], y_sign = [-1, 1])
        linear_extrude(height = seam_z)
            hull() {
                translate([x_sign * screw_x, y_sign * screw_y])
                    circle(d = screw_post_d);
                translate([x_sign > 0 ? guide_x : -screw_x, y_sign > 0 ? screw_y : -inner_rear_y - internal_feature_embed])
                    square([screw_x - guide_x, inner_rear_y + internal_feature_embed - screw_y]);
            }
}

module screw_pilots() {
    each_screw(seam_z - thread_depth)
        cylinder(d = screw_thread_d, h = thread_depth + 0.1);
    each_screw(seam_z - shank_clear_depth)
        cylinder(d = screw_shank_clear_d, h = shank_clear_depth + 0.1);
}

// Close the electronics bay below the load cell around each slot.
module main_carabiner_slot_walls() {
    linear_extrude(height = loadcell_bottom_z - loadcell_slot_clear_z)
        intersection() {
            union() {
                carabiner_slot_wall_2d(-1);
                carabiner_slot_wall_2d(1);
            }
            case_outline_2d();
        }
}

module carabiner_slot_cuts() {
    translate([0, 0, -0.2])
        linear_extrude(height = seam_z + 0.4)
            for (x_sign = [-1, 1])
                carabiner_slot_2d(x_sign);
}

// Channel the switch drops into, from the floor to the top of its body: a
// ledge under it, side walls beside it and lips behind its body, either side
// of a slit for the lugs and their joints. It merges into the right front
// screw post.
module switch_channel() {
    difference() {
        box(span(switch_x, switch_channel_half_w), [inner_front_y - internal_feature_embed, switch_channel_rear_y],
            [floor_top_z - internal_feature_embed, switch_channel_top_z]);
        box(span(switch_x, switch_body_w / 2 + switch_clear), [inner_front_y - 0.1, switch_body_rear_y + switch_clear],
            [switch_bottom_z, switch_channel_top_z + 0.1]);
        box(span(switch_x, switch_slit_w / 2), [switch_body_rear_y, switch_channel_rear_y + 0.1],
            [switch_bottom_z, switch_channel_top_z + 0.1]);
    }
}

// The knob slot runs out through the top of the main body, so the switch
// drops in; the lid tab closes it above the knob.
module switch_knob_slot() {
    box(span(switch_x, switch_knob_slot_w / 2), [outer_front_y - 0.1, inner_front_y + 0.1],
        [switch_knob_z[0] - switch_knob_clear, seam_z + 0.1]);
}

// Centered on the bottom face, mirrored so it reads from below.
module brand_engrave_bottom() {
    translate([0, 0, -0.1])
        linear_extrude(height = brand_depth + 0.1)
            mirror([1, 0, 0])
                rotate([0, 0, -90])
                    resize([brand_l, 0], auto = true)
                        text(brand_text, font = brand_font, halign = "center", valign = "center");
}

// Reads from behind the rear wall.
module brand_engrave_rear_wall() {
    translate([0, outer_rear_y - rear_brand_depth, seam_z / 2])
        rotate([90, 0, 180])
            linear_extrude(height = rear_brand_depth + 0.1)
                resize([rear_brand_w, 0], auto = true)
                    text(rear_brand_text, font = brand_font, halign = "center", valign = "center");
}

module main_part() {
    difference() {
        union() {
            difference() {
                linear_extrude(height = seam_z)
                    case_outline_2d();
                translate([0, 0, floor_top_z])
                    linear_extrude(height = seam_z)
                        cavity_2d();
            }
            loadcell_pads();
            notch_pins();
            pcb_column();
            screw_posts();
            main_carabiner_slot_walls();
            switch_channel();
        }
        screw_pilots();
        carabiner_slot_cuts();
        end_wall_grooves();
        switch_knob_slot();
        usb_hole_cut();
        usb_pocket_cut();
        brand_engrave_bottom();
        brand_engrave_rear_wall();
    }
}

main_part();

if ($preview && show_assembly)
    %full_assembly();

if ($preview && show_lid_preview)
    color([0.8, 0.8, 0.8, lid_preview_alpha])
        lid_part();

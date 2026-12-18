//
// Main enclosure part (base body)
// - load-cell pads
// - screw posts through the load cell's edge notches, which retain it, with
//   pilots for the self-tapping screws, threaded only near the tip
// - floor column carrying the PCB under the USB-C connector, and guide ribs
// - front-wall USB-C opening, switch holder, knob slot and ON/OFF labels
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

assert(thread_depth <= seam_z - floor_t,
    str("Screw pilot depth ", thread_depth, " mm does not fit the posts."));
assert(screw_thread_d < screw_d && screw_d < screw_shank_clear_d && screw_shank_clear_d <= screw_post_d - 3,
    "The screw must thread in the pilot, pass the clear bore and leave 1.5 mm of post rim.");
assert(shank_clear_depth > 0 && screw_thread_len >= 1.5 * screw_d && screw_thread_len <= 2 * screw_d,
    "The screw must thread 1.5 to 2 diameters below a clear bore: enough to hold the lid, short enough to strip before the screw snaps.");
assert(pcb_guide_x[0] > max([for (p = pcb_cable_pads) abs(p[0])]) + wire_d / 2 + 0.5,
    "The board guide ribs must leave a lane beside the wire pads.");
assert(usb_x + usb_pocket_w / 2 < switch_knob_slot_x[0] - 1,
    "The switch knob slot must clear the USB-C pocket.");
assert(switch_z + switch_label_spacing / 2 + switch_label_size <= switch_lid_tab_z[0]
    && switch_z - switch_label_spacing / 2 - switch_label_size >= switch_knob_z[0] - switch_knob_clear,
    "The ON and OFF labels must stay within the knob slot's height.");

module loadcell_pads() {
    for (x_sign = [-1, 1], y_sign = [-1, 1])
        box(x_sign * span(loadcell_pad_x, loadcell_pad_size[0] / 2),
            y_sign * span(loadcell_pad_y, loadcell_pad_size[1] / 2),
            [floor_top_z - internal_feature_embed, loadcell_bottom_z]);
}

// Floor column from the front wall to the load cell's guard. It stays below
// the bottom parts; fingers on top carry the board on its bare support
// windows, inset by the board's play: pcb_guide_clear sideways and
// pcb_front_gap toward the rear, and they end with the column. The lid clamps
// the board onto them through the USB-C shell, right above.
module pcb_column() {
    box(pcb_column_x, [inner_front_y - internal_feature_embed, pcb_column_y[1]],
        [floor_top_z - internal_feature_embed, pcb_column_top_z]);
    for (w = pcb_support_windows)
        box([w[0] + pcb_guide_clear, w[1] - pcb_guide_clear],
            [pcb_y + w[2], min(pcb_y + w[3] - pcb_front_gap, pcb_column_y[1])],
            [pcb_column_top_z - internal_feature_embed, pcb_board_bottom_z]);
}

// The posts fill the plate's four edge notches, holding it in X and Y, and
// merge into the front and rear walls.
module screw_posts() {
    linear_extrude(height = seam_z)
        screw_posts_2d(internal_feature_embed);
}

// Ribs on the front wall guide the board's long edges.
module pcb_guides() {
    for (s = [-1, 1])
        box(s * pcb_guide_x, [inner_front_y - internal_feature_embed, pcb_column_y[1]],
            [floor_top_z - internal_feature_embed, seam_z]);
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

// Holder for the lower ear in front of the load cell: a floor ledge under it,
// side walls beside it and a lip behind it, leaving a groove along the wall.
// It merges into the right front screw post.
module switch_holder() {
    difference() {
        box(span(switch_x, switch_holder_half_w), [inner_front_y - internal_feature_embed, switch_lip_y[1]],
            [floor_top_z - internal_feature_embed, switch_holder_top_z]);
        box(span(switch_x, switch_flange_w / 2 + switch_clear), [inner_front_y - 0.1, switch_lip_y[0]],
            [switch_ear_z[0], switch_holder_top_z + 0.1]);
    }
}

// The knob slot runs out through the top of the main body, so the switch
// drops in. Above the knob a wider notch takes the lid tab, which closes it.
module switch_knob_slot() {
    box(switch_knob_slot_x, [outer_front_y - 0.1, inner_front_y + 0.1],
        [switch_knob_z[0] - switch_knob_clear, seam_z + 0.1]);
    box(switch_tab_notch_x, [outer_front_y - 0.1, inner_front_y + 0.1],
        [switch_lid_tab_z[0] - switch_knob_clear, seam_z + 0.1]);
}

// ON above OFF, centered on the knob's travel and within the slot's height,
// reading from the front.
module switch_labels() {
    for (l = [["ON", "bottom", switch_z + switch_label_spacing / 2],
              ["OFF", "top", switch_z - switch_label_spacing / 2]])
        translate([switch_knob_slot_x[0] - switch_label_gap, outer_front_y + switch_label_depth, l[2]])
            rotate([90, 0, 0])
                linear_extrude(height = switch_label_depth + 0.1)
                    scale([switch_label_stretch, 1])
                        text(l[0], size = switch_label_size, font = brand_font, halign = "right", valign = l[1]);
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
            pcb_column();
            screw_posts();
            pcb_guides();
            main_carabiner_slot_walls();
            switch_holder();
        }
        screw_pilots();
        carabiner_slot_cuts();
        end_wall_grooves();
        switch_knob_slot();
        switch_labels();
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

//
// Lid enclosure part
// - screw holes aligned with case_main.scad
// - carabiner slot walls that close the electronics bay above the load cell
// - USB-C receptacle pocket and shell clamp, PCB rear stops, battery hold-downs,
//   side, front and rear stops
// - switch tab closing the knob slot and holding the switch down
// - countersunk screw holes
// - locating lip inside the main walls
//

include <placement.scad>
use <pcb.scad>

render_fn = is_undef(render_fn) ? 96 : render_fn;
$fn = render_fn;

/*** Enclosure parameters ***/
screw_hole_lead_in_d = 3.8; // underside funnel for easier post entry during assembly
screw_hole_lead_in_depth = 0.3;

internal_feature_embed = 0.15; // overlap underside features into the roof for a fused STL

print_layout = false; // true: flip lid for support-free printing (outer top face on bed)

/*** Derived placement ***/
assert(led_window_t > 0 && led_window_t < lid_t - 1,
    "The LED windows must close the holes and leave them deep.");
assert(screw_head_d < screw_countersink_d && screw_d < screw_clear_d,
    "The screw head and shank must clear the countersink and lid hole.");
assert(countersink_depth + screw_hole_lead_in_depth <= lid_t - 0.3,
    str("The countersink and lead-in must leave a straight lid hole. countersink=",
        countersink_depth, " mm."));
assert(lid_lip_clear <= (screw_clear_d - screw_d) / 2,
    "The lip must locate the lid before the screws touch their lid holes.");
assert(lid_lip_chamfer < lid_lip_t && lid_lip_chamfer < lid_lip_depth,
    "The lip chamfer must leave a flat lip face.");
assert(switch_lid_cheek_x[1] > switch_x + switch_holder_half_w + lid_lip_clear,
    "The switch tab cheek must join the lid lip.");

// Strip inside the main walls, clear of the board and its guide ribs, the
// screw posts, the switch and the end-wall grooves.
module lid_lip_2d() {
    difference() {
        offset(delta = -lid_lip_clear)
            cavity_2d();
        offset(delta = -lid_lip_clear - lid_lip_t)
            cavity_2d();
        square([2 * (pcb_guide_x[1] + lid_lip_clear), 2 * outer_rear_y + 1], center = true);
        offset(delta = lid_lip_clear)
            screw_posts_2d();
        translate([switch_x - switch_holder_half_w - lid_lip_clear, -outer_rear_y - 1])
            square([2 * (switch_holder_half_w + lid_lip_clear), switch_lid_rib_y[1] + lid_lip_clear + outer_rear_y + 1]);
        square([2 * outer_end_x + 1, 2 * (slot_wall_outer_y + slot_wall_fit + lid_lip_clear)], center = true);
    }
}

// Chamfered on the outer bottom edge, so it drops into the main body.
module lid_lip() {
    z0 = seam_z - lid_lip_depth;
    intersection() {
        translate([0, 0, z0])
            linear_extrude(height = lid_lip_depth + internal_feature_embed)
                lid_lip_2d();
        hull() {
            translate([0, 0, z0])
                linear_extrude(height = 0.01)
                    offset(delta = -lid_lip_clear - lid_lip_chamfer)
                        cavity_2d();
            translate([0, 0, z0 + lid_lip_chamfer])
                linear_extrude(height = lid_lip_depth - lid_lip_chamfer + internal_feature_embed)
                    offset(delta = -lid_lip_clear)
                        cavity_2d();
        }
    }
}

// The countersink runs 0.1 mm past the lid top at the same 45 degree slope.
module screw_holes() {
    each_screw(seam_z - 0.1)
        cylinder(d = screw_clear_d, h = lid_t + 0.2);
    each_screw(seam_z - 0.1)
        cylinder(d1 = screw_hole_lead_in_d, d2 = screw_clear_d, h = screw_hole_lead_in_depth + 0.1);
    each_screw(lid_top_z - countersink_depth)
        cylinder(d1 = screw_clear_d, d2 = screw_countersink_d + 0.2, h = countersink_depth + 0.1);
}

module lid_screw_shank_fit_probe() {
    each_screw(seam_z - 0.2)
        cylinder(d = screw_d, h = lid_t + 0.4);
}

// Seated countersunk heads, raised by dz.
module lid_screw_head_probe(dz) {
    each_screw(lid_top_z - screw_head_sink - screw_head_h + dz)
        cylinder(d1 = screw_d, d2 = screw_head_d, h = screw_head_h);
}

// Blind from the underside, leaving the window at the outer face.
module led_view_hole(x, y, d) {
    translate([x, y, seam_z - 0.1])
        cylinder(d = d, h = lid_t - led_window_t + 0.1);
}

module led_view_holes() {
    led_view_hole(status_led_x, status_led_view_y, status_led_view_d);
    led_view_hole(rgb_led_x, rgb_led_view_y, rgb_led_view_d);
}

// Close the electronics bay above the load cell around each slot; the
// straight wall ends reach into the end-wall grooves. Their battery faces are
// chamfered at the bottom like the battery side stops, so they leave the
// stops' lead-in to them.
module lid_carabiner_slot_walls() {
    x_in = carabiner_slot_inner_x - loadcell_slot_wall_t;
    difference() {
        translate([0, 0, lid_hold_down_z])
            linear_extrude(height = seam_z + internal_feature_embed - lid_hold_down_z)
                intersection() {
                    union() {
                        carabiner_slot_wall_2d(-1);
                        carabiner_slot_wall_2d(1);
                    }
                    lid_slot_wall_bound_2d();
                }
        for (s = [-1, 1])
            hull() {
                box(s * [x_in - 0.1, x_in + battery_stop_chamfer], span(0, slot_wall_outer_y),
                    [lid_hold_down_z - 0.1, lid_hold_down_z]);
                box(s * [x_in - 0.1, x_in], span(0, slot_wall_outer_y),
                    [lid_hold_down_z + battery_stop_chamfer, lid_hold_down_z + battery_stop_chamfer + 0.01]);
            }
    }
}

module lid_carabiner_slot_cuts() {
    translate([0, 0, seam_z - 0.1])
        linear_extrude(height = lid_t + 0.2)
            for (x_sign = [-1, 1])
                carabiner_slot_2d(x_sign);
}

// The receptacle rises above the seam into this pocket, which clears it
// wherever the lid seats and the board sits within its guides.
module usb_lid_pocket() {
    translate([0, pcb_y, seam_z - 0.1])
        linear_extrude(height = usb_lid_pocket_top_z - seam_z + 0.1)
            offset(delta = lid_seat_play + pcb_guide_clear + usb_lid_clear)
                pcb_rect_2d(usb_rect);
}

// Hangs from the pocket roof onto the shell top.
module usb_clamp() {
    translate([0, pcb_y, usb_top_z - usb_clamp_preload])
        linear_extrude(height = usb_lid_pocket_top_z + internal_feature_embed - (usb_top_z - usb_clamp_preload))
            pcb_rect_2d(usb_clamp_rect);
}

module pcb_rear_stops() {
    w = pcb_rear_stop_x[1] - pcb_rear_stop_x[0];
    y0 = pcb_rear_y + pcb_rear_stop_clear;
    z_chamfer = pcb_rear_stop_z_min + pcb_rear_stop_chamfer;
    for (s = [-1, 1])
        translate([s > 0 ? pcb_rear_stop_x[0] : -pcb_rear_stop_x[1], y0, 0])
            hull() {
                translate([0, 0, z_chamfer])
                    cube([w, pcb_rear_stop_t, seam_z - z_chamfer + internal_feature_embed]);
                translate([0, pcb_rear_stop_chamfer, pcb_rear_stop_z_min])
                    cube([w, pcb_rear_stop_t - pcb_rear_stop_chamfer, 0.01]);
            }
}

module battery_hold_downs() {
    for (s = [-1, 1])
        box(s * battery_hold_down_x, battery_hold_down_y,
            [battery_top_z + battery_hold_down_clear, seam_z + internal_feature_embed]);
}

// A stop from the lid down to just above the load cell, spanning x and y. At
// the bottom it narrows to x_low and y_low on its battery side over
// battery_stop_chamfer, so the closing lid pushes the battery into place.
module battery_stop(x, y, x_low, y_low) {
    z_chamfer = lid_hold_down_z + battery_stop_chamfer;
    hull() {
        box(x, y, [z_chamfer, seam_z + internal_feature_embed]);
        box(x_low, y_low, [lid_hold_down_z, z_chamfer]);
    }
}

// Ribs from each hold-down down beside the battery.
module battery_side_stops() {
    x0 = battery_side_stop_x[0];
    x1 = battery_side_stop_x[1];
    for (s = [-1, 1])
        battery_stop(s * [x0, x1], battery_hold_down_y, s * [x0 + battery_stop_chamfer, x1], battery_hold_down_y);
}

// Ribs from each hold-down's front end down in front of the battery's corner.
module battery_front_stops() {
    y = [battery_hold_down_y[0], battery_stop_front_y];
    for (s = [-1, 1])
        battery_stop(s * [battery_hold_down_x[0], battery_side_stop_x[1]], y,
            s * [battery_hold_down_x[0], battery_side_stop_x[1]], [y[0], y[1] - battery_stop_chamfer]);
}

// The battery ends over the load cell, so this wall stops just above it.
module battery_rear_stop() {
    x = span(0, bat_W / 2 - battery_rear_stop_inset);
    y = [battery_stop_rear_y, battery_stop_rear_y + battery_rear_stop_t];
    battery_stop(x, y, x, [y[0] + battery_stop_chamfer, y[1]]);
}

// Fills the knob slot and its wall notch above the knob's travel, in front of
// the upper ear, and turns back beside the switch body as a cheek into the
// lid lip. A rib from the cheek behind the upper ear backs the switch. All
// clear the notch and the switch wherever the lid seats.
module switch_slot_tab() {
    z = [switch_lid_tab_z[0], seam_z + internal_feature_embed];
    box([switch_knob_slot_x[0] + lid_seat_play, switch_lid_cheek_x[1]],
        [outer_front_y, inner_front_y - lid_seat_play - switch_hold_down_clear], z);
    box(switch_lid_cheek_x, [outer_front_y, switch_lid_rib_y[1]], z);
    box([switch_x - switch_flange_w / 2, switch_lid_cheek_x[1]], switch_lid_rib_y,
        [switch_body_z[1] + switch_hold_down_clear, z[1]]);
}

module brand_engrave_lid() {
    translate([0, 0, lid_top_z - brand_depth])
        linear_extrude(height = brand_depth + 0.1)
            rotate([0, 0, 90])
                resize([brand_l, 0], auto = true)
                    text(brand_text, font = brand_font, halign = "center", valign = "center");
}

module lid_part() {
    difference() {
        union() {
            translate([0, 0, seam_z])
                linear_extrude(height = lid_t)
                    case_outline_2d();
            lid_carabiner_slot_walls();
            lid_lip();
            pcb_rear_stops();
            battery_hold_downs();
            battery_side_stops();
            battery_front_stops();
            battery_rear_stop();
            switch_slot_tab();
        }
        screw_holes();
        led_view_holes();
        lid_carabiner_slot_cuts();
        usb_pocket_cut(lid_seat_play);
        usb_lid_pocket();
        brand_engrave_lid();
    }
    usb_clamp();
}

module lid_part_print_layout() {
    translate([0, 0, lid_top_z])
        rotate([180, 0, 0])
            lid_part();
}

if (print_layout) {
    lid_part_print_layout();
} else {
    lid_part();
}

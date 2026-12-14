//
// Crimpdeq assembly: load cell, battery, PCB and switch in case coordinates
// Units: mm
//

use <load_cell.scad>
use <battery.scad>
use <pcb.scad>
include <placement.scad>

render_fn = is_undef(render_fn) ? 96 : render_fn;
$fn = render_fn;

module asm_loadcell() {
    translate([0, 0, loadcell_bottom_z]) {
        linear_extrude(height = lc_T)
            loadcell_2d();
        loadcell_gauge_cover();
    }
}

module asm_battery() {
    translate([0, battery_y, battery_bottom_z + bat_T / 2])
        battery_model();
}

module asm_pcb() {
    translate([0, pcb_y, pcb_board_bottom_z])
        pcb_model();
}

// Flange on the inner front-wall face, body, lugs with the solder joints on
// the middle and left ones, and the knob swept over its travel. inset shrinks
// every box, so faces the switch shares with its seat leave no sliver.
module asm_switch(inset = 0) {
    module part(x, y, z) {
        box([x[0] + inset, x[1] - inset], [y[0] + inset, y[1] - inset], [z[0] + inset, z[1] - inset]);
    }

    part(span(switch_x, switch_flange_l / 2), [inner_front_y, switch_body_y], switch_ear_z);
    part(span(switch_x, switch_body_l / 2), [switch_body_y, switch_body_rear_y], switch_body_z);
    part(span(switch_x, switch_lug_pitch + switch_lug_w / 2), [switch_body_rear_y, switch_lug_tip_y],
        span(switch_z, switch_lug_t / 2));
    part([switch_x - switch_lug_pitch - switch_joint_d / 2, switch_x + switch_joint_d / 2],
        [switch_body_rear_y, switch_rear_y], span(switch_z, switch_joint_d / 2));
    part(switch_knob_x, [inner_front_y - switch_knob_h, inner_front_y], span(switch_z, switch_knob_w / 2));
}

module full_assembly(show_pcb = true) {
    color("silver") asm_loadcell();
    asm_battery();
    if (show_pcb)
        asm_pcb();
    color("red") asm_switch();
}

full_assembly();

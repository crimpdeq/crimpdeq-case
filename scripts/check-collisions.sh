#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

scad_file="$repo_root/case/collision_check.scad"

if [[ ! -f "$scad_file" ]]; then
    echo "Missing collision check file: $scad_file" >&2
    exit 1
fi

if ! command -v openscad >/dev/null 2>&1; then
    echo "openscad not found in PATH" >&2
    exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo "python3 not found in PATH" >&2
    exit 1
fi

openscad_cmd=(openscad)
if [[ -z "${DISPLAY:-}" ]] && command -v xvfb-run >/dev/null 2>&1; then
    openscad_cmd=(xvfb-run -a openscad)
fi

cpu_count() {
    if command -v nproc >/dev/null 2>&1; then
        nproc
    elif command -v getconf >/dev/null 2>&1; then
        getconf _NPROCESSORS_ONLN
    else
        echo 1
    fi
}

default_jobs="$(cpu_count)"
if [[ ! "$default_jobs" =~ ^[0-9]+$ ]] || (( default_jobs < 1 )); then
    default_jobs=1
fi
if (( default_jobs > 4 )); then
    default_jobs=4
fi

render_fn="${OPENSCAD_RENDER_FN:-24}"
check_jobs="${CHECK_JOBS:-$default_jobs}"
if [[ ! "$render_fn" =~ ^[0-9]+$ ]] || (( render_fn < 3 )); then
    echo "OPENSCAD_RENDER_FN must be an integer >= 3 (got: $render_fn)" >&2
    exit 1
fi

if [[ ! "$check_jobs" =~ ^[0-9]+$ ]] || (( check_jobs < 1 )); then
    echo "CHECK_JOBS must be an integer >= 1 (got: $check_jobs)" >&2
    exit 1
fi

# A warning such as an undefined value can silently drop a probe and turn a
# real collision into an empty result, so treat warnings as errors.
openscad_defs=(
    --hardwarnings
    -D "render_fn=${render_fn}"
)

checks=(
    "main_lid_eps_up empty"
    "main_lid_eps_down nonempty"
    "main_lid_shifted empty"
    "main_lid_lip_stop_x_neg nonempty"
    "main_lid_lip_stop_x_pos nonempty"
    "main_lid_lip_stop_y_neg nonempty"
    "main_lid_lip_stop_y_pos nonempty"
    "main_loadcell_eps_z_minus nonempty"
    "main_loadcell_eps_z_plus empty"
    "main_loadcell_arm_x_neg empty"
    "main_loadcell_arm_x_pos empty"
    "main_loadcell_play empty"
    "main_loadcell_stop_x_neg nonempty"
    "main_loadcell_stop_x_pos nonempty"
    "main_loadcell_stop_y_pos nonempty"
    "main_loadcell_stop_y_neg nonempty"
    "main_eye_access_x_neg empty"
    "main_eye_access_x_pos empty"
    "main_battery empty"
    "main_loadcell_drop_in empty"
    "main_battery_drop_in empty"
    "main_pcb_drop_in empty"
    "main_pcb_eps_z_minus nonempty"
    "main_pcb_play empty"
    "main_pcb_guide_x_neg nonempty"
    "main_pcb_guide_x_pos nonempty"
    "main_pcb_front_stop nonempty"
    "main_cable_pad_wires empty"
    "main_switch_wires empty"
    "main_battery_wires empty"
    "main_loadcell_wires empty"
    "main_switch empty"
    "main_switch_back_stop nonempty"
    "main_switch_side_stop_x_neg nonempty"
    "main_switch_side_stop_x_pos nonempty"
    "main_switch_seat nonempty"
    "main_screw_pilot_fit empty"
    "main_screw_shank_clear empty"
    "main_screw_thread nonempty"
    "main_usb_cable empty"
    "main_usb_overmold_stop nonempty"
    "main_corner_end_xn_yn nonempty"
    "main_corner_end_xn_yp nonempty"
    "main_corner_end_xp_yn nonempty"
    "main_corner_end_xp_yp nonempty"
    "main_slot_seal_xn_yn nonempty"
    "main_slot_seal_xn_yp nonempty"
    "main_slot_seal_xp_yn nonempty"
    "main_slot_seal_xp_yp nonempty"
    "lid_loadcell empty"
    "lid_loadcell_lift empty"
    "lid_eye_access_x_neg empty"
    "lid_eye_access_x_pos empty"
    "lid_corner_roof_xn_yn nonempty"
    "lid_corner_roof_xn_yp nonempty"
    "lid_corner_roof_xp_yn nonempty"
    "lid_corner_roof_xp_yp nonempty"
    "lid_battery empty"
    "lid_battery_shifted empty"
    "lid_battery_rear_stop nonempty"
    "lid_battery_front_stop nonempty"
    "lid_battery_front_lead_in empty"
    "lid_battery_rear_lead_in empty"
    "lid_battery_side_lead_in empty"
    "lid_battery_stop_x_neg nonempty"
    "lid_battery_stop_x_pos nonempty"
    "lid_battery_lift nonempty"
    "lid_pcb_clamped nonempty"
    "lid_pcb_outside_clamp empty"
    "lid_pcb_seat_shifted empty"
    "lid_pcb_rear_travel empty"
    "lid_pcb_rear_stop nonempty"
    "lid_usb_receptacle_pocket empty"
    "lid_usb_clamp_off_shell empty"
    "lid_usb_cable empty"
    "lid_usb_cable_shifted empty"
    "lid_switch empty"
    "lid_switch_shifted empty"
    "lid_switch_hold_down nonempty"
    "lid_switch_back_stop nonempty"
    "lid_switch_wires empty"
    "lid_battery_wires empty"
    "lid_loadcell_wires empty"
    "lid_screw_shank_fit empty"
    "lid_screw_head_fit empty"
    "lid_screw_head_seat nonempty"
    "lid_status_led_sightline empty"
    "lid_rgb_led_sightline empty"
    "lid_led_windows_closed empty"
    "lid_title_led_clear empty"
    "battery_on_loadcell nonempty"
    "loadcell_pcb empty"
    "loadcell_switch empty"
    "battery_pcb empty"
    "battery_lift_pcb empty"
    "battery_wires empty"
    "switch_wires empty"
    "pcb_wires empty"
    "battery_switch empty"
    "pcb_switch empty"
)

check_mode() {
    local mode="$1"
    local expected="$2"
    local log_file="$tmp_dir/${mode}.log"
    local out_file="$tmp_dir/${mode}.stl"
    local status_file="$tmp_dir/${mode}.status"
    local error_file="$tmp_dir/${mode}.error"
    local result

    if "${openscad_cmd[@]}" "${openscad_defs[@]}" -D "mode=\"${mode}\"" -o "$out_file" "$scad_file" >"$log_file" 2>&1; then
        result="nonempty"
    else
        if grep -q "Current top level object is empty" "$log_file"; then
            result="empty"
        else
            printf '%-28s %s\n' "$mode" "openscad-error" >"$status_file"
            {
                echo "openscad error for mode=$mode"
                tail -n 50 "$log_file" || true
            } >"$error_file"
            return 1
        fi
    fi

    printf '%-28s %s (expected %s)\n' "$mode" "$result" "$expected" >"$status_file"
    if [[ "$result" != "$expected" ]]; then
        {
            echo "Collision check failed for mode=$mode"
            tail -n 50 "$log_file" || true
        } >"$error_file"
        return 1
    fi
}

echo "Running collision matrix with: ${openscad_cmd[*]} ${openscad_defs[*]}"
echo "Running ${#checks[@]} checks with CHECK_JOBS=$check_jobs"

pids=()
failed=0
for check in "${checks[@]}"; do
    IFS=' ' read -r mode expected <<< "$check"
    check_mode "$mode" "$expected" &
    pids+=("$!")

    # macOS ships Bash 3.2, which has no `wait -n`. Waiting for the oldest
    # active job keeps the concurrency bounded and remains portable.
    if (( ${#pids[@]} >= check_jobs )); then
        if ! wait "${pids[0]}"; then
            failed=1
        fi
        pids=("${pids[@]:1}")
    fi
done

# Bash 3.2 treats an empty "${pids[@]}" as unbound under `set -u`.
for pid in ${pids[@]+"${pids[@]}"}; do
    if ! wait "$pid"; then
        failed=1
    fi
done

for check in "${checks[@]}"; do
    IFS=' ' read -r mode _ <<< "$check"
    if [[ -f "$tmp_dir/${mode}.status" ]]; then
        IFS= read -r status_line < "$tmp_dir/${mode}.status"
        printf '%s\n' "$status_line"
    else
        printf '%-28s %s\n' "$mode" "missing-status"
        failed=1
    fi
done

if (( failed )); then
    for check in "${checks[@]}"; do
        IFS=' ' read -r mode _ <<< "$check"
        if [[ -f "$tmp_dir/${mode}.error" ]]; then
            printf '\n--- %s ---\n' "$mode" >&2
            while IFS= read -r line; do
                printf '%s\n' "$line" >&2
            done < "$tmp_dir/${mode}.error"
        fi
    done
    exit 1
fi

echo "Collision checks passed."

echo "Checking exported STL connectivity"
main_stl="$tmp_dir/case_main.stl"
lid_stl="$tmp_dir/case_lid.stl"
"${openscad_cmd[@]}" "${openscad_defs[@]}" -D "print_layout=true" -o "$main_stl" "$repo_root/case/case_main.scad" >/dev/null 2>&1
"${openscad_cmd[@]}" "${openscad_defs[@]}" -D "print_layout=true" -o "$lid_stl" "$repo_root/case/case_lid.scad" >/dev/null 2>&1
coupon_main_stl="$tmp_dir/fit_coupon_main.stl"
coupon_lid_stl="$tmp_dir/fit_coupon_lid.stl"
"${openscad_cmd[@]}" "${openscad_defs[@]}" -D 'part="main"' -o "$coupon_main_stl" "$repo_root/case/fit_coupon.scad" >/dev/null 2>&1
"${openscad_cmd[@]}" "${openscad_defs[@]}" -D 'part="lid"' -o "$coupon_lid_stl" "$repo_root/case/fit_coupon.scad" >/dev/null 2>&1
python3 "$repo_root/scripts/check-stl-components.py" "$main_stl" "$lid_stl" "$coupon_main_stl" "$coupon_lid_stl"

echo "STL connectivity checks passed."

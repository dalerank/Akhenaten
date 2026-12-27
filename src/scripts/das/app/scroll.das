module scroll

[config_table]
function scroll_config(var config : scroll_t_config_t) {
    with (config) {
        mouse_border = 1
        touch_border = 100
        drag_min_delta = 4
        drag_decay_time = 350
        regular_decay_time = 75
        key_wait_time_after_hold = 500
        ms_per_step = 12
        ms_min = 2
        mouse_pan_log_k = 0.052
        step_city.set([60, 44, 30, 20, 16, 12, 10, 8, 6, 4, 2])
        step_empire.set([20, 15, 10, 7, 5, 4, 3, 3, 2, 2, 1])
    }
}

[config_table]
function touch_config(var config : touch_config_t) {
    with (config) {
        click_time = 300u
        not_moving_range = 5
        scroll_finger_radius = 25
        move_end_tolerance = 60u
        stale_touch_time = 3000u
    }
}

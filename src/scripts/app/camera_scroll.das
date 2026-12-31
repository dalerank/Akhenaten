module camera_scroll

require engine_natives

[script_call]
function camera_scroll_update() {
    var tile_step = false
    let delta = city_scroll_delta(tile_step)
    if (delta == int2(0)) {
        return
    }
    let tile = camera_tile()
    scroll_camera(tile_step ? whole_tile_step(delta) : delta)
    if (camera_tile() != tile) {
        decay_city_sound_views()
    }
}

function whole_tile_step(step : int2) : int2 {
    let pos = camera_position()
    let to_tile = camera_snap_to_tile(pos, sign(step)) - pos
    return int2(to_tile.x != 0 ? to_tile.x : step.x, to_tile.y != 0 ? to_tile.y : step.y)
}

[script_call]
function camera_scroll_touch(placing, capture_input : bool) {
    let started = touch_earliest_has_started() != 0
    let ended = touch_earliest_has_ended() != 0
    if (placing) {
        if (started) {
            let view = camera_view_rect()
            scroll_set_margins(view.xy, view.zw)
        }
        if (ended) {
            scroll_restore_margins()
        }
        return
    }
    scroll_restore_margins()
    if (!capture_input) {
        return
    }
    if (started || touch_latest_was_click()) {
        scroll_drag_start(DRAG_TOUCH)
    } elif (ended && touch_earliest_not_click()) {
        scroll_drag_end()
    }
}

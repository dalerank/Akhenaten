module map_rotation

require engine_natives
require game/script_events

[on_event]
function on_rotate_map(ev : event_rotate_map) {
    if (ev.value == int(HotkeyAction.rotate_map_left)) {
        camera_rotate_left()
    } elif (ev.value == int(HotkeyAction.rotate_map_right)) {
        camera_rotate_right()
    }
}

[on_event]
function on_rotate_map_reset(ev : event_rotate_map_reset) {
    camera_rotate_north()
}

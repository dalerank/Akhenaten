module fps_hud

require engine_natives
require game/script_events

let FPS_POS = int2(5, 0)
let UPDATE_MS_POS = int2(40, 0)
let DRAW_MS_POS = int2(70, 0)
let BOTTOM_MARGIN = 19

function draw_number(mark : string; value : int; pos : int2) {
    label_colored("{mark}{value}", pos, Font.normal_white_on_dark, COLOR_FONT_RED)
}

[on_event]
function draw_fps(ev : event_draw_hud) {
    if (!game_feature("gameui_draw_fps") || !(window_is_city_view() || ui_window_is("window_sliding_sidebar"))) {
        return
    }
    begin_widget(int2(0, screen_height() - BOTTOM_MARGIN))
    draw_number("f", ev.fps, FPS_POS)
    draw_number("g", ev.update_ms, UPDATE_MS_POS)
    draw_number("d", ev.draw_ms, DRAW_MS_POS)
    end_widget()
}

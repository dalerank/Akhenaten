module display_options_window

require window_base
require strings

let SCALE_STEP = 5
let SCALE_MIN = 50
let SCALE_MAX = 300
let SIZE_SEPARATOR = " x "

[window(kind=window)]
struct DisplayOptionsWindow : WindowBase {
    original_scale : int
    original_fullscreen : bool
    original_resolution : int2
    original_size : int2

    function config(var ui : WindowParams) {
        ui {
            pos = self.centered()
            draw_underlying = true
            defer_relayout = true

            OuterPanel background { size = (24, 21) }

            Header title {
                pos = (10, 10)
                size = (px(24), 20)
                text = "#display_options_title"
                align = "center"
            }

            Button btnfullscreen {
                pos = (16, 46)
                size = (224, 20)
                onclick_event = "toggle_fullscreen"
            }

            Text videodriver { pos = (px(24) / 2 + 60, 50) }

            Text lbl_scale {
                pos = (16, 78)
                text = "#display_options_ui_scale"
                font = Font.normal_black_on_light
            }

            ArrowDown arrow_scale_down { pos = (264, 74) }
            ArrowUp arrow_scale_up { pos = (288, 74) }

            Text scale_pct {
                pos = (326, 78)
                font = Font.small_plain
            }

            ScrollableList resolutions {
                pos = (16, 100)
                size = (20, 12)
                view_items = 11
                draw_scrollbar_always = true
                onclick_event = "resolution_selected"
            }

            Text save_changes {
                margin = Margin(left = px(24) / 2 - 80, bottom = -35)
                text = loc(43, 5)
            }

            OkButton btnok {
                margin = Margin(left = px(24) / 2 + 10, bottom = -40)
                onclick_event = "accept"
            }

            CancelButton btncancel {
                margin = Margin(left = px(24) / 2 + 60, bottom = -40)
                onclick_event = "go_back"
            }
        }
    }

    function centered() : int2 {
        return int2(sw(-px(24)) / 2, sh(-px(21)) / 2)
    }

    function init() {
        original_scale = display_options_get_scale()
        original_fullscreen = display_options_is_fullscreen()
        original_resolution = game_option_size("gameopt_fullscreen_resolution")
        original_size = game_option_size("gameopt_display_size")

        let windowed = !game_is_fullscreen_only()
        let desktop = !platform_is_android()
        w.resolutions.enabled = desktop && windowed
        w.btnfullscreen.enabled = windowed
        w.videodriver.enabled = desktop

        if (desktop && windowed) {
            w.resolutions.clear_items()
            for (i in range(display_options_video_modes_count())) {
                w.resolutions.add_item(display_options_video_get_mode(i), i)
            }
            self.select_resolution()
        }
        if (desktop) {
            w.videodriver.text = display_options_video_driver_caption()
        }
    }

    function draw_background() {
        w.pos = self.centered()
        w.scale_pct.text = "{display_options_get_scale()}%"
        if (w.btnfullscreen.enabled) {
            w.btnfullscreen.text = loc(42, display_options_is_fullscreen() ? 2 : 1)
        }
    }

    function select_resolution() {
        if (w.resolutions.enabled) {
            let size = display_options_get_resolution()
            w.resolutions.select_item("{size.x}{SIZE_SEPARATOR}{size.y}")
        }
    }

    function set_scale(percent : int) {
        display_options_set_scale(clamp(percent, SCALE_MIN, SCALE_MAX))
    }

    function change_scale(step : int) {
        self.set_scale(display_options_get_scale() + step)
        self.select_resolution()
    }

    function on_arrow_scale_down() {
        self.change_scale(-SCALE_STEP)
    }

    function on_arrow_scale_up() {
        self.change_scale(SCALE_STEP)
    }

    function on_toggle_fullscreen() {
        emit(event_app_toggle_fullscreen(value = 0))
    }

    function on_resolution_selected(text : string) {
        let cross = find(text, SIZE_SEPARATOR)
        if (cross < 0) {
            return
        }
        let size = int2(int(slice(text, 0, cross)), int(slice(text, cross + length(SIZE_SEPARATOR))))
        if (size.x <= 0 || size.y <= 0) {
            return
        }
        display_options_set_fullscreen_resolution(size.x, size.y)
        if (display_options_is_fullscreen()) {
            display_options_set_window_size_setting(size.x, size.y)
        } elif (size != display_options_get_resolution()) {
            emit(event_display_options_apply_resolution(w = size.x, h = size.y))
        }
        display_options_save()
    }

    function on_accept() {
        display_options_save()
        window_go_back()
    }

    function on_go_back() {
        if (original_scale != display_options_get_scale()) {
            self.set_scale(original_scale)
        }
        display_options_set_fullscreen_resolution(original_resolution.x, original_resolution.y)
        display_options_set_window_size_setting(original_size.x, original_size.y)
        if (display_options_is_fullscreen() != original_fullscreen) {
            emit(event_app_toggle_fullscreen(value = 0))
        } elif (!original_fullscreen && display_options_get_window_size() != original_size) {
            emit(event_display_options_apply_resolution(w = original_size.x, h = original_size.y))
        }
        display_options_save()
        window_go_back()
    }
}

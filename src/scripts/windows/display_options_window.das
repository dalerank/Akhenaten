module display_options_window

require window_base
require strings

let WIDTH = 30
let HEIGHT = 27
let SCALE_STEP = 5
let SCALE_MIN = 50
let SCALE_MAX = 300
let SIZE_SEPARATOR = " x "
let CURSOR_OPTION = "gameopt_cursor_scale"
let CURSOR_AUTO = 0
let CURSOR_SCALES = fixed_array(CURSOR_AUTO, 100, 150, 200)
let DRIVER_AUTO = ""
let DRIVER_SLOW = "software"

[window(kind=window)]
struct DisplayOptionsWindow : WindowBase {
    original_scale : int
    original_cursor : float
    original_driver : string
    original_fullscreen : bool
    original_resolution : int2
    original_size : int2

    function config(var ui : WindowParams) {
        ui {
            pos = self.centered()
            draw_underlying = true
            defer_relayout = true

            OuterPanel background { size = (WIDTH, HEIGHT) }

            Header title {
                pos = (10, 10)
                size = (px(WIDTH), 20)
                text = "#display_options_title"
                align = "center"
            }

            Button btnfullscreen {
                pos = (16, 46)
                size = (224, 20)
                onclick_event = "toggle_fullscreen"
            }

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

            Text lbl_cursor {
                pos = (16, 106)
                text = "#display_options_cursor_size"
                font = Font.normal_black_on_light
            }

            ArrowDown arrow_cursor_down { pos = (264, 102) }
            ArrowUp arrow_cursor_up { pos = (288, 102) }

            Text cursor_size {
                pos = (326, 106)
                font = Font.small_plain
            }

            Text lbl_driver {
                pos = (16, 134)
                text = "#display_options_driver"
                font = Font.normal_black_on_light
            }

            ArrowDown arrow_driver_down { pos = (264, 130) }
            ArrowUp arrow_driver_up { pos = (288, 130) }

            Text driver_choice {
                pos = (326, 134)
                font = Font.small_plain
            }

            Text driver_now {
                pos = (16, 158)
                font = Font.small_plain
            }

            Text driver_restart {
                pos = (16, 174)
                text = "#display_options_driver_restart"
                font = Font.small_plain
            }

            ScrollableList resolutions {
                pos = (16, 194)
                size = (25, 12)
                view_items = 11
                draw_scrollbar_always = true
                onclick_event = "resolution_selected"
            }

            Text save_changes {
                margin = Margin(left = px(WIDTH) / 2 - 80, bottom = -35)
                text = loc(43, 5)
            }

            OkButton btnok {
                margin = Margin(left = px(WIDTH) / 2 + 10, bottom = -40)
                onclick_event = "accept"
            }

            CancelButton btncancel {
                margin = Margin(left = px(WIDTH) / 2 + 60, bottom = -40)
                onclick_event = "go_back"
            }
        }
    }

    function centered() : int2 {
        return int2(sw(-px(WIDTH)) / 2, sh(-px(HEIGHT)) / 2)
    }

    function init() {
        original_scale = display_options_get_scale()
        original_cursor = game_option(CURSOR_OPTION)
        original_driver = display_options_saved_video_driver()
        original_fullscreen = display_options_is_fullscreen()
        original_resolution = game_option_size("gameopt_fullscreen_resolution")
        original_size = game_option_size("gameopt_display_size")

        let windowed = !game_is_fullscreen_only()
        let desktop = !platform_is_android()
        w.resolutions.enabled = desktop && windowed
        w.btnfullscreen.enabled = windowed
        w.lbl_cursor.enabled = desktop
        w.cursor_size.enabled = desktop
        w.arrow_cursor_down.enabled = desktop
        w.arrow_cursor_up.enabled = desktop
        w.arrow_cursor_down.readonly = display_options_forced_cursor_scale() != 0
        w.arrow_cursor_up.readonly = display_options_forced_cursor_scale() != 0

        if (desktop && windowed) {
            w.resolutions.clear_items()
            for (i in range(display_options_video_modes_count())) {
                w.resolutions.add_item(display_options_video_get_mode(i), i)
            }
            self.select_resolution()
        }
        let choice = display_options_can_choose_video_driver()
        w.lbl_driver.enabled = choice
        w.arrow_driver_down.enabled = choice
        w.arrow_driver_up.enabled = choice
        w.driver_choice.enabled = choice
        w.driver_restart.enabled = choice
        w.driver_now.enabled = desktop
        w.driver_now.text = "{loc("#display_options_driver_now")} {self.driver_text(display_options_video_driver_caption())}"
    }

    function draw_background() {
        w.pos = self.centered()
        w.scale_pct.text = "{display_options_get_scale()}%"
        w.cursor_size.text = self.cursor_size_text()
        w.driver_choice.text = self.driver_text(display_options_saved_video_driver())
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

    function cursor_size_text() : string {
        let forced = display_options_forced_cursor_scale()
        let percent = forced != 0 ? forced : int(game_option(CURSOR_OPTION))
        return percent == CURSOR_AUTO ? loc("#display_options_cursor_auto") : "{percent}%"
    }

    function change_cursor(step : int) {
        var at = 0
        for (percent, i in CURSOR_SCALES, count()) {
            if (percent == int(game_option(CURSOR_OPTION))) {
                at = i
            }
        }
        set_game_option(CURSOR_OPTION, float(CURSOR_SCALES[clamp(at + step, 0, length(CURSOR_SCALES) - 1)]))
    }

    function on_arrow_cursor_down() {
        self.change_cursor(-1)
    }

    function on_arrow_cursor_up() {
        self.change_cursor(1)
    }

    function driver_text(name : string) : string {
        if (name == DRIVER_AUTO) {
            return loc("#display_options_cursor_auto")
        }
        return name == DRIVER_SLOW ? "{name} ({loc("#display_options_driver_slow")})" : name
    }

    function change_driver(step : int) {
        let count = display_options_video_drivers_count()
        let saved = display_options_saved_video_driver()
        var at = 0
        for (i in range(count)) {
            if (display_options_video_get_driver(i) == saved) {
                at = i + 1
            }
        }
        let next = clamp(at + step, 0, count)
        display_options_save_video_driver(next == 0 ? DRIVER_AUTO : display_options_video_get_driver(next - 1))
    }

    function on_arrow_driver_down() {
        self.change_driver(-1)
    }

    function on_arrow_driver_up() {
        self.change_driver(1)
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
        set_game_option(CURSOR_OPTION, original_cursor)
        if (display_options_saved_video_driver() != original_driver) {
            display_options_save_video_driver(original_driver)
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

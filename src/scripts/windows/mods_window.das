module mods_window

require window_base

let DOT_FRAMES = 30

[window(kind=window)]
struct ModsWindow : WindowBase {
    function config(var ui : WindowParams) {
        ui {
            pos = (sw(-px(40)) / 2, sh(-px(30)) / 2)
            allow_rmb_goback = true

            Background background_image {
                pack = Pack.unloaded
                id = 9
            }

            OuterPanel background { size = (40, 30) }

            Header title {
                margin = Margin(top = 20)
                size = (px(40), 20)
                text = "#mods_window_title"
                align = "center"
            }

            LargeButton unpack_scripts {
                margin = Margin(right = -156, top = 20)
                size = (156, 25)
                text = "#mods_window_unpack_scripts"
            }

            LargeButton refresh_mods {
                margin = Margin(right = -156, top = 44)
                size = (156, 25)
                text = "#mods_window_refresh_list"
            }

            ScrollableList mods {
                pos = (16, 75)
                size = (36, 23)
                view_items = 11
                draw_scrollbar_always = true
                onrender_item = "draw_mod"
                ondoubleclick_event = "doubleclick_item"
            }

            Text bottom_text {
                margin = Margin(bottom = -35)
                size = (px(40), 20)
                text = "#mods_window_hint"
                font = Font.normal_black_on_light
                align = "center"
            }
        }
    }

    function init() {
        log_marker("window_show:mods_window")
        self.fill_list()
    }

    function fill_list() {
        w.mods.clear_items()
        for (i in range(mods_count())) {
            w.mods.add_item(mods_name(i), 0)
        }
    }

    function draw_mod(text : string; x, y, font : int) {
        ui_draw_label("[{self.mod_state(text)}] {mods_display_name(text)}{self.download_dots(text)}", int2(x, y), font)
    }

    function mod_state(id : string) : string {
        if (!mods_downloaded(id)) {
            let progress = mods_download_progress(id)
            return progress > 0 ? "{progress}" : "n/a"
        }
        return !mods_enabled(id) ? "OFF" : mods_broken(id) ? "ERR" : "ON"
    }

    function download_dots(id : string) : string {
        if (mods_downloaded(id) || mods_download_progress(id) <= 0) {
            return ""
        }
        let dots = fixed_array("", ".", "..")
        return dots[game_frame() / DOT_FRAMES % 3]
    }

    function on_doubleclick_item(text : string) {
        if (empty(text)) {
            return
        }
        if (mods_downloaded(text)) {
            mods_toggle(text)
            mods_remount()
        } elif (mods_download_progress(text) == 0) {
            mods_download_mod_async(text)
        }
    }

    function on_unpack_scripts() {
        let message = mods_unpack_scripts()
        if (!empty(message)) {
            ui_dialog_show_ok(message, "Scripts unpacked")
        }
    }

    function on_refresh_mods() {
        mods_download_info_async()
    }

    function on_event_mods_info_updated() {
        self.fill_list()
    }
}

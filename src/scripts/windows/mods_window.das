module mods_window

require window_base

[window(kind=window)]
struct ModsWindow : WindowBase {
    dot_frames : int = 30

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
                buttons_size_y = 25
                text_padding_y = 6
                draw_scrollbar_always = true
                onrender_item = "draw_mod"
                ondoubleclick_event = "doubleclick_item"

                Checkbox mod_switch {
                    pos = (0, -6)
                    enabled = false
                }

                Dummy mod_name { pos = (32, 0) }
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
        let pos = int2(x, y)
        if (mods_downloaded(text)) {
            self.draw_switch(text, pos + w.mod_switch.pos)
        } else {
            ui_draw_label(self.download_state(text), pos, font)
        }
        let mark = mods_enabled(text) && mods_broken(text) ? "ERR " : ""
        ui_draw_label("{mark}{mods_display_name(text)}{self.download_dots(text)}", pos + w.mod_name.pos, font)
    }

    function draw_switch(id : string; pos : int2) {
        var box & = unsafe(w.mod_switch)
        box.selected = mods_enabled(id)
        if (ui_button_clicked(box.text, pos, box.size, box.font, 0, "")) {
            self.switch_mod(id)
        }
    }

    function switch_mod(id : string) {
        mods_toggle(id)
        mods_remount()
    }

    function download_state(id : string) : string {
        let progress = mods_download_progress(id)
        return progress > 0 ? "{progress}" : "n/a"
    }

    function download_dots(id : string) : string {
        if (mods_downloaded(id) || mods_download_progress(id) <= 0) {
            return ""
        }
        let dots = fixed_array("", ".", "..")
        return dots[game_frame() / dot_frames % 3]
    }

    function on_doubleclick_item(text : string) {
        if (empty(text)) {
            return
        }
        if (mods_downloaded(text)) {
            self.switch_mod(text)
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

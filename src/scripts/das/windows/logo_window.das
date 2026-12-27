module logo_window

require window_base
require math

[window(kind=window)]
struct WindowLogo : WindowBase {
    tick : int

    function config(var ui : WindowParams) {
        ui {
            Background background {
                pack = Pack.unloaded
                id = 7
            }

            TextCenter hint {
                pos = (sw(-px(320)) / 2, sh(-px(20)) / 2 + 260)
                size = (px(320), px(20))
                text = loc(13, 7)
                font = Font.small_plain
                color_mask = 0xffffffff
            }
        }
    }

    function init() {
        tick = 0
    }

    function draw() {
        tick++
        let shade = uint(int(floor(128. + cos(float(tick) * 0.03) * 128.)))
        w.hint.text_color = (shade << 24u) + (shade << 16u) + (shade << 8u) + shade
        if (mouse_released()) {
            emit(event_show_main_menu(play_intro = false))
        }
    }
}

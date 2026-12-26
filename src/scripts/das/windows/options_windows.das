module options_windows

require modal_window
require math

struct SpeedOption {
    name : string
    option : string
    text_id : int
    y : int
}

let SPEEDS = fixed_array(
    SpeedOption(name = "game", option = "gameopt_game_speed", text_id = 2, y = 60),
    SpeedOption(name = "scroll", option = "gameopt_scroll_speed", text_id = 3, y = 96),
    SpeedOption(name = "clouds", option = "gameopt_clouds_speed", text_id = 5, y = 132),
    SpeedOption(name = "middle_pan", option = "gameopt_middle_mouse_pan_speed", text_id = 7, y = 168)
)

let MIDDLE_MOUSE_PAN = "gameopt_middle_mouse_camera_pan"

[window(kind=modal_window)]
struct SpeedOptionsWindow : ModalWindow {
    original : float[4]
    original_pan : bool

    function config(var p : WindowParams) {
        self.add_frame(p, int2(20, 22), loc(45, 0))
        for (speed in SPEEDS) {
            p.add("{speed.name}_speed_label", Text(text = loc(45, speed.text_id), pos = int2(32, speed.y + 6),
                font = Font.small_plain))
            p.add("{speed.name}_speed_value", Text(pos = int2(248, speed.y + 6), font = Font.small_plain))
            self.add_arrows(p, speed.name, int2(192, speed.y))
        }
        p.add("middle_mouse_label", Text(text = loc(45, 6), pos = int2(32, 210), font = Font.small_plain))
        p.add("middle_mouse_pan", Checkbox(pos = int2(248, 204), checkedfn = "middle_mouse_pans"))
        p.add("btnok", OkButton(margin = Margin(left = px(20) / 2 - 40, bottom = -40)))
        p.add("btncancel", CancelButton(margin = Margin(left = px(20) / 2 + 20, bottom = -40)))
    }

    function init() {
        for (speed, value in SPEEDS, original) {
            value = percent_of(speed.option)
        }
        original_pan = game_feature(MIDDLE_MOUSE_PAN)
    }

    function draw() {
        for (speed in SPEEDS) {
            w.element("{speed.name}_speed_value").text = "{int(percent_of(speed.option))}%"
        }
    }

    function middle_mouse_pans() : bool {
        return game_feature(MIDDLE_MOUSE_PAN)
    }

    function on_middle_mouse_pan() {
        set_game_feature(MIDDLE_MOUSE_PAN, !game_feature(MIDDLE_MOUSE_PAN))
    }

    function on_btnok() {
        window_go_back()
    }

    function on_btncancel() {
        for (speed, value in SPEEDS, original) {
            set_game_option(speed.option, value)
        }
        emit(event_update_game_tick_timer(reserved = 0))
        set_game_feature(MIDDLE_MOUSE_PAN, original_pan)
        window_go_back()
    }

    function on_arrow_game_down() {
        emit(event_change_gamespeed(increase = false))
    }

    function on_arrow_game_up() {
        emit(event_change_gamespeed(increase = true))
    }

    function on_arrow_scroll_down() {
        emit(event_change_scroll_speed(increase = false))
    }

    function on_arrow_scroll_up() {
        emit(event_change_scroll_speed(increase = true))
    }

    function on_arrow_clouds_down() {
        emit(event_change_clouds_speed(increase = false))
    }

    function on_arrow_clouds_up() {
        emit(event_change_clouds_speed(increase = true))
    }

    function on_arrow_middle_pan_down() {
        emit(event_change_middle_mouse_pan_speed(increase = false))
    }

    function on_arrow_middle_pan_up() {
        emit(event_change_middle_mouse_pan_speed(increase = true))
    }
}

enum SoundKind {
    music
    speech
    effects
    city
}

let SOUND_NAMES = fixed_array("music", "speech", "effects", "city")

[window(kind=modal_window)]
struct SoundOptionsWindow : ModalWindow {
    original_volume : float[4]
    original_enabled : bool[4]

    function config(var p : WindowParams) {
        self.place(p, int2(24, 18))
        p.add("background", OuterPanel(size = int2(24, 18)))
        p.add("title", Header(pos = int2(10, 10), size = int2(px(24), 20), text = loc(46, 0), align = "center"))
        p.add("lbl_quiet", Text(pos = int2(16, 48), text = loc(46, 10), font = Font.small_plain))
        p.add("lbl_loud", Text(pos = int2(280, 48), text = loc(46, 11), font = Font.small_plain))
        for (name, index in SOUND_NAMES, 0..4) {
            let y = 68 + 30 * index
            p.add("arrow_{name}_down", ArrowDown(pos = int2(264, y), param1 = index, param2 = -1,
                onclick_event = "change_volume"))
            p.add("arrow_{name}_up", ArrowUp(pos = int2(288, y), param1 = index, param2 = 1,
                onclick_event = "change_volume"))
            p.add("btn_{name}", Button(pos = int2(16, y), size = int2(224, 20), font = Font.normal_black_on_dark,
                param1 = index, onclick_event = "toggle_sound"))
            p.add("{name}_pct", Text(pos = int2(326, y + 4), font = Font.small_plain))
        }
        p.add("btnok", OkButton(margin = Margin(left = px(24) / 2 - 40, bottom = -40)))
        p.add("btncancel", CancelButton(margin = Margin(left = px(24) / 2 + 20, bottom = -40)))
    }

    function init() {
        for (index in 0..4) {
            original_volume[index] = game_option(volume_option(index))
            original_enabled[index] = game_feature(enabled_option(index))
        }
    }

    function draw() {
        for (name, index in SOUND_NAMES, 0..4) {
            w.element("btn_{name}").text = loc(46, 1 + 2 * index + (game_feature(enabled_option(index)) ? 1 : 0))
            w.element("{name}_pct").text = "{int(percent_of(volume_option(index)))}%"
        }
    }

    function on_change_volume(param1, param2 : int) {
        set_game_option(volume_option(param1), game_option(volume_option(param1)) + float(param2))
    }

    function on_toggle_sound(param1 : int) {
        self.enable_sound(param1, !game_feature(enabled_option(param1)))
    }

    function enable_sound(index : int; enabled : bool) {
        if (game_feature(enabled_option(index)) == enabled) {
            return
        }
        set_game_feature(enabled_option(index), enabled)
        if (index == int(SoundKind.music)) {
            if (enabled) {
                music_update()
            } else {
                music_stop()
            }
        } elif (index == int(SoundKind.speech) && !enabled) {
            speech_stop()
        }
    }

    function on_btnok() {
        window_go_back()
    }

    function on_btncancel() {
        for (index in 0..4) {
            set_game_option(volume_option(index), original_volume[index])
            self.enable_sound(index, original_enabled[index])
        }
        window_go_back()
    }
}

function percent_of(option : string) : float {
    return floor(game_option(option) + 0.5)
}

function volume_option(index : int) : string {
    return "gameopt_sound_{SOUND_NAMES[index]}_volume"
}

function enabled_option(index : int) : string {
    return "gameopt_sound_{SOUND_NAMES[index]}_enabled"
}

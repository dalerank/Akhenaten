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

[window(kind=modal_window)]
struct SpeedOptionsWindow : ModalWindow {
    original : float[4]
    original_pan : bool

    function config(var ui : WindowParams) {
        ui {
            self.add_frame(ui, int2(20, 22), loc(45, 0))

            for (speed in SPEEDS) {
                Text "{speed.name}_speed_label" {
                    pos = (32, speed.y + 6)
                    text = loc(45, speed.text_id)
                    font = Font.small_plain
                }

                Text "{speed.name}_speed_value" {
                    pos = (248, speed.y + 6)
                    font = Font.small_plain
                }

                self.add_arrows(ui, speed.name, int2(192, speed.y))
            }

            Text middle_mouse_label {
                pos = (32, 210)
                text = loc(45, 6)
                font = Font.small_plain
            }

            Checkbox middle_mouse_pan {
                pos = (248, 204)
                checkedfn = "middle_mouse_pans"
            }

            OkButton btnok { margin = Margin(left = px(20) / 2 - 40, bottom = -40) }
            CancelButton btncancel { margin = Margin(left = px(20) / 2 + 20, bottom = -40) }
        }
    }

    function init() {
        for (speed, value in SPEEDS, original) {
            value = percent_of(speed.option)
        }
        original_pan = game_feature.gameopt_middle_mouse_camera_pan
    }

    function draw() {
        for (speed in SPEEDS) {
            w.element("{speed.name}_speed_value").text = "{int(percent_of(speed.option))}%"
        }
    }

    function middle_mouse_pans() : bool {
        return game_feature.gameopt_middle_mouse_camera_pan
    }

    function on_middle_mouse_pan() {
        game_feature.gameopt_middle_mouse_camera_pan := !game_feature.gameopt_middle_mouse_camera_pan
    }

    function on_btnok() {
        window_go_back()
    }

    function on_btncancel() {
        for (speed, value in SPEEDS, original) {
            set_game_option(speed.option, value)
        }
        emit(event_update_game_tick_timer(reserved = 0))
        game_feature.gameopt_middle_mouse_camera_pan := original_pan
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

    function config(var ui : WindowParams) {
        ui {
            self.place(ui, int2(24, 18))

            OuterPanel background { size = (24, 18) }

            Header title {
                pos = (10, 10)
                size = (px(24), 20)
                text = loc(46, 0)
                align = "center"
            }

            Text lbl_quiet {
                pos = (16, 48)
                text = loc(46, 10)
                font = Font.small_plain
            }

            Text lbl_loud {
                pos = (280, 48)
                text = loc(46, 11)
                font = Font.small_plain
            }

            for (name, index in SOUND_NAMES, 0..4) {
                let y = 68 + 30 * index

                ArrowDown "arrow_{name}_down" {
                    pos = (264, y)
                    param1 = index
                    param2 = -1
                    onclick_event = "change_volume"
                }

                ArrowUp "arrow_{name}_up" {
                    pos = (288, y)
                    param1 = index
                    param2 = 1
                    onclick_event = "change_volume"
                }

                Button "btn_{name}" {
                    pos = (16, y)
                    size = (224, 20)
                    font = Font.normal_black_on_dark
                    param1 = index
                    onclick_event = "toggle_sound"
                }

                Text "{name}_pct" {
                    pos = (326, y + 4)
                    font = Font.small_plain
                }
            }

            OkButton btnok { margin = Margin(left = px(24) / 2 - 40, bottom = -40) }
            CancelButton btncancel { margin = Margin(left = px(24) / 2 + 20, bottom = -40) }
        }
    }

    function init() {
        for (index in 0..4) {
            original_volume[index] = game_option(volume_option(index))
            original_enabled[index] = feature_enabled(enabled_option(index))
        }
    }

    function draw() {
        for (name, index in SOUND_NAMES, 0..4) {
            w.element("btn_{name}").text = loc(46, 1 + 2 * index + (feature_enabled(enabled_option(index)) ? 1 : 0))
            w.element("{name}_pct").text = "{int(percent_of(volume_option(index)))}%"
        }
    }

    function on_change_volume(param1, param2 : int) {
        set_game_option(volume_option(param1), game_option(volume_option(param1)) + float(param2))
    }

    function on_toggle_sound(param1 : int) {
        self.enable_sound(param1, !feature_enabled(enabled_option(param1)))
    }

    function enable_sound(index : int; enabled : bool) {
        if (feature_enabled(enabled_option(index)) == enabled) {
            return
        }
        set_feature_enabled(enabled_option(index), enabled)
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

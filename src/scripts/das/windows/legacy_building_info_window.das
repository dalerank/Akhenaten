module legacy_building_info_window

require building_info_window

struct NativeBuildingWindow : BuildingInfoWindow {
    function init(bid : int) {
        play_speech("Wavs/DESERT1.WAV")
    }
}

[window(kind=building_info_window)]
struct InfoWindowNativeHut : NativeBuildingWindow {
    function config(var p : WindowParams) {
        p.add_related(BuildingType.unused_native_hut_88)
        add_plain_description(p, "$\{131.0\}", "$\{131.1\}")
    }
}

[window(kind=building_info_window)]
struct InfoWindowNativeMeeting : NativeBuildingWindow {
    function config(var p : WindowParams) {
        p.add_related(BuildingType.unused_native_meeting_89)
        add_plain_description(p, "$\{132.0\}", "$\{132.1\}")
    }
}

[window(kind=building_info_window)]
struct InfoWindowNativeCrops : NativeBuildingWindow {
    function config(var p : WindowParams) {
        p.add_related(BuildingType.unused_native_crops_93)
        add_plain_description(p, "$\{133.0\}", "$\{133.1\}")
    }
}

[window(kind=building_info_window)]
struct InfoWindowMissionPost : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.reserver_mission_post_80)
        p.add("title", Text(pos = int2(0, 12), size = int2(px(29), 13), text = "$\{134.0\}",
            font = Font.large_black_on_light, align = "center"))
        p.add("warning_text", Text(pos = int2(32, 46), wrap = px(27), text = "$\{134.1\}",
            font = Font.normal_black_on_light, multiline = true))
    }

    function init(bid : int) {
        play_speech("Wavs/BARRACK.WAV")
    }
}

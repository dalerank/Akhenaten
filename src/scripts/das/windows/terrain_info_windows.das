module terrain_info_windows

require info_window
require floods_text

struct TerrainInfoWindow : InfoWindow {
    function add_frame(var p : WindowParams; title : string; description : string = "") {
        p.add("background", OuterPanel(size = int2(29, 20)))
        p.add("title", Text(pos = int2(0, 16), size = int2(px(29), 13), text = title,
            font = Font.large_black_on_light, align = "center"))
        p.add("describe", Text(pos = int2(30, 78), text = description, font = Font.normal_black_on_dark,
            multiline = true, wrap = text_width()))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
    }

    function add_rock_sounds(var p : WindowParams) {
        for (index in 1..6) {
            p.add_open_sound("wavs/rock{index}.wav")
        }
    }

    function add_basin_status(var p : WindowParams; y, height : int) {
        p.add("basin_status", Text(pos = int2(30, y), size = int2(px(26), height), font = Font.normal_black_on_dark,
            multiline = true, wrap = text_width()))
    }
}

function text_width() : int {
    return game_language_current() == "en" ? px(26) : 404
}

[window(kind=terrain_info_window)]
struct TerrainInfoEmpty : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.empty)
        p.add_open_sound("Wavs/DESERT1.WAV")
        self.add_frame(p, loc(70, 20), loc(70, 42))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoRoad : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.road)
        p.help_id = "message_game_concept_roads"
        self.add_frame(p, loc(28, 5), loc(70, 42))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoWall : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.wall)
        p.help_id = "message_building_defensive_structures"
        p.add_open_sound("Wavs/ROCK1.WAV")
        self.add_frame(p, loc(139, 0), loc(139, 1))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoMudWall : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.mud_wall)
        p.help_id = "message_building_defensive_structures"
        p.add_open_sound("Wavs/ROCK1.WAV")
        self.add_frame(p, loc(139, 0), loc(139, 1))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoBrickWall : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.brick_wall)
        p.help_id = "message_building_defensive_structures"
        p.add_open_sound("Wavs/ROCK1.WAV")
        self.add_frame(p, loc(28, 168), loc(70, 59))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoStrongWall : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.strong_wall)
        p.help_id = "message_building_defensive_structures"
        p.add_open_sound("Wavs/ROCK1.WAV")
        self.add_frame(p, loc(166, 0), loc(166, 1))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoPlaza : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.plaza)
        p.help_id = "message_building_garden_plaze_statue"
        self.add_frame(p, loc(137, 0), loc(137, 1))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoOreRock : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.ore_rock)
        p.help_id = "message_history_gold_and_gold_mining"
        self.add_rock_sounds(p)
        self.add_frame(p, loc(70, 26), loc(70, 38))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoRock : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.rock)
        p.help_id = "message_history_gold_and_gold_mining"
        self.add_rock_sounds(p)
        self.add_frame(p, loc(70, 12), loc(70, 38))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoWater : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.water)
        p.help_id = "message_tutorial_food_and_farming"
        p.add_open_sound("Wavs/WATER1.WAV")
        self.add_frame(p, loc(70, 13), loc(70, 39))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoBridge : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.bridge)
        p.help_id = "message_game_concept_water_crossings"
        p.add_open_sound("Wavs/DESERT1.WAV")
        self.add_frame(p, loc(70, 21), loc(70, 47))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoTree : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.tree)
        p.help_id = "message_drinking_water"
        self.add_frame(p, loc(70, 11), loc(70, 43))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoMarshland : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.marshland)
        p.add_open_sound("Wavs/DESERT1.WAV")
        self.add_frame(p, loc(70, 31), loc(70, 57))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoDunes : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.dunes)
        p.add_open_sound("Wavs/DESERT1.WAV")
        self.add_frame(p, loc(70, 32), loc(70, 58))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoShrub : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.shrub)
        p.add_open_sound("Wavs/DESERT1.WAV")
        self.add_frame(p, loc(70, 14), loc(70, 40))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoEntryFlag : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.entry_flag)
        p.add_open_sound("Wavs/DESERT1.WAV")
        self.add_frame(p, loc(70, 24), loc(70, 50))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoExitFlag : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.exit_flag)
        p.add_open_sound("Wavs/DESERT1.WAV")
        self.add_frame(p, loc(70, 25), loc(70, 51))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoEarthquake : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.earthquake)
        p.add_open_sound("Wavs/DESERT1.WAV")
        self.add_frame(p, loc(70, 15), loc(70, 41))
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoGarden : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.garden)
        p.help_id = "message_building_garden_plaze_statue"
        p.add_open_sound("Wavs/park1.wav")
        self.add_frame(p, "")
        p.add("describe", Text(pos = int2(32, 66), wrap = px(26), font = Font.normal_black_on_light,
            multiline = true))
    }

    function init() {
        let group = int(building_params(BuildingType.gardens).meta.text_id)
        w.title.text = loc(group, 0)
        w.describe.text = loc(group, 1)
    }
}

struct FloodplainWindow : TerrainInfoWindow {
    function add_floodplain(var p : WindowParams) {
        p.help_id = "message_tutorial_food_and_farming"
        self.add_frame(p, loc(70, 29))
        self.add_basin_status(p, 170, 80)
    }

    function show_floodplain(grid_offset, text_id : int) {
        w.describe.text = loc(177, text_id)
        let basin = basin_note(map_basin_id_at(map_tile_at_grid_offset(grid_offset)), "")
        let floods = (
            game_feature("gameui_enhanced_nilometer") && city().nilometer_shown
            ? "{flood_phase_text()}\n{next_flood_text()}" : ""
        )
        w.basin_status.text = empty(basin) || empty(floods) ? "{basin}{floods}" : "{basin}\n{floods}"
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoFloodplain : FloodplainWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.floodplain)
        self.add_floodplain(p)
    }

    function init(grid_offset : int) {
        self.show_floodplain(grid_offset, 3)
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoFloodplainSubmerged : FloodplainWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.floodplain_submerged)
        self.add_floodplain(p)
    }

    function init(grid_offset : int) {
        self.show_floodplain(grid_offset, 4)
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoRubble : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.rubble)
        p.add_open_sound("wavs/fire.wav")
        self.add_frame(p, "")
        p.add("title", Text(pos = int2(0, 16), text = "$\{140.0\}", size = int2(px(29), 20),
            font = Font.large_black_on_light, align = "center"))
        p.add("warning_text", Text(debug_tag = 1, pos = int2(0, 46), text = "no_text", size = int2(px(29), 20),
            wrap = px(29), align = "center", font = Font.normal_black_on_light))
        p.add("subtitle", Text(pos = int2(30, 76), text = "$\{140.1\}", size = int2(px(26), -1),
            wrap = text_width(), font = Font.normal_black_on_light, multiline = true))
    }

    function init(grid_offset : int) {
        w.warning_text.text = loc(41, map_rubble_building_type_at_grid(grid_offset))
    }
}

let CANAL_DRY_OFFSET = 48

[window(kind=terrain_info_window)]
struct TerrainInfoCanal : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.canal)
        p.help_id = "message_game_concept_irrigation"
        p.add_open_sound("Wavs/WATER1.WAV")
        self.add_frame(p, loc(141, 0))
    }

    function init(grid_offset : int) {
        let tile = map_tile_at_grid_offset(grid_offset)
        let wet = (map_canal_at(tile) != 0
            && map_image_at(tile) - terrain_canal_image_begin() < CANAL_DRY_OFFSET)
        w.describe.text = loc(141, wet ? 1 : 2)
    }
}

[window(kind=terrain_info_window)]
struct TerrainInfoDike : TerrainInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(TerrainInfoType.dike)
        p.help_id = "message_game_concept_irrigation"
        self.add_frame(p, "#building_dike", "#building_dike_info")
        self.add_basin_status(p, 160, 50)
    }

    function init(grid_offset : int) {
        let basin = map_basin_adjacent_id(map_tile_at_grid_offset(grid_offset))
        w.basin_status.text = basin_note(basin, loc("#terrain_dike_breached"))
    }
}

function basin_note(basin : int; no_basin : string) : string {
    if (!game_feature("gameplay_enhanced_flood_basins")) {
        return ""
    }
    if (basin == 0) {
        return no_basin
    }
    let area = "{map_basin_area(basin)} {loc("#terrain_dike_tiles")}"
    let farms = "{map_basin_farm_count(basin)} {loc("#terrain_dike_farms")}"
    return "{loc("#terrain_dike_sealed")} — {area}, {farms}. {loc("#terrain_dike_bonus_hint")}"
}

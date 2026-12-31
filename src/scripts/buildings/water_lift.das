module water_lift

require waterside
require building_data

let PUMPED_WATER = 1
let RIVER_WATER = 2
let WORK_ANIMATIONS = fixed_array("work_n", "work_e", "work_s", "work_w")

struct WaterLiftData {
    spare : uint8[72]
    input_tiles : int[2]
    output_tiles : int[2]
}

function input_tile(var lift : Building; index : int) : Tile {
    return tile_at_offset(lift.data(type<WaterLiftData>).input_tiles[index])
}

function output_tile(var lift : Building; index : int) : Tile {
    return tile_at_offset(lift.data(type<WaterLiftData>).output_tiles[index])
}

function find_water_tiles(var lift : Building) {
    var d = lift.data(type<WaterLiftData>)
    let front = lift.orientation
    for (i in range(2)) {
        d.input_tiles[i] = lift.shore_tile(front, i).grid_offset
        d.output_tiles[i] = lift.shore_tile((front + 2) % 4, i).grid_offset
    }
}

function gets_river_water(var lift : Building) : bool {
    return (!blood_river_active()
        && (lift.input_tile(0).has_terrain(TERRAIN_WATER) || lift.input_tile(1).has_terrain(TERRAIN_WATER)))
}

[script_call]
function find_water_for_lifts() {
    each_building(BuildingType.water_lift, $(var lift : Building) {
        lift.find_water_tiles()
        lift.has_water_access = uint8(lift.gets_river_water() ? RIVER_WATER : 0)
    })
}

[script_call]
function pump_water_lifts() {
    var pumped = true
    while (pumped) {
        pumped = false
        each_building(BuildingType.water_lift, $(var lift : Building) {
            if (int(lift.has_water_access) == RIVER_WATER && lift.num_workers > 0) {
                lift.has_water_access = uint8(PUMPED_WATER)
                pumped = true
                lift.output_tile(0).fill_canal()
                lift.output_tile(1).fill_canal()
            }
        })
    }
    each_building(BuildingType.water_lift, $(var lift : Building) {
        if (lift.num_workers > 0 && int(lift.has_water_access) != 0) {
            lift.tile.add_irrigation_range(int(lift.size), int(lift.params().irrigation.radius))
        }
    })
}

[building(type=water_lift)]
struct WaterLift : Waterside {
    d : WaterLiftData?

    function saved_bytes() : int {
        return typeinfo sizeof(type<WaterLiftData>)
    }

    function config(var p : building_static_params) {
        self.waterside_config(p)
        p {
            building_size = 2
            cost = (6, 12, 25, 50, 100)
            laborers = 8
            fire_risk = 0
            damage_risk = 3
            labor_category = LaborCategory.food_production
            fire_proof = true
            info_sound = "Wavs/waterwheel.WAV"
            city_sound = "water_lift"
            overlay = Overlay.water

            meta { text_id = 107; help_link = "message_game_concept_irrigation" }
            flags { draw_normal_anim = true }
            desirability { value = -3; step = 1; step_size = 1; radius = 3 }
            needs { floodplain_shoreline = true }
            planner_update_rule { canals = true }
            irrigation { value = 32; radius = 2 }

            animations {
                Anim preview { path = "pharaoh_terrain/transport_00029" }
                Anim base { path = "pharaoh_terrain/transport_00029" }
                Anim base_no_water { path = "pharaoh_terrain/transport_00033" }
                Anim base_floodplain { path = "pharaoh_terrain/transport_00037" }
                Anim work_n {
                    pos = (50, 15)
                    path = "sprambient/shadne_00038"
                    max_frames = 12
                    duration = 8
                    internal_offset = true
                }
                Anim work_e {
                    pos = (54, 14)
                    path = "sprambient/shadse_00051"
                    max_frames = 12
                    duration = 8
                    internal_offset = true
                }
                Anim work_s {
                    pos = (60, 15)
                    path = "sprambient/shadsw_00064"
                    max_frames = 12
                    duration = 8
                    internal_offset = true
                }
                Anim work_w {
                    pos = (68, 20)
                    path = "sprambient/shadnw_00077"
                    max_frames = 12
                    duration = 8
                    internal_offset = true
                }
                Anim minimap { pack = Pack.general; id = 151 }
            }
        }
    }

    function on_create(orientation : int) {
        b.orientation = orientation
    }

    function place_on_map() {
        var shape = "base"
        if (!b.tile.terrain_in_radius(b.size, 1, TERRAIN_WATER)) {
            shape = "base_no_water"
        } elif (b.tile.terrain_in_radius(b.size, 1, TERRAIN_FLOODPLAIN)) {
            shape = "base_floodplain"
        }
        b.place_water_tiles(b.params().first_image(shape) + view_orientation(b.orientation))
    }

    function on_place_update_tiles(orientation, style : int) {
        self.place_on_map()
    }

    function on_post_load() {
        b.base_on_post_load()
        self.place_on_map()
    }

    function update_map_orientation(orientation : int) {
        self.place_on_map()
    }

    function spawn_figure() {
        b.check_labor_problem()
        if (b.has_road_access) {
            b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        }
    }

    function update_day() {
        b.base_update_day()
        b.find_water_tiles()
        if (b.gets_river_water() && int(b.has_water_access) == 0) {
            b.has_water_access = uint8(RIVER_WATER)
        }
    }

    function update_count() {
        b.count_building(b.num_workers > 0 && int(b.has_water_access) != 0)
    }

    function update_graphic() {
        b.base_update_graphic()
        if (!b.play_animation) {
            b.set_animation("none")
            b.base_update_graphic()
            return
        }
        b.set_animation(WORK_ANIMATIONS[view_orientation(b.orientation)])
    }

    function highlight_access_tiles() {
        for (i in range(2)) {
            b.input_tile(i).highlight(HighlightMode.green)
            b.output_tile(i).highlight(HighlightMode.yellow)
        }
    }
}

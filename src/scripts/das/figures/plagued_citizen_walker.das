module plagued_citizen_walker

require service_walker
require figure_config

enum Action {
    created = 8
    going_to_road = 9
    roaming = 10
    legacy_created = 120
    legacy_roaming = 121
}

struct Config {
    sick_ticks : int = 500
    road_radius : int = 2
}

struct CorpseFrame {
    from_tick : int
    frame : int
}

let settings = Config()

let corpse_frames = fixed_array(
    CorpseFrame(from_tick = 0, frame = 0),
    CorpseFrame(from_tick = 2, frame = 1),
    CorpseFrame(from_tick = 4, frame = 2),
    CorpseFrame(from_tick = 6, frame = 3),
    CorpseFrame(from_tick = 8, frame = 4),
    CorpseFrame(from_tick = 32, frame = 5),
    CorpseFrame(from_tick = 72, frame = 6),
    CorpseFrame(from_tick = 152, frame = 7),
    CorpseFrame(from_tick = 256, frame = 0),
    CorpseFrame(from_tick = 258, frame = 1),
    CorpseFrame(from_tick = 260, frame = 2),
    CorpseFrame(from_tick = 262, frame = 3),
    CorpseFrame(from_tick = 264, frame = 4),
    CorpseFrame(from_tick = 288, frame = 0)
)

let temple_complexes = fixed_array(
    BuildingType.temple_complex_osiris, BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah,
    BuildingType.temple_complex_seth, BuildingType.temple_complex_bast
)

function advance_action(var f : Figure; action : Action) {
    f.advance_action(int(action))
}

function corpse_frame(ticks : int) : int {
    var frame = 0
    for (row in corpse_frames) {
        if (ticks < row.from_tick) {
            break
        }
        frame = row.frame
    }
    return frame
}

function bast_complex_has_altar() : bool {
    for (complex in temple_complexes) {
        if (temple_complex_id(complex) != 0) {
            return complex == BuildingType.temple_complex_bast && temple_complex_has_altar(complex)
        }
    }
    return false
}

function cures_plague(var healer : Figure) : bool {
    let kind = healer.figure_type
    return (kind == FigureType.herbalist
        || kind == FigureType.priest && healer.home_god == int(God.god_bast) && bast_complex_has_altar())
}

[script_call]
function create_plagued_citizen(house_id : int) : int {
    var house & = unsafe(get_building(house_id))
    if (!house.valid || !house.is_main) {
        return 0
    }
    var f = figure_create(FigureType.plagued_citizen, house.tile, DIR_TOP_RIGHT)
    if (!f.alive) {
        return 0
    }
    f.wait_ticks = int16(settings.sick_ticks)
    f.advance_action(Action.created)
    f.roam_from(house)
    return int(f.id)
}

[script_call]
function cure_carrier(carrier_id, healer_id : int) : bool {
    if (!cures_plague(figure_record(healer_id))) {
        return false
    }
    figure_record(carrier_id).poof()
    return true
}

[figure(type=plagued_citizen)]
struct PlaguedCitizenWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads

            animations {
                Anim walk { pack = Pack.spr_main; id = 203; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 205; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.plagued_citizen) }
            }

            sounds {
                Sound plagued_i_feel_awful { file = "disease_e01.wav"; text = "#plagued_i_feel_awful" }
                Sound plagued_fever_spreads { file = "plagued_fever_spreads.wav"; text = "#plagued_fever_spreads" }
                Sound plagued_no_food_in_city { file = "plagued_no_food_in_city.wav"; text = "#plagued_no_food_in_city" }
                Sound plagued_city_have_no_army { file = "plagued_city_have_no_army.wav"; text = "#plagued_city_have_no_army" }
                Sound plagued_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound plagued_gods_are_angry { file = "plagued_gods_are_angry.wav"; text = "#plagued_gods_are_angry" }
                Sound plagued_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound plagued_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound plagued_low_entertainment { file = "plagued_low_entertainment.wav"; text = "#plagued_low_entertainment" }
                Sound plagued_city_is_good { file = "plagued_city_is_good.wav"; text = "#plagued_city_is_good" }
                Sound plagued_city_is_amazing { file = "plagued_city_is_amazing.wav"; text = "#plagued_city_is_amazing" }
            }
        }
    }

    function create() {
        f.terrain_usage = uint8(TerrainUsage.any)
        f.advance_action(Action.created)
    }

    function road_near_home() : Tile {
        return closest_road(*f.home, settings.road_radius)
    }

    function leave_home() {
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        let road = self.road_near_home()
        if (!road.valid) {
            f.poof()
            return
        }
        f.advance_action(Action.going_to_road)
        f.set_cross_country_destination(road)
        f.roam_length = int16(0)
    }

    function walk_to_road() {
        f.use_cross_country = true
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        if (!f.move_cross_country(1)) {
            return
        }
        if (building_id(f.tile) == int(f.home.id)) {
            f.poof()
            return
        }
        f.advance_action(Action.roaming)
        f.terrain_usage = uint8(TerrainUsage.roads)
        f.roam_from(*f.home)
        f.roam_length = int16(0)
    }

    function roam() {
        f.roam_length = int16(int(f.roam_length) + 1)
        if (int(f.roam_length) >= int(f.max_roam_length)) {
            let road = self.road_near_home()
            f.poof()
            if (road.valid) {
                return
            }
        }
        f.roam_ticks(1)
    }

    function start_roaming() {
        f.advance_action(Action.roaming)
        f.terrain_usage = uint8(TerrainUsage.roads)
        f.wait_ticks = int16(settings.sick_ticks)
        f.roam_length = int16(0)
    }

    function action() {
        f.max_roam_length = f.wait_ticks
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        let state = int(f.action_state)
        if (state == int(Action.created)) {
            self.leave_home()
        } elif (state == int(Action.going_to_road)) {
            self.walk_to_road()
        } elif (state == int(Action.legacy_created) || state == int(Action.legacy_roaming)) {
            self.start_roaming()
        } elif (state == int(Action.roaming)) {
            self.roam()
        }
    }

    function roaming() {
    }

    function animation() {
        f.set_animation(int(f.action_state) == ACTION_CORPSE ? "death" : "walk")
    }

    function image() {
        if (int(f.action_state) == ACTION_CORPSE && !game_feature("gameplay_change_plagued_citizen_remake")) {
            f.main_image_id = uint16(f.first_image("death") + corpse_frame(int(f.wait_ticks)))
        } else {
            f.set_default_image()
        }
    }

    function provide_service() : int {
        f.each_building_near($(var b : Building) {
            var house & = unsafe(get_building(int(b.main.id)))
            if (b.hsize > 0 && house.is_house && house.house_population > 0 && !house.has_plague) {
                infect_house(house)
            }
        })
        return 0
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.push("plagued_i_feel_awful")
        keys.push("plagued_fever_spreads")
        keys.add_if(mood_is(LowMoodReason.no_food), "plagued_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "plagued_much_unemployment")
        keys.add_if(no_army(), "plagued_city_have_no_army")
        keys.add_if(need_workers(), "plagued_need_workers")
        keys.add_if(gods_are_angry(), "plagued_gods_are_angry")
        keys.add_if(low_reputation(), "plagued_city_is_bad")
        keys.add_if(low_entertainment(), "plagued_low_entertainment")
        keys.add_if(sentiment > 50, "plagued_city_is_good")
        keys.add_if(sentiment > 90, "plagued_city_is_amazing")
        return keys.pick("")
    }
}

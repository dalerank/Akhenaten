module water_carrier_walker

require service_walker
require walker_actions
require figure_config
require ../buildings/industry.das

struct Config {
    brewery_water : int = 100
}

let settings = Config()

[figure(type=water_carrier)]
struct WaterCarrierWalker : HomeWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.water
            terrain_usage = TerrainUsage.roads
            max_roam_length = 640
            record_path = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 59; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 60; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.water_carrier) }
            }

            sounds {
                Sound water_desease_can_start_at_any_moment { file = "water_g01.wav"; text = "#water_desease_can_start_at_any_moment" }
                Sound water_no_food_in_city { file = "water_g02.wav"; text = "#water_no_food_in_city" }
                Sound water_city_have_no_army { file = "water_g03.wav"; text = "#water_city_have_no_army" }
                Sound water_need_workers { file = "water_g04.wav"; text = "#water_need_workers" }
                Sound water_gods_are_angry { file = "water_g05.wav"; text = "#water_gods_are_angry" }
                Sound water_city_is_bad { file = "water_g06.wav"; text = "#water_city_is_bad" }
                Sound water_much_unemployments { file = "water_g07.wav"; text = "#water_much_unemployments" }
                Sound water_low_entertainment { file = "water_g08.wav"; text = "#water_low_entertainment" }
                Sound water_city_is_good { file = "water_g09.wav"; text = "#water_city_is_good" }
                Sound water_city_is_amazing { file = "water_g10.wav"; text = "#water_city_is_amazing" }
            }
        }
    }

    function acquire_attack() {
        f.kill()
    }

    function action() {
        let state = int(f.action_state)
        if (state == int(WaterCarrierAction.roaming)) {
            f.roam(TerrainUsage.roads, int(WaterCarrierAction.returning))
        } elif (state == int(WaterCarrierAction.returning)) {
            if (f.return_home(TerrainUsage.prefer_roads, -1)) {
                f.hand_path_to_home()
            }
        } elif (state == int(WaterCarrierAction.attacked)) {
            f.kill()
        } else {
            f.advance_action(int(WaterCarrierAction.roaming))
        }
    }

    function fill_breweries() {
        f.each_building_near($(var b : Building) {
            if (b.building_type == BuildingType.brewery_workshop) {
                b.data(type<IndustryData>).process_water = uint8(settings.brewery_water)
            }
        })
    }

    function provide_service() : int {
        if (blood_river_active()) {
            return 0
        }
        if (game_feature("gameplay_brewery_requires_water")) {
            self.fill_breweries()
        }
        return f.cover_inhabited_houses(HouseCoverage.water_supply)
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(city().health < 30, "water_desease_can_start_at_any_moment")
        keys.add_if(mood_is(LowMoodReason.no_food), "water_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "water_much_unemployments")
        keys.add_if(no_army(), "water_city_have_no_army")
        keys.add_if(need_workers(), "water_need_workers")
        keys.add_if(gods_are_angry(), "water_gods_are_angry")
        keys.add_if(low_reputation(), "water_city_is_bad")
        keys.add_if(low_entertainment(), "water_low_entertainment")
        if (sentiment > 90) {
            keys.push("water_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("water_city_is_good")
        }
        return keys.pick("water_city_is_good")
    }
}

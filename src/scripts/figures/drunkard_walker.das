module drunkard_walker

require service_walker
require walker_actions
require figure_data
require figure_config

struct Config {
    start_ticks : int = 10
    walk_ticks : int = 50
    vomit_ticks : int = 50
    drunk_house_mark : int = 96
    drunk_house_route_cost : int = 100
}

struct DrunkardData {
    moved_ticks : int16
}

let settings = Config()

function advance_action(var f : Figure; action : DrunkardAction) {
    f.advance_action(int(action))
}

[figure(type=drunkard)]
struct DrunkardWalker : ServiceWalker {
    d : DrunkardData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384

            animations {
                Anim walk { pack = Pack.spr_main; id = 203; max_frames = 12 }
                Anim back { pack = Pack.spr_main; id = 203; max_frames = 12 }
                Anim womit { pack = Pack.spr_main; id = 204; max_frames = 12; duration = 4 }
                Anim death { pack = Pack.spr_main; id = 205; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.plagued_citizen) }
            }

            sounds {
                Sound drunkard_need_drink { file = "drunkard_e01.wav"; text = "#drunkard_need_drink" }
                Sound drunkard_going_to_tavern { file = "drunkard_e02.wav"; text = "#drunkard_going_to_tavern" }
                Sound drunkard_time_for_beer { file = "drunkard_e03.wav"; text = "#drunkard_time_for_beer" }
                Sound drunkard_feeling_dizzy { file = "drunkard_e04.wav"; text = "#drunkard_feeling_dizzy" }
                Sound drunkard_oh_my_stomach { file = "drunkard_e05.wav"; text = "#drunkard_oh_my_stomach" }
                Sound drunkard_going_home { file = "drunkard_e06.wav"; text = "#drunkard_going_home" }
                Sound drunkard_disease_risk { file = "drunkard_disease_risk.wav"; text = "#drunkard_disease_risk" }
                Sound drunkard_no_food_in_city { file = "drunkard_no_food_in_city.wav"; text = "#drunkard_no_food_in_city" }
                Sound drunkard_city_have_no_army { file = "drunkard_city_have_no_army.wav"; text = "#drunkard_city_have_no_army" }
                Sound drunkard_need_workers { file = "drunkard_need_workers.wav"; text = "#drunkard_need_workers" }
                Sound drunkard_gods_are_angry { file = "drunkard_gods_are_angry.wav"; text = "#drunkard_gods_are_angry" }
                Sound drunkard_city_is_bad { file = "drunkard_city_is_bad.wav"; text = "#drunkard_city_is_bad" }
                Sound drunkard_much_unemployment { file = "drunkard_much_unemployment.wav"; text = "#drunkard_much_unemployment" }
                Sound drunkard_low_entertainment { file = "drunkard_low_entertainment.wav"; text = "#drunkard_low_entertainment" }
                Sound drunkard_city_is_good { file = "drunkard_city_is_good.wav"; text = "#drunkard_city_is_good" }
                Sound drunkard_city_is_amazing { file = "drunkard_city_is_amazing.wav"; text = "#drunkard_city_is_amazing" }
            }
        }
    }

    function before_action() {
        if (f.home.state != BuildingState.valid) {
            f.poof()
        }
    }

    function ready_to_go() : bool {
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        return int(f.wait_ticks) > settings.start_ticks
    }

    function go_to(building_id : int; next_action : DrunkardAction) {
        if (building_id == 0) {
            f.poof()
            return
        }
        f.set_destination_building(building_id)
        f.advance_action(next_action)
    }

    function look_for_senet_house() {
        if (self.ready_to_go()) {
            let venue = f.home.closest_route(BuildingType.senet_house, BuildingType.senet_house, $(var b : Building) : int => 0)
            self.go_to(venue, DrunkardAction.goto_senet_house)
        }
    }

    function look_for_sober_house() {
        if (self.ready_to_go()) {
            let house = f.home.closest_route(BuildingType.house_crude_hut, BuildingType.house_palatial_estate,
                $(var b : Building) : int => b.drunkard_active * settings.drunk_house_route_cost)
            self.go_to(house, DrunkardAction.return_home)
        }
    }

    function vomit() {
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        if (int(f.wait_ticks) <= 0) {
            f.wait_ticks = int16(0)
            f.advance_action(DrunkardAction.return_home)
        }
    }

    function stagger_home() {
        d.moved_ticks = int16(int(d.moved_ticks) - 1)
        if (int(d.moved_ticks) <= 0) {
            f.advance_action(DrunkardAction.womit)
            d.moved_ticks = int16(settings.walk_ticks)
            f.wait_ticks = int16(settings.vomit_ticks)
        } elif (f.walk_to_destination(TerrainUsage.prefer_roads)) {
            f.target_building.drunkard_active = settings.drunk_house_mark
            f.poof()
        }
    }

    function action() {
        let state = int(f.action_state)
        if (state == int(CommonAction.recalculate) || state == int(DrunkardAction.created_sober)) {
            self.look_for_senet_house()
        } elif (state == int(DrunkardAction.created)) {
            self.look_for_sober_house()
        } elif (state == int(DrunkardAction.goto_senet_house)) {
            if (f.walk_to_building(*f.target_building, -1, int(DrunkardAction.enter_senet_house))) {
                f.poof()
            }
        } elif (state == int(DrunkardAction.womit)) {
            self.vomit()
        } elif (state == int(DrunkardAction.return_home)) {
            self.stagger_home()
        }
    }

    function animation() {
        let state = int(f.action_state)
        if (state == int(DrunkardAction.womit)) {
            f.set_animation("womit")
        } elif (state == int(DrunkardAction.return_home)) {
            f.set_animation("back")
        } else {
            f.set_animation("walk")
        }
    }

    function city_phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(city().health < 30, "drunkard_disease_risk")
        keys.add_if(mood_is(LowMoodReason.no_food), "drunkard_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "drunkard_much_unemployment")
        keys.add_if(no_army(), "drunkard_city_have_no_army")
        keys.add_if(need_workers(), "drunkard_need_workers")
        keys.add_if(gods_are_angry(), "drunkard_gods_are_angry")
        keys.add_if(low_reputation(), "drunkard_city_is_bad")
        keys.add_if(low_entertainment(), "drunkard_low_entertainment")
        if (sentiment > 90) {
            keys.push("drunkard_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("drunkard_city_is_good")
        }
        return keys.pick("drunkard_feeling_dizzy")
    }

    function phrase_key() : string {
        let state = int(f.action_state)
        if (state == int(DrunkardAction.created_sober)) {
            return "drunkard_need_drink"
        } elif (state == int(DrunkardAction.enter_senet_house)) {
            return "drunkard_time_for_beer"
        } elif (state == int(DrunkardAction.created)) {
            return "drunkard_feeling_dizzy"
        } elif (state == int(DrunkardAction.womit)) {
            return "drunkard_oh_my_stomach"
        } elif (state == int(DrunkardAction.goto_senet_house) && crt_random(2) == 0) {
            return "drunkard_going_to_tavern"
        } elif (state == int(DrunkardAction.return_home) && crt_random(2) == 0) {
            return "drunkard_going_home"
        }
        return self.city_phrase_key()
    }
}

module noble_walker

require service_walker
require walker_actions
require figure_config

[figure(type=nobles)]
struct NobleWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 10
            max_roam_length = 128
            terrain_usage = TerrainUsage.roads

            animations {
                Anim walk { pack = Pack.spr_main; id = 45; max_frames = 12 }
                Anim cart { pack = Pack.spr_main; id = 52; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.nobles) }
            }

            sounds {
                Sound noble_taking_a_stroll { file = "noble_taking_a_stroll.wav"; text = "#noble_taking_a_stroll" }
                Sound noble_returning_home { file = "noble_returning_home.wav"; text = "#noble_returning_home" }
                Sound noble_disease_risk { file = "noble_disease_risk.wav"; text = "#noble_disease_risk" }
                Sound noble_no_food_in_city { file = "noble_no_food_in_city.wav"; text = "#noble_no_food_in_city" }
                Sound noble_city_have_no_army { file = "noble_city_have_no_army.wav"; text = "#noble_city_have_no_army" }
                Sound noble_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound noble_gods_are_angry { file = "noble_gods_are_angry.wav"; text = "#noble_gods_are_angry" }
                Sound noble_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound noble_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound noble_low_entertainment { file = "noble_low_entertainment.wav"; text = "#noble_low_entertainment" }
                Sound noble_city_is_good { file = "noble_city_is_good.wav"; text = "#noble_city_is_good" }
                Sound noble_city_is_amazing { file = "noble_city_is_amazing.wav"; text = "#noble_city_is_amazing" }
            }
        }
    }

    function before_action() {
        if (f.home.state != BuildingState.valid) {
            f.poof()
        }
    }

    function action() {
        let state = int(f.action_state)
        if (state == int(NobleAction.roaming)) {
            f.roam(TerrainUsage.roads, int(NobleAction.returning))
        } elif (state == int(NobleAction.returning)) {
            f.return_home(TerrainUsage.roads, -1)
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let state = int(f.action_state)
        let sentiment = city().sentiment
        if (state == int(NobleAction.roaming)) {
            keys.push("noble_taking_a_stroll")
        } elif (state == int(NobleAction.returning)) {
            keys.push("noble_returning_home")
        }
        keys.add_if(city().health < 30, "noble_disease_risk")
        keys.add_if(mood_is(LowMoodReason.no_food), "noble_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "noble_much_unemployment")
        keys.add_if(no_army(), "noble_city_have_no_army")
        keys.add_if(need_workers(), "noble_need_workers")
        keys.add_if(gods_are_angry(), "noble_gods_are_angry")
        keys.add_if(low_reputation(), "noble_city_is_bad")
        keys.add_if(low_entertainment(), "noble_low_entertainment")
        keys.add_if(sentiment > 50, "noble_city_is_good")
        keys.add_if(sentiment > 90, "noble_city_is_amazing")
        keys.add_if(empty(keys), "noble_taking_a_stroll")
        return keys.pick("")
    }
}

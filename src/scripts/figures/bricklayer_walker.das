module bricklayer_walker

require service_walker
require figure_config

[figure(type=bricklayer)]
struct BricklayerWalker : ServiceWalker {
    function config(var p : figure_bricklayer_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 512

            animations {
                Anim walk { pack = Pack.spr_main; id = 109; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 110; max_frames = 8; loop = false }
                Anim work { pack = Pack.spr_main; id = 111; max_frames = 12; duration = 4 }
                Anim idle { pack = Pack.spr_main; id = 112; max_frames = 8; duration = 2 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.bricklayer) }
            }

            sounds {
                Sound brick_bricklaying_time_at_monument { file = "brick_e01.wav"; text = "#brick_bricklaying_time_at_monument" }
                Sound brick_monument_will_be_strong { file = "brick_e02.wav"; text = "#brick_monument_will_be_strong" }
                Sound brick_waiting_for_bricks { file = "brick_waiting_for_bricks.wav"; text = "#brick_waiting_for_bricks" }
                Sound brick_looking_for_spot { file = "brick_looking_for_spot.wav"; text = "#brick_looking_for_spot" }
                Sound brick_work_statue { file = "brick_work_statue.wav"; text = "#brick_work_statue" }
                Sound brick_return_to_guild { file = "brick_return_to_guild.wav"; text = "#brick_return_to_guild" }
                Sound brick_leaving_site { file = "brick_leaving_site.wav"; text = "#brick_leaving_site" }
                Sound brick_disease_risk { file = "brick_disease_risk.wav"; text = "#brick_disease_risk" }
                Sound brick_no_food_in_city { file = "brick_no_food_in_city.wav"; text = "#brick_no_food_in_city" }
                Sound brick_city_have_no_army { file = "brick_city_have_no_army.wav"; text = "#brick_city_have_no_army" }
                Sound brick_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound brick_gods_are_angry { file = "brick_gods_are_angry.wav"; text = "#brick_gods_are_angry" }
                Sound brick_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound brick_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound brick_low_entertainment { file = "brick_low_entertainment.wav"; text = "#brick_low_entertainment" }
                Sound brick_city_is_good { file = "brick_city_is_good.wav"; text = "#brick_city_is_good" }
                Sound brick_city_is_amazing { file = "brick_city_is_amazing.wav"; text = "#brick_city_is_amazing" }
            }

            ghost_ticks = 10
            task_search_base = 30
            task_search_rand = 30
            guild_road_radius = 2
            climb_ticks = 30
        }
    }

    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(BricklayerAction.work)) {
            return "brick_monument_will_be_strong"
        } elif (action == int(BricklayerAction.wait_for_block)) {
            return "brick_waiting_for_bricks"
        } elif (action == int(BricklayerAction.find_part) || action == int(BricklayerAction.roam)) {
            return "brick_looking_for_spot"
        } elif (action == int(BricklayerAction.return_home) || action == int(BricklayerAction.go_to_guild_road)) {
            return "brick_return_to_guild"
        } elif (action == int(BricklayerAction.walk_to_part) || action == int(BricklayerAction.climb_ramp)) {
            return "brick_leaving_site"
        }
        return ""
    }

    function phrase_key() : string {
        let key = self.action_phrase()
        return empty(key) ? city_phrase("brick", "brick_bricklaying_time_at_monument") : key
    }
}

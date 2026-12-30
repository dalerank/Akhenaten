module carpenter_walker

require service_walker
require figure_config

[figure(type=carpenter)]
struct CarpenterWalker : ServiceWalker {
    function config(var p : figure_carpenter_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 512

            animations {
                Anim walk { pack = Pack.spr_main; id = 145; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 146; max_frames = 8; loop = false }
                Anim work_ground { pack = Pack.spr_main; id = 147; max_frames = 7 }
                Anim work_wall { pack = Pack.spr_main; id = 148; max_frames = 7 }
                Anim climbing { pack = Pack.spr_main; id = 149; max_frames = 3 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.carpenter) }
            }

            sounds {
                Sound carpenter_work_my_tools_need_for_monument { file = "carpenter_e01.wav"; text = "#carpenter_work_my_tools_need_for_monument" }
                Sound carpenter_this_monument_will_be_short { file = "carpenter_e02.wav"; text = "#carpenter_this_monument_will_be_short" }
                Sound carpenter_work_wall { file = "carpenter_work_wall.wav"; text = "#carpenter_work_wall" }
                Sound carpenter_looking_for_spot { file = "carpenter_looking_for_spot.wav"; text = "#carpenter_looking_for_spot" }
                Sound carpenter_return_to_guild { file = "carpenter_return_to_guild.wav"; text = "#carpenter_return_to_guild" }
                Sound carpenter_work_garden { file = "carpenter_work_garden.wav"; text = "#carpenter_work_garden" }
                Sound carpenter_disease_risk { file = "carpenter_disease_risk.wav"; text = "#carpenter_disease_risk" }
                Sound carpenter_no_food_in_city { file = "carpenter_no_food_in_city.wav"; text = "#carpenter_no_food_in_city" }
                Sound carpenter_city_have_no_army { file = "carpenter_city_have_no_army.wav"; text = "#carpenter_city_have_no_army" }
                Sound carpenter_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound carpenter_gods_are_angry { file = "carpenter_gods_are_angry.wav"; text = "#carpenter_gods_are_angry" }
                Sound carpenter_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound carpenter_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound carpenter_low_entertainment { file = "carpenter_low_entertainment.wav"; text = "#carpenter_low_entertainment" }
                Sound carpenter_city_is_good { file = "carpenter_city_is_good.wav"; text = "#carpenter_city_is_good" }
                Sound carpenter_city_is_amazing { file = "carpenter_city_is_amazing.wav"; text = "#carpenter_city_is_amazing" }
            }

            ghost_ticks = 10
            task_search_base = 30
            task_search_rand = 30
            guild_road_radius = 2
            mausoleum_head_start = 10
            mausoleum_work_ticks = 50
            pyramid_work_ticks = 30
            climb_ticks = 30
            statue_work_ticks = 100
        }
    }

    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(CarpenterAction.roam)) {
            return "carpenter_looking_for_spot"
        } elif (action == int(CarpenterAction.work)) {
            return "carpenter_this_monument_will_be_short"
        } elif (action == int(CarpenterAction.climb_ramp)) {
            return "carpenter_work_wall"
        } elif (action == int(CarpenterAction.return_home) || action == int(CarpenterAction.go_to_guild_road)) {
            return "carpenter_return_to_guild"
        } elif (action == int(CarpenterAction.go_to_site)) {
            return "carpenter_work_my_tools_need_for_monument"
        }
        return ""
    }

    function phrase_key() : string {
        let key = self.action_phrase()
        return empty(key) ? city_phrase("carpenter", "carpenter_work_my_tools_need_for_monument") : key
    }
}

module carpenter_walker

require service_walker
require figure_config

[figure(type=carpenter)]
struct CarpenterWalker : ServiceWalker {
    function config(var p : figure_carpenter_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 145, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 146, max_frames = 8, loop = false)
            animations.work_ground = Anim(pack = Pack.spr_main, id = 147, max_frames = 7)
            animations.work_wall = Anim(pack = Pack.spr_main, id = 148, max_frames = 7)
            animations.climbing = Anim(pack = Pack.spr_main, id = 149, max_frames = 3)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.carpenter))
            sounds.carpenter_work_my_tools_need_for_monument = Sound(file = "carpenter_e01.wav", text = "#carpenter_work_my_tools_need_for_monument")
            sounds.carpenter_this_monument_will_be_short = Sound(file = "carpenter_e02.wav", text = "#carpenter_this_monument_will_be_short")
            sounds.carpenter_work_wall = Sound(file = "carpenter_work_wall.wav", text = "#carpenter_work_wall")
            sounds.carpenter_looking_for_spot = Sound(file = "carpenter_looking_for_spot.wav", text = "#carpenter_looking_for_spot")
            sounds.carpenter_return_to_guild = Sound(file = "carpenter_return_to_guild.wav", text = "#carpenter_return_to_guild")
            sounds.carpenter_work_garden = Sound(file = "carpenter_work_garden.wav", text = "#carpenter_work_garden")
            sounds.carpenter_disease_risk = Sound(file = "carpenter_disease_risk.wav", text = "#carpenter_disease_risk")
            sounds.carpenter_no_food_in_city = Sound(file = "carpenter_no_food_in_city.wav", text = "#carpenter_no_food_in_city")
            sounds.carpenter_city_have_no_army = Sound(file = "carpenter_city_have_no_army.wav", text = "#carpenter_city_have_no_army")
            sounds.carpenter_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.carpenter_gods_are_angry = Sound(file = "carpenter_gods_are_angry.wav", text = "#carpenter_gods_are_angry")
            sounds.carpenter_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.carpenter_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.carpenter_low_entertainment = Sound(file = "carpenter_low_entertainment.wav", text = "#carpenter_low_entertainment")
            sounds.carpenter_city_is_good = Sound(file = "carpenter_city_is_good.wav", text = "#carpenter_city_is_good")
            sounds.carpenter_city_is_amazing = Sound(file = "carpenter_city_is_amazing.wav", text = "#carpenter_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 512
            ghost_ticks = uint16(10)
            task_search_base = uint16(30)
            task_search_rand = uint16(30)
            guild_road_radius = uint8(2)
            mausoleum_head_start = uint16(10)
            mausoleum_work_ticks = uint16(50)
            pyramid_work_ticks = uint16(30)
            climb_ticks = uint16(30)
            statue_work_ticks = uint16(100)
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

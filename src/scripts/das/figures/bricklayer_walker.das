module bricklayer_walker

require service_walker
require figure_config

[figure(type=bricklayer)]
struct BricklayerWalker : ServiceWalker {
    function config(var p : figure_bricklayer_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 109, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 110, max_frames = 8, loop = false)
            animations.work = Anim(pack = Pack.spr_main, id = 111, max_frames = 12, duration = 4)
            animations.idle = Anim(pack = Pack.spr_main, id = 112, max_frames = 8, duration = 2)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.bricklayer))
            sounds.brick_bricklaying_time_at_monument = Sound(file = "brick_e01.wav", text = "#brick_bricklaying_time_at_monument")
            sounds.brick_monument_will_be_strong = Sound(file = "brick_e02.wav", text = "#brick_monument_will_be_strong")
            sounds.brick_waiting_for_bricks = Sound(file = "brick_waiting_for_bricks.wav", text = "#brick_waiting_for_bricks")
            sounds.brick_looking_for_spot = Sound(file = "brick_looking_for_spot.wav", text = "#brick_looking_for_spot")
            sounds.brick_work_statue = Sound(file = "brick_work_statue.wav", text = "#brick_work_statue")
            sounds.brick_return_to_guild = Sound(file = "brick_return_to_guild.wav", text = "#brick_return_to_guild")
            sounds.brick_leaving_site = Sound(file = "brick_leaving_site.wav", text = "#brick_leaving_site")
            sounds.brick_disease_risk = Sound(file = "brick_disease_risk.wav", text = "#brick_disease_risk")
            sounds.brick_no_food_in_city = Sound(file = "brick_no_food_in_city.wav", text = "#brick_no_food_in_city")
            sounds.brick_city_have_no_army = Sound(file = "brick_city_have_no_army.wav", text = "#brick_city_have_no_army")
            sounds.brick_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.brick_gods_are_angry = Sound(file = "brick_gods_are_angry.wav", text = "#brick_gods_are_angry")
            sounds.brick_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.brick_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.brick_low_entertainment = Sound(file = "brick_low_entertainment.wav", text = "#brick_low_entertainment")
            sounds.brick_city_is_good = Sound(file = "brick_city_is_good.wav", text = "#brick_city_is_good")
            sounds.brick_city_is_amazing = Sound(file = "brick_city_is_amazing.wav", text = "#brick_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 512
            ghost_ticks = uint16(10)
            task_search_base = uint16(30)
            task_search_rand = uint16(30)
            guild_road_radius = uint8(2)
            climb_ticks = uint16(30)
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

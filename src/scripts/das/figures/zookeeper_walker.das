module zookeeper_walker

require service_walker
require figure_config

[figure(type=zookeeper)]
struct ZookeeperWalker : ServiceWalker {
    function config(var p : figure_zookeeper_static_params) {
        with (p) {
            overlay = Overlay.zoo
            animations.walk = Anim(pack = Pack.expansion_spr, id = 20, max_frames = 12)
            animations.death = Anim(pack = Pack.expansion_spr, id = 21, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.expansion, id = 1)
            sounds.zookeeper_danger_of_plague = Sound(file = "zookeeper_e01.wav", text = "#zookeeper_danger_of_plague")
            sounds.zookeeper_no_food_in_city = Sound(file = "zookeeper_e02.wav", text = "#zookeeper_no_food_in_city")
            sounds.zookeeper_defenses_are_weak = Sound(file = "zookeeper_e03.wav", text = "#zookeeper_defenses_are_weak")
            sounds.zookeeper_need_more_workers = Sound(file = "zookeeper_e04.wav", text = "#zookeeper_need_more_workers")
            sounds.zookeeper_gods_are_angry = Sound(file = "zookeeper_e05.wav", text = "#zookeeper_gods_are_angry")
            sounds.zookeeper_reputation_is_low = Sound(file = "zookeeper_e06.wav", text = "#zookeeper_reputation_is_low")
            sounds.zookeeper_high_unemployment = Sound(file = "zookeeper_e07.wav", text = "#zookeeper_high_unemployment")
            sounds.zookeeper_low_entertainment = Sound(file = "zookeeper_e08.wav", text = "#zookeeper_low_entertainment")
            sounds.zookeeper_city_is_ok = Sound(file = "zookeeper_e09.wav", text = "#zookeeper_city_is_ok")
            sounds.zookeeper_city_is_amazing = Sound(file = "zookeeper_e10.wav", text = "#zookeeper_city_is_amazing")
            category = FigureCategory.armed
            max_damage = 50
            attack_value = 5
            defense_value = 0
            terrain_usage = TerrainUsage.roads
            max_roam_length = 512
            venue_walk_ticks = 3200
            home_road_radius = 2
            ferry_wait_ticks = 100
            permission = Permission.entertainer
            can_cross_ferry = true
            boards_ferry = true
        }
    }

    function phrase_key() : string {
        if (city().invading_enemies > 0) {
            return "zookeeper_defenses_are_weak"
        }
        if (city().health < 20) {
            return "zookeeper_danger_of_plague"
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(sentiment < 30, "zookeeper_reputation_is_low")
        keys.add_if(city().workers_needed > 10, "zookeeper_need_more_workers")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "zookeeper_high_unemployment")
        keys.add_if(mood_is(LowMoodReason.no_food), "zookeeper_no_food_in_city")
        keys.add_if(gods_are_angry(), "zookeeper_gods_are_angry")
        keys.add_if(low_entertainment(), "zookeeper_low_entertainment")
        if (sentiment > 90) {
            keys.push("zookeeper_city_is_amazing")
        } elif (sentiment > 40) {
            keys.push("zookeeper_city_is_ok")
        }
        return keys.pick("zookeeper_city_is_ok")
    }
}

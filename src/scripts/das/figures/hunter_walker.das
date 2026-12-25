module hunter_walker

require service_walker
require figure_config

function hunter_config(var p : auto) {
    with (p) {
        animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.ostrich_hunter))
        category = FigureCategory.armed
        max_damage = 30
        attack_value = 4
        missile_attack_value = int8(4)
        animal_attack_value = uint8(100)
        shoot_tick = int16(9)
        shoot_timeout = int16(300)
        retry_ticks = int16(20)
        attack_distance = uint8(3)
        terrain_usage = TerrainUsage.prefer_roads
        missile_type = FigureType.hunter_spear
        record_path = true
    }
}

struct HunterWalker : ServiceWalker {
    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(OstrichHunterAction.investigate)) {
            return "hunter_investigate"
        } elif (action == int(OstrichHunterAction.chase_prey)) {
            return "hunter_chase"
        } elif (action == int(OstrichHunterAction.hunt)) {
            return "hunter_hunting"
        } elif (action == int(OstrichHunterAction.move_packed)) {
            return "hunter_back"
        } elif (action == int(OstrichHunterAction.move_random_packed)) {
            return "hunter_reroute_packed"
        } elif (action == int(OstrichHunterAction.look_random_packed)) {
            return "hunter_look_packed"
        } elif (action == int(OstrichHunterAction.unloading)) {
            return "hunter_unloading"
        }
        return ""
    }

    function phrase_key() : string {
        let key = self.action_phrase()
        return empty(key) ? city_phrase("hunter", "hunter_back") : key
    }
}

[figure(type=antelope_hunter)]
struct AntelopeHunterWalker : HunterWalker {
    function config(var p : figure_antelope_hunter_static_params) {
        p.hunter_config()
        with (p) {
            animations.walk = Anim(pack = Pack.spr_ambient, id = 36, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_ambient, id = 37, max_frames = 8, loop = false)
            animations.hunt = Anim(pack = Pack.spr_ambient, id = 38, max_frames = 12, loop = false)
            animations.fight = Anim(pack = Pack.spr_ambient, id = 39, max_frames = 12)
            animations.pack = Anim(pack = Pack.spr_ambient, id = 41, max_frames = 18, loop = false)
            animations.unpack = Anim(pack = Pack.spr_ambient, id = 41, max_frames = 18, loop = false, start_frame = 17, reverse = true)
            animations.move_pack = Anim(pack = Pack.spr_ambient, id = 42, max_frames = 12)
            sounds.hunter_investigate = Sound(file = "hunter_antelope_investigate.wav", text = "#hunter_antelope_investigate")
            sounds.hunter_chase = Sound(file = "hunter_antelope_chase.wav", text = "#hunter_antelope_chase")
            sounds.hunter_hunting = Sound(file = "hunter_antelope_hunting.wav", text = "#hunter_antelope_hunting")
            sounds.hunter_back = Sound(file = "hunter_antelope_back.wav", text = "#hunter_antelope_back")
            sounds.hunter_reroute_packed = Sound(file = "hunter_antelope_reroute_packed.wav", text = "#hunter_antelope_reroute_packed")
            sounds.hunter_look_packed = Sound(file = "hunter_antelope_look_packed.wav", text = "#hunter_antelope_look_packed")
            sounds.hunter_unloading = Sound(file = "hunter_antelope_unloading.wav", text = "#hunter_antelope_unloading")
            sounds.hunter_disease_risk = Sound(file = "hunter_antelope_disease_risk.wav", text = "#hunter_antelope_disease_risk")
            sounds.hunter_no_food_in_city = Sound(file = "hunter_antelope_no_food_in_city.wav", text = "#hunter_antelope_no_food_in_city")
            sounds.hunter_city_have_no_army = Sound(file = "hunter_antelope_city_have_no_army.wav", text = "#hunter_antelope_city_have_no_army")
            sounds.hunter_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.hunter_gods_are_angry = Sound(file = "hunter_antelope_gods_are_angry.wav", text = "#hunter_antelope_gods_are_angry")
            sounds.hunter_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.hunter_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.hunter_low_entertainment = Sound(file = "hunter_antelope_low_entertainment.wav", text = "#hunter_antelope_low_entertainment")
            sounds.hunter_city_is_good = Sound(file = "hunter_antelope_city_is_good.wav", text = "#hunter_antelope_city_is_good")
            sounds.hunter_city_is_amazing = Sound(file = "hunter_antelope_city_is_amazing.wav", text = "#hunter_antelope_city_is_amazing")
            prey_type = FigureType.antelope
        }
    }
}

[figure(type=ostrich_hunter)]
struct OstrichHunterWalker : HunterWalker {
    function config(var p : figure_ostrich_hunter_static_params) {
        p.hunter_config()
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 45, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 46, max_frames = 8, loop = false)
            animations.hunt = Anim(pack = Pack.spr_main, id = 47, max_frames = 12, loop = false)
            animations.fight = Anim(pack = Pack.spr_main, id = 48, max_frames = 12)
            animations.pack = Anim(pack = Pack.spr_main, id = 50, max_frames = 12, loop = false)
            animations.unpack = Anim(pack = Pack.spr_main, id = 50, max_frames = 12, loop = false, start_frame = 11, reverse = true)
            animations.move_pack = Anim(pack = Pack.spr_main, id = 51, max_frames = 12)
            sounds.hunter_investigate = Sound(file = "hunter_ostrich_investigate.wav", text = "#hunter_ostrich_investigate")
            sounds.hunter_chase = Sound(file = "hunter_ostrich_chase.wav", text = "#hunter_ostrich_chase")
            sounds.hunter_hunting = Sound(file = "hunt_ostrich_e01.wav", text = "#hunter_ostrich_hunting")
            sounds.hunter_back = Sound(file = "hunt_ostrich_e02.wav", text = "#hunter_ostrich_back")
            sounds.hunter_reroute_packed = Sound(file = "hunter_ostrich_reroute_packed.wav", text = "#hunter_ostrich_reroute_packed")
            sounds.hunter_look_packed = Sound(file = "hunter_ostrich_look_packed.wav", text = "#hunter_ostrich_look_packed")
            sounds.hunter_unloading = Sound(file = "hunter_ostrich_unloading.wav", text = "#hunter_ostrich_unloading")
            sounds.hunter_disease_risk = Sound(file = "hunter_ostrich_disease_risk.wav", text = "#hunter_ostrich_disease_risk")
            sounds.hunter_no_food_in_city = Sound(file = "hunter_ostrich_no_food_in_city.wav", text = "#hunter_ostrich_no_food_in_city")
            sounds.hunter_city_have_no_army = Sound(file = "hunter_ostrich_city_have_no_army.wav", text = "#hunter_ostrich_city_have_no_army")
            sounds.hunter_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.hunter_gods_are_angry = Sound(file = "hunter_ostrich_gods_are_angry.wav", text = "#hunter_ostrich_gods_are_angry")
            sounds.hunter_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.hunter_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.hunter_low_entertainment = Sound(file = "hunter_ostrich_low_entertainment.wav", text = "#hunter_ostrich_low_entertainment")
            sounds.hunter_city_is_good = Sound(file = "hunter_ostrich_city_is_good.wav", text = "#hunter_ostrich_city_is_good")
            sounds.hunter_city_is_amazing = Sound(file = "hunter_ostrich_city_is_amazing.wav", text = "#hunter_ostrich_city_is_amazing")
            prey_type = FigureType.ostrich
        }
    }
}

[figure(type=birds_hunter)]
struct BirdsHunterWalker : HunterWalker {
    function config(var p : figure_birds_hunter_static_params) {
        p.hunter_config()
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 184, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 185, max_frames = 8, loop = false)
            animations.fight = Anim(pack = Pack.spr_main, id = 186, max_frames = 12)
            animations.hunt = Anim(pack = Pack.spr_main, id = 186, max_frames = 12, loop = false)
            animations.pack = Anim(pack = Pack.spr_main, id = 186, max_frames = 12, loop = false)
            animations.unpack = Anim(pack = Pack.spr_main, id = 186, max_frames = 12, loop = false, start_frame = 11, reverse = true)
            animations.move_pack = Anim(pack = Pack.spr_main, id = 184, max_frames = 12)
            sounds.hunter_investigate = Sound(file = "hunter_birds_investigate.wav", text = "#hunter_birds_investigate")
            sounds.hunter_chase = Sound(file = "hunter_birds_chase.wav", text = "#hunter_birds_chase")
            sounds.hunter_hunting = Sound(file = "hunt_bird_e01.wav", text = "#hunter_birds_hunting")
            sounds.hunter_back = Sound(file = "hunt_bird_e02.wav", text = "#hunter_birds_back")
            sounds.hunter_reroute_packed = Sound(file = "hunter_birds_reroute_packed.wav", text = "#hunter_birds_reroute_packed")
            sounds.hunter_look_packed = Sound(file = "hunter_birds_look_packed.wav", text = "#hunter_birds_look_packed")
            sounds.hunter_unloading = Sound(file = "hunter_birds_unloading.wav", text = "#hunter_birds_unloading")
            sounds.hunter_disease_risk = Sound(file = "hunter_birds_disease_risk.wav", text = "#hunter_birds_disease_risk")
            sounds.hunter_no_food_in_city = Sound(file = "hunter_birds_no_food_in_city.wav", text = "#hunter_birds_no_food_in_city")
            sounds.hunter_city_have_no_army = Sound(file = "hunter_birds_city_have_no_army.wav", text = "#hunter_birds_city_have_no_army")
            sounds.hunter_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.hunter_gods_are_angry = Sound(file = "hunter_birds_gods_are_angry.wav", text = "#hunter_birds_gods_are_angry")
            sounds.hunter_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.hunter_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.hunter_low_entertainment = Sound(file = "hunter_birds_low_entertainment.wav", text = "#hunter_birds_low_entertainment")
            sounds.hunter_city_is_good = Sound(file = "hunter_birds_city_is_good.wav", text = "#hunter_birds_city_is_good")
            sounds.hunter_city_is_amazing = Sound(file = "hunter_birds_city_is_amazing.wav", text = "#hunter_birds_city_is_amazing")
            prey_type = FigureType.birds
        }
    }
}

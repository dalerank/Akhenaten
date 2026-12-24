module mummy_walker

require service_walker
require figure_config

[figure(type=mummy)]
struct MummyWalker : ServiceWalker {
    function config(var p : figure_mummy_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.expansion_spr, id = 40, max_frames = 12)
            animations.attack = Anim(pack = Pack.expansion_spr, id = 41, max_frames = 11)
            animations.idle = Anim(pack = Pack.expansion_spr, id = 42, max_frames = 12)
            animations.death = Anim(pack = Pack.expansion_spr, id = 40, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.expansion, id = 1, offset = 8)
            sounds.mummy_risen = Sound(file = "mummy_risen.wav", text = "#mummy_risen")
            sounds.mummy_walks_streets = Sound(file = "mummy_walks_streets.wav", text = "#mummy_walks_streets")
            sounds.mummy_attacking = Sound(file = "mummy_attacking.wav", text = "#mummy_attacking")
            sounds.mummy_disease_risk = Sound(file = "mummy_disease_risk.wav", text = "#mummy_disease_risk")
            sounds.mummy_no_food_in_city = Sound(file = "mummy_no_food_in_city.wav", text = "#mummy_no_food_in_city")
            sounds.mummy_city_have_no_army = Sound(file = "mummy_city_have_no_army.wav", text = "#mummy_city_have_no_army")
            sounds.mummy_need_workers = Sound(file = "mummy_need_workers.wav", text = "#mummy_need_workers")
            sounds.mummy_gods_are_angry = Sound(file = "mummy_gods_are_angry.wav", text = "#mummy_gods_are_angry")
            sounds.mummy_city_is_bad = Sound(file = "mummy_city_is_bad.wav", text = "#mummy_city_is_bad")
            sounds.mummy_much_unemployment = Sound(file = "mummy_much_unemployment.wav", text = "#mummy_much_unemployment")
            sounds.mummy_low_entertainment = Sound(file = "mummy_low_entertainment.wav", text = "#mummy_low_entertainment")
            sounds.mummy_city_is_good = Sound(file = "mummy_city_is_good.wav", text = "#mummy_city_is_good")
            sounds.mummy_city_is_amazing = Sound(file = "mummy_city_is_amazing.wav", text = "#mummy_city_is_amazing")
            category = FigureCategory.hostile
            is_enemy = true
            max_damage = 20
            attack_value = 8
            defense_value = 2
            terrain_usage = TerrainUsage.any
            max_roam_length = 480
            road_radius = uint8(6)
            roam_min = uint8(25)
            roam_spread = uint8(50)
        }
    }

    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(MummyAction.created)) {
            return "mummy_risen"
        } elif (action == int(MummyAction.roaming)) {
            return "mummy_walks_streets"
        }
        return ""
    }

    function phrase_key() : string {
        var keys : array<string>
        let key = f.plays_animation("attack") ? "mummy_attacking" : self.action_phrase()
        keys.add_if(!empty(key), key)
        keys.add_city_phrases("mummy")
        keys.add_if(empty(keys), "mummy_walks_streets")
        return keys.pick("")
    }
}

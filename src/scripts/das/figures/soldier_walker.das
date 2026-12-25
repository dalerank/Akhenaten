module soldier_walker

require guard
require figure_config

function soldier_config(var p : auto) {
    with (p) {
        overlay = Overlay.pavilion
        sounds.soldier_no_enemies_sighted = Sound(file = "guard_e01.wav", text = "#soldier_no_enemies_sighted")
        sounds.soldier_ready_approaching_enemy = Sound(file = "guard_e02.wav", text = "#soldier_ready_approaching_enemy")
        sounds.soldier_no_trouble_defeating_army = Sound(file = "guard_e03.wav", text = "#soldier_no_trouble_defeating_army")
        sounds.soldier_enemy_is_fierce = Sound(file = "guard_e04.wav", text = "#soldier_enemy_is_fierce")
        sounds.soldier_disease_risk = Sound(file = "soldier_disease_risk.wav", text = "#soldier_disease_risk")
        sounds.soldier_no_food_in_city = Sound(file = "soldier_no_food_in_city.wav", text = "#soldier_no_food_in_city")
        sounds.soldier_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
        sounds.soldier_gods_are_angry = Sound(file = "soldier_gods_are_angry.wav", text = "#soldier_gods_are_angry")
        sounds.soldier_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
        sounds.soldier_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
        sounds.soldier_low_entertainment = Sound(file = "soldier_low_entertainment.wav", text = "#soldier_low_entertainment")
        sounds.soldier_city_is_good = Sound(file = "soldier_city_is_good.wav", text = "#soldier_city_is_good")
        sounds.soldier_city_is_amazing = Sound(file = "soldier_city_is_amazing.wav", text = "#soldier_city_is_amazing")
        is_soldier = true
        category = FigureCategory.armed
        terrain_usage = TerrainUsage.any
    }
}

struct SoldierWalker : GuardWalker {
    function phrase_key() : string {
        let action = int(f.action_state)
        if (action == int(SoldierAction.attack)) {
            return "soldier_ready_approaching_enemy"
        } elif (action == int(SoldierAction.going_to_distant_battle) || action == int(SoldierAction.at_distant_battle)) {
            return "soldier_no_trouble_defeating_army"
        }
        return self.guard_phrase("soldier")
    }
}

[figure(type=infantry)]
struct InfantryWalker : SoldierWalker {
    function config(var p : figure_static_params) {
        p.soldier_config()
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 64, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 65, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.spr_main, id = 66, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.infantry))
            max_damage = 150
            attack_value = 10
            speed_mult = uint8(1)
        }
    }
}

[figure(type=archer)]
struct ArcherWalker : SoldierWalker {
    function config(var p : figure_static_params) {
        p.soldier_config()
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 61, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 62, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.spr_main, id = 63, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.archer))
            max_damage = 80
            attack_value = 4
            missile_attack_value = int8(4)
            missile_delay = int16(100)
            missile_range = int8(10)
            speed_mult = uint8(1)
        }
    }
}

[figure(type=fcharioteer)]
struct CharioteerWalker : SoldierWalker {
    function config(var p : figure_static_params) {
        p.soldier_config()
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 67, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 68, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.spr_main, id = 69, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.fcharioteer))
            max_damage = 120
            attack_value = 8
            missile_attack_value = int8(8)
            missile_delay = int16(100)
            missile_range = int8(10)
            speed_mult = uint8(2)
        }
    }
}

module soldier_walker

require guard
require figure_config

function soldier_config(var p : auto) {
    p {
        overlay = Overlay.pavilion
        is_soldier = true
        category = FigureCategory.armed
        terrain_usage = TerrainUsage.any

        sounds {
            Sound soldier_no_enemies_sighted { file = "soldier_no_enemies_sighted.wav"; text = "#soldier_no_enemies_sighted" }
            Sound soldier_ready_approaching_enemy { file = "soldier_ready_approaching_enemy.wav"; text = "#soldier_ready_approaching_enemy" }
            Sound soldier_no_trouble_defeating_army { file = "soldier_no_trouble_defeating_army.wav"; text = "#soldier_no_trouble_defeating_army" }
            Sound soldier_enemy_is_fierce { file = "soldier_enemy_is_fierce.wav"; text = "#soldier_enemy_is_fierce" }
            Sound soldier_disease_risk { file = "soldier_disease_risk.wav"; text = "#soldier_disease_risk" }
            Sound soldier_no_food_in_city { file = "soldier_no_food_in_city.wav"; text = "#soldier_no_food_in_city" }
            Sound soldier_need_workers { file = "soldier_need_workers.wav"; text = "#soldier_need_workers" }
            Sound soldier_gods_are_angry { file = "soldier_gods_are_angry.wav"; text = "#soldier_gods_are_angry" }
            Sound soldier_city_is_bad { file = "soldier_city_is_bad.wav"; text = "#soldier_city_is_bad" }
            Sound soldier_much_unemployment { file = "soldier_much_unemployment.wav"; text = "#soldier_much_unemployment" }
            Sound soldier_low_entertainment { file = "soldier_low_entertainment.wav"; text = "#soldier_low_entertainment" }
            Sound soldier_city_is_good { file = "soldier_city_is_good.wav"; text = "#soldier_city_is_good" }
            Sound soldier_city_is_amazing { file = "soldier_city_is_amazing.wav"; text = "#soldier_city_is_amazing" }
        }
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
        p {
            max_damage = 150
            attack_value = 10
            speed_mult = 1

            animations {
                Anim walk { pack = Pack.spr_main; id = 64; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 65; max_frames = 8; loop = false }
                Anim attack { pack = Pack.spr_main; id = 66; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.infantry) }
            }
        }
    }
}

[figure(type=archer)]
struct ArcherWalker : SoldierWalker {
    function config(var p : figure_static_params) {
        p.soldier_config()
        p {
            max_damage = 80
            attack_value = 4
            missile_attack_value = 4
            missile_delay = 100
            missile_range = 10
            speed_mult = 1

            animations {
                Anim walk { pack = Pack.spr_main; id = 61; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 62; max_frames = 8; loop = false }
                Anim attack { pack = Pack.spr_main; id = 63; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.archer) }
            }
        }
    }
}

[figure(type=fcharioteer)]
struct CharioteerWalker : SoldierWalker {
    function config(var p : figure_static_params) {
        p.soldier_config()
        p {
            max_damage = 120
            attack_value = 8
            missile_attack_value = 8
            missile_delay = 100
            missile_range = 10
            speed_mult = 2

            animations {
                Anim walk { pack = Pack.spr_main; id = 67; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 68; max_frames = 8; loop = false }
                Anim attack { pack = Pack.spr_main; id = 69; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.fcharioteer) }
            }
        }
    }
}

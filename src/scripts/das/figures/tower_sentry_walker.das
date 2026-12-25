module tower_sentry_walker

require guard
require figure_config

[figure(type=tower_sentry)]
struct TowerSentryWalker : GuardWalker {
    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.crime
            animations.walk = Anim(pack = Pack.spr_main, id = 54, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 55, max_frames = 8, loop = false)
            animations.fire = Anim(pack = Pack.spr_main, id = 56, max_frames = 12)
            animations.attack = Anim(pack = Pack.spr_main, id = 197, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.tower_sentry))
            sounds.tower_sentry_no_enemies_sighted = Sound(file = "guard_e01.wav", text = "#tower_sentry_no_enemies_sighted")
            sounds.tower_sentry_ready_approaching_enemy = Sound(file = "guard_e02.wav", text = "#tower_sentry_ready_approaching_enemy")
            sounds.tower_sentry_no_trouble_defeating_army = Sound(file = "guard_e03.wav", text = "#tower_sentry_no_trouble_defeating_army")
            sounds.tower_sentry_enemy_is_fierce = Sound(file = "guard_e04.wav", text = "#tower_sentry_enemy_is_fierce")
            sounds.tower_sentry_disease_risk = Sound(file = "soldier_disease_risk.wav", text = "#tower_sentry_disease_risk")
            sounds.tower_sentry_no_food_in_city = Sound(file = "soldier_no_food_in_city.wav", text = "#tower_sentry_no_food_in_city")
            sounds.tower_sentry_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.tower_sentry_gods_are_angry = Sound(file = "soldier_gods_are_angry.wav", text = "#tower_sentry_gods_are_angry")
            sounds.tower_sentry_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.tower_sentry_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.tower_sentry_low_entertainment = Sound(file = "soldier_low_entertainment.wav", text = "#tower_sentry_low_entertainment")
            sounds.tower_sentry_city_is_good = Sound(file = "soldier_city_is_good.wav", text = "#tower_sentry_city_is_good")
            sounds.tower_sentry_city_is_amazing = Sound(file = "soldier_city_is_amazing.wav", text = "#tower_sentry_city_is_amazing")
            category = FigureCategory.armed
            max_damage = 40
            attack_value = 6
            is_soldier = true
            terrain_usage = TerrainUsage.walls
            max_roam_length = 800
            missile_delay = int16(40)
            missile_attack_value = int8(6)
            boards_ferry = true
        }
    }

    function phrase_key() : string {
        let action = int(f.action_state)
        if (action == int(TowerSentryAction.attack) || action == int(TowerSentryAction.firing)) {
            return "tower_sentry_ready_approaching_enemy"
        }
        return self.guard_phrase("tower_sentry")
    }
}

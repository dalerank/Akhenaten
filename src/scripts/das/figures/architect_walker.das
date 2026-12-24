module architect_walker

require service_walker
require figure_config

struct DamageLevels {
    extreme : int = 70
    high : int = 50
}

let damage_levels = DamageLevels()

[figure(type=architect)]
struct ArchitectWalker : ServiceWalker {
    function config(var p : figure_architector_static_params) {
        with (p) {
            overlay = Overlay.damage
            animations.walk = Anim(pack = Pack.spr_main, id = 4, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 5, max_frames = 8, loop = false)
            animations.work_ground = Anim(pack = Pack.spr_main, id = 49, max_frames = 6)
            animations.work_stand = Anim(pack = Pack.spr_main, id = 50, max_frames = 6)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.architect))
            sounds.engineer_extreme_damage_level = Sound(file = "engineer_e01.wav", text = "#engineer_extreme_damage_level")
            sounds.engineer_i_am_works = Sound(file = "engineer_e02.wav", text = "#engineer_i_am_works")
            sounds.engineer_high_damage_level = Sound(file = "engineer_g01.wav", text = "#engineer_high_damage_level")
            sounds.engineer_no_food_in_city = Sound(file = "engineer_g02.wav", text = "#engineer_no_food_in_city")
            sounds.engineer_city_not_safety = Sound(file = "engineer_g03.wav", text = "#engineer_city_not_safety")
            sounds.engineer_need_more_workers = Sound(file = "engineer_g04.wav", text = "#engineer_need_more_workers")
            sounds.engineer_gods_are_angry = Sound(file = "engineer_g05.wav", text = "#engineer_gods_are_angry")
            sounds.engineer_city_has_bad_reputation = Sound(file = "engineer_g06.wav", text = "#engineer_city_has_bad_reputation")
            sounds.engineer_city_is_good = Sound(file = "engineer_g07.wav", text = "#engineer_city_is_good")
            sounds.engineer_low_entertainment = Sound(file = "engineer_g08.wav", text = "#engineer_low_entertainment")
            sounds.engineer_city_is_bad = Sound(file = "engineer_g09.wav", text = "#engineer_city_is_bad")
            sounds.engineer_city_is_amazing = Sound(file = "engineer_g10.wav", text = "#engineer_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.roads
            max_service_buildings = 100
            max_roam_length = 640
            permission = Permission.maintenance
            effect_radius = 2
            risk_reduction_strength = 100
            risk_reduction_amount = 100
            record_path = true
        }
    }

    function any_collapse_risk_above(level : int) : bool {
        for (id in range(1, MAX_BUILDINGS)) {
            let b = building_at(id)
            if (b != null && int(b.collapse_risk) > level) {
                return true
            }
        }
        return false
    }

    function phrase_key() : string {
        if (int(f.action_state) == int(ArchitectorAction.going_to_damage)) {
            return "engineer_extreme_damage_level"
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(self.any_collapse_risk_above(damage_levels.extreme), "engineer_extreme_damage_level")
        keys.add_if(no_army(), "engineer_city_not_safety")
        keys.add_if(self.any_collapse_risk_above(damage_levels.high), "engineer_high_damage_level")
        keys.add_if(mood_is(LowMoodReason.no_food), "engineer_no_food_in_city")
        keys.add_if(need_many_workers(), "engineer_need_more_workers")
        keys.add_if(gods_are_angry(), "engineer_gods_are_angry")
        keys.add_if(sentiment < 30, "engineer_city_has_bad_reputation")
        keys.add_if(sentiment > 50, "engineer_city_is_good")
        keys.add_if(sentiment >= 30, "engineer_city_is_bad")
        keys.add_if(low_entertainment(), "engineer_low_entertainment")
        keys.add_if(sentiment > 90, "engineer_city_is_amazing")
        keys.push("engineer_i_am_works")
        return keys.pick("")
    }
}

[config_table]
function city_architect_coverage(var t : architect_coverage_config_t) {
    with (t) {
        full_value = 255
        daily_decay = 1
        covered_from = 155
    }
}

module physician_walker

require service_walker
require figure_config

[figure(type=physician)]
struct PhysicianWalker : ServiceWalker {
    function config(var p : figure_physician_static_params) {
        with (p) {
            overlay = Overlay.physician
            animations.walk = Anim(pack = Pack.spr_main, id = 71, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 72, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.physician))
            sounds.doctor_plague_could_strike_us_dead = Sound(file = "doctor_e01.wav", text = "#doctor_plague_could_strike_us_dead")
            sounds.doctor_concerned_about_plague = Sound(file = "doctor_g01.wav", text = "#doctor_concerned_about_plague")
            sounds.doctor_no_food_in_city = Sound(file = "doctor_g02.wav", text = "#doctor_no_food_in_city")
            sounds.doctor_defenses_weak = Sound(file = "doctor_g03.wav", text = "#doctor_defenses_are_weak")
            sounds.doctor_need_more_workers = Sound(file = "doctor_g04.wav", text = "#doctor_need_more_workers")
            sounds.doctor_gods_are_angry = Sound(file = "doctor_g05.wav", text = "#doctor_gods_are_angry")
            sounds.doctor_reputation_is_low = Sound(file = "doctor_g06.wav", text = "#doctor_reputation_is_low")
            sounds.doctor_unemployment_is_high = Sound(file = "doctor_g07.wav", text = "#doctor_unemployment_is_high")
            sounds.doctor_low_entertainment = Sound(file = "doctor_g08.wav", text = "#doctor_low_entertainment")
            sounds.doctor_city_is_ok = Sound(file = "doctor_g09.wav", text = "#doctor_city_is_ok")
            sounds.doctor_city_is_the_best = Sound(file = "doctor_g10.wav", text = "#doctor_city_is_the_best")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
            permission = Permission.medicine
            health_heal_amount = 1
            malaria_risk_reduction = 25
            disease_risk_reduction = 25
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let health = city().health
        if (health < 20) {
            keys.push("doctor_plague_could_strike_us_dead")
        } elif (health < 40) {
            keys.push("doctor_concerned_about_plague")
        } elif (health > 80) {
            keys.push("doctor_city_is_the_best")
        }
        keys.add_if(mood_is(LowMoodReason.no_food), "doctor_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "doctor_unemployment_is_high")
        keys.add_if(no_army(), "doctor_defenses_weak")
        keys.add_if(need_workers(), "doctor_need_more_workers")
        keys.add_if(gods_are_angry(), "doctor_gods_are_angry")
        keys.add_if(low_reputation(), "doctor_reputation_is_low")
        keys.add_if(low_entertainment(), "doctor_low_entertainment")
        return keys.pick("doctor_city_is_ok")
    }
}

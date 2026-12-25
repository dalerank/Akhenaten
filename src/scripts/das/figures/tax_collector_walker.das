module tax_collector_walker

require service_walker
require figure_config

[figure(type=tax_collector)]
struct TaxCollectorWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.tax_income
            animations.walk = Anim(pack = Pack.spr_main, id = 41, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 42, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.tax_collector))
            sounds.taxman_need_more_tax_collectors = Sound(file = "taxman_e01.wav", text = "#taxman_need_more_tax_collectors")
            sounds.taxman_high_taxes = Sound(file = "taxman_e02.wav", text = "#taxman_high_taxes")
            sounds.taxman_much_pooh_houses = Sound(file = "taxman_e03.wav", text = "#taxman_much_pooh_houses")
            sounds.taxman_desease_can_start_at_any_moment = Sound(file = "taxman_g01.wav", text = "#taxman_desease_can_start_at_any_moment")
            sounds.taxman_no_food_in_city = Sound(file = "taxman_g02.wav", text = "#taxman_no_food_in_city")
            sounds.taxman_city_have_no_army = Sound(file = "taxman_g03.wav", text = "#taxman_city_have_no_army")
            sounds.taxman_need_workers = Sound(file = "taxman_g04.wav", text = "#taxman_need_workers")
            sounds.taxman_gods_are_angry = Sound(file = "taxman_g05.wav", text = "#taxman_gods_are_angry")
            sounds.taxman_city_is_bad = Sound(file = "taxman_g06.wav", text = "#taxman_city_is_bad")
            sounds.taxman_much_unemployments = Sound(file = "taxman_g07.wav", text = "#taxman_much_unemployments")
            sounds.taxman_low_entertainment = Sound(file = "taxman_g08.wav", text = "#taxman_low_entertainment")
            sounds.taxman_city_is_good = Sound(file = "taxman_g09.wav", text = "#taxman_city_is_good")
            sounds.taxman_city_is_amazing = Sound(file = "taxman_g10.wav", text = "#taxman_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.roads
            max_roam_length = 512
            permission = Permission.tax_collector
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(city().percentage_taxed_people < 80, "taxman_need_more_tax_collectors")
        keys.add_if(city().percentage_taxed_people >= 50, "taxman_much_pooh_houses")
        keys.add_if(city().health < 30, "taxman_desease_can_start_at_any_moment")
        keys.add_if(mood_is(LowMoodReason.high_taxes), "taxman_high_taxes")
        keys.add_if(mood_is(LowMoodReason.no_food), "taxman_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "taxman_much_unemployments")
        keys.add_if(no_army(), "taxman_city_have_no_army")
        keys.add_if(need_workers(), "taxman_need_workers")
        keys.add_if(gods_are_angry(), "taxman_gods_are_angry")
        keys.add_if(low_reputation(), "taxman_city_is_bad")
        keys.add_if(low_entertainment(), "taxman_low_entertainment")
        if (sentiment > 90) {
            keys.push("taxman_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("taxman_city_is_good")
        }
        return keys.pick("taxman_city_is_good")
    }
}

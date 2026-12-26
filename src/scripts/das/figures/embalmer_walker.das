module embalmer_walker

require service_walker
require figure_config
require ../buildings/mortuary.das

[figure(type=embalmer)]
struct EmbalmerWalker : HomeWalker {
    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.mortuary
            animations.walk = Anim(pack = Pack.spr_main, id = 195, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 196, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.embalmer))
            sounds.embalmer_health_worsening = Sound(file = "embalmer_e01.WAV", text = "#embalmer_health_worsening")
            sounds.embalmer_concerned_about_plague = Sound(file = "embalmer_g01.WAV", text = "#embalmer_concerned_about_plague")
            sounds.embalmer_no_food_in_city = Sound(file = "embalmer_g02.WAV", text = "#embalmer_no_food_in_city")
            sounds.embalmer_defenses_weak = Sound(file = "embalmer_g03.WAV", text = "#embalmer_defenses_weak")
            sounds.embalmer_need_more_workers = Sound(file = "embalmer_g04.WAV", text = "#embalmer_need_more_workers")
            sounds.embalmer_gods_are_angry = Sound(file = "embalmer_g05.WAV", text = "#embalmer_gods_are_angry")
            sounds.embalmer_reputation_is_low = Sound(file = "embalmer_g06.WAV", text = "#embalmer_reputation_is_low")
            sounds.embalmer_unemployment_is_high = Sound(file = "embalmer_g07.WAV", text = "#embalmer_unemployment_is_high")
            sounds.embalmer_low_entertainment = Sound(file = "embalmer_g08.WAV", text = "#embalmer_low_entertainment")
            sounds.embalmer_city_is_ok = Sound(file = "embalmer_g09.WAV", text = "#embalmer_city_is_ok")
            sounds.embalmer_city_is_the_best = Sound(file = "embalmer_g10.WAV", text = "#embalmer_city_is_the_best")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
            permission = Permission.medicine
        }
    }

    function serve_with_cap() : int {
        var home = f.home
        if (home.building_type != BuildingType.mortuary) {
            return 0
        }
        var served = home.data(type<MortuaryData>)
        if (served.residents_served_this_month >= int(home.params().max_serve_clients)) {
            return 0
        }
        return f.each_building_near($(var b : Building) {
            let people = b.house_population
            if (people > 0 && b.house_coverage(HouseCoverage.mortuary) < FULL_COVERAGE / 2) {
                served.residents_served_this_month += people
                b.set_house_coverage(HouseCoverage.mortuary, FULL_COVERAGE)
            }
        })
    }

    function provide_service() : int {
        if (game_feature("gameplay_change_mortuary_service_cap")) {
            return self.serve_with_cap()
        }
        return f.cover_inhabited_houses(HouseCoverage.mortuary)
    }

    function phrase_key() : string {
        if (city().health < 30) {
            return "embalmer_health_worsening"
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(city().health < 40, "embalmer_health_worsening")
        keys.add_if(mood_is(LowMoodReason.no_food), "embalmer_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "embalmer_unemployment_is_high")
        keys.add_if(no_army(), "embalmer_defenses_weak")
        keys.add_if(need_workers(), "embalmer_need_more_workers")
        keys.add_if(gods_are_angry(), "embalmer_gods_are_angry")
        keys.add_if(low_reputation(), "embalmer_reputation_is_low")
        keys.add_if(low_entertainment(), "embalmer_low_entertainment")
        if (sentiment > 90) {
            keys.push("embalmer_city_is_the_best")
        } elif (sentiment > 50) {
            keys.push("embalmer_city_is_ok")
        }
        return keys.pick("embalmer_city_is_ok")
    }
}

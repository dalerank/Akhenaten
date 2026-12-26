module herbalist_walker

require service_walker
require walker_actions
require figure_config
require figure_data

struct TerrainRisk {
    terrain : int
    radius : int
    risk : int
}

struct Config {
    malaria_risk_reduction : int = 25
    low_health : int = 20
    remake_min_health : int = 50
    remake_risk_reduction : int = 30
    remake_shore_risk : int = 40
    remake_terrain_risks : TerrainRisk[5] = fixed_array(
        TerrainRisk(terrain = TERRAIN_MARSHLAND, radius = 3, risk = 50),
        TerrainRisk(terrain = TERRAIN_MARSHLAND, radius = 2, risk = 40),
        TerrainRisk(terrain = TERRAIN_WATER, radius = 2, risk = 30),
        TerrainRisk(terrain = TERRAIN_FLOODPLAIN, radius = 1, risk = 40),
        TerrainRisk(terrain = TERRAIN_FLOODPLAIN, radius = 2, risk = 30)
    )
}

let settings = Config()

struct HerbalistData {
    see_low_health : int16
}

function terrain_risk(tile : Tile; size : int) : int {
    var risk = tile.adjacent_to_water(size) ? settings.remake_shore_risk : 0
    for (row in settings.remake_terrain_risks) {
        if (row.risk > risk && tile.terrain_in_radius(size, row.radius, row.terrain)) {
            risk = row.risk
        }
    }
    return risk
}

[figure(type=herbalist)]
struct HerbalistWalker : HomeWalker {
    d : HerbalistData?

    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.apothecary
            animations.walk = Anim(pack = Pack.spr_main, id = 180, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 181, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.herbalist))
            sounds.malaria_not_a_problem = Sound(file = "apothecary_e02.wav", text = "#malaria_not_a_problem")
            sounds.malaria_outbreak_could_strike = Sound(file = "apothecary_e03.wav", text = "#malaria_outbreak_could_strike")
            sounds.herbalist_no_food_in_city = Sound(file = "herbalist_no_food_in_city.wav", text = "#herbalist_no_food_in_city")
            sounds.herbalist_city_have_no_army = Sound(file = "herbalist_city_have_no_army.wav", text = "#herbalist_city_have_no_army")
            sounds.herbalist_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.herbalist_gods_are_angry = Sound(file = "herbalist_gods_are_angry.wav", text = "#herbalist_gods_are_angry")
            sounds.herbalist_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.herbalist_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.herbalist_low_entertainment = Sound(file = "herbalist_low_entertainment.wav", text = "#herbalist_low_entertainment")
            sounds.herbalist_city_is_good = Sound(file = "herbalist_city_is_good.wav", text = "#herbalist_city_is_good")
            sounds.herbalist_city_is_amazing = Sound(file = "herbalist_city_is_amazing.wav", text = "#herbalist_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
            permission = Permission.medicine
        }
    }

    function action() {
        let state = int(f.action_state)
        if (state == ACTION_CORPSE) {
            return
        }
        if (state == int(HerbalistAction.created)) {
            f.advance_action(int(HerbalistAction.going))
        } elif (state == int(HerbalistAction.entering_home) || state == int(HerbalistAction.entering_home_old)) {
            f.enter_home()
        } elif (state == int(HerbalistAction.roaming)) {
            f.roam(TerrainUsage.roads, int(HerbalistAction.returning))
        } elif (state == int(HerbalistAction.returning)) {
            f.return_home(TerrainUsage.roads, int(HerbalistAction.entering_home))
        } else {
            f.advance_action(int(HerbalistAction.returning))
        }
    }

    function note_low_health(b : Building) {
        if (b.common_health < settings.low_health) {
            d.see_low_health = int16(int(d.see_low_health) + 1)
        }
    }

    function serve_remake() : int {
        let houses = f.each_building_near($(var b : Building) {
            self.note_low_health(b)
            b.common_health = max(b.common_health, settings.remake_min_health)
            if (b.is_house) {
                b.set_house_coverage(HouseCoverage.apothecary, FULL_COVERAGE)
                let risk = max(terrain_risk(b.tile, b.size), b.malaria_risk - settings.remake_risk_reduction)
                b.malaria_risk = clamp(risk, 0, 100)
            }
        })
        f.cure_plagued_nearby(1)
        return houses
    }

    function serve() : int {
        var houses = 0
        f.each_building_near($(var b : Building) {
            if (b.house_population > 0) {
                self.note_low_health(b)
                b.set_house_coverage(HouseCoverage.apothecary, FULL_COVERAGE)
                houses++
            }
        })
        return houses
    }

    function provide_service() : int {
        f.lower_malaria_risk_nearby(settings.malaria_risk_reduction)
        let houses = game_feature("gameplay_change_apothecary_remake") ? self.serve_remake() : self.serve()
        f.min_max_seen = uint8(d.see_low_health)
        return houses
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        if (int(f.min_max_seen) > 0) {
            keys.push("malaria_outbreak_could_strike")
        } else {
            keys.push("malaria_not_a_problem")
        }
        keys.add_if(mood_is(LowMoodReason.no_food), "herbalist_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "herbalist_much_unemployment")
        keys.add_if(no_army(), "herbalist_city_have_no_army")
        keys.add_if(need_workers(), "herbalist_need_workers")
        keys.add_if(gods_are_angry(), "herbalist_gods_are_angry")
        keys.add_if(low_reputation(), "herbalist_city_is_bad")
        keys.add_if(low_entertainment(), "herbalist_low_entertainment")
        keys.add_if(sentiment > 50, "herbalist_city_is_good")
        keys.add_if(sentiment > 90, "herbalist_city_is_amazing")
        return keys.pick("malaria_not_a_problem")
    }
}

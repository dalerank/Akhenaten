module physician_walker

require service_walker
require walker_actions
require figure_config

struct Config {
    health_heal_amount : int = 1
    disease_risk_reduction : int = 25
}

let settings = Config()

[figure(type=physician)]
struct PhysicianWalker : HomeWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.physician
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
            permission = Permission.medicine

            animations {
                Anim walk { pack = Pack.spr_main; id = 71; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 72; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.physician) }
            }

            sounds {
                Sound doctor_plague_could_strike_us_dead { file = "doctor_e01.wav"; text = "#doctor_plague_could_strike_us_dead" }
                Sound doctor_concerned_about_plague { file = "doctor_g01.wav"; text = "#doctor_concerned_about_plague" }
                Sound doctor_no_food_in_city { file = "doctor_g02.wav"; text = "#doctor_no_food_in_city" }
                Sound doctor_defenses_weak { file = "doctor_g03.wav"; text = "#doctor_defenses_are_weak" }
                Sound doctor_need_more_workers { file = "doctor_g04.wav"; text = "#doctor_need_more_workers" }
                Sound doctor_gods_are_angry { file = "doctor_g05.wav"; text = "#doctor_gods_are_angry" }
                Sound doctor_reputation_is_low { file = "doctor_g06.wav"; text = "#doctor_reputation_is_low" }
                Sound doctor_unemployment_is_high { file = "doctor_g07.wav"; text = "#doctor_unemployment_is_high" }
                Sound doctor_low_entertainment { file = "doctor_g08.wav"; text = "#doctor_low_entertainment" }
                Sound doctor_city_is_ok { file = "doctor_g09.wav"; text = "#doctor_city_is_ok" }
                Sound doctor_city_is_the_best { file = "doctor_g10.wav"; text = "#doctor_city_is_the_best" }
            }
        }
    }

    function action() {
        let state = int(f.action_state)
        if (state == int(PhysicianAction.created)) {
            f.advance_action(int(PhysicianAction.going))
        } elif (state == int(PhysicianAction.going)) {
            f.advance_action(int(PhysicianAction.roaming))
        } elif (state == int(PhysicianAction.entering_home) || state == int(PhysicianAction.entering_home_old)) {
            f.enter_home()
        } elif (state == int(PhysicianAction.roaming)) {
            f.roam(TerrainUsage.roads, int(PhysicianAction.returning))
        } elif (state == int(PhysicianAction.returning)) {
            f.return_home(TerrainUsage.roads, int(PhysicianAction.entering_home))
        }
    }

    function serve_with_cap() : int {
        var home = f.home
        if (int(home.residents_served_this_month) >= int(home.params().max_serve_clients)) {
            return 0
        }
        f.lower_disease_risk_nearby(settings.disease_risk_reduction)
        return f.each_building_near($(var b : Building) {
            let people = b.house_population
            if (people <= 0) {
                return
            }
            if (b.house_coverage(HouseCoverage.physician) < FULL_COVERAGE / 2) {
                home.residents_served_this_month = uint16(int(home.residents_served_this_month) + people)
                b.set_house_coverage(HouseCoverage.physician, FULL_COVERAGE)
            }
            b.common_health = min(b.common_health + settings.health_heal_amount, 100)
        })
    }

    function provide_service() : int {
        if (game_feature("gameplay_change_physician_service_cap")) {
            return self.serve_with_cap()
        }
        f.lower_disease_risk_nearby(settings.disease_risk_reduction)
        return f.cover_inhabited_houses(HouseCoverage.physician)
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

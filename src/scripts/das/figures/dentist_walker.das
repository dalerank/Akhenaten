module dentist_walker

require service_walker
require figure_config
require walker_actions
require ../buildings/dentist.das

struct Toothache {
    route_cost : int = 100
    cost_per_bad_tooth : int = -10
}

let toothache = Toothache()

[figure(type=dentist)]
struct DentistWalker : HomeWalker {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
            permission = Permission.medicine

            animations {
                Anim walk { pack = Pack.spr_main; id = 182; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 183; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.dentist) }
            }

            sounds {
                Sound dentist_concerned_about_plague { file = "dentist_g01.wav"; text = "#dentist_concerned_about_plague" }
                Sound dentist_no_food_in_city { file = "dentist_g02.wav"; text = "#dentist_no_food_in_city" }
                Sound dentist_defenses_weak { file = "dentist_g03.wav"; text = "#dentist_defenses_are_weak" }
                Sound dentist_need_more_workers { file = "dentist_g04.wav"; text = "#dentist_need_more_workers" }
                Sound dentist_gods_are_angry { file = "dentist_g05.wav"; text = "#dentist_gods_are_angry" }
                Sound dentist_reputation_is_low { file = "dentist_g06.wav"; text = "#dentist_reputation_is_low" }
                Sound dentist_unemployment_is_high { file = "dentist_g07.wav"; text = "#dentist_much_unemployments" }
                Sound dentist_low_entertainment { file = "dentist_g08.wav"; text = "#dentist_low_entertainment" }
                Sound dentist_city_is_ok { file = "dentist_g09.wav"; text = "#dentist_city_is_ok" }
                Sound dentist_city_is_the_best { file = "dentist_g10.wav"; text = "#dentist_city_is_amazing" }
            }
        }
    }

    function reached_monthly_cap() : bool {
        return (game_feature("gameplay_change_dentist_service_cap")
            && f.home.data(type<DentistData>).residents_served_this_month >= int(f.home.params().max_serve_clients))
    }

    function look_for_bad_teeth() {
        let house_id = f.home.closest_route(BuildingType.house_common_manor, BuildingType.house_palatial_estate,
            $(var house : Building) : int {
                let bad_teeth = house.nobles_with_bad_teeth
                let cost = toothache.route_cost + bad_teeth * toothache.cost_per_bad_tooth
                return bad_teeth > 0 && house.house_population > 0 ? cost : NO_ROUTE
            })
        if (house_id > 0) {
            f.set_destination_building(house_id)
            f.advance_action(int(DentistAction.going_to_noble_house))
        }
    }

    function treat_nobles(var house : Building) {
        let people = house.house_population
        if (people <= 0 || f.home.building_type != BuildingType.dentist || self.reached_monthly_cap()) {
            return
        }
        var served = f.home.data(type<DentistData>)
        house.set_house_coverage(HouseCoverage.dentist, FULL_COVERAGE)
        served.residents_served_this_month += people
        house.nobles_with_bad_teeth = max(house.nobles_with_bad_teeth - 1, 0)
    }

    function action() {
        if (!game_feature("gameplay_change_dentist_toothache")) {
            return
        }
        let state = int(f.action_state)
        if (state == int(RoamerAction.roaming)) {
            self.look_for_bad_teeth()
        } elif (state == int(DentistAction.going_to_noble_house)) {
            var house = f.target_building
            if (house.valid && house.has_nobles && house.nobles_with_bad_teeth > 0) {
                f.walk_to_building(*house, int(DentistAction.treating_nobles), -1)
            } else {
                f.advance_action(int(RoamerAction.roaming))
            }
        } elif (state == int(DentistAction.treating_nobles)) {
            var house = f.target_building
            if (house.valid && house.has_nobles) {
                self.treat_nobles(*house)
            }
            f.advance_action(int(RoamerAction.roaming))
        }
    }

    function provide_service() : int {
        if (!game_feature("gameplay_change_dentist_service_cap")) {
            return f.cover_inhabited_houses(HouseCoverage.dentist)
        }
        if (f.home.building_type != BuildingType.dentist || self.reached_monthly_cap()) {
            return 0
        }
        var served = f.home.data(type<DentistData>)
        return f.each_building_near($(var b : Building) {
            let people = b.house_population
            if (people > 0 && b.house_coverage(HouseCoverage.dentist) < FULL_COVERAGE / 2) {
                served.residents_served_this_month += people
                b.set_house_coverage(HouseCoverage.dentist, FULL_COVERAGE)
            }
        })
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(city().health < 40, "dentist_concerned_about_plague")
        keys.add_if(mood_is(LowMoodReason.no_food), "dentist_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "dentist_unemployment_is_high")
        keys.add_if(no_army(), "dentist_defenses_weak")
        keys.add_if(need_workers(), "dentist_need_more_workers")
        keys.add_if(gods_are_angry(), "dentist_gods_are_angry")
        keys.add_if(low_reputation(), "dentist_reputation_is_low")
        keys.add_if(low_entertainment(), "dentist_low_entertainment")
        if (sentiment > 90) {
            keys.push("dentist_city_is_the_best")
        } elif (sentiment > 50) {
            keys.push("dentist_city_is_ok")
        }
        return keys.pick("dentist_city_is_ok")
    }
}

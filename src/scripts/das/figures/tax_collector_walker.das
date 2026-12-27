module tax_collector_walker

require building_walker
require figure_config
require figure_data
require walker_actions

struct Config {
    home_road_radius : int = 2
    tax_coverage : int = 50
}

let settings = Config()

struct TaxCollectorData {
    poor_taxed : int16
    middle_taxed : int16
    reach_taxed : int16
}

[figure(type=tax_collector)]
struct TaxCollectorWalker : BuildingWalker {
    d : TaxCollectorData?

    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.tax_income
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.roads
            max_roam_length = 512
            permission = Permission.tax_collector

            animations {
                Anim walk { pack = Pack.spr_main; id = 41; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 42; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.tax_collector) }
            }

            sounds {
                Sound taxman_need_more_tax_collectors { file = "taxman_e01.wav"; text = "#taxman_need_more_tax_collectors" }
                Sound taxman_high_taxes { file = "taxman_e02.wav"; text = "#taxman_high_taxes" }
                Sound taxman_much_pooh_houses { file = "taxman_e03.wav"; text = "#taxman_much_pooh_houses" }
                Sound taxman_desease_can_start_at_any_moment { file = "taxman_g01.wav"; text = "#taxman_desease_can_start_at_any_moment" }
                Sound taxman_no_food_in_city { file = "taxman_g02.wav"; text = "#taxman_no_food_in_city" }
                Sound taxman_city_have_no_army { file = "taxman_g03.wav"; text = "#taxman_city_have_no_army" }
                Sound taxman_need_workers { file = "taxman_g04.wav"; text = "#taxman_need_workers" }
                Sound taxman_gods_are_angry { file = "taxman_g05.wav"; text = "#taxman_gods_are_angry" }
                Sound taxman_city_is_bad { file = "taxman_g06.wav"; text = "#taxman_city_is_bad" }
                Sound taxman_much_unemployments { file = "taxman_g07.wav"; text = "#taxman_much_unemployments" }
                Sound taxman_low_entertainment { file = "taxman_g08.wav"; text = "#taxman_low_entertainment" }
                Sound taxman_city_is_good { file = "taxman_g09.wav"; text = "#taxman_city_is_good" }
                Sound taxman_city_is_amazing { file = "taxman_g10.wav"; text = "#taxman_city_is_amazing" }
            }
        }
    }

    function home_road() : Tile {
        return f.home.closest_road(settings.home_road_radius)
    }

    function leave_office() {
        if (self.waits_inside()) {
            return
        }
        let road = self.home_road()
        if (road.valid) {
            self.cross_country_to(road, int(TaxCollectorAction.entering_exiting))
        } else {
            f.poof()
        }
    }

    function roam_streets() {
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        f.roam_length = int16(int(f.roam_length) + 1)
        if (int(f.roam_length) >= int(f.max_roam_length)) {
            let road = self.home_road()
            if (road.valid) {
                f.advance_action(int(TaxCollectorAction.returning))
                f.set_destination(road)
            } else {
                f.poof()
            }
        }
        f.roam_ticks(1)
        if (int(f.direction) == DIR_NONE) {
            f.direction = uint8((f.roam_random_counter + f.tile.random) & 6)
        }
    }

    function action() {
        let state = int(f.action_state)
        if (state == int(TaxCollectorAction.created)) {
            self.leave_office()
        } elif (state == int(TaxCollectorAction.entering_exiting)) {
            self.cross_door(int(TaxCollectorAction.roaming))
        } elif (state == int(TaxCollectorAction.roaming)) {
            self.roam_streets()
        } elif (state == int(TaxCollectorAction.returning)) {
            self.walk_to_door(int(TaxCollectorAction.entering_exiting))
        }
    }

    function count_taxed(house_type : BuildingType) {
        if (int(house_type) < int(BuildingType.house_ordinary_cottage)) {
            d.poor_taxed = int16(int(d.poor_taxed) + 1)
        } elif (int(house_type) < int(BuildingType.house_common_manor)) {
            d.middle_taxed = int16(int(d.middle_taxed) + 1)
        } else {
            d.reach_taxed = int16(int(d.reach_taxed) + 1)
        }
    }

    function provide_service() : int {
        var highest_tax = 0
        var houses = 0
        let office = f.home
        f.each_building_near($(var b : Building) {
            if (b.house_population > 0) {
                highest_tax = max(highest_tax, b.house_model().tax_multiplier.get())
                self.count_taxed(b.building_type)
                b.note_tax_collector(*office, settings.tax_coverage)
                houses++
            }
        })
        f.min_max_seen = uint8(highest_tax)
        return houses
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

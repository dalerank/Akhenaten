#include "city_health.h"
#include "city/city_plagues.h"
#include "city/city_religion.h"
#include "io/chunk_serializer.h"
#include "core/xvalue.h"
#include "city/city_temple_complexes.h"
#include "city/city_health_chunks.h"
#include "core/app_module.h"
#include "game/sim_schedule.h"

#include "core/profiler.h"
#include "core/calc.h"
#include "building/building_house.h"
#include "building/building_temple_complex.h"
#include "city/buildings.h"
#include "city/city.h"
#include "city/city_population.h"
#include "city/city_figures.h"
#include "game/game_config.h"
#include "game/game_events.h"
#include "city/coverage.h"
#include "city/city_message.h"
#include "core/random.h"
#include "scenario/scenario.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "city/city_floods.h"
#include "city/city_warnings.h"
#include "grid/building.h"
#include "grid/grid.h"
#include "grid/terrain.h"
#include "das/das_vm.h"

#include <algorithm>
#include <cmath>

city_health_rules_t DAS_CONFIG_TABLE(city_health_rules);

void city_health_t::change(int amount) {
    value = calc_bound(value + amount, 0, 100);
}

namespace {

    bool remake_disease() {
        return !!game_features::gameplay_change_remake_disease;
    }

    bool map_has_terrain(int terrain) {
        const int width = scenario().map.width;
        const int height = scenario().map.height;
        for (int y = 0; y < height; y++) {
            for (int x = 0; x < width; x++) {
                const int t = map_terrain_get(tile2i(x, y));
                if ((t & terrain) && !(t & TERRAIN_DIKE)) {
                    return true;
                }
            }
        }
        return false;
    }

    int nearest_terrain_distance(tile2i origin, int terrain, int max_distance) {
        static const int steps[4][2] = {{1, 0}, {0, 1}, {-1, 0}, {0, -1}};
        const int width = scenario().map.width;
        const int height = scenario().map.height;
        for (int ring = 0; ring <= max_distance && ring < GRID_LENGTH; ring++) {
            const int size = ring * 2 + 1;
            int x = origin.x() - ring;
            int y = origin.y() - ring;
            for (const auto& step : steps) {
                for (int i = 0; i < size; i++) {
                    if (x >= 0 && y >= 0 && x < width && y < height) {
                        const int t = map_terrain_get(tile2i(x, y));
                        if ((t & terrain) && !(t & TERRAIN_DIKE)) {
                            const int dx = origin.x() - x;
                            const int dy = origin.y() - y;
                            return (int)std::sqrt((double)(dx * dx + dy * dy));
                        }
                    }
                    x += step[0];
                    y += step[1];
                }
                x -= step[0];
                y -= step[1];
            }
        }
        return max_distance;
    }

    const city_health_malaria_climate* malaria_climate() {
        for (const auto& row : city_health_rules.malaria_climates) {
            if (row.climate == scenario().climate) {
                return &row;
            }
        }
        return nullptr;
    }

    bool can_catch_plague(building_house& house) {
        return house.base.state != BUILDING_STATE_UNUSED && house.house_population() != 0 && house.hsize();
    }

    xstring health_warning(int health, bool rising) {
        for (const auto& row : city_health_rules.warnings) {
            if (health < row.below) {
                return rising ? row.rising : row.falling;
            }
        }
        return {};
    }

} // namespace

void city_health_t::infect_house(building& main) {
    if (remake_disease()) {
        main.mark_plague(city_health_rules.plague_house_days);
        return;
    }

    auto* house = main.dcast_house();
    if (!house) {
        return;
    }

    auto& d = house->runtime_data();
    city_population().remove(d.population);
    d.population = 0;
    main.has_plague = true;
    d.sick_months = (uint8_t)city_health_rules.sick_months;
    d.disease_risk = 0;
    d.malaria_risk = 0;
    events::emit(event_city_disease{simtime().absolute_day(true)});
}

void city_health_t::lower_disease_risk(building& b, int amount) {
    auto* house = b.dcast_house();
    if (!house || b.state == BUILDING_STATE_UNUSED) {
        return;
    }
    auto& d = house->runtime_data();
    d.disease_risk = (uint16_t)std::max(0, d.disease_risk - amount);
}

void city_health_t::lower_malaria_risk(building& b, int amount) {
    auto* house = b.dcast_house();
    if (!house || b.state == BUILDING_STATE_UNUSED) {
        return;
    }
    auto& d = house->runtime_data();
    d.malaria_risk = (uint16_t)std::max(0, d.malaria_risk - amount);
}

void city_health_t::create_plague_carrier(const building& house) {
    das_vm().script_call("create_plagued_citizen", {bvariant((int32_t)house.id)});
}

bool city_health_t::start_plague(bool random_house) {
    building_house* chosen = nullptr;
    int best_risk = 0;
    buildings_house_do([&](building_house* house) {
        if (can_catch_plague(*house) && house->runtime_data().disease_risk > best_risk) {
            chosen = house;
            best_risk = house->runtime_data().disease_risk;
        }
    });

    if (random_house && !chosen) {
        int count = 0;
        buildings_house_do([&](building_house* house) {
            if (!can_catch_plague(*house)) {
                return;
            }
            count++;
            random_generate_next();
            if (((uint16_t)random_short() % count) == 0) {
                chosen = house;
            }
        });
    }

    if (!chosen) {
        return false;
    }

    infect_house(chosen->base);
    create_plague_carrier(chosen->base);
    plague_message_building = chosen->id();
    return true;
}

void city_health_t::measure_distances(building_house& house, tile2i from, bool map_has_marsh, bool map_has_water) {
    const int max_distance = std::max(scenario().map.width, scenario().map.height);
    auto& d = house.runtime_data();
    d.marsh_distance
      = (uint8_t)(map_has_marsh ? nearest_terrain_distance(from, TERRAIN_MARSHLAND, max_distance) : max_distance);
    d.water_distance
      = (uint8_t)(map_has_water ? nearest_terrain_distance(from, TERRAIN_WATER, max_distance) : max_distance);
}

void city_health_t::start_house_risks(building& b) {
    auto* house = b.dcast_house();
    if (!house || !b.id || remake_disease()) {
        return;
    }
    const tile2i map_corner(0, 0);
    measure_distances(*house, map_corner, true, true);
    update_house_risks(*house);
}

void city_health_t::restore_house_risks(building& b, building& saved) {
    auto* house = b.dcast_house();
    auto* saved_house = saved.dcast_house();
    if (!house || !saved_house || !b.id || remake_disease()) {
        return;
    }
    auto& d = house->runtime_data();
    const auto& kept = saved_house->runtime_data();
    d.disease_risk = kept.disease_risk;
    d.malaria_risk = kept.malaria_risk;
    d.marsh_distance = kept.marsh_distance;
    d.water_distance = kept.water_distance;
}

int city_health_t::malaria_growth(const building_house& house) const {
    if (remake_disease()) {
        return 0;
    }
    const auto& rules = city_health_rules;
    const auto& d = house.runtime_data();
    const city_health_malaria_climate* climate = malaria_climate();
    int water_distance = d.water_distance;
    int bonus = 0;
    int divisor = 1;
    if (climate) {
        if (!climate->measure_water) {
            water_distance = climate->water_distance;
        }
        bonus = climate->bonus;
        divisor = std::max(1, climate->divisor);
    }

    const int marsh_nearness = (rules.malaria_marsh_distance - d.marsh_distance) * rules.malaria_marsh_weight;
    return (house.model().malaria_risk - value + marsh_nearness - water_distance + bonus) / divisor;
}

int city_health_t::months_to_malaria(const building_house& house) const {
    const int left = city_health_rules.risk_max - house.runtime_data().malaria_risk;
    const int growth = malaria_growth(house);
    if (growth <= 0) {
        return -1;
    }
    return (left + growth - 1) / growth;
}

int city_health_t::malaria_radius() const {
    const auto& rules = city_health_rules;
    int radius = (100 - value) / std::max(1, rules.malaria_radius_health_step);
    const auto& months = rules.malaria_radius_bonus_months;
    if (std::find(months.begin(), months.end(), (e_month)simtime().month) != months.end()) {
        radius++;
    }
    return std::min(radius, rules.malaria_max_radius);
}

void city_health_t::update_house_risks(building_house& house) {
    const auto& rules = city_health_rules;
    random_generate_next();
    auto& d = house.runtime_data();
    const model_house& model = house.model();

    const int health_shortfall = rules.disease_health_level - value;
    const int disease = d.disease_risk + model.disease_risk + health_shortfall * rules.disease_health_weight;
    d.disease_risk = (uint16_t)std::clamp(disease, 0, rules.risk_max);
    d.malaria_risk = (uint16_t)std::clamp(d.malaria_risk + malaria_growth(house), 0, rules.risk_max);
}

void city_health_t::spread_malaria(building_house& house) {
    infect_house(house.base);
    malaria_message_building = house.id();

    const int radius = malaria_radius();
    if (radius <= 0) {
        return;
    }

    const tile2i source = house.tile();
    const int x_min = std::max(0, source.x() - radius);
    const int y_min = std::max(0, source.y() - radius);
    const int x_max = std::min(scenario().map.width - 1, source.x() + radius);
    const int y_max = std::min(scenario().map.height - 1, source.y() + radius);
    for (int y = y_min; y <= y_max; y++) {
        for (int x = x_min; x <= x_max; x++) {
            const int bid = map_building_at(tile2i(x, y));
            auto* other = bid ? building_get(bid)->dcast_house() : nullptr;
            if (!other || !can_catch_plague(*other)) {
                continue;
            }
            const int distance = std::max(std::abs(x - source.x()), std::abs(y - source.y()));
            other->runtime_data().plague_distance = (uint8_t)distance;
        }
    }
}

void city_health_t::decrease_plague_distance() {
    buildings_house_do([](building_house* house) {
        auto& d = house->runtime_data();
        if (!can_catch_plague(*house) || d.plague_distance == 0) {
            return;
        }
        if (--d.plague_distance == 0) {
            infect_house(house->base);
        }
    });
}

void city_health_t::post_disease_messages() {
    auto post = [](int32_t& bid, pcstr message) {
        if (!bid) {
            return;
        }
        const building* b = building_get(bid);
        events::emit(event_message{true, message, b->type, b->tile.grid_offset(), SOURCE_LOCATION});
        bid = 0;
    };
    post(plague_message_building, "message_a_plague");
    post(disease_message_building, "message_disease_strikes");
    post(malaria_message_building, "message_malaria");
}

void city_health_t::show_health_warning(int old_value) {
    const auto& rules = city_health_rules;
    const bool tens_changed = (value / 10) != (old_value / 10);
    const bool populated = city_population().current > rules.warning_min_population;
    xstring warning;
    if (value > old_value) {
        if (tens_changed && populated) {
            warning = health_warning(value, true);
        }
    } else if (value < old_value) {
        if ((tens_changed && populated) || value < rules.warning_always_below) {
            warning = health_warning(value, false);
        }
    }
    if (!warning.empty()) {
        events::emit(event_city_warning{warning});
    }
}

void city_health_t::start_disease(int total_people, bool force, int plague_people) {
    if (!force && value >= 40) {
        // Natural check blocked by good health — drop a leftover Bast force flag.
        city_gods().bast_curse_active = false;
        return;
    }

    int chance_value = random_byte() & 0x3f;
    const bool bast_forced = city_gods().bast_curse_active;
    if (bast_forced) {
        // Force the roll; clear flag only after an outbreak outcome below.
        chance_value = 0;
    }

    if (!force && (chance_value > 40 - value)) {
        return;
    }

    int sick_people = calc_adjust_with_percentage(total_people, 7 + (random_byte() & 3));
    if (plague_people > 0) {
        sick_people = plague_people;
    }

    if (sick_people <= 0) {
        if (bast_forced) {
            city_gods().bast_curse_active = false;
        }
        return;
    }

    int people_to_plague = sick_people - num_mortuary_workers;
    if (people_to_plague <= 0) {
        if (bast_forced) {
            city_gods().bast_curse_active = false;
        }
        change(10);
        message_manager().post_with_popup_delay(MESSAGE_CAT_HEALTH_PROBLEM, false, "message_malaria", 0, 0);
        return;
    }

    building *warn_building = nullptr;
    auto infect_house = [&](building_house *house) {
        auto main = house->main();
        if (main->base.has_plague) {
            return; // already counted / spawned this outbreak
        }
        warn_building = &main->base;
        people_to_plague -= house->house_population();
        city_health_t::infect_house(main->base);
        if (!!game_features::gameplay_change_plagued_citizen_remake) {
            city_health_t::create_plague_carrier(main->base);
        }
    };

    // kill people where has little common_health
    buildings_house_do([&] (building_house *house) {
        if (people_to_plague <= 0 || !house || !house->base.is_main() || house->house_population() <= 0) {
            return;
        }

        if (house->main()->base.common_health < 10) {
            infect_house(house);
        }
    });

    // kill people who don't have access to apothecary/physician
    buildings_house_do([&] (building_house *house) {
        if (people_to_plague <= 0 || !house->base.is_main() || house->house_population() <= 0) {
            return;
        }

        auto &housed = house->runtime_data();
        if (!(housed.apothecary || housed.physician)) {
            infect_house(house);
        }
    });

    // kill people in tents
    buildings_house_do([&] (building_house *house) {
        if (people_to_plague <= 0 || !house->base.is_main() || house->house_population() <= 0) {
            return;
        }

        if (house->house_level() <= HOUSE_STURDY_HUT) {
            infect_house(house);
        }
    });

    // kill anyone
    buildings_house_do([&] (building_house *house) {
        if (people_to_plague <= 0 || !house->base.is_main() || house->house_population() <= 0) {
            return;
        }

        infect_house(house);
    });

    // Nothing newly infected (all candidates already had plague) — no cooldown bump / spam.
    if (!warn_building) {
        if (bast_forced) {
            city_gods().bast_curse_active = false;
        }
        return;
    }

    if (bast_forced) {
        city_gods().bast_curse_active = false;
    }

    // OG city_health_start_plague_at_house: one carrier from the outbreak's house.
    if (!game_features::gameplay_change_plagued_citizen_remake.to_bool()) {
        create_plague_carrier(*warn_building);
    }

    change(10);
    events::emit(event_city_disease{simtime().absolute_day(true)});

    e_building_type btype = warn_building->type;
    int grid_offset = warn_building->tile.grid_offset();
    if (num_mortuary_workers > 0) {
        message_manager().post_with_popup_delay(MESSAGE_CAT_HEALTH_PROBLEM, force, "message_disease", btype,
          grid_offset);
    } else {
        message_manager().post_with_popup_delay(MESSAGE_CAT_HEALTH_PROBLEM, force, "message_disease_strikes", btype,
          grid_offset);
    }
}

void city_health_t::update_coverage() {
    OZZY_PROFILER_FUNCTION();
    // OG culture_update_health_coverage: share of people in houses still visited by each service.
    int population = 0;
    int with_apothecary = 0;
    int with_mortuary = 0;
    int with_physician = 0;
    int with_dentist = 0;
    buildings_house_do([&] (building_house *house) {
        const int people = house->house_population();
        if (people <= 0) {
            return;
        }
        population += people;
        auto &housed = house->runtime_data();
        if (housed.apothecary) {
            with_apothecary += people;
        }
        if (housed.mortuary) {
            with_mortuary += people;
        }
        if (housed.physician) {
            with_physician += people;
        }
        if (housed.dentist) {
            with_dentist += people;
        }
    });

    auto& coverage = city_coverage();
    coverage.apothecary = (uint8_t)calc_percentage(with_apothecary, population);
    coverage.mortuary = (uint8_t)calc_percentage(with_mortuary, population);
    coverage.physician = (uint8_t)calc_percentage(with_physician, population);
    coverage.dentist = (uint8_t)calc_percentage(with_dentist, population);
}

void city_health_t::update_month_remake() {
    if (city_population().current < 200 || scenario().is_scenario_id(1, 2)) {
        value = 50;
        target_value = 50;
        return;
    }

    // OG city_health_update: mortuary / physician / food types (apothecary does not count).
    const auto &rules = city_health_rules;

    int total_population = 0;
    int healthy_population = 0;
    buildings_house_do([&] (building_house* house) {
        const short hpop = house->house_population();
        if (hpop <= 0) {
            return;
        }

        total_population += hpop;
        auto &housed = house->runtime_data();
        int coverage_pts = 0;
        if (housed.mortuary) {
            coverage_pts = rules.mortuary_points;
        }
        if (housed.physician) {
            coverage_pts += rules.physician_points;
        }
        const int food = housed.num_foods;
        if (food) {
            coverage_pts += rules.food_points;
        }
        if (food > 1) {
            coverage_pts += rules.second_food_points;
        }
        if (food > 2) {
            coverage_pts += rules.third_food_points;
        }
        if (food && housed.physician) {
            coverage_pts += rules.physician_and_food_points;
        }
        healthy_population += (int)(coverage_pts * rules.coverage_factor * hpop);
    });

    target_value = calc_percentage(healthy_population, total_population);
    const int pop = city_population().current;
    for (const auto &entry : rules.population_bonus) {
        if (pop < entry.pop) {
            target_value += entry.bonus;
            break;
        }
    }

    // OG Isis altar on Bast complex: improve overall city health.
    if (city_temple_complexes().has_upgrade(BUILDING_TEMPLE_COMPLEX_BAST, etc_upgrade_altar)) {
        target_value += building_temple_complex_bast::current_params().isis_health_bonus;
    }

    const int step = rules.monthly_step;
    if (value < target_value) {
        value += step;
        if (value > target_value) {
            value = target_value;
        }

    } else if (value > target_value) {
        value -= step;
        if (value < target_value) {
            value = target_value;
        }
    }
    value = calc_bound(value, 0, 100);

    start_disease(total_population, false, 0);
}

void city_health_t::update_month_og() {
    const auto& rules = city_health_rules;
    const bool tutorial = scenario().is_scenario_id(1, 2);
    if (tutorial) {
        value = rules.tutorial_health;
        target_value = rules.tutorial_health;
    } else {
        const bool has_marsh = recompute_distances && map_has_terrain(TERRAIN_MARSHLAND);
        const bool has_water = recompute_distances && map_has_terrain(TERRAIN_WATER);
        int people = 0;
        int healthy = 0;
        buildings_house_do([&](building_house* house) {
            if (house->state() != BUILDING_STATE_VALID || !house->hsize() || house->house_population() == 0) {
                return;
            }

            people += house->house_population();
            if (recompute_distances) {
                measure_distances(*house, house->tile(), has_marsh, has_water);
            }
            update_house_risks(*house);
            auto& d = house->runtime_data();
            if (d.malaria_risk == rules.risk_max) {
                spread_malaria(*house);
            } else if (d.disease_risk == rules.risk_max) {
                infect_house(house->base);
                disease_message_building = house->id();
            }

            int coverage = 0;
            if (d.mortuary) {
                coverage = rules.mortuary_points;
            }
            if (d.physician) {
                coverage += rules.physician_points;
            }
            const int food = d.num_foods;
            if (food) {
                coverage += rules.food_points;
            }
            if (food > 1) {
                coverage += rules.second_food_points;
            }
            if (food > 2) {
                coverage += rules.third_food_points;
            }
            if (food && d.physician) {
                coverage += rules.physician_and_food_points;
            }
            const double scaled = (double)coverage * (double)rules.coverage_factor;
            healthy += (int)(scaled * (double)house->house_population());
        });
        recompute_distances = false;

        target_value = calc_percentage(healthy, people);
        const int pop = city_population().current;
        for (const auto& entry : rules.population_bonus) {
            if (pop < entry.pop) {
                target_value += entry.bonus;
                break;
            }
        }

        if (city_temple_complexes().has_upgrade(BUILDING_TEMPLE_COMPLEX_BAST, etc_upgrade_altar)) {
            target_value = calc_adjust_with_percentage(target_value, rules.bast_altar_percentage);
        }

        random_generate_next();
        if ((random_short() % 100) < rules.plague_chance - value) {
            start_plague(false);
        }

        const int old_value = value;
        if (value < target_value) {
            value = std::min(value + rules.monthly_step, target_value);
        } else if (value > target_value) {
            value = std::max(value - rules.monthly_step, target_value);
        }
        show_health_warning(old_value);
        value = calc_bound(value, 0, 100);
    }

    buildings_house_do([](building_house* house) {
        auto& d = house->runtime_data();
        if (
          house->state() != BUILDING_STATE_VALID || !house->hsize() || !house->base.has_plague || d.sick_months == 0) {
            return;
        }
        if (--d.sick_months == 0) {
            house->base.has_plague = false;
        }
    });

    if (!tutorial) {
        decrease_plague_distance();
        post_disease_messages();
    }
}

void city_health_t::update_month() {
    if (remake_disease()) {
        update_month_remake();
    } else {
        update_month_og();
    }
}

void city_health_t::note_flood_distances() {
    if (floods().state_is(FLOOD_STATE_FLOODING) || floods().state_is(FLOOD_STATE_CONTRACTING)) {
        recompute_distances = true;
    }
}

void city_health_t::reset_mortuary_workers() {
    num_mortuary_workers = 0;
}

void city_health_t::add_mortuary_workers(int amount) {
    num_mortuary_workers += amount;
}

city_health_t& city_health() {
    return xvalue<city_health_t>::ref();
}

void city_health_t::reset() {
    *this = {};
}

class health_sim_system : public sim_system {
public:
    const char* name() const override { return "health"; }
    void on_reset() override { city_health().reset(); }
    void on_load(e_load_phase phase) override {
        if (phase == LOAD_PHASE_MAP_TILES) {
            city_health().recompute_distances = true;
        }
    }
    void push_save_sections() override { g_chunk_io.push_chunk<city_health_chunk>(city_health_chunk::size, false); }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_health_coverage, SIM_PHASE_TICK,
          [](int) {
              city_health().update_coverage();
              city_health().note_flood_distances();
          },
          33});
        schedule.add({sim_step_plague_day, SIM_PHASE_DAY, [](int) { city_plagues().update_day(); }});
        schedule.add({sim_step_health_month, SIM_PHASE_MONTH_CITY, [](int) { city_health().update_month(); }});
    }
};

void ANK_REGISTER_APPLICATION_MODULE(register_health_system) {
    static health_sim_system system;
    g_simulation.register_system(&system);
}

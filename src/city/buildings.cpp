#include "buildings.h"
#include "city/city_buildings.h"
#include "building/building_storage.h"
#include "scenario/scenario.h"
#include "building/building_granary.h"
#include "city/city_health.h"
#include "game/simulation.h"
#include "core/app_module.h"
#include "game/sim_schedule.h"
#include "city/buildings_chunks.h"
#include "core/xvalue.h"
#include "io/chunk_serializer.h"

#include "building/building_house.h"
#include "building/building_shipyard.h"
#include "core/profiler.h"
#include "grid/water.h"
#include "grid/building.h"
#include "grid/terrain.h"
#include "grid/routing/routing.h"
#include "city/city.h"
#include "city/building_index.h"
#include "game/game_config.h"

#include <algorithm>
#include <set>

city_buildings_t::tracked_buildings_t g_tracked_buildings;

void city_buildings_t::track_building(building &b, bool active) {
    g_tracked_buildings[b.type].push_back(b.id);
    increase_count(b.type, active);
}

void city_buildings_t::check_buildings_twins() {
    std::set<int> occuped;
    for (auto &b : city_buildings()) {
        if (b.is_valid()) {
            auto result = occuped.insert(b.tile.grid_offset());
            if (!result.second) {
                verify_no_crash(false && "twin building, second will be removed");
                b.state = BUILDING_STATE_UNUSED;
            }
        }
    }
}

bool city_buildings_has_distribution_center() {
    return city_building_stats().distribution_center_placed;
}

void city_buildings_add_distribution_center(building* center) {
    city_building_stats().distribution_center_placed = 1;
    if (!city_building_stats().distribution_center.grid_offset()) {
        city_building_stats().distribution_center_building_id = center->id;
        city_building_stats().distribution_center.set(center->tile.grid_offset());
    }
}

void city_buildings_remove_distribution_center(building* center) {
    if (center->tile.grid_offset() == city_building_stats().distribution_center.grid_offset()) {
        city_building_stats().distribution_center.set(0);
        //        city_building_stats().distribution_center.grid_offset() = 0;
        //        city_building_stats().distribution_center.x = 0;
        //        city_building_stats().distribution_center.y = 0;
        city_building_stats().distribution_center_placed = 0;
    }
}

int city_buildings_get_trade_center() {
    return city_building_stats().trade_center_building_id;
}

void city_buildings_set_trade_center(int building_id) {
    city_building_stats().trade_center_building_id = building_id;
}

int city_buildings_triumphal_obelisk_available() {
    return city_building_stats().triumphal_obelisk_available > city_building_stats().triumphal_obelisk_placed;
}

void city_buildings_build_triumphal_obelisk() {
    city_building_stats().triumphal_obelisk_placed++;
}

void city_buildings_remove_triumphal_obelisk(void) {
    if (city_building_stats().triumphal_obelisk_placed > 0)
        city_building_stats().triumphal_obelisk_placed--;
}

void city_buildings_earn_triumphal_obelisk(void) {
    city_building_stats().triumphal_obelisk_available++;
}

tile2i city_buildings_main_native_meeting_center() {
    return city_building_stats().main_native_meeting;
}
void city_buildings_set_main_native_meeting_center(int x, int y) {
    city_building_stats().main_native_meeting.set(x, y);
}

int city_buildings_is_mission_post_operational(void) {
    return city_building_stats().mission_post_operational > 0;
}

void city_buildings_set_mission_post_operational(void) {
    city_building_stats().mission_post_operational = 1;
}

tile2i city_building_get_festival_square_position() {
    return city_building_stats().festival_square;
}

int city_buildings_unknown_value() {
    return city_building_stats().unknown_value;
}

void city_buildings_t::update_open_water_access() {
    OZZY_PROFILER_FUNCTION();
}

void city_buildings_t::update_counters() {
    OZZY_PROFILER_FUNCTION();

    std::fill(buildings.begin(), buildings.end(), record{ 0, 0 });
    std::fill(industry.begin(), industry.end(), record{ 0, 0 });

    city_building_stats().reset_tracked_buildings_counters();
    city_health().reset_mortuary_workers();

    buildings_valid_do([] (building &b) {
        b.dcast()->update_count();
    });

    for (auto &b : city_buildings()) {
        if (b.type != BUILDING_NONE && b.state == BUILDING_STATE_CREATED) {
            increase_count(b.type, false);
        }
    }
}

int city_buildings_t::count_industry_active(e_resource resource) {
    return industry[resource].active;
}

int city_buildings_t::count_industry_total(e_resource resource) {
    return industry[resource].total;
}

int city_buildings_t::count_active(std::initializer_list<e_building_type> types) {
    int count = 0;
    for (const auto &type : types) {
        count += buildings[type].active;
    }

    return count;
}

int city_buildings_t::count_total(std::initializer_list<e_building_type> types) {
    int count = 0;
    for (const auto &type : types) {
        count += buildings[type].total;
    }

    return count;
}

int city_buildings_t::count_active(e_building_type type) {
    return buildings[type].active;
}

int city_buildings_t::count_total(e_building_type type) {
    return buildings[type].total;
}

void city_buildings_t::increase_count(e_building_type type, bool active) {
    buildings[type].total++;
    buildings[type].active += (active ? 1 : 0);
}

void city_buildings_t::increase_active(e_building_type type) {
    buildings[type].active++;
}

void city_buildings_t::increase_industry_count(int resource, bool active) {
    industry[resource].total++;
    industry[resource].active += (active ? 1 : 0);
}

void city_buildings_t::on_post_load () {
    building_index().rebuild();
    buildings_valid_do([] (building &b) {
        b.dcast()->on_post_load();
    });

    check_buildings_twins();
}

const city_buildings_t::tracked_buildings_t &city_buildings_t::tracked_buildings() const {
    return g_tracked_buildings;
}

city_buildings_t& city_building_stats() {
    return xvalue<city_buildings_t>::ref();
}

void city_buildings_t::reset() {
    *this = city_buildings_t();
    shipyard_repair_queues().clear();
}

void city_buildings_t::update_tick(bool refresh_only) {
    has_high_fire_risk = false;
    festival_square = tile2i::invalid;
    festival_building_id = 0;
    palace_point = tile2i::invalid;
    palace_building_id = 0;
    mansion_building_id = 0;
    for (auto it = building_begin(), end = building_end(); it != end; ++it) {
        if (!it->is_valid()) {
            continue;
        }
        if (it->type == BUILDING_FESTIVAL_SQUARE && it->is_main()) {
            festival_square = it->tile;
            festival_building_id = it->id;
        }
        note_placed(*it);
        if (it->fire_risk > 70) {
            has_high_fire_risk = true;
        }
        it->dcast()->on_tick(refresh_only);
    }
}

void city_buildings_t::reset_tracked_buildings_counters() {
    for (auto &bids: g_tracked_buildings) {
        bids.clear();
    }
}

void city_buildings_t::update_day() {
    buildings_valid_do([](building &b) {
        b.dcast()->update_day();
    });
}

void city_buildings_t::update_year() {
    buildings_valid_do([] (building &b) {
        b.dcast()->update_year();
    });
}

void city_buildings_t::reload_objects() {
    buildings_valid_do([] (building &b) {
        b.dcast()->on_config_reload();
    });
}

static bool is_mansion_type(e_building_type type) {
    return type == BUILDING_PERSONAL_MANSION || type == BUILDING_FAMILY_MANSION || type == BUILDING_DYNASTY_MANSION;
}

void city_buildings_t::note_placed(building& b) {
    if (!b.is_main()) {
        return;
    }
    if (b.is_palace() && palace_building_id == 0) {
        palace_point = b.tile;
        palace_building_id = b.id;
    }
    if (is_mansion_type(b.type) && mansion_building_id == 0) {
        mansion_building_id = b.id;
    }
}

bool city_buildings_t::has_palace() const {
    const building* b = building_get(palace_building_id);
    return palace_building_id > 0 && b->is_valid() && b->is_palace();
}

bool city_buildings_t::has_mansion() const {
    const building* b = building_get(mansion_building_id);
    return mansion_building_id > 0 && b->is_valid() && is_mansion_type(b->type);
}

void city_buildings_t::update_month() {
    buildings_valid_do([] (building &b) {
        b.dcast()->update_month();
    });
}

void city_buildings_t::update_week() {
    map_terrain_remove_all(TERRAIN_FOUNTAIN_RANGE);
    buildings_valid_do([](building &b) {
        b.dcast()->update_week();
    });
}

void city_buildings_t::update_religion_supply_houses() {
    OZZY_PROFILER_FUNCTION();

    // Always clear; remake proximity access is opt-in (OG: houses get religion from priests only).
    for (auto &b : city_buildings()) {
        if (b.state != BUILDING_STATE_VALID) {
            continue;
        }
        if (auto house = b.dcast_house(); !!house) {
            house->runtime_data().shrine_access = false;
        }
    }

    if (!game_features::gameplay_change_shrine_house_access.to_bool()) {
        return;
    }

    svector<building *, 512> shrines;
    for (auto &b : city_buildings()) {
        if (b.state == BUILDING_STATE_VALID && b.is_shrine()) {
            shrines.push_back(&b);
        }
    }

    auto mark_shrine_access = [](building *shrine, int radius) {
        grid_area area = map_grid_get_area(shrine->tile, 1, radius);
        for (int yy = area.tmin_y, endy = area.tmax_y; yy <= endy; yy++) {
            for (int xx = area.tmin_x, endx = area.tmax_x; xx <= endx; xx++) {
                int building_id = map_building_at(tile2i(xx, yy));
                auto house = building_get(building_id)->dcast_house();
                if (house) {
                    house->runtime_data().shrine_access = true;
                }
            }
        }
    };

    for (auto &s : shrines) {
        mark_shrine_access(s, 3);
    }
}

bool city_buildings_t::determine_granary_get_foods(resource_list& foods, int road_network) {
    if (scenario().kingdom_supplies_grain) {
        return false;
    }

    foods.clear();
    buildings_valid_do(
      [&](building& b) {
          building_granary* granary = b.dcast_granary();
          verify_no_crash(granary);
          if (!granary->has_road_access()) {
              return;
          }

          if (!building_granary_touches_network(b, road_network)) {
              return;
          }

          const int pct_workers = granary->worker_percentage();
          if (pct_workers < 100 || granary->amount(RESOURCE_NONE) < 100) {
              return;
          }

          if (!granary->is_empty_all()) {
              return;
          }

          for (const auto& r : resource_list::foods) {
              if (granary->is_getting(r.type)) {
                  foods[r.type] = 1;
              }
          }
      },
      BUILDING_GRANARY);

    return foods.any();
}

class buildings_system : public sim_system {
public:
    const char* name() const override { return "buildings"; }
    void on_reset() override {
        city_building_stats().reset();
        city_building_stats().reset_tracked_buildings_counters();
        building_storage_clear_all();
        city_buildings().clear_all();
    }
    void push_save_sections() override {
        g_chunk_io.push_chunk<city_buildings_chunk>(city_buildings_chunk::size, false);
    }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_generate_figures, SIM_PHASE_TICK, [](int tick) {
                          if (tick != 31) {
                              return;
                          }
                          city_building_stats().generate_figures();
                      }});
        schedule.add(
          {sim_step_buildings_tick, SIM_PHASE_TICK_BEGIN, [](int) { city_building_stats().update_tick(false); }});
        schedule.add({sim_step_open_water_access, SIM_PHASE_TICK, [](int tick) {
                          if (tick != 19) {
                              return;
                          }
                          city_building_stats().update_open_water_access();
                      }});
        schedule.add({sim_step_water_supply, SIM_PHASE_TICK, [](int tick) {
                          if (tick != 27) {
                              return;
                          }
                          city_building_stats().update_water_supply();
                      }});
        schedule.add({sim_step_religion_supply, SIM_PHASE_TICK, [](int tick) {
                          if (tick != 28) {
                              return;
                          }
                          city_building_stats().update_religion_supply_houses();
                      }});
        schedule.add({sim_step_building_counters, SIM_PHASE_TICK, [](int tick) {
                          if (tick != 33) {
                              return;
                          }
                          city_building_stats().update_counters();
                      }});
        schedule.add({sim_step_buildings_day, SIM_PHASE_DAY, [](int) { city_building_stats().update_day(); }});
        schedule.add(
          {sim_step_buildings_month, SIM_PHASE_MONTH_CITY, [](int) { city_building_stats().update_month(); }});
        schedule.add({sim_step_buildings_year, SIM_PHASE_YEAR, [](int) { city_building_stats().update_year(); }});
    }
};

void ANK_REGISTER_APPLICATION_MODULE(register_buildings_system) {
    static buildings_system system;
    g_simulation.register_system(&system);
}

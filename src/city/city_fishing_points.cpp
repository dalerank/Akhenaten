#include "city_fishing_points.h"
#include "empire/empire.h"
#include "game/sim_schedule.h"

#include "scenario/scenario.h"
#include "das/das_vm.h"
#include "city/city.h"
#include "city/city_figures.h"
#include "grid/water.h"
#include "grid/figure.h"
#include "grid/terrain.h"

#include <algorithm>
#include <random>
#include "core/calc.h"
#include "core/app_module.h"
#include "core/console_command.h"
#include "core/random.h"
#include "core/xvalue.h"
#include "game/game_config.h"
#include "game/simulation.h"
#include "game/simulation_time.h"

city_fishing_points_t& city_fishing_points() {
    return xvalue<city_fishing_points_t>::ref();
}

declare_console_command_p(addfishpoints) {
    int count = args.next_int(0);

    city_fishing_points().update_month(count);
}

void city_fishing_points_t::create() {
    scenario().foreach_fishing_point([](tile2i tile) {
        // OG: create_flotsam spawns FIGURE_SEAGULLS; create_fishing_points spawns JUMPING_FISH.
        das_vm().script_call("spawn_seagulls", {bvariant(tile)});
        das_vm().script_call("spawn_fishing_point", {bvariant(tile)});
    });
}

tile2i city_fishing_points_t::random_fishing_point(tile2i pos, bool free_only) {
    const auto& fpoints = scenario().fishing_points;

    svector<tile2i, MAX_FISH_POINTS> apoints;
    std::copy_if(std::begin(fpoints), std::end(fpoints), std::back_inserter(apoints), [] (auto p) { return p.x() > 0; });

    if (apoints.empty()) {
        return tile2i::invalid;
    }

    const uint32_t seed = random_hash(simtime().absolute_tick(), pos.grid_offset(), RANDOM_SALT_FISHING_POINT);
    random_hash_shuffle_front(apoints, (int)apoints.size(), seed);
    for (auto p: apoints) {
        if (free_only) {
            grid_area area = map_grid_get_area(p, 1, 1);
            tile2i result = area.find_if([] (const tile2i &tt) {
                return map_has_figure_types_at(tt, make_array(FIGURE_FISHING_BOAT));
            });

            if (result.valid()) {
                continue;
            }
        }

        return p;
    }

    return tile2i::invalid;
}

tile2i city_fishing_points_t::closest_fishing_point(tile2i pos, bool free_only, tile2i exclude_tile) {
    const auto& fpoints = scenario().fishing_points;

    svector<tile2i, MAX_FISH_POINTS> apoints;
    std::copy_if(std::begin(fpoints), std::end(fpoints), std::back_inserter(apoints), [exclude_tile] (auto p) {
        return p.x() > 0 && p != exclude_tile;
    });

    if (apoints.empty()) {
        return tile2i::invalid;
    }

    int min_dist = 10000;
    tile2i result;
    for (auto p: apoints) {
        int dist = calc_maximum_distance(pos, p);

        if (free_only) {
            grid_area area = map_grid_get_area(pos, 1, 1);
            tile2i result = area.find_if([] (const tile2i &tt) {
                return map_has_figure_types_at(tt, make_array(FIGURE_FISHING_BOAT));
            });

            dist += result.valid() ? 100 : 0;
        }

        if (dist < min_dist) {
            min_dist = dist;
            result = p;
        }
    }

    return (min_dist < 10000) ? result : tile2i::invalid;
}

void city_fishing_points_t::reset() {
    tile_cache &river = river_tiles();
    int num_points = std::max<int>(1, (int)river.size() / 500);
    update_month(num_points);
}

void city_fishing_points_t::clear() {
    for (int i = 1; i < MAX_FIGURES; i++) {
        figure *f = figure_get(i);
        if (f->type == FIGURE_FISHING_POINT || f->type == FIGURE_SEAGULLS) {
            f->poof();
        }
    }
}

void city_fishing_points_t::update_month(int points_num) {
    clear();

    // Periodic monthly call (default arg) — keep existing positions and just
    // re-spawn the figure entities. Re-rolling teleported spots and broke trips.
    if (points_num < 0) {
        create();
        return;
    }

    int num_fishing_spots = 0;
    scenario().fishing_points.assign(MAX_FISH_POINTS, tile2i::invalid);

    if (points_num >= 0) {
        num_fishing_spots = std::min<uint8_t>(MAX_FISH_POINTS, points_num);
    }

    tile_cache &river = river_tiles();
    std::vector<int> deep_water;
    for (const auto &tile : river) {
        if (map_terrain_is(tile, TERRAIN_DEEPWATER) && !map_terrain_is(tile, TERRAIN_FLOODPLAIN)) {
            deep_water.push_back(tile);
        }
    }

    // OG takes the spots from the map and draws nothing here; a local engine seeded from the (unadvanced) LFSR
    // keeps this repeatable without touching the LFSR or crt streams.
    std::minstd_rand engine(random_data_struct()->iv1);

    if (!deep_water.empty()) {
        for (int i = 0; i < num_fishing_spots; i++) {
            const int index = (int)(engine() % deep_water.size());
            scenario().fishing_points[i] = tile2i(deep_water[index]);
        }
    }

    create();
}

class fishing_points_system : public sim_system {
public:
    const char* name() const override { return "fishing_points"; }
    void on_reset() override {}
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_flotsam, SIM_PHASE_DAY, [](int) { das_vm().script_call("flotsam_day"); }});
        schedule.add({sim_step_fishing_points, SIM_PHASE_MONTH_CITY, [](int) {
                          if (game_features::gameplay_change_fishing_points_monthly_respawn.to_bool()
                              && empire().can_produce_resource(RESOURCE_FISH)
                              && !scenario().events.blood_river_sweep_active()) {
                              city_fishing_points().update_month();
                          }
                      }});
    }
};

void ANK_REGISTER_APPLICATION_MODULE(register_fishing_points_system) {
    static fishing_points_system system;
    g_simulation.register_system(&system);
}

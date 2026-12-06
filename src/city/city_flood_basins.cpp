#include "city_flood_basins.h"

#include "building/building.h"
#include "building/building_dike.h"
#include "city/city_message.h"
#include "core/app_module.h"
#include "core/profiler.h"
#include "core/random.h"
#include "core/xvalue.h"
#include "game/game_config.h"
#include "game/simulation.h"
#include "grid/basin.h"
#include "grid/building.h"
#include "grid/canals.h"
#include "grid/grid.h"
#include "grid/irrigation_value.h"
#include "grid/terrain.h"
#include "grid/tiles.h"

#include <algorithm>

namespace {

    constexpr uint8_t CREST_RUN_UNSET = 0xFF;

    const vec2i ADJACENT_DIRS[4] = {vec2i(0, -1), vec2i(1, 0), vec2i(0, 1), vec2i(-1, 0)};

    bool is_basin_fillable(tile2i tile) {
        if (!map_grid_is_inside(tile, 1)) {
            return false;
        }
        if (!map_terrain_is(tile, TERRAIN_FLOODPLAIN)) {
            return false;
        }
        if (map_terrain_is(tile, TERRAIN_DIKE)) {
            return false;
        }
        return true;
    }

    template <typename F>
    void foreach_map_offset(F&& f) {
        int grid_offset = scenario_map_data()->start_offset;
        for (int y = 0; y < scenario_map_data()->height; y++, grid_offset += scenario_map_data()->border_size) {
            for (int x = 0; x < scenario_map_data()->width; x++, grid_offset++) {
                f(grid_offset);
            }
        }
    }

} // namespace

flood_basins_t& flood_basins() {
    return xvalue<flood_basins_t>::ref();
}

class flood_basins_sim_system : public sim_system {
public:
    const char* name() const override { return "flood_basins"; }
    void on_reset() override { flood_basins().reset(); }
};

void ANK_REGISTER_APPLICATION_MODULE(register_flood_basins_system) {
    static flood_basins_sim_system system;
    g_simulation.register_system(&system);
}

void flood_basins_t::reset() {
    *this = {};
}

int flood_basins_t::area(uint16_t basin_id) const {
    if (basin_id == 0) {
        return 0;
    }
    for (const auto& b : basins) {
        if (b.id == basin_id) {
            return b.area;
        }
    }
    return 0;
}

int flood_basins_t::farm_count(uint16_t basin_id) const {
    if (basin_id == 0 || !game_features::gameplay_enhanced_flood_basins.to_bool()) {
        return 0;
    }

    int count = 0;
    foreach_map_offset([&](int grid_offset) {
        if (map_basin_id_at(grid_offset) != basin_id) {
            return;
        }
        const int bid = map_building_at(grid_offset);
        if (!bid) {
            return;
        }
        building* b = building_get(bid);
        if (b && b->dcast_farm() && b->tile.grid_offset() == grid_offset) {
            count++;
        }
    });
    return count;
}

int flood_basins_t::fill_component(int seed_offset) {
    component.clear();
    tile2i seed(seed_offset);
    auto& ids = grids().get(e_grid_id::basin_id);
    if (!is_basin_fillable(seed) || ids.get(seed_offset) != 0) {
        return 0;
    }

    fill_queue.clear();
    fill_queue.push_back(seed_offset);
    ids.set(seed_offset, BASIN_ID_VISITED);
    component.push_back(seed_offset);

    size_t head = 0;
    while (head < fill_queue.size()) {
        const int offset = fill_queue[head++];
        tile2i tile(offset);
        for (const vec2i& dir : ADJACENT_DIRS) {
            tile2i next = tile.shifted(dir.x, dir.y);
            if (!is_basin_fillable(next)) {
                continue;
            }
            const int next_offset = next.grid_offset();
            if (ids.get(next_offset) != 0) {
                continue;
            }
            ids.set(next_offset, BASIN_ID_VISITED);
            fill_queue.push_back(next_offset);
            component.push_back(next_offset);
        }
    }

    return (int)component.size();
}

bool flood_basins_t::dikes_seal_component() {
    if (component.empty()) {
        return false;
    }

    if ((int)best_crest_run.size() != GRID_SIZE_TOTAL) {
        best_crest_run.assign(GRID_SIZE_TOTAL, CREST_RUN_UNSET);
        in_component.assign(GRID_SIZE_TOTAL, 0);
    }
    touched.clear();

    for (int offset : component) {
        in_component[(size_t)offset] = 1;
        touched.push_back(offset);
    }

    crest_queue.clear();
    crest_queue.push_back({component[0], 0});
    best_crest_run[(size_t)component[0]] = 0;

    size_t head = 0;
    bool sealed_by_dikes = false;
    while (head < crest_queue.size()) {
        const crest_step_t cur = crest_queue[head++];
        if (cur.dike_run > best_crest_run[(size_t)cur.offset]) {
            continue;
        }

        tile2i tile(cur.offset);
        const bool on_dike = map_terrain_is(tile, TERRAIN_DIKE);

        if (!on_dike && !in_component[(size_t)cur.offset]) {
            if (cur.dike_run > 0 && cur.dike_run <= flood_basin_rules.max_dike_crest_run) {
                sealed_by_dikes = true;
                break;
            }
            continue;
        }

        for (const vec2i& dir : ADJACENT_DIRS) {
            tile2i next = tile.shifted(dir.x, dir.y);
            if (!map_grid_is_inside(next, 1)) {
                continue;
            }
            const bool next_dike = map_terrain_is(next, TERRAIN_DIKE);
            if (!next_dike && !map_terrain_is(next, TERRAIN_FLOODPLAIN)) {
                continue;
            }
            const int next_offset = next.grid_offset();
            if (next_offset < 0 || next_offset >= GRID_SIZE_TOTAL) {
                continue;
            }

            uint8_t next_run = 0;
            if (next_dike) {
                next_run = (uint8_t)std::min(cur.dike_run + 1, 255);
                if (next_run > flood_basin_rules.max_dike_crest_run) {
                    continue;
                }
            } else if (on_dike) {
                next_run = cur.dike_run;
            }

            if (best_crest_run[(size_t)next_offset] <= next_run) {
                continue;
            }
            if (best_crest_run[(size_t)next_offset] == CREST_RUN_UNSET) {
                touched.push_back(next_offset);
            }
            best_crest_run[(size_t)next_offset] = next_run;
            crest_queue.push_back({next_offset, next_run});
        }
    }

    for (int offset : touched) {
        best_crest_run[(size_t)offset] = CREST_RUN_UNSET;
        in_component[(size_t)offset] = 0;
    }
    return sealed_by_dikes;
}

void flood_basins_t::rebuild() {
    OZZY_PROFILER_FUNCTION();
    basins.clear();
    auto& ids = grids().get(e_grid_id::basin_id);
    ids.clear();

    if (!game_features::gameplay_enhanced_flood_basins.to_bool()) {
        irrigation_value().update();
        return;
    }

    uint16_t next_id = 1;
    foreach_map_offset([&](int grid_offset) {
        if (!is_basin_fillable(tile2i(grid_offset))) {
            return;
        }
        if (ids.get(grid_offset) != 0) {
            return;
        }

        const int area = fill_component(grid_offset);
        if (area >= flood_basin_rules.min_area && area <= flood_basin_rules.max_area && next_id < BASIN_ID_VISITED
            && dikes_seal_component()) {
            for (int tile_offset : component) {
                ids.set(tile_offset, next_id);
            }
            basins.push_back({next_id, area});
            next_id++;
        }
    });

    foreach_map_offset([&](int grid_offset) {
        if (ids.get(grid_offset) == BASIN_ID_VISITED) {
            ids.set(grid_offset, 0);
        }
    });

    map_irrigation_restamp_from_wet_canals();
    irrigation_value().update();
}

int flood_basins_t::breach_perimeter(int max_tiles, int* first_breach_offset) {
    if (first_breach_offset) {
        *first_breach_offset = -1;
    }
    if (max_tiles <= 0 || !game_features::gameplay_enhanced_flood_basins.to_bool()) {
        return 0;
    }
    if (basins.empty()) {
        return 0;
    }

    std::vector<int> candidates;
    foreach_map_offset([&](int grid_offset) {
        if (!map_terrain_is(grid_offset, TERRAIN_DIKE)) {
            return;
        }
        if (map_basin_adjacent_id(tile2i(grid_offset)) == 0) {
            return;
        }
        candidates.push_back(grid_offset);
    });

    if (candidates.empty()) {
        return 0;
    }

    for (int i = (int)candidates.size() - 1; i > 0; i--) {
        const int j = anti_scum_random_15bit() % (i + 1);
        std::swap(candidates[(size_t)i], candidates[(size_t)j]);
    }

    const int remove_count = std::min(max_tiles, (int)candidates.size());
    int min_x = 9999, min_y = 9999, max_x = -1, max_y = -1;
    for (int i = 0; i < remove_count; i++) {
        const int offset = candidates[(size_t)i];
        if (i == 0 && first_breach_offset) {
            *first_breach_offset = offset;
        }
        map_terrain_remove(offset, TERRAIN_DIKE);
        map_refresh_river_image_at(offset, true);
        tile2i t(offset);
        min_x = std::min(min_x, t.x());
        min_y = std::min(min_y, t.y());
        max_x = std::max(max_x, t.x());
        max_y = std::max(max_y, t.y());
    }

    const int span = std::max(max_x - min_x, max_y - min_y) + 3;
    building_dike::update_area_dikes(tile2i(min_x, min_y).shifted(-1, -1), span);
    rebuild();
    return remove_count;
}

void flood_basins_t::breach_by_destructive_flood() {
    if (!game_features::gameplay_enhanced_flood_basins.to_bool()) {
        return;
    }
    const int min_tiles = flood_basin_rules.breach_min_tiles;
    const int max_tiles = min_tiles + (anti_scum_random_15bit() % (flood_basin_rules.breach_max_tiles - min_tiles + 1));
    int first_offset = -1;
    if (breach_perimeter(max_tiles, &first_offset) > 0) {
        messages::popup("message_dike_breach", 0, first_offset >= 0 ? first_offset : 0);
    }
}

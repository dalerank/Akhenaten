#include "scenario/scenario.h"

#include "core/calc.h"
#include "grid/grid.h"
#include "js/js_game.h"

const map_data_t* scenario_map_data() {
    return &scenario().map;
}

void scenario_data_t::init_entry_exit() {
    if (map.entry_point.x() == -1 || map.entry_point.y() == -1) {
        map.entry_point.x(map.width - 1);
        map.entry_point.y(map.height / 2);
    }

    if (map.exit_point.x() == -1 || map.exit_point.y() == -1) {
        map.exit_point = map.entry_point;
    }
}

void scenario_data_t::foreach_prey_point(std::function<void(tile2i)> callback) const {
    for (const herd_point_t& hp : herd_points_prey) {
        if (hp.valid()) {
            callback(hp.tile);
        }
    }
}

void scenario_data_t::foreach_fishing_point(void (*callback)(tile2i)) const {
    for (const tile2i& fish_tile : fishing_points) {
        if (fish_tile.valid()) {
            callback(fish_tile);
        }
    }
}

ANK_BOUND(__scenario_flotsam_enabled, scenario().env.flotsam_enabled)
ANK_BOUND(__scenario_has_animals, scenario().env.has_animals)
ANK_BOUND(__scenario_hide_nilometer, scenario().env.hide_nilometer)
ANK_BOUND(__scenario_alt_predator_type, scenario().alt_predator_type)

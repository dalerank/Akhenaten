#include "editor.h"

#include "grid/routing/routing_terrain.h"
#include "scenario/scenario.h"

// TODO !!!!!!

void scenario_editor_t::set_entry_point(int x, int y) {
    scenario().map.entry_point = tile2i{x, y};
    scenario().is_saved = 0;
}

void scenario_editor_t::set_exit_point(int x, int y) {
    scenario().map.exit_point = tile2i{x, y};
    scenario().is_saved = 0;
}

static void update_river() {
    map_routing_update_water();
}

void scenario_editor_t::set_river_entry_point(int x, int y) {
    scenario().map.river_entry_point = tile2i{x, y};
    scenario().is_saved = 0;
    update_river();
}

void scenario_editor_t::set_river_exit_point(int x, int y) {
    scenario().map.river_exit_point = tile2i{x, y};
    scenario().is_saved = 0;
    update_river();
}

void scenario_editor_t::clear_predator_herd_points() {
    scenario().herd_points_predator.assign(MAX_PREDATOR_HERD_POINTS, herd_point_t{});
    scenario().is_saved = 0;
}

tile2i scenario_editor_t::predator_herd_point(int id) const {
    if (id < 0 || (size_t)id >= scenario().herd_points_predator.size()) {
        return tile2i::invalid;
    }
    return scenario().herd_points_predator[id].tile;
}

void scenario_editor_t::set_predator_herd_point(int id, int x, int y) {
    if (id < 0 || id >= MAX_PREDATOR_HERD_POINTS) {
        return;
    }
    if (scenario().herd_points_predator.size() < MAX_PREDATOR_HERD_POINTS) {
        scenario().herd_points_predator.resize(MAX_PREDATOR_HERD_POINTS);
    }
    scenario().herd_points_predator[id].tile = tile2i{x, y};
    scenario().is_saved = 0;
}

void scenario_editor_t::clear_fishing_points() {
    scenario().fishing_points.assign(MAX_FISH_POINTS, tile2i::invalid);
    scenario().is_saved = 0;
}

tile2i scenario_editor_t::fishing_point(int id) const {
    if (id < 0 || (size_t)id >= scenario().fishing_points.size()) {
        return tile2i::invalid;
    }
    return scenario().fishing_points[id];
}

void scenario_editor_t::set_fishing_point(int id, int x, int y) {
    if (id < 0 || id >= MAX_FISH_POINTS) {
        return;
    }
    if (scenario().fishing_points.size() < MAX_FISH_POINTS) {
        scenario().fishing_points.resize(MAX_FISH_POINTS, tile2i::invalid);
    }
    scenario().fishing_points[id] = tile2i{x, y};
    scenario().is_saved = 0;
}

int scenario_editor_t::count_invasion_points() const {
    int points = 0;
    for (const tile2i& t : scenario().invasion_points_land) {
        if (t.valid())
            points++;
    }
    for (const tile2i& t : scenario().invasion_points_sea) {
        if (t.valid())
            points++;
    }
    return points;
}

void scenario_editor_t::clear_invasion_points() {
    scenario().invasion_points_land.assign(MAX_INVASION_POINTS_LAND, tile2i::invalid);
    scenario().invasion_points_sea.assign(MAX_INVASION_POINTS_SEA, tile2i::invalid);
    scenario().is_saved = 0;
}

tile2i scenario_editor_t::land_invasion_point(int id) const {
    if (id < 0 || (size_t)id >= scenario().invasion_points_land.size()) {
        return tile2i::invalid;
    }
    return scenario().invasion_points_land[id];
}

void scenario_editor_t::set_land_invasion_point(int id, int x, int y) {
    if (id < 0 || id >= MAX_INVASION_POINTS_LAND) {
        return;
    }
    if (scenario().invasion_points_land.size() < MAX_INVASION_POINTS_LAND) {
        scenario().invasion_points_land.resize(MAX_INVASION_POINTS_LAND, tile2i::invalid);
    }
    scenario().invasion_points_land[id] = tile2i{x, y};
    scenario().is_saved = 0;
}

tile2i scenario_editor_t::sea_invasion_point(int id) const {
    if (id < 0 || (size_t)id >= scenario().invasion_points_sea.size()) {
        return tile2i::invalid;
    }
    return scenario().invasion_points_sea[id];
}

tile2i scenario_editor_t::prey_herd_point(int id) const {
    if (id < 0 || (size_t)id >= scenario().herd_points_prey.size()) {
        return tile2i::invalid;
    }
    return scenario().herd_points_prey[id].tile;
}

tile2i scenario_editor_t::disembark_point(int id) const {
    if (id < 0 || (size_t)id >= scenario().disembark_points.size()) {
        return tile2i::invalid;
    }
    return scenario().disembark_points[id];
}

tile2i scenario_editor_t::earthquake_point() const {
    return scenario().earthquake_point;
}

void scenario_editor_t::set_earthquake_point(int x, int y) {
    scenario().earthquake_point = tile2i{x, y};
    scenario().is_saved = 0;
}

void scenario_editor_t::updated_terrain() {
    scenario().is_saved = 0;
}

#include "js_game.h"

#include "building/building.h"
#include "building/construction/build_planner.h"
#include "building/construction/routed.h"
#include "core/calc.h"
#include "core/profiler.h"
#include "graphics/painter.h"
#include "graphics/image.h"
#include "graphics/view/view.h"
#include "grid/building.h"
#include "grid/building_tiles.h"
#include "grid/figure.h"
#include "grid/image.h"
#include "grid/orientation.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "mujs/mujs.h"

static painter planner_painter() {
    return city_planner().draw_ctx ? *city_planner().draw_ctx : make_painter();
}

ANK_GLOBAL_OBJECT(city_planner(), __city_planner, build_type, in_progress, draw_as_constructing,
  construction_update_items, should_update_land_routing, finalize_check_result, need_flag_result, preview_allow_result,
  absolute_orientation, relative_orientation, building_variant, custom_building_variant, start, end, total_cost,
  global_rotation, road_orientation, pivot);

void __city_planner_reset() {
    city_planner().reset();
}
ANK_FUNCTION(__city_planner_reset)

void __city_planner_update(int x, int y) {
    city_planner().update(tile2i(x, y));
}
ANK_FUNCTION_2(__city_planner_update);

int __city_planner_can_be_placed() {
    return city_planner().can_be_placed();
}
ANK_FUNCTION(__city_planner_can_be_placed);

void __city_planner_construction_start(int x, int y) {
    city_planner().construction_start(tile2i(x, y));
}
ANK_FUNCTION_2(__city_planner_construction_start);

void __city_planner_construction_update(int x, int y) {
    city_planner().construction_update(tile2i(x, y));
}
ANK_FUNCTION_2(__city_planner_construction_update);

void __city_planner_construction_finalize() {
    city_planner().construction_finalize();
}
ANK_FUNCTION(__city_planner_construction_finalize);

void __city_planner_construction_cancel() {
    city_planner().construction_cancel();
}
ANK_FUNCTION(__city_planner_construction_cancel);

void __city_planner_update_orientations() {
    city_planner().update_orientations();
}
ANK_FUNCTION(__city_planner_update_orientations);

void __city_planner_next_building_variant() {
    city_planner().next_building_variant();
}
ANK_FUNCTION(__city_planner_next_building_variant);

bool __city_planner_auto_cycle_next_type() {
    return city_planner().auto_cycle_next_type();
}
ANK_FUNCTION(__city_planner_auto_cycle_next_type);

int __city_planner_last_created_building_id() {
    return city_planner().last_created_building_id();
}
ANK_FUNCTION(__city_planner_last_created_building_id);

void __city_planner_validate_last_created() {
    city_planner().validate_last_created();
}
ANK_FUNCTION(__city_planner_validate_last_created);

void __city_planner_draw_from_below(vec2i pixel, int image_id) {
    painter ctx = planner_painter();
    ghost_draw::draw_from_below(ctx, image_id, pixel, COLOR_MASK_GREEN);
}
ANK_FUNCTION_2(__city_planner_draw_from_below);

int __map_venue_build_orientation(tile2i tile, int mode) {
    int view_orientation = 0;
    if (!map_venue_ghost_orientation(tile, (e_venue_mode_orientation)mode, &view_orientation)) {
        return -1;
    }
    return view_orientation;
}
ANK_FUNCTION_2(__map_venue_build_orientation);

void __city_planner_draw_flat_tile(vec2i pixel, color color_mask) {
    painter ctx = planner_painter();
    ghost_draw::draw_ground_tile(ctx, pixel, color_mask);
}
ANK_FUNCTION_2(__city_planner_draw_flat_tile);

int __city_planner_tile_grid_offset(int orientation, int index) {
    return build_planner::tile_grid_offset(orientation, index);
}
ANK_FUNCTION_2(__city_planner_tile_grid_offset);

tile2i __map_tile_shift_offset(tile2i tile, int offset) {
    return tile.shifted(offset);
}
ANK_FUNCTION_2(__map_tile_shift_offset);

bool __map_has_figure_at(tile2i tile) {
    return map_has_figure_at(tile);
}
ANK_FUNCTION_1(__map_has_figure_at);

vec2i __lookup_tile_to_pixel(tile2i t) {
    return camera().lookup_tile_to_pixel(t);
}
ANK_FUNCTION_1(__lookup_tile_to_pixel);

int __map_citizen_grid(tile2i tile) {
    return tile.valid() ? grids().get(e_grid_id::routing_land_citizen).get(tile.grid_offset()) : -1;
}
ANK_FUNCTION_1(__map_citizen_grid);

int __calc_general_direction(tile2i from, tile2i to) {
    return calc_general_direction(from, to);
}
ANK_FUNCTION_2(__calc_general_direction);

bool __map_routing_calculate_distances_for_building(int mode, tile2i tile) {
    return routing().calculate_distances_for_building((e_routed_mode)mode, tile);
}
ANK_FUNCTION_2(__map_routing_calculate_distances_for_building);

int __place_routed_building(tile2i start, tile2i end, int mode) {
    const routed_building_result result = place_routed_building(start, end, (e_routed_mode)mode);
    return result.ok ? result.items : 0;
}
ANK_FUNCTION_3(__place_routed_building);

int __map_image_at(tile2i tile) {
    return map_image_at(tile);
}
ANK_FUNCTION_1(__map_image_at);

void __map_image_set(tile2i tile, int image_id) {
    map_image_set(tile, image_id);
}
ANK_FUNCTION_2(__map_image_set);


#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_bridge.h"
#include "building/building_dike.h"
#include "building/building_road.h"
#include "building/construction/build_planner.h"
#include "building/construction/routed.h"
#include "building/planner_preview.h"
#include "city/city_animals.h"
#include "city/city_finance.h"
#include "city/city_flood_basins.h"
#include "city/city_fog_of_war.h"
#include "core/calc.h"
#include "core/image_groups.h"
#include "core/image_ids.h"
#include "das/das_types.h"
#include "game/undo.h"
#include "graphics/image.h"
#include "graphics/view/view.h"
#include "grid/canals.h"
#include "grid/gardens.h"
#include "grid/image.h"
#include "grid/property.h"
#include "grid/road_canal.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "grid/tiles.h"

MAKE_TYPE_FACTORY(building_static_params, building_static_params);
MAKE_TYPE_FACTORY(PlannerPreview, das_planner_preview);
DAS_BASE_BIND_ENUM_FACTORY(e_bridge_part, "BridgePart")
DAS_BASE_BIND_ENUM_CAST(e_bridge_part, "BridgePart")
DAS_BASE_BIND_ENUM_FACTORY(e_pack, "Pack")
DAS_BASE_BIND_ENUM_CAST(e_pack, "Pack")
DAS_BASE_BIND_ENUM_FACTORY(e_routed_mode, "RoutedMode")
DAS_BASE_BIND_ENUM_CAST(e_routed_mode, "RoutedMode")

namespace {

    struct das_road_bindings {
        static tile2i copy(tile2i tile) { return tile2i(tile.x(), tile.y()); }

        static tile2i preview_drag_start(const das_planner_preview& p) { return copy(p.start); }
        static bool preview_in_progress(const das_planner_preview& p) { return p.planner.in_progress; }
        static int32_t preview_total_cost(const das_planner_preview& p) { return p.planner.total_cost; }
        static void preview_update_land_routing(das_planner_preview& p) { p.planner.should_update_land_routing = true; }
        static int32_t preview_path_length(const das_planner_preview& p) {
            return (int32_t)p.planner.preview_path.size();
        }
        static tile2i preview_path_tile(const das_planner_preview& p, int32_t index) {
            const auto& path = p.planner.preview_path;
            return index >= 0 && index < (int32_t)path.size() ? copy(path[index]) : tile2i::invalid;
        }
        static void preview_path_add(das_planner_preview& p, const tile2i& tile) {
            p.planner.preview_path.push_back(copy(tile));
        }
        static void preview_path_clear(das_planner_preview& p) { p.planner.preview_path.clear(); }

        static int32_t add_bridge_style(building_static_params& p, e_pack pack, int32_t id) {
            auto& styles = static_cast<building_low_bridge::static_params&>(p).styles;
            if (styles.full()) {
                return -1;
            }
            styles.push_back({image_desc{(int16_t)pack, (int16_t)id, 0}});
            return (int32_t)styles.size() - 1;
        }

        static void bridge_part(building_static_params& p, int32_t style, e_bridge_part part, int32_t image,
          das::int2 pos) {
            auto& styles = static_cast<building_low_bridge::static_params&>(p).styles;
            if (style >= 0 && style < (int32_t)styles.size() && !styles[style].parts.full()) {
                styles[style].parts.push_back({part, (uint8_t)image, {pos.x, pos.y}});
            }
        }

        static bool tile_has_terrain(const tile2i& tile, int32_t mask) { return map_terrain_is(tile, mask); }
        static void tile_add_terrain(const tile2i& tile, int32_t mask) { map_terrain_add(tile, mask); }
        static bool tile_adjacent_x(const tile2i& tile, int32_t mask) {
            return map_terrain_has_adjacent_x_with_type(tile.grid_offset(), mask);
        }
        static bool tile_adjacent_y(const tile2i& tile, int32_t mask) {
            return map_terrain_has_adjacent_y_with_type(tile.grid_offset(), mask);
        }
        static bool tile_adjacent(const tile2i& tile, int32_t mask) {
            return map_terrain_has_adjecent_with_type(tile.grid_offset(), mask);
        }
        static int32_t tile_count_adjacent(const tile2i& tile, int32_t mask) {
            return map_terrain_count_directly_adjacent_with_type(tile.grid_offset(), mask);
        }
        static bool tile_is_plaza_or_earthquake(const tile2i& tile) {
            return map_property_is_plaza_or_earthquake(tile);
        }
        static das::int2 tile_pixel(const tile2i& tile) {
            const vec2i pixel = camera().lookup_tile_to_pixel(tile);
            return das::int2(pixel.x, pixel.y);
        }
        static int32_t tile_direction_to(const tile2i& tile, const tile2i& target) {
            return calc_general_direction(tile, target);
        }

        static int32_t tile_routing_distance(const tile2i& tile) { return routing().distance(tile); }
        static bool tile_can_start_canal(const tile2i& tile) {
            return routing().can_place_initial_road_or_canal(tile.grid_offset(), 1);
        }
        static bool tile_can_place_road_under_canal(const tile2i& tile) { return map_can_place_road_under_canal(tile); }
        static bool tile_can_place_canal_on_road(const tile2i& tile) { return map_can_place_canal_on_road(tile); }
        static int32_t tile_canal_with_road_image(const tile2i& tile) {
            return map_canal_first_image() + map_get_canal_with_road_image(tile.grid_offset());
        }
        static int32_t tile_canal_image(const tile2i& tile) {
            const terrain_image img = map_image_context_get_canal(tile.grid_offset());
            return get_canal_image(tile.grid_offset(), map_terrain_is(tile, TERRAIN_ROAD), 0, img);
        }
        static int32_t dirt_road_image() { return image_id_from_group(GROUP_TERRAIN_DIRT_ROAD); }

        static bool find_build_route(e_routed_mode mode, const tile2i& start) {
            return routing().calculate_distances_for_building(mode, start);
        }
        static int32_t place_routed(e_routed_mode mode, const tile2i& start, const tile2i& end) {
            const routed_building_result result = place_routed_building(start, end, mode);
            return result.ok ? result.items : 0;
        }
        static bool place_routed_items(e_routed_mode mode, const tile2i& start, const tile2i& end, int32_t& items) {
            const routed_building_result result = place_routed_building(start, end, mode);
            items = result.items;
            return result.ok;
        }
        static void update_land_routing() { routing().update_land(); }
        static bool tile_can_place_dike(const tile2i& tile) { return building_dike::can_place_on_tile(tile); }
        static void rebuild_flood_basins() { flood_basins().rebuild(); }
        static void tile_fill_canal(const tile2i& tile) { map_canal_fill_from_offset(tile); }
        static void tile_add_irrigation_range(const tile2i& tile, int32_t size, int32_t radius) {
            map_add_irrigation_range(tile, size, radius);
        }
        static void update_canal_images() { map_canal_update_all_tiles(0); }
        static void update_canal_images_in_area(const tile2i& tmin, const tile2i& tmax) {
            map_tiles_update_region_canals(tmin, tmax);
        }

        static bool tile_can_place_garden(const tile2i& tile) {
            return map_garden_fits(tile) && city_fog_of_war().is_explored(tile);
        }
        static bool tile_is_paved_road(const tile2i& tile) { return building_road::is_paved(tile); }
        static void tile_mark_plaza(const tile2i& tile) {
            map_image_set(tile, 0);
            map_property_mark_plaza_or_earthquake(tile.grid_offset());
            map_property_set_multi_tile_size(tile.grid_offset(), 1);
            map_property_mark_draw_tile(tile.grid_offset());
        }
        static void update_plaza_images() { map_tiles_update_all_plazas(); }
        static bool herd_point_in_area(const tile2i& tmin, const tile2i& tmax) {
            return city_animals().herd_point_in_area(tmin, tmax);
        }
        static void update_garden_images() { map_tiles_gardens_update_all(); }

        static void restore_map(bool properties) { game_undo_restore_map(properties ? 1 : 0); }
        static void clear_construction_marks() { map_property_clear_constructing_and_deleted(); }
        static bool is_out_of_money() { return city_finance().is_out_of_money(); }
    };

} // namespace

void das_bind_roads(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_road_bindings;
    const auto read = SideEffects::accessExternal;
    const auto write = SideEffects::modifyExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    addExtern<DAS_BIND_FUN(B::preview_drag_start), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, ".`drag_start", read,
      "B::preview_drag_start")
      ->args({"p"});
    addExtern<DAS_BIND_FUN(B::preview_in_progress)>(module, lib, ".`in_progress", read, "B::preview_in_progress")
      ->args({"p"});
    addExtern<DAS_BIND_FUN(B::preview_total_cost)>(module, lib, ".`total_cost", read, "B::preview_total_cost")
      ->args({"p"});
    addExtern<DAS_BIND_FUN(B::preview_update_land_routing)>(module, lib, "update_land_routing", change,
      "B::preview_update_land_routing")
      ->args({"p"});
    addExtern<DAS_BIND_FUN(B::preview_path_length)>(module, lib, ".`path_length", read, "B::preview_path_length")
      ->args({"p"});
    addExtern<DAS_BIND_FUN(B::preview_path_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "path_tile", read,
      "B::preview_path_tile")
      ->args({"p", "index"});
    addExtern<DAS_BIND_FUN(B::preview_path_add)>(module, lib, "add_path_tile", change, "B::preview_path_add")
      ->args({"p", "tile"});
    addExtern<DAS_BIND_FUN(B::preview_path_clear)>(module, lib, "clear_path", change, "B::preview_path_clear")
      ->args({"p"});

    addExtern<DAS_BIND_FUN(B::tile_has_terrain)>(module, lib, "has_terrain", read, "B::tile_has_terrain")
      ->args({"tile", "mask"});
    addExtern<DAS_BIND_FUN(B::tile_add_terrain)>(module, lib, "add_terrain", write, "B::tile_add_terrain")
      ->args({"tile", "mask"});
    addExtern<DAS_BIND_FUN(B::tile_adjacent_x)>(module, lib, "has_adjacent_x", read, "B::tile_adjacent_x")
      ->args({"tile", "mask"});
    addExtern<DAS_BIND_FUN(B::tile_adjacent_y)>(module, lib, "has_adjacent_y", read, "B::tile_adjacent_y")
      ->args({"tile", "mask"});
    addExtern<DAS_BIND_FUN(B::tile_adjacent)>(module, lib, "has_adjacent", read, "B::tile_adjacent")
      ->args({"tile", "mask"});
    addExtern<DAS_BIND_FUN(B::tile_count_adjacent)>(module, lib, "count_adjacent", read, "B::tile_count_adjacent")
      ->args({"tile", "mask"});
    addExtern<DAS_BIND_FUN(B::tile_is_plaza_or_earthquake)>(module, lib, "is_plaza_or_earthquake", read,
      "B::tile_is_plaza_or_earthquake")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_pixel)>(module, lib, "pixel", read, "B::tile_pixel")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_direction_to)>(module, lib, "direction_to", SideEffects::none,
      "B::tile_direction_to")
      ->args({"tile", "target"});

    addExtern<DAS_BIND_FUN(B::tile_routing_distance)>(module, lib, "routing_distance", read, "B::tile_routing_distance")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_can_start_canal)>(module, lib, "can_start_canal", read, "B::tile_can_start_canal")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_can_place_road_under_canal)>(module, lib, "can_place_road_under_canal", read,
      "B::tile_can_place_road_under_canal")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_can_place_canal_on_road)>(module, lib, "can_place_canal_on_road", read,
      "B::tile_can_place_canal_on_road")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_canal_with_road_image)>(module, lib, "canal_with_road_image", read,
      "B::tile_canal_with_road_image")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_canal_image)>(module, lib, "canal_image", read, "B::tile_canal_image")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::dirt_road_image)>(module, lib, "dirt_road_image", read, "B::dirt_road_image");

    addExtern<DAS_BIND_FUN(B::add_bridge_style)>(module, lib, "add_bridge_style", SideEffects::modifyArgument,
      "B::add_bridge_style")
      ->args({"p", "pack", "id"});
    addExtern<DAS_BIND_FUN(B::bridge_part)>(module, lib, "bridge_part", SideEffects::modifyArgument, "B::bridge_part")
      ->args({"p", "style", "part", "image", "pos"});
    addExtern<DAS_BIND_FUN(B::find_build_route)>(module, lib, "find_build_route", write, "B::find_build_route")
      ->args({"mode", "start"});
    addExtern<DAS_BIND_FUN(B::place_routed)>(module, lib, "place_routed", write, "B::place_routed")
      ->args({"mode", "start", "end"});
    addExtern<DAS_BIND_FUN(B::place_routed_items)>(module, lib, "place_routed", change, "B::place_routed_items")
      ->args({"mode", "start", "end", "items"});
    addExtern<DAS_BIND_FUN(B::update_land_routing)>(module, lib, "update_land_routing", write,
      "B::update_land_routing");
    addExtern<DAS_BIND_FUN(B::tile_can_place_dike)>(module, lib, "can_place_dike", read, "B::tile_can_place_dike")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::rebuild_flood_basins)>(module, lib, "rebuild_flood_basins", write,
      "B::rebuild_flood_basins");
    addExtern<DAS_BIND_FUN(B::tile_fill_canal)>(module, lib, "fill_canal", write, "B::tile_fill_canal")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_add_irrigation_range)>(module, lib, "add_irrigation_range", write,
      "B::tile_add_irrigation_range")
      ->args({"tile", "size", "radius"});
    addExtern<DAS_BIND_FUN(B::update_canal_images)>(module, lib, "update_canal_images", write,
      "B::update_canal_images");
    addExtern<DAS_BIND_FUN(B::update_canal_images_in_area)>(module, lib, "update_canal_images", write,
      "B::update_canal_images_in_area")
      ->args({"tmin", "tmax"});

    addExtern<DAS_BIND_FUN(B::tile_can_place_garden)>(module, lib, "can_place_garden", read, "B::tile_can_place_garden")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_is_paved_road)>(module, lib, "is_paved_road", read, "B::tile_is_paved_road")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_mark_plaza)>(module, lib, "mark_plaza", write, "B::tile_mark_plaza")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::update_plaza_images)>(module, lib, "update_plaza_images", write,
      "B::update_plaza_images");
    addExtern<DAS_BIND_FUN(B::herd_point_in_area)>(module, lib, "herd_point_in_area", read, "B::herd_point_in_area")
      ->args({"tmin", "tmax"});
    addExtern<DAS_BIND_FUN(B::update_garden_images)>(module, lib, "update_garden_images", write,
      "B::update_garden_images");

    addExtern<DAS_BIND_FUN(B::restore_map)>(module, lib, "restore_map_before_build", write, "B::restore_map")
      ->args({"properties"});
    addExtern<DAS_BIND_FUN(B::clear_construction_marks)>(module, lib, "clear_construction_marks", write,
      "B::clear_construction_marks");
    addExtern<DAS_BIND_FUN(B::is_out_of_money)>(module, lib, "is_out_of_money", read, "B::is_out_of_money");

    addConstant(module, "TERRAIN_BUILDING", (int32_t)TERRAIN_BUILDING);
    addConstant(module, "TERRAIN_GARDEN", (int32_t)TERRAIN_GARDEN);
    addConstant(module, "TERRAIN_CANAL", (int32_t)TERRAIN_CANAL);
    addConstant(module, "TERRAIN_ROAD_BLOCKED", (int32_t)TERRAIN_ROAD_BLOCKED);
    addConstant(module, "TERRAIN_NOT_CLEAR", (int32_t)TERRAIN_NOT_CLEAR);
    addConstant(module, "TERRAIN_PLANER_FUTURE", (int32_t)TERRAIN_PLANER_FUTURE);
}

#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building.h"
#include "building/building_wall.h"
#include "building/construction/build_planner.h"
#include "building/planner_preview.h"
#include "city/campaign_carry.h"
#include "city/city_animals.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "city/city_fog_of_war.h"
#include "city/military.h"
#include "das/das_types.h"
#include "figure/combat.h"
#include "figure/enemy_army.h"
#include "figure/figure.h"
#include "figure/formation.h"
#include "figuretype/figure_missile.h"
#include "game/undo.h"
#include "grid/building.h"
#include "grid/building_tiles.h"
#include "grid/grid.h"
#include "grid/property.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "grid/tiles.h"
#include "grid/wall_material.h"

MAKE_TYPE_FACTORY(figure_static_params, figure_static_params);
MAKE_TYPE_FACTORY(PlannerPreview, das_planner_preview);

namespace {

    struct das_military_bindings {
        static tile2i tile_copy(const tile2i& tile) { return tile2i(tile.x(), tile.y()); }

        static const figure_static_params& params(const figure& f) { return f.params(); }
        static const figure_static_params& figure_params(e_figure_type type) { return figure_static_params::get(type); }

        static tile2i missile_target(figure& f, int32_t range) {
            tile2i target = tile2i::invalid;
            return figure_combat_get_missile_target_for_soldier(&f, range, &target) ? tile_copy(target)
                                                                                    : tile2i::invalid;
        }

        static void fire_missile(figure& f, const tile2i& target, e_figure_type missile) {
            figure_missile::create(f.id, f.tile, target, missile);
        }

        static figure* attack_target_at(const tile2i& tile) {
            const figure_id id = ::attack_target_at(tile);
            return id ? figure_get(id) : nullptr;
        }

        static figure* city_target_at(const tile2i& tile) {
            const figure_id id = ::city_target_at(tile);
            return id ? figure_get(id) : nullptr;
        }

        static int32_t missile_damage(figure& target, int32_t attack, int32_t defense) {
            formation* legion = formations().get(target.formation_id);
            return missile_og_damage(attack, missile_og_defense(&target, legion, defense));
        }

        static void update_morale_after_death(formation& m) { m.update_morale_after_death(); }

        static void stand_at(figure& f, const tile2i& tile) {
            f.map_figure_remove();
            f.tile = tile;
            f.map_figure_add();
        }

        static void stand_in_center(figure& f, const tile2i& tile) {
            f.map_figure_remove();
            f.tile = tile;
            f.cc_coords = {15 * tile.x() + 7, 15 * tile.y() + 7};
            f.map_figure_add();
        }

        static int32_t current_height(const figure& f) { return f.current_height; }
        static void set_current_height(figure& f, int32_t height) { f.current_height = (uint8_t)height; }
        static tile2i source_tile(const figure& f) { return tile_copy(f.source_tile); }
        static void set_source_tile(figure& f, const tile2i& tile) { f.source_tile = tile; }
        static void advance_tick(figure& f) { f.advance_figure_tick(); }

        static void place_tiles(building& b, int32_t image, int32_t terrain) {
            map_building_tiles_add(b.id, b.tile, b.size, image, terrain);
        }

        static void update_area_walls(const tile2i& tile, int32_t size) {
            building_mud_wall::update_area_walls(tile, size);
        }

        static void request_tower_sentry() { city_military().request_tower_sentry(); }

        static int32_t roam_direction(const building& b) { return b.figure_roam_direction; }

        static void set_roam_direction(building& b, int32_t direction) { b.figure_roam_direction = (uint8_t)direction; }

        static int32_t enemy_formations() { return enemy_armies().total_enemy_formations(); }

        static bool wall_passable(const tile2i& tile) { return routing().is_wall_passable(tile.grid_offset()); }

        static tile2i wall_near(int32_t x, int32_t y, int32_t radius) {
            int wall_x = 0;
            int wall_y = 0;
            map_grid_bound(&x, &y);
            return routing().wall_tile_in_radius(x, y, radius, &wall_x, &wall_y) ? tile2i(wall_x, wall_y)
                                                                                 : tile2i::invalid;
        }

        static bool native_attack_active() { return city_military().is_native_attack_active(); }
        static void count_attacking_native() { city_figures().add_attacking_native(); }

        static bool has_tower_sentry_request() { return city_military().has_tower_sentry_request(); }

        static int32_t next_formation(int32_t id) {
            for (int next = std::max(id, 0) + 1; next < MAX_FORMATIONS; ++next) {
                if (formations().get(next)->in_use) {
                    return next;
                }
            }
            return 0;
        }

        static formation& get_formation(int32_t id) { return *formations().get(id); }

        static int32_t figure_at_place(const formation& m, int32_t place) {
            return place >= 0 && place < formation::max_figures_count ? m.figures[place] : 0;
        }

        static void count_formation_figures() { formations().calculate_figures(); }

        static tile2i standing_tile(const formation& m) { return tile_copy(m.standing_tile()); }

        static void settle(formation& m, const tile2i& tile) {
            m.home = tile;
            m.tile = tile;
            m.standard_tile = tile;
        }

        static int32_t formation_layout(const formation& m) { return m.layout; }
        static void set_formation_layout(formation& m, int32_t layout) { m.layout = (e_formation_layout)layout; }
        static int32_t free_formation() { return formations().get_free(1)->id; }
        static void clear_formation(int32_t id) { formations().clear(id); }
        static void count_batalions() { formations().calculate_batalion_totals(); }

        static void fill_from_campaign(formation& m, e_building_type fort) {
            campaign_carry().try_apply_to_fort(fort, m.id);
        }

        static void refund_campaign_troops(e_building_type fort) { campaign_carry().refund_fort_if_applied(fort); }

        static building& add_building(e_building_type type, const tile2i& tile) {
            return *city_buildings().create(type, tile, 0);
        }

        static void remember_for_undo(building& b) { game_undo_add_building(&b); }

        static bool is_area_clear(const tile2i& tile, int32_t size, int32_t terrain) {
            return map_building_tiles_are_clear(tile, size, terrain) != 0;
        }

        static void mark_construction(das_planner_preview& p, const tile2i& tile, int32_t size, int32_t terrain) {
            p.planner.mark_construction(tile, {size, size}, terrain, false);
        }

        static void clear_highlights() { map_clear_highlights(); }

        static void cover_tile(const building& b, const tile2i& tile, int32_t image, int32_t terrain) {
            map_building_tiles_add(b.id, tile, 1, image, terrain);
        }

        static void update_land_and_wall_routes() {
            routing().update_land();
            routing().update_walls();
        }

        static bool is_breeding_ground(const tile2i& tile) { return city_animals().breeding_ground_at(tile, 1); }
        static bool is_explored(const tile2i& tile) { return city_fog_of_war().is_explored(tile); }
        static void update_empty_land_images(const tile2i& tmin, const tile2i& tmax) {
            map_tiles_update_region_empty_land(false, tmin, tmax);
        }

        static void lay_wall(const tile2i& tile) {
            map_terrain_add(tile, TERRAIN_WALL);
            map_property_clear_constructing(tile);
        }
        static e_building_type wall_type(const tile2i& tile) {
            const e_wall_material material = map_wall_material_at(tile);
            return material == WALL_MATERIAL_NONE ? BUILDING_NONE : wall_building_type_from_material(material);
        }
        static void set_wall_type(const tile2i& tile, e_building_type type) {
            map_wall_material_set(tile, wall_material_from_building_type(type));
        }
        static void paint_walls(const tile2i& tile, e_building_type unknown_type) {
            building_mud_wall::update_area_walls(tile, 1, unknown_type);
        }
    };

} // namespace

void das_bind_military(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_military_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    const auto modify = SideEffects::modifyArgument;

    addExtern<DAS_BIND_FUN(B::params), SimNode_ExtFuncCallRef>(module, lib, "params", read, "B::params")->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_params), SimNode_ExtFuncCallRef>(module, lib, "figure_params", read,
      "B::figure_params")
      ->args({"type"});
    addExtern<DAS_BIND_FUN(B::missile_target), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "missile_target", read,
      "B::missile_target")
      ->args({"f", "range"});
    addExtern<DAS_BIND_FUN(B::fire_missile)>(module, lib, "fire_missile", change, "B::fire_missile")
      ->args({"f", "target", "missile"});
    addExtern<DAS_BIND_FUN(B::attack_target_at)>(module, lib, "attack_target_at", read, "B::attack_target_at")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::city_target_at)>(module, lib, "city_target_at", read, "B::city_target_at")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::missile_damage)>(module, lib, "missile_damage", read, "B::missile_damage")
      ->args({"target", "attack", "defense"});
    addExtern<DAS_BIND_FUN(B::update_morale_after_death)>(module, lib, "update_morale_after_death", change,
      "B::update_morale_after_death")
      ->args({"m"});
    addExtern<DAS_BIND_FUN(B::stand_at)>(module, lib, "stand_at", change, "B::stand_at")->args({"f", "tile"});
    addExtern<DAS_BIND_FUN(B::stand_in_center)>(module, lib, "stand_in_center", change, "B::stand_in_center")
      ->args({"f", "tile"});
    addExtern<DAS_BIND_FUN(B::standing_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, ".`standing_tile", read,
      "B::standing_tile")
      ->args({"m"});
    addExtern<DAS_BIND_FUN(B::current_height)>(module, lib, ".`current_height", read, "B::current_height")->args({"f"});
    addExtern<DAS_BIND_FUN(B::set_current_height)>(module, lib, ".`current_height`clone", modify,
      "B::set_current_height")
      ->args({"f", "height"});
    addExtern<DAS_BIND_FUN(B::source_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, ".`source_tile", read,
      "B::source_tile")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::set_source_tile)>(module, lib, "set_source_tile", modify, "B::set_source_tile")
      ->args({"f", "tile"});
    addExtern<DAS_BIND_FUN(B::advance_tick)>(module, lib, "advance_tick", change, "B::advance_tick")->args({"f"});
    addExtern<DAS_BIND_FUN(B::place_tiles)>(module, lib, "place_tiles", change, "B::place_tiles")
      ->args({"b", "image", "terrain"});
    addExtern<DAS_BIND_FUN(B::update_area_walls)>(module, lib, "update_area_walls", SideEffects::modifyExternal,
      "B::update_area_walls")
      ->args({"tile", "size"});
    addExtern<DAS_BIND_FUN(B::request_tower_sentry)>(module, lib, "request_tower_sentry", SideEffects::modifyExternal,
      "B::request_tower_sentry");
    addExtern<DAS_BIND_FUN(B::roam_direction)>(module, lib, ".`roam_direction", read, "B::roam_direction")->args({"b"});
    addExtern<DAS_BIND_FUN(B::set_roam_direction)>(module, lib, ".`roam_direction`clone", modify,
      "B::set_roam_direction")
      ->args({"b", "direction"});
    addExtern<DAS_BIND_FUN(B::enemy_formations)>(module, lib, "enemy_formations", read, "B::enemy_formations");
    addExtern<DAS_BIND_FUN(B::wall_passable)>(module, lib, ".`wall_passable", read, "B::wall_passable")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::wall_near), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "wall_near", read,
      "B::wall_near")
      ->args({"x", "y", "radius"});

    addExtern<DAS_BIND_FUN(B::native_attack_active)>(module, lib, "native_attack_active", read,
      "B::native_attack_active");
    addExtern<DAS_BIND_FUN(B::count_attacking_native)>(module, lib, "count_attacking_native",
      SideEffects::modifyExternal, "B::count_attacking_native");

    addConstant(module, "FORMATION_FIGURES", (int32_t)formation::max_figures_count);
    addExtern<DAS_BIND_FUN(B::has_tower_sentry_request)>(module, lib, "has_tower_sentry_request", read,
      "B::has_tower_sentry_request");
    addExtern<DAS_BIND_FUN(B::next_formation)>(module, lib, "next_formation", read, "B::next_formation")->args({"id"});
    addExtern<DAS_BIND_FUN(B::get_formation), SimNode_ExtFuncCallRef>(module, lib, "get_formation", read,
      "B::get_formation")
      ->args({"id"});
    addExtern<DAS_BIND_FUN(B::figure_at_place)>(module, lib, "figure_at_place", read, "B::figure_at_place")
      ->args({"m", "place"});
    addExtern<DAS_BIND_FUN(B::count_formation_figures)>(module, lib, "count_formation_figures",
      SideEffects::modifyExternal, "B::count_formation_figures");

    addConstant(module, "FORMATION_DOUBLE_LINE_1", (int32_t)FORMATION_DOUBLE_LINE_1);
    addExtern<DAS_BIND_FUN(B::settle)>(module, lib, "settle", modify, "B::settle")->args({"m", "tile"});
    addExtern<DAS_BIND_FUN(B::formation_layout)>(module, lib, ".`layout", read, "B::formation_layout")->args({"m"});
    addExtern<DAS_BIND_FUN(B::set_formation_layout)>(module, lib, ".`layout`clone", modify, "B::set_formation_layout")
      ->args({"m", "layout"});
    addExtern<DAS_BIND_FUN(B::free_formation)>(module, lib, "free_formation", read, "B::free_formation");
    addExtern<DAS_BIND_FUN(B::clear_formation)>(module, lib, "clear_formation", SideEffects::modifyExternal,
      "B::clear_formation")
      ->args({"id"});
    addExtern<DAS_BIND_FUN(B::count_batalions)>(module, lib, "count_batalions", SideEffects::modifyExternal,
      "B::count_batalions");
    addExtern<DAS_BIND_FUN(B::fill_from_campaign)>(module, lib, "fill_from_campaign", change, "B::fill_from_campaign")
      ->args({"m", "fort"});
    addExtern<DAS_BIND_FUN(B::refund_campaign_troops)>(module, lib, "refund_campaign_troops",
      SideEffects::modifyExternal, "B::refund_campaign_troops")
      ->args({"fort"});
    addExtern<DAS_BIND_FUN(B::add_building), SimNode_ExtFuncCallRef>(module, lib, "add_building",
      SideEffects::modifyExternal, "B::add_building")
      ->args({"type", "tile"});
    addExtern<DAS_BIND_FUN(B::remember_for_undo)>(module, lib, "remember_for_undo", SideEffects::modifyExternal,
      "B::remember_for_undo")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::is_area_clear)>(module, lib, "is_area_clear", read, "B::is_area_clear")
      ->args({"tile", "size", "terrain"});
    addExtern<DAS_BIND_FUN(B::mark_construction)>(module, lib, "mark_construction", change, "B::mark_construction")
      ->args({"p", "tile", "size", "terrain"});
    addExtern<DAS_BIND_FUN(B::clear_highlights)>(module, lib, "clear_highlights", SideEffects::modifyExternal,
      "B::clear_highlights");

    addExtern<DAS_BIND_FUN(B::cover_tile)>(module, lib, "cover_tile", SideEffects::modifyExternal, "B::cover_tile")
      ->args({"b", "tile", "image", "terrain"});
    addExtern<DAS_BIND_FUN(B::update_land_and_wall_routes)>(module, lib, "update_land_and_wall_routes",
      SideEffects::modifyExternal, "B::update_land_and_wall_routes");

    addExtern<DAS_BIND_FUN(B::is_breeding_ground)>(module, lib, "is_breeding_ground", read, "B::is_breeding_ground")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::is_explored)>(module, lib, "is_explored", read, "B::is_explored")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::update_empty_land_images)>(module, lib, "update_empty_land_images",
      SideEffects::modifyExternal, "B::update_empty_land_images")
      ->args({"tmin", "tmax"});
    addExtern<DAS_BIND_FUN(B::lay_wall)>(module, lib, "lay_wall", SideEffects::modifyExternal, "B::lay_wall")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::wall_type)>(module, lib, ".`wall_type", read, "B::wall_type")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::set_wall_type)>(module, lib, "set_wall_type", SideEffects::modifyExternal,
      "B::set_wall_type")
      ->args({"tile", "wall"});
    addExtern<DAS_BIND_FUN(B::paint_walls)>(module, lib, "paint_walls", SideEffects::modifyExternal, "B::paint_walls")
      ->args({"tile", "unknown_type"});
}

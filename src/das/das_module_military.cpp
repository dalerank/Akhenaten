#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building.h"
#include "building/building_wall.h"
#include "city/military.h"
#include "das/das_types.h"
#include "figure/combat.h"
#include "figure/enemy_army.h"
#include "figure/figure.h"
#include "figure/formation.h"
#include "figuretype/figure_missile.h"
#include "grid/building_tiles.h"
#include "grid/grid.h"
#include "grid/routing/routing.h"

MAKE_TYPE_FACTORY(figure_static_params, figure_static_params);

namespace {

    struct das_military_bindings {
        static tile2i tile_copy(const tile2i& tile) { return tile2i(tile.x(), tile.y()); }

        static const figure_static_params& params(const figure& f) { return f.params(); }

        static tile2i missile_target(figure& f, int32_t range) {
            tile2i target = tile2i::invalid;
            return figure_combat_get_missile_target_for_soldier(&f, range, &target) ? tile_copy(target)
                                                                                    : tile2i::invalid;
        }

        static void fire_missile(figure& f, const tile2i& target, e_figure_type missile) {
            figure_missile::create(f.id, f.tile, target, missile);
        }

        static void stand_at(figure& f, const tile2i& tile) {
            f.map_figure_remove();
            f.tile = tile;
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
    };

} // namespace

void das_bind_military(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_military_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    const auto modify = SideEffects::modifyArgument;

    addExtern<DAS_BIND_FUN(B::params), SimNode_ExtFuncCallRef>(module, lib, "params", read, "B::params")->args({"f"});
    addExtern<DAS_BIND_FUN(B::missile_target), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "missile_target", read,
      "B::missile_target")
      ->args({"f", "range"});
    addExtern<DAS_BIND_FUN(B::fire_missile)>(module, lib, "fire_missile", change, "B::fire_missile")
      ->args({"f", "target", "missile"});
    addExtern<DAS_BIND_FUN(B::stand_at)>(module, lib, "stand_at", change, "B::stand_at")->args({"f", "tile"});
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
}

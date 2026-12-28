#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_wharf.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_fishing_points.h"
#include "das/das_types.h"
#include "figure/figure.h"
#include "game/game_config.h"
#include "grid/grid.h"
#include "grid/terrain.h"
#include "grid/water.h"
#include "scenario/scenario.h"

#include <algorithm>
#include <iterator>

namespace {

    struct das_fishing_bindings {
        static int32_t animation_frame(const figure& f) { return f.animctx.frame; }
        static bool is_crossing(const figure& f) { return f.cc_delta.x + f.cc_delta.y > 0; }

        static bool crosses_only(figure& f, int32_t terrain) {
            const vec2i coords = f.cc_coords;
            const vec2i delta = f.cc_delta;
            const short delta_xy = f.cc_delta_xy;

            bool only = true;
            for (int guard = 0; guard < 1000; guard++) {
                const tile2i tile(f.cc_coords.x / 15, f.cc_coords.y / 15);
                if (!map_grid_is_inside(tile, 1) || !map_terrain_is(tile, terrain)) {
                    only = false;
                    break;
                }
                if (!is_crossing(f)) {
                    break;
                }
                f.cross_country_advance();
            }

            f.cc_coords = coords;
            f.cc_delta = delta;
            f.cc_delta_xy = delta_xy;
            return only;
        }

        static bool turn_across(figure& f, const tile2i& to, int32_t terrain) {
            if (!to.valid() || !map_grid_is_inside(to, 1)) {
                return false;
            }

            const tile2i destination = f.destination_tile;
            const vec2i cc_destination = f.cc_destination;
            const vec2i delta = f.cc_delta;
            const short delta_xy = f.cc_delta_xy;
            const uint8_t cc_direction = f.cc_direction;
            const uint8_t direction = f.direction;

            f.set_cross_country_destination(to);
            if (crosses_only(f, terrain)) {
                return true;
            }

            f.destination_tile = destination;
            f.cc_destination = cc_destination;
            f.cc_delta = delta;
            f.cc_delta_xy = delta_xy;
            f.cc_direction = cc_direction;
            f.direction = direction;
            return false;
        }

        static void request_fishing_boat() { city_building_stats().request_fishing_boat(); }

        static building* first_wharf(const das::TBlock<bool, building&>& block, das::Context* context,
          das::LineInfoArg* at) {
            building_wharf* found = building_first_ex<building_wharf>([&](building_wharf* wharf) {
                return das::das_invoke<bool>::invoke<building&>(context, at, block, wharf->base);
            });
            return found ? &found->base : nullptr;
        }

        static bool is_fishing_point(const tile2i& tile) {
            const auto& points = scenario().fishing_points;
            return std::any_of(std::begin(points), std::end(points),
              [&](const tile2i& point) { return point.valid() && point == tile; });
        }

        static tile2i closest_fishing_point(const tile2i& from, const tile2i& exclude) {
            return city_fishing_points().closest_fishing_point(from, false, exclude);
        }

        static tile2i random_fishing_point(const tile2i& from) {
            return city_fishing_points().random_fishing_point(from, true);
        }

        static tile2i other_fishing_tile(figure& f) {
            tile2i tile;
            map_water_find_alternative_fishing_boat_tile(f, tile);
            return tile;
        }

        static bool fishing_boat_remake() { return game_features::gameplay_change_fishing_boat_remake.to_bool(); }

        static building* home_fishing_wharf(figure& f) {
            building* home = f.home();
            return home->type == BUILDING_FISHING_WHARF ? home : nullptr;
        }

        static bool is_worn_out(const figure& f) { return f.damage >= f.max_damage(); }
        static void set_damage(figure& f, int32_t value) { f.damage = (uint16_t)value; }

        static int32_t turned_image(figure& f, int32_t direction) {
            return f.animctx.start_frame() + f.figure_image_normalize_direction(direction)
                   + 8 * f.animctx.current_frame();
        }
    };

} // namespace

void das_bind_fishing(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_fishing_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;

    addExtern<DAS_BIND_FUN(B::animation_frame)>(module, lib, ".`animation_frame", read, "B::animation_frame")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::is_crossing)>(module, lib, ".`is_crossing", read, "B::is_crossing")->args({"f"});
    addExtern<DAS_BIND_FUN(B::crosses_only)>(module, lib, "crosses_only", change, "B::crosses_only")
      ->args({"f", "terrain"});
    addExtern<DAS_BIND_FUN(B::turn_across)>(module, lib, "turn_across", change, "B::turn_across")
      ->args({"f", "to", "terrain"});
    addExtern<DAS_BIND_FUN(B::request_fishing_boat)>(module, lib, "request_fishing_boat", SideEffects::modifyExternal,
      "B::request_fishing_boat");
    addExtern<DAS_BIND_FUN(B::first_wharf)>(module, lib, "first_wharf", change, "B::first_wharf")
      ->args({"block", "context", "at"});
    addExtern<DAS_BIND_FUN(B::is_fishing_point)>(module, lib, "is_fishing_point", read, "B::is_fishing_point")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::closest_fishing_point), SimNode_ExtFuncCallAndCopyOrMove>(module, lib,
      "closest_fishing_point", read, "B::closest_fishing_point")
      ->args({"from", "exclude"});
    addExtern<DAS_BIND_FUN(B::random_fishing_point), SimNode_ExtFuncCallAndCopyOrMove>(module, lib,
      "random_fishing_point", read, "B::random_fishing_point")
      ->args({"from"});
    addExtern<DAS_BIND_FUN(B::other_fishing_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "other_fishing_tile",
      change, "B::other_fishing_tile")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::fishing_boat_remake)>(module, lib, "fishing_boat_remake", read, "B::fishing_boat_remake");
    addExtern<DAS_BIND_FUN(B::home_fishing_wharf)>(module, lib, ".`fishing_wharf", change, "B::home_fishing_wharf")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::is_worn_out)>(module, lib, ".`worn_out", read, "B::is_worn_out")->args({"f"});
    addExtern<DAS_BIND_FUN(B::set_damage)>(module, lib, "set_damage", SideEffects::modifyArgument, "B::set_damage")
      ->args({"f", "value"});
    addExtern<DAS_BIND_FUN(B::turned_image)>(module, lib, "turned_image", change, "B::turned_image")
      ->args({"f", "direction"});
}

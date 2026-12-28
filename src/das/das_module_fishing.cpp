#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "city/buildings.h"
#include "das/das_types.h"
#include "figure/figure.h"
#include "grid/grid.h"
#include "grid/terrain.h"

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
}

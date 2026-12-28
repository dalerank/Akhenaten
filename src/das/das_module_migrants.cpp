#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_house.h"
#include "city/city.h"
#include "city/city_population.h"
#include "city/map.h"
#include "das/das_types.h"
#include "figure/cart_images.h"
#include "figure/figure.h"
#include "grid/floodplain.h"
#include "grid/terrain.h"
#include "grid/tiles.h"

namespace {

    struct das_migrant_bindings {
        static tile2i city_entry_point() { return city_map().entry_point; }
        static tile2i closest_exit_tile() { return city_map().closest_exit_tile_within_radius(); }

        static void remove_population(int32_t people) { city_population().remove(people); }
        static void remove_homeless(int32_t people) { city_population().remove_homeless(people); }

        static void building_add_population(building& b, int32_t people, bool homeless) {
            if (auto* house = b.dcast_house()) {
                house->add_population(people, homeless);
            }
        }

        static void building_change_population(building& b, int32_t delta) {
            if (auto* house = b.dcast_house()) {
                house->change_population((short)delta);
            }
        }

        static void building_change_to_vacant_lot(building& b) {
            if (auto* house = b.dcast_house()) {
                house->change_to_vacant_lot();
            }
        }

        static void building_forget_figure(building& b, const figure& f) { b.remove_figure_by_id(f.id); }

        static bool figure_enter_building(figure& f, building& b) { return f.do_enterbuilding(true, &b); }
        static void figure_drop_route_into_water(figure& f) { f.dcast()->drop_route_if_heading_into_non_ferry_water(); }
        static void figure_revive(figure& f) { f.state = FIGURE_STATE_ALIVE; }

        static void figure_pull_cart(figure& f, int32_t first_image, int32_t direction) {
            f.cart_image_id = (uint16_t)(first_image + direction);
            f.cart_offset = cart_offsets.immigrant_cart.at((direction + 4) % 8);
        }

        static void trample_floodplain(const tile2i& tile) {
            if (!map_terrain_is(tile, TERRAIN_FLOODPLAIN)) {
                return;
            }
            const int grid_offset = tile.grid_offset();
            map_set_floodplain_growth(grid_offset, 0);
            set_floodplain_land_tiles_image(grid_offset, false);
            map_refresh_river_image_at(grid_offset, false);
        }
    };

} // namespace

void das_bind_migrants(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_migrant_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    const auto act = SideEffects::modifyExternal;

    addExtern<DAS_BIND_FUN(B::city_entry_point), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "city_entry_point",
      read, "B::city_entry_point");
    addExtern<DAS_BIND_FUN(B::closest_exit_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "closest_exit_tile",
      read, "B::closest_exit_tile");
    addExtern<DAS_BIND_FUN(B::remove_population)>(module, lib, "remove_population", act, "B::remove_population")
      ->args({"people"});
    addExtern<DAS_BIND_FUN(B::remove_homeless)>(module, lib, "remove_homeless", act, "B::remove_homeless")
      ->args({"people"});

    addExtern<DAS_BIND_FUN(B::building_add_population)>(module, lib, "add_population", change,
      "B::building_add_population")
      ->args({"b", "people", "homeless"});
    addExtern<DAS_BIND_FUN(B::building_change_population)>(module, lib, "change_population", change,
      "B::building_change_population")
      ->args({"b", "delta"});
    addExtern<DAS_BIND_FUN(B::building_change_to_vacant_lot)>(module, lib, "change_to_vacant_lot", change,
      "B::building_change_to_vacant_lot")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_forget_figure)>(module, lib, "forget_figure", change,
      "B::building_forget_figure")
      ->args({"b", "f"});

    addExtern<DAS_BIND_FUN(B::figure_enter_building)>(module, lib, "enter_building", change, "B::figure_enter_building")
      ->args({"f", "b"});
    addExtern<DAS_BIND_FUN(B::figure_drop_route_into_water)>(module, lib, "drop_route_into_water", change,
      "B::figure_drop_route_into_water")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_revive)>(module, lib, "revive", change, "B::figure_revive")->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_pull_cart)>(module, lib, "pull_cart", change, "B::figure_pull_cart")
      ->args({"f", "first_image", "direction"});
    addExtern<DAS_BIND_FUN(B::trample_floodplain)>(module, lib, "trample_floodplain", act, "B::trample_floodplain")
      ->args({"tile"});
}

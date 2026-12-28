#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_bazaar.h"
#include "building/building_dock.h"
#include "building/building_storage.h"
#include "city/city_figures.h"
#include "das/das_types.h"
#include "figuretype/figure_war_ship.h"

namespace {

    struct das_order_bindings {
        static int32_t storage(building& b) {
            const building_storage* store = b.dcast_storage();
            return store ? store->storage_id() : 0;
        }
        static void storage_cycle(building& b, e_resource resource) {
            if (const int32_t id = storage(b)) {
                building_storage_cycle_resource_state(id, resource, false);
            }
        }
        static void storage_step(building& b, e_resource resource, bool increase) {
            if (const int32_t id = storage(b)) {
                building_storage_increase_decrease_resource_state(id, resource, increase);
            }
        }
        static void storage_toggle_empty_all(building& b) {
            if (const int32_t id = storage(b)) {
                building_storage_toggle_empty_all(id);
            }
        }
        static void storage_accept_none(building& b) {
            if (const int32_t id = storage(b)) {
                building_storage_accept_none(id);
            }
        }

        static void mothball_toggle(building& b) { b.mothball_toggle(); }

        static void dock_accept_all(building& b) {
            if (building_dock* dock = b.dcast_dock()) {
                dock->accept_all_goods();
            }
        }
        static void dock_accept_none(building& b) {
            if (building_dock* dock = b.dcast_dock()) {
                dock->unaccept_all_goods();
            }
        }
        static void dock_toggle_good(building& b, e_resource resource) {
            if (building_dock* dock = b.dcast_dock()) {
                dock->toggle_good_accepted(resource);
            }
        }

        static void bazaar_accept_none(building& b) {
            if (building_bazaar* bazaar = b.dcast_bazaar()) {
                bazaar->unaccept_all_goods();
            }
        }
        static void bazaar_toggle_good(building& b, e_resource resource) {
            if (building_bazaar* bazaar = b.dcast_bazaar()) {
                bazaar->toggle_res_accepted(resource);
            }
        }
        static void set_bazaar_desired_variety(building& b, int32_t value) {
            if (building_bazaar* bazaar = b.dcast_bazaar()) {
                bazaar->set_desired_variety((uint8_t)value);
            }
        }
        static void set_bazaar_min_variety(building& b, int32_t value) {
            if (building_bazaar* bazaar = b.dcast_bazaar()) {
                bazaar->set_min_variety((uint8_t)value);
            }
        }

        static void set_warship_order(int32_t fid, int32_t order) {
            if (figure_warship* ship = figure_get<figure_warship>(fid)) {
                ship->set_order(order);
            }
        }
    };

} // namespace

void das_bind_orders(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_order_bindings;
    const auto change = SideEffects::modifyArgumentAndExternal;

    addExtern<DAS_BIND_FUN(B::storage_cycle)>(module, lib, "storage_cycle", change, "B::storage_cycle")
      ->args({"b", "resource"});
    addExtern<DAS_BIND_FUN(B::storage_step)>(module, lib, "storage_step", change, "B::storage_step")
      ->args({"b", "resource", "increase"});
    addExtern<DAS_BIND_FUN(B::storage_toggle_empty_all)>(module, lib, "storage_toggle_empty_all", change,
      "B::storage_toggle_empty_all")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::storage_accept_none)>(module, lib, "storage_accept_none", change,
      "B::storage_accept_none")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::mothball_toggle)>(module, lib, "mothball_toggle", change, "B::mothball_toggle")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::dock_accept_all)>(module, lib, "dock_accept_all", change, "B::dock_accept_all")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::dock_accept_none)>(module, lib, "dock_accept_none", change, "B::dock_accept_none")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::dock_toggle_good)>(module, lib, "dock_toggle_good", change, "B::dock_toggle_good")
      ->args({"b", "resource"});
    addExtern<DAS_BIND_FUN(B::bazaar_accept_none)>(module, lib, "bazaar_accept_none", change, "B::bazaar_accept_none")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::bazaar_toggle_good)>(module, lib, "bazaar_toggle_good", change, "B::bazaar_toggle_good")
      ->args({"b", "resource"});
    addExtern<DAS_BIND_FUN(B::set_bazaar_desired_variety)>(module, lib, ".`bazaar_desired_variety`clone", change,
      "B::set_bazaar_desired_variety")
      ->args({"b", "value"});
    addExtern<DAS_BIND_FUN(B::set_bazaar_min_variety)>(module, lib, ".`bazaar_min_variety`clone", change,
      "B::set_bazaar_min_variety")
      ->args({"b", "value"});
    addExtern<DAS_BIND_FUN(B::set_warship_order)>(module, lib, "set_warship_order", SideEffects::modifyExternal,
      "B::set_warship_order")
      ->args({"fid", "order"});
}

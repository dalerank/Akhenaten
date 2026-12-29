#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_dock.h"
#include "building/building_impl.h"
#include "building/construction/build_planner.h"
#include "building/planner_preview.h"
#include "building/building_storage_yard.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "das/das_types.h"
#include "empire/empire.h"
#include "figure/figure.h"
#include "figuretype/figure_trader_ship.h"
#include "grid/building.h"
#include "grid/figure.h"
#include "grid/image.h"
#include "grid/water.h"

using dock_data = building_dock::runtime_data_t;
using trade_ship_data = figure_trade_ship::runtime_data_t;
using trade_ship_budget = figure_trade_ship::visit_budget_slot;

MAKE_TYPE_FACTORY(PlannerPreview, das_planner_preview);
MAKE_TYPE_FACTORY(DockData, dock_data);
MAKE_TYPE_FACTORY(TradeShipBudget, trade_ship_budget);
MAKE_TYPE_FACTORY(TradeShipData, trade_ship_data);
DAS_BASE_BIND_ENUM_FACTORY(e_highlight_mode, "HighlightMode")
DAS_BASE_BIND_ENUM_CAST(e_highlight_mode, "HighlightMode")

namespace {

    struct das_dock_bindings {
        static tile2i access_point(const water_access_tiles& tiles, int32_t index) {
            const tile2i& tile = index == 0 ? tiles.point_a : tiles.point_b;
            return tile2i(tile.x(), tile.y());
        }

        static tile2i building_water_access_tile(building& b, int32_t index) {
            return access_point(b.dcast()->get_water_access_tiles(), index);
        }

        static tile2i building_water_output_tile(building& b, int32_t index) {
            return access_point(b.dcast()->get_water_output_tiles(), index);
        }

        static figure* valid_figure(int32_t id) {
            figure* f = id > 0 ? figure_get(id) : nullptr;
            return f && f->is_valid() ? f : nullptr;
        }

        static figure* building_slot_figure(const building& b, e_building_slot slot) {
            return valid_figure(b.get_figure_id(slot));
        }

        static void building_clear_slot(building& b, e_building_slot slot) { b.set_figure(slot, 0); }

        static void building_update_docking_points(building& b, int32_t offset) {
            map_water_update_docking_points(b, b.dcast()->get_orientation(), offset);
        }

        static void request_transport_ship() { city_building_stats().request_transport_ship(); }
        static void request_warship_ship() { city_building_stats().request_warship_ship(); }

        static figure* dock_trade_ship(building& b) {
            const building_dock* dock = b.dcast()->dcast_dock();
            return dock ? valid_figure(dock->runtime_data().trade_ship) : nullptr;
        }

        static dock_data* data_of_dock(building& b) {
            building_dock* dock = b.dcast_dock();
            return dock ? &dock->runtime_data() : nullptr;
        }

        static void each_dock(const das::TBlock<void, building&>& block, das::Context* context, das::LineInfoArg* at) {
            for (building& b : city_buildings()) {
                if (b.is_valid() && b.dcast_dock()) {
                    das::das_invoke<void>::invoke<building&>(context, at, block, b);
                }
            }
        }

        static bool serves_docks(const building& b) {
            building_storage* store = const_cast<building&>(b).dcast_storage();
            return store && store->get_permission(BUILDING_STORAGE_PERMISSION_DOCK);
        }

        static figure_trade_ship* ship_of(const figure& f) { return const_cast<figure&>(f).dcast<figure_trade_ship>(); }

        static trade_ship_data* data_of_ship(const figure& f) {
            figure_trade_ship* ship = ship_of(f);
            return ship ? &ship->runtime_data() : nullptr;
        }

        static int32_t hold_capacity(const figure& f) {
            const figure_trade_ship* ship = ship_of(f);
            return ship ? ship->max_capacity() : 0;
        }

        static int32_t trade_city_id(const figure& f) {
            const figure_trade_ship* ship = ship_of(f);
            return ship ? ship->empire_city().handle : empire_city_handle{}.handle;
        }

        static int32_t sell_room(const figure& f, e_resource resource) {
            const figure_trade_ship* ship = ship_of(f);
            return ship ? ship->empire_trader().sell_room(resource) : 0;
        }

        static int32_t buy_room(const figure& f, e_resource resource) {
            const figure_trade_ship* ship = ship_of(f);
            return ship ? ship->empire_trader().buy_room(resource) : 0;
        }

        static bool can_import_from(int32_t city_id, e_resource resource) {
            return empire().city(city_id) && empire().can_import_resource_from_city(city_id, resource);
        }

        static bool can_export_to(int32_t city_id, e_resource resource) {
            return empire().can_export_resource_to_city(city_id, resource);
        }

        static bool tile_has_figure(const tile2i& tile) { return map_has_figure_at(tile); }
        static void tile_highlight(const tile2i& tile, e_highlight_mode mode) { map_highlight_set(tile, mode); }
        static int32_t tile_image(const tile2i& tile) { return map_image_at(tile); }

        static int32_t count_active_buildings(e_building_type type) { return city_building_stats().count_active(type); }

        static void preview_set_warning(das_planner_preview& p, const char* id) {
            p.planner.set_warning(xstring(id ? id : ""));
        }
    };

} // namespace

namespace das {

    struct DockDataAnnotation : ManagedStructureAnnotation<dock_data, false, false> {
        DockDataAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("DockData", ml) {
            addField<DAS_BIND_MANAGED_FIELD(queued_docker_id)>("queued_docker_id", "queued_docker_id");
            addField<DAS_BIND_MANAGED_FIELD(num_ships)>("num_ships", "num_ships");
            addField<DAS_BIND_MANAGED_FIELD(docker_ids)>("docker_ids", "docker_ids");
            addField<DAS_BIND_MANAGED_FIELD(trade_ship)>("trade_ship", "trade_ship");
        }
    };

    struct TradeShipBudgetAnnotation : ManagedStructureAnnotation<trade_ship_budget, false, false> {
        TradeShipBudgetAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("TradeShipBudget", ml) {
            addField<DAS_BIND_MANAGED_FIELD(resource)>("resource", "resource");
            addField<DAS_BIND_MANAGED_FIELD(remaining_chunks)>("remaining_chunks", "remaining_chunks");
        }
    };

    struct TradeShipDataAnnotation : ManagedStructureAnnotation<trade_ship_data, false, false> {
        TradeShipDataAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("TradeShipData", ml) {
            addField<DAS_BIND_MANAGED_FIELD(failed_dock_attempts)>("failed_dock_attempts", "failed_dock_attempts");
            addField<DAS_BIND_MANAGED_FIELD(ship_dock_index)>("ship_dock_index", "ship_dock_index");
            addField<DAS_BIND_MANAGED_FIELD(amount_bought)>("amount_bought", "amount_bought");
            addField<DAS_BIND_MANAGED_FIELD(import_budgets)>("import_budgets", "import_budgets");
        }
    };

} // namespace das

void das_bind_docks(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_dock_bindings;
    const auto read = SideEffects::accessExternal;
    const auto write = SideEffects::modifyExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    module.addAnnotation(new DockDataAnnotation(lib));
    module.addAnnotation(new TradeShipBudgetAnnotation(lib));
    module.addAnnotation(new TradeShipDataAnnotation(lib));

    addExtern<DAS_BIND_FUN(B::building_water_access_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib,
      "water_access_tile", read, "B::building_water_access_tile")
      ->args({"b", "index"});
    addExtern<DAS_BIND_FUN(B::building_water_output_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib,
      "water_output_tile", read, "B::building_water_output_tile")
      ->args({"b", "index"});
    addExtern<DAS_BIND_FUN(B::building_slot_figure)>(module, lib, "slot_figure", read, "B::building_slot_figure")
      ->args({"b", "slot"});
    addExtern<DAS_BIND_FUN(B::building_clear_slot)>(module, lib, "clear_slot", change, "B::building_clear_slot")
      ->args({"b", "slot"});
    addExtern<DAS_BIND_FUN(B::building_update_docking_points)>(module, lib, "update_docking_points", change,
      "B::building_update_docking_points")
      ->args({"b", "offset"});
    addExtern<DAS_BIND_FUN(B::request_transport_ship)>(module, lib, "request_transport_ship", write,
      "B::request_transport_ship");
    addExtern<DAS_BIND_FUN(B::request_warship_ship)>(module, lib, "request_warship_ship", write,
      "B::request_warship_ship");
    addExtern<DAS_BIND_FUN(B::dock_trade_ship)>(module, lib, "trade_ship", read, "B::dock_trade_ship")->args({"b"});
    addExtern<DAS_BIND_FUN(B::data_of_dock)>(module, lib, "dock_data", change, "B::data_of_dock")->args({"b"});
    addExtern<DAS_BIND_FUN(B::each_dock)>(module, lib, "each_dock", write, "B::each_dock")
      ->args({"block", "context", "at"});
    addExtern<DAS_BIND_FUN(B::serves_docks)>(module, lib, ".`serves_docks", read, "B::serves_docks")->args({"b"});
    addExtern<DAS_BIND_FUN(B::data_of_ship)>(module, lib, "trade_ship_data", read, "B::data_of_ship")->args({"f"});
    addExtern<DAS_BIND_FUN(B::hold_capacity)>(module, lib, ".`hold_capacity", read, "B::hold_capacity")->args({"f"});
    addExtern<DAS_BIND_FUN(B::trade_city_id)>(module, lib, ".`trade_city_id", read, "B::trade_city_id")->args({"f"});
    addExtern<DAS_BIND_FUN(B::sell_room)>(module, lib, "sell_room", read, "B::sell_room")->args({"f", "resource"});
    addExtern<DAS_BIND_FUN(B::buy_room)>(module, lib, "buy_room", read, "B::buy_room")->args({"f", "resource"});
    addExtern<DAS_BIND_FUN(B::can_import_from)>(module, lib, "can_import_from", read, "B::can_import_from")
      ->args({"city_id", "resource"});
    addExtern<DAS_BIND_FUN(B::can_export_to)>(module, lib, "can_export_to", read, "B::can_export_to")
      ->args({"city_id", "resource"});
    addExtern<DAS_BIND_FUN(B::tile_has_figure)>(module, lib, ".`has_figure", read, "B::tile_has_figure")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_highlight)>(module, lib, "highlight", write, "B::tile_highlight")
      ->args({"tile", "mode"});
    addExtern<DAS_BIND_FUN(B::tile_image)>(module, lib, "image", read, "B::tile_image")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::count_active_buildings)>(module, lib, "count_active_buildings", read,
      "B::count_active_buildings")
      ->args({"type"});
    addExtern<DAS_BIND_FUN(B::preview_set_warning)>(module, lib, "set_warning", change, "B::preview_set_warning")
      ->args({"p", "id"});
    addConstant(module, "CAN_PLACE", (int32_t)CAN_PLACE);
    addConstant(module, "CAN_NOT_PLACE", (int32_t)CAN_NOT_PLACE);
    addConstant(module, "CAN_NOT_BUT_GREEN", (int32_t)CAN_NOT_BUT_GREEN);
}

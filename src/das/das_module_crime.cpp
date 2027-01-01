#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_house.h"
#include "building/monuments.h"
#include "city/city_figures.h"
#include "city/city_finance.h"
#include "city/city_health.h"
#include "city/city_message.h"
#include "city/city_warnings.h"
#include "city/map.h"
#include "das/das_types.h"
#include "empire/trade_prices.h"
#include "figure/figure.h"
#include "figure/formation.h"
#include "game/difficulty.h"
#include "game/game_events.h"
#include "game/simulation_time.h"
#include "grid/routing/routing.h"
#include "scenario/scenario.h"

namespace {

    struct das_crime_bindings {
        static bool walk_to_destination(figure& f, e_terrain_usage terrain) {
            return f.do_gotobuilding(f.destination(), true, terrain);
        }

        static int32_t building_drunkard_active(building& b) {
            const auto* house = b.dcast_house();
            return house ? house->runtime_data().drunkard_active : 0;
        }

        static void building_set_drunkard_active(building& b, int32_t value) {
            if (auto* house = b.dcast_house()) {
                house->runtime_data().drunkard_active = (uint8_t)value;
            }
        }

        static void building_set_house_happiness(building& b, int32_t value) {
            if (auto* house = b.dcast_house()) {
                house->runtime_data().house_happiness = (uint8_t)value;
            }
        }

        static int32_t building_crime_risk(building& b) {
            const auto* house = b.dcast_house();
            return house ? house->runtime_data().crime_risk : 0;
        }

        static void building_set_crime_risk(building& b, int32_t value) {
            if (auto* house = b.dcast_house()) {
                house->runtime_data().crime_risk = (uint16_t)value;
            }
        }

        static int32_t absolute_day() { return simtime().absolute_day(true); }

        static int32_t first_reachable(const figure& f, const das::TArray<int32_t>& offsets) {
            const int* tiles = (const int*)offsets.data;
            const int count = (int)offsets.size;
            const bool on_roads
              = f.terrain_usage == TERRAIN_USAGE_ROADS || f.terrain_usage == TERRAIN_USAGE_PREFER_ROADS;
            int found = on_roads ? routing().citizen_find_first_of_road(f.tile, tiles, count, f.can_cross_ferry()) : 0;
            if (!found && f.terrain_usage != TERRAIN_USAGE_ROADS) {
                found = routing().citizen_find_first_of_land(f.tile, tiles, count, f.can_cross_ferry());
            }
            return found - 1;
        }

        static int32_t building_hsize(const building& b) {
            const auto* house = const_cast<building&>(b).dcast_house();
            return house ? house->hsize() : 0;
        }

        static void infect_house(building& b) { city_health_t::infect_house(b); }

        static void count_rioter(const figure& f) { city_figures().add_rioter(!f.targeted_by_figure_id); }

        static bool head_to_riot_target(figure& f) {
            int x = 0;
            int y = 0;
            const int id = formations().rioter_target_building(&x, &y);
            if (!id) {
                return false;
            }
            f.destination_tile = tile2i(x, y);
            f.set_destination((building_id)id);
            f.route_remove();
            return true;
        }

        static int32_t robber_steal_percent() { return difficulty().robber_steal_pct(); }
        static int32_t taxes_this_year() { return city_finance().this_year.income.taxes; }
        static void share_treasury() { city_finance().distribute_treasury(); }
        static void steal_from_treasury(int32_t amount) { city_finance().process_stolen(amount); }
        static void record_stolen(int32_t amount) { city_finance().record_stolen(amount); }
        static void count_crime() { city_finance().crimes_this_month++; }
        static void raise_alarm(int32_t ticks) { city_figures().security_breach_duration = ticks; }
        static tile2i city_exit_point() { return city_map().exit_point; }
        static tile2i city_entry_flag() { return city_map().entry_flag; }
        static tile2i city_exit_flag() { return city_map().exit_flag; }

        static tile2i city_exit_tile() {
            if (city_map().exit_point.valid()) {
                return city_map().exit_point;
            }
            if (city_map().entry_point.valid()) {
                return city_map().entry_point;
            }
            scenario().init_entry_exit();
            const auto& map = scenario().map;
            if (map.exit_point.valid()) {
                return map.exit_point;
            }
            return map.entry_point.valid() ? map.entry_point : tile2i(map.width - 1, map.height / 2);
        }

        static const building_monument* tomb(const building& b) {
            const bool is_tomb
              = b.is_valid() && b.is_main() && b.is_monument() && !building_monument_is_non_tomb_type(b.type);
            return is_tomb ? const_cast<building&>(b).dcast_monument() : nullptr;
        }

        static bool building_is_tomb(const building& b) { return tomb(b) != nullptr; }

        static bool building_is_unfinished_monument(const building& b) {
            const auto* monument = const_cast<building&>(b).dcast_monument();
            return monument && monument->is_unfinished();
        }

        static int32_t burial_stock(const building& b, e_resource resource) {
            const auto* monument = const_cast<building&>(b).dcast_monument();
            return monument ? monument->burial_stock(resource) : 0;
        }

        static bool take_burial_load(building& b, e_resource resource) {
            auto* monument = b.dcast_monument();
            return monument && monument->take_burial_stock(resource, 1);
        }

        static int32_t dispatched_burial_loads(e_resource resource) {
            return scenario().monuments.burial_provisions[resource].dispatched;
        }

        static int32_t buy_price(e_resource resource) { return trade_prices().buy(resource); }
        static int32_t tomb_robbery_penalty() { return difficulty().tomb_robbery_kingdom_penalty(); }

        static void send_city_warning(const char* id) { events::emit(event_city_warning{id ? id : ""}); }

        static void send_city_warning_text(const char* text) {
            events::emit(event_city_warning_text{text ? text : ""});
        }

        static void send_city_message(bool popup, const char* id, int32_t amount, const tile2i& tile) {
            events::emit(event_message{popup, id ? id : "", amount, tile.grid_offset(), SOURCE_LOCATION});
        }
    };

} // namespace

void das_bind_crime(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_crime_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    const auto act = SideEffects::modifyExternal;

    addConstant(module, "TICKS_IN_DAY", (int32_t)simulation_time_t::ticks_in_day);

    addExtern<DAS_BIND_FUN(B::walk_to_destination)>(module, lib, "walk_to_destination", change,
      "B::walk_to_destination")
      ->args({"f", "terrain"});
    addExtern<DAS_BIND_FUN(B::building_drunkard_active)>(module, lib, ".`drunkard_active", read,
      "B::building_drunkard_active")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_set_drunkard_active)>(module, lib, ".`drunkard_active`clone",
      SideEffects::modifyArgument, "B::building_set_drunkard_active")
      ->args({"b", "value"});
    addExtern<DAS_BIND_FUN(B::building_set_house_happiness)>(module, lib, ".`house_happiness`clone",
      SideEffects::modifyArgument, "B::building_set_house_happiness")
      ->args({"b", "value"});
    addExtern<DAS_BIND_FUN(B::building_crime_risk)>(module, lib, ".`crime_risk", read, "B::building_crime_risk")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_set_crime_risk)>(module, lib, ".`crime_risk`clone", SideEffects::modifyArgument,
      "B::building_set_crime_risk")
      ->args({"b", "value"});
    addExtern<DAS_BIND_FUN(B::absolute_day)>(module, lib, "absolute_day", read, "B::absolute_day");
    addExtern<DAS_BIND_FUN(B::first_reachable)>(module, lib, "first_reachable", change, "B::first_reachable")
      ->args({"f", "offsets"});
    addExtern<DAS_BIND_FUN(B::building_hsize)>(module, lib, ".`hsize", read, "B::building_hsize")->args({"b"});
    addExtern<DAS_BIND_FUN(B::infect_house)>(module, lib, "infect_house", change, "B::infect_house")->args({"b"});
    addExtern<DAS_BIND_FUN(B::count_rioter)>(module, lib, "count_rioter", change, "B::count_rioter")->args({"f"});
    addExtern<DAS_BIND_FUN(B::head_to_riot_target)>(module, lib, "head_to_riot_target", change,
      "B::head_to_riot_target")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::robber_steal_percent)>(module, lib, "robber_steal_percent", read,
      "B::robber_steal_percent");
    addExtern<DAS_BIND_FUN(B::taxes_this_year)>(module, lib, "taxes_this_year", read, "B::taxes_this_year");
    addExtern<DAS_BIND_FUN(B::share_treasury)>(module, lib, "share_treasury", act, "B::share_treasury");
    addExtern<DAS_BIND_FUN(B::steal_from_treasury)>(module, lib, "steal_from_treasury", act, "B::steal_from_treasury")
      ->args({"amount"});
    addExtern<DAS_BIND_FUN(B::record_stolen)>(module, lib, "record_stolen", act, "B::record_stolen")->args({"amount"});
    addExtern<DAS_BIND_FUN(B::count_crime)>(module, lib, "count_crime", act, "B::count_crime");
    addExtern<DAS_BIND_FUN(B::raise_alarm)>(module, lib, "raise_alarm", act, "B::raise_alarm")->args({"ticks"});
    addExtern<DAS_BIND_FUN(B::city_exit_point), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "city_exit_point", read,
      "B::city_exit_point");
    addExtern<DAS_BIND_FUN(B::city_entry_flag), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "city_entry_flag", read,
      "B::city_entry_flag");
    addExtern<DAS_BIND_FUN(B::city_exit_flag), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "city_exit_flag", read,
      "B::city_exit_flag");
    addExtern<DAS_BIND_FUN(B::city_exit_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "city_exit_tile", act,
      "B::city_exit_tile");
    addExtern<DAS_BIND_FUN(B::building_is_tomb)>(module, lib, ".`is_tomb", read, "B::building_is_tomb")->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_is_unfinished_monument)>(module, lib, ".`is_unfinished_monument", read,
      "B::building_is_unfinished_monument")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::burial_stock)>(module, lib, "burial_stock", read, "B::burial_stock")
      ->args({"b", "resource"});
    addExtern<DAS_BIND_FUN(B::take_burial_load)>(module, lib, "take_burial_load", SideEffects::modifyArgument,
      "B::take_burial_load")
      ->args({"b", "resource"});
    addExtern<DAS_BIND_FUN(B::dispatched_burial_loads)>(module, lib, "dispatched_burial_loads", read,
      "B::dispatched_burial_loads")
      ->args({"resource"});
    addExtern<DAS_BIND_FUN(::burial_provisions_migrate_city_pool_to_tombs)>(module, lib,
      "fill_tombs_with_dispatched_loads", act, "::burial_provisions_migrate_city_pool_to_tombs");
    addExtern<DAS_BIND_FUN(::burial_provisions_sync_city_dispatched)>(module, lib, "recount_dispatched_loads", act,
      "::burial_provisions_sync_city_dispatched");
    addExtern<DAS_BIND_FUN(B::buy_price)>(module, lib, "buy_price", read, "B::buy_price")->args({"resource"});
    addExtern<DAS_BIND_FUN(B::tomb_robbery_penalty)>(module, lib, "tomb_robbery_penalty", read,
      "B::tomb_robbery_penalty");
    addExtern<DAS_BIND_FUN(B::send_city_warning)>(module, lib, "send_city_warning", act, "B::send_city_warning")
      ->args({"id"});
    addExtern<DAS_BIND_FUN(B::send_city_warning_text)>(module, lib, "send_city_warning_text", act,
      "B::send_city_warning_text")
      ->args({"text"});
    addExtern<DAS_BIND_FUN(B::send_city_message)>(module, lib, "send_city_message", act, "B::send_city_message")
      ->args({"popup", "id", "amount", "tile"});
}

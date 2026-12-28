#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_house.h"
#include "city/city_figures.h"
#include "city/city_finance.h"
#include "city/city_health.h"
#include "city/city_message.h"
#include "city/city_warnings.h"
#include "city/map.h"
#include "city/ratings.h"
#include "das/das_types.h"
#include "figure/figure.h"
#include "figure/formation.h"
#include "figuretype/figure_tomb_robber.h"
#include "game/difficulty.h"
#include "game/game_events.h"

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

        static int32_t building_criminal_active(building& b) {
            const auto* house = b.dcast_house();
            return house ? house->runtime_data().criminal_active : 0;
        }

        static void building_set_criminal_active(building& b, int32_t value) {
            if (auto* house = b.dcast_house()) {
                house->runtime_data().criminal_active = (uint8_t)value;
            }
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
        static void steal_from_treasury(int32_t amount) { city_finance().process_stolen(amount); }
        static void record_stolen(int32_t amount) { city_finance().record_stolen(amount); }
        static void count_crime() { city_finance().crimes_this_month++; }
        static void record_criminal() { city_ratings().monument_record_criminal(); }
        static bool tombs_attract_robbers() { return figure_tomb_robber::og_possible(); }
        static tile2i city_exit_point() { return city_map().exit_point; }

        static void send_city_warning(const char* id) { events::emit(event_city_warning{id ? id : ""}); }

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
    addExtern<DAS_BIND_FUN(B::building_criminal_active)>(module, lib, ".`criminal_active", read,
      "B::building_criminal_active")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_set_criminal_active)>(module, lib, ".`criminal_active`clone",
      SideEffects::modifyArgument, "B::building_set_criminal_active")
      ->args({"b", "value"});
    addExtern<DAS_BIND_FUN(B::building_hsize)>(module, lib, ".`hsize", read, "B::building_hsize")->args({"b"});
    addExtern<DAS_BIND_FUN(B::infect_house)>(module, lib, "infect_house", change, "B::infect_house")->args({"b"});
    addExtern<DAS_BIND_FUN(B::count_rioter)>(module, lib, "count_rioter", change, "B::count_rioter")->args({"f"});
    addExtern<DAS_BIND_FUN(B::head_to_riot_target)>(module, lib, "head_to_riot_target", change,
      "B::head_to_riot_target")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::robber_steal_percent)>(module, lib, "robber_steal_percent", read,
      "B::robber_steal_percent");
    addExtern<DAS_BIND_FUN(B::taxes_this_year)>(module, lib, "taxes_this_year", read, "B::taxes_this_year");
    addExtern<DAS_BIND_FUN(B::steal_from_treasury)>(module, lib, "steal_from_treasury", act, "B::steal_from_treasury")
      ->args({"amount"});
    addExtern<DAS_BIND_FUN(B::record_stolen)>(module, lib, "record_stolen", act, "B::record_stolen")->args({"amount"});
    addExtern<DAS_BIND_FUN(B::count_crime)>(module, lib, "count_crime", act, "B::count_crime");
    addExtern<DAS_BIND_FUN(B::record_criminal)>(module, lib, "record_criminal", act, "B::record_criminal");
    addExtern<DAS_BIND_FUN(B::tombs_attract_robbers)>(module, lib, "tombs_attract_robbers", read,
      "B::tombs_attract_robbers");
    addExtern<DAS_BIND_FUN(B::city_exit_point), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "city_exit_point", read,
      "B::city_exit_point");
    addExtern<DAS_BIND_FUN(B::send_city_warning)>(module, lib, "send_city_warning", act, "B::send_city_warning")
      ->args({"id"});
    addExtern<DAS_BIND_FUN(B::send_city_message)>(module, lib, "send_city_message", act, "B::send_city_message")
      ->args({"popup", "id", "amount", "tile"});
}

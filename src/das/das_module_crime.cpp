#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_house.h"
#include "city/city_figures.h"
#include "city/city_health.h"
#include "das/das_types.h"
#include "figure/figure.h"
#include "figure/formation.h"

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
    };

} // namespace

void das_bind_crime(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_crime_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;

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
    addExtern<DAS_BIND_FUN(B::building_hsize)>(module, lib, ".`hsize", read, "B::building_hsize")->args({"b"});
    addExtern<DAS_BIND_FUN(B::infect_house)>(module, lib, "infect_house", change, "B::infect_house")->args({"b"});
    addExtern<DAS_BIND_FUN(B::count_rioter)>(module, lib, "count_rioter", change, "B::count_rioter")->args({"f"});
    addExtern<DAS_BIND_FUN(B::head_to_riot_target)>(module, lib, "head_to_riot_target", change,
      "B::head_to_riot_target")
      ->args({"f"});
}

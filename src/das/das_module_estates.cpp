#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building.h"
#include "building/building_water_lift.h"
#include "city/buildings.h"
#include "das/das_types.h"
#include "game/difficulty.h"
#include "grid/water.h"

namespace {

    struct das_estate_bindings {
        static void building_track(building& b, bool active) { city_building_stats().track_building(b, active); }

        static int32_t tracked_buildings(e_building_type type) {
            return (int32_t)city_building_stats().track_buildings(type).size();
        }

        static int32_t tracked_building(e_building_type type, int32_t index) {
            const auto& ids = city_building_stats().track_buildings(type);
            return index >= 0 && index < (int32_t)ids.size() ? (int32_t)ids[index] : 0;
        }

        static int32_t mansion_enemy_theft_percent() { return difficulty().mansion_enemy_theft_pct(); }

        static void building_count(building& b, bool active) { city_building_stats().increase_count(b.type, active); }

        static void building_place_water_tiles(building& b, int32_t image) {
            map_water_add_building(b.id, b.tile, b.size, image);
        }

        static void water_lift_update_tiles(building& b) {
            if (auto* lift = b.dcast_water_lift()) {
                lift->update_inout_tiles();
            }
        }
    };

} // namespace

void das_bind_estates(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_estate_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;

    addExtern<DAS_BIND_FUN(B::building_track)>(module, lib, "track_building", change, "B::building_track")
      ->args({"b", "active"});
    addExtern<DAS_BIND_FUN(B::tracked_buildings)>(module, lib, "tracked_buildings", read, "B::tracked_buildings")
      ->args({"type"});
    addExtern<DAS_BIND_FUN(B::tracked_building)>(module, lib, "tracked_building", read, "B::tracked_building")
      ->args({"type", "index"});
    addExtern<DAS_BIND_FUN(B::mansion_enemy_theft_percent)>(module, lib, "mansion_enemy_theft_percent", read,
      "B::mansion_enemy_theft_percent");
    addExtern<DAS_BIND_FUN(B::building_count)>(module, lib, "count_building", change, "B::building_count")
      ->args({"b", "active"});
    addExtern<DAS_BIND_FUN(B::building_place_water_tiles)>(module, lib, "place_water_tiles", change,
      "B::building_place_water_tiles")
      ->args({"b", "image"});
    addExtern<DAS_BIND_FUN(B::water_lift_update_tiles)>(module, lib, "update_water_lift_tiles", change,
      "B::water_lift_update_tiles")
      ->args({"b"});
}

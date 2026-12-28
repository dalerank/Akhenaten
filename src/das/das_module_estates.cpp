#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building.h"
#include "building/building_temple_complex.h"
#include "building/building_water_lift.h"
#include "building/construction/build_planner.h"
#include "building/planner_preview.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "das/das_types.h"
#include "game/difficulty.h"
#include "game/undo.h"
#include "grid/building_tiles.h"
#include "grid/image.h"
#include "grid/terrain.h"
#include "grid/tiles.h"
#include "grid/water.h"

MAKE_TYPE_FACTORY(PlannerPreview, das_planner_preview);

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

        static das::int2 temple_site_offset(int32_t orientation) {
            const vec2i offset = building_temple_complex::site_offset(orientation);
            return das::int2(offset.x, offset.y);
        }

        static building* building_add_part(building& previous, e_building_type type, const tile2i& tile,
          int32_t orientation, int32_t size) {
            building* part = city_buildings().create(type, tile, orientation);
            game_undo_add_building(part);
            part->size = size;
            part->prev_part_building_id = previous.id;
            previous.next_part_building_id = part->id;
            return part;
        }

        static building* building_next_part(building& b) {
            return b.next_part_building_id > 0 ? building_get(b.next_part_building_id) : nullptr;
        }
        static building* building_main_part(building& b) { return b.main(); }
        static void building_turn(building& b, int32_t orientation) { b.dcast()->update_map_orientation(orientation); }
        static void building_place_part(building& b, const tile2i& tile, int32_t size, int32_t image) {
            map_building_tiles_add(b.id, tile, size, image, TERRAIN_BUILDING);
        }

        static void tile_set_image(const tile2i& tile, int32_t image) { map_image_set(tile, image); }
        static void tile_clear_building(const tile2i& tile) { map_building_tile_clear_at(tile.grid_offset(), 0); }
        static void update_empty_land(const tile2i& tmin, const tile2i& tmax) {
            map_tiles_update_region_empty_land(true, tmin, tmax);
        }

        static void preview_set_tile_image(das_planner_preview& p, das::int2 place, int32_t image) {
            p.planner.set_tile_image(place.y, place.x, image);
        }
    };

} // namespace

void das_bind_estates(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_estate_bindings;
    const auto read = SideEffects::accessExternal;
    const auto write = SideEffects::modifyExternal;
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

    addExtern<DAS_BIND_FUN(B::temple_site_offset)>(module, lib, "temple_site_offset", SideEffects::none,
      "B::temple_site_offset")
      ->args({"orientation"});
    addExtern<DAS_BIND_FUN(B::building_add_part)>(module, lib, "add_building_part", change, "B::building_add_part")
      ->args({"previous", "type", "tile", "orientation", "size"});
    addExtern<DAS_BIND_FUN(B::building_next_part)>(module, lib, "next_part", read, "B::building_next_part")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_main_part)>(module, lib, "main_part", read, "B::building_main_part")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_turn)>(module, lib, "update_map_orientation", change, "B::building_turn")
      ->args({"b", "orientation"});
    addExtern<DAS_BIND_FUN(B::building_place_part)>(module, lib, "place_part", change, "B::building_place_part")
      ->args({"b", "tile", "size", "image"});
    addExtern<DAS_BIND_FUN(B::tile_set_image)>(module, lib, "set_image", write, "B::tile_set_image")
      ->args({"tile", "image"});
    addExtern<DAS_BIND_FUN(B::tile_clear_building)>(module, lib, "clear_building_tile", write, "B::tile_clear_building")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::update_empty_land)>(module, lib, "update_empty_land", write, "B::update_empty_land")
      ->args({"tmin", "tmax"});
    addExtern<DAS_BIND_FUN(B::preview_set_tile_image)>(module, lib, "set_tile_image", change,
      "B::preview_set_tile_image")
      ->args({"p", "place", "image"});
}

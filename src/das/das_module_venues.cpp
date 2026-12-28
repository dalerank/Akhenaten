#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building.h"
#include "city/buildings.h"
#include "core/random.h"
#include "das/das_types.h"
#include "game/simulation_time.h"
#include "grid/building.h"
#include "grid/building_tiles.h"
#include "grid/grid.h"
#include "grid/image.h"
#include "grid/orientation.h"
#include "grid/property.h"
#include "grid/road_network.h"
#include "grid/terrain.h"

DAS_BASE_BIND_ENUM_FACTORY(e_venue_mode_orientation, "VenueModeOrientation")
DAS_BASE_BIND_ENUM_CAST(e_venue_mode_orientation, "VenueModeOrientation")

namespace {

    struct das_venue_bindings {
        static tile2i tile_at_offset(int32_t grid_offset) {
            const tile2i tile(grid_offset);
            return tile2i(tile.x(), tile.y());
        }

        static int32_t tile_road_network(const tile2i& tile) { return tile.valid() ? map_road_network_get(tile) : 0; }

        static bool tile_fits(const tile2i& tile, int32_t size) { return map_grid_is_inside(tile, size) != 0; }
        static void tile_set_image(const tile2i& tile, int32_t image) { map_image_set(tile, image); }
        static void tile_set_building(const tile2i& tile, const building& b) {
            map_building_set(tile.grid_offset(), b.id);
        }
        static void tile_clear_constructing(const tile2i& tile) { map_property_clear_constructing(tile); }

        static int32_t tile_venue_map_orientation(const tile2i& tile, e_venue_mode_orientation mode) {
            int orientation = 0;
            map_orientation_for_venue(tile.x(), tile.y(), mode, &orientation);
            return orientation;
        }

        static int32_t view_orientation() { return map_view_orientation(); }

        static void building_place_part(const building& b, const tile2i& tile, int32_t size, int32_t image) {
            map_building_tiles_add(b.id, tile, size, image, TERRAIN_BUILDING);
        }

        static int32_t pavilion_play_roll(const building& b) {
            return (int32_t)(random_hash(simtime().absolute_day(true), b.id, RANDOM_SALT_PAVILION_PLAY) % 10);
        }

        static void count_active(e_building_type type) { city_building_stats().increase_active(type); }
    };

} // namespace

void das_bind_venues(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_venue_bindings;
    const auto read = SideEffects::accessExternal;
    const auto write = SideEffects::modifyExternal;

    addExtern<DAS_BIND_FUN(B::tile_at_offset), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "tile_at_offset", read,
      "B::tile_at_offset")
      ->args({"grid_offset"});
    addExtern<DAS_BIND_FUN(B::tile_road_network)>(module, lib, ".`road_network", read, "B::tile_road_network")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_fits)>(module, lib, "fits", read, "B::tile_fits")->args({"tile", "size"});
    addExtern<DAS_BIND_FUN(B::tile_set_image)>(module, lib, "set_image", write, "B::tile_set_image")
      ->args({"tile", "image"});
    addExtern<DAS_BIND_FUN(B::tile_set_building)>(module, lib, "set_building", write, "B::tile_set_building")
      ->args({"tile", "b"});
    addExtern<DAS_BIND_FUN(B::tile_clear_constructing)>(module, lib, "clear_constructing", write,
      "B::tile_clear_constructing")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_venue_map_orientation)>(module, lib, "venue_map_orientation", read,
      "B::tile_venue_map_orientation")
      ->args({"tile", "mode"});
    addExtern<DAS_BIND_FUN(B::view_orientation)>(module, lib, "view_orientation", read, "B::view_orientation");
    addExtern<DAS_BIND_FUN(B::building_place_part)>(module, lib, "place_part", write, "B::building_place_part")
      ->args({"b", "tile", "size", "image"});
    addExtern<DAS_BIND_FUN(B::pavilion_play_roll)>(module, lib, "pavilion_play_roll", read, "B::pavilion_play_roll")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::count_active)>(module, lib, "count_active", write, "B::count_active")->args({"type"});
}

#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_farm.h"
#include "building/building_house.h"
#include "city/city_figures.h"
#include "city/city_floods.h"
#include "city/city_plagues.h"
#include "core/log.h"
#include "das/das_types.h"
#include "figuretype/figure_homeless.h"
#include "game/game_events.h"
#include "grid/grid.h"
#include "grid/road_access.h"
#include "grid/terrain.h"
#include "grid/water.h"
#include "scenario/scenario.h"

MAKE_TYPE_FACTORY(Plagues, city_plagues_t);

namespace {

    struct das_nature_bindings {
        static void figure_fly_to(figure& f, const tile2i& tile, int32_t offset) {
            f.cc_coords.x += offset;
            f.cc_coords.y += offset;
            f.destination_tile = tile;
            f.set_cross_country_direction(f.cc_coords.x, f.cc_coords.y, 15 * tile.x() + offset, 15 * tile.y() + offset,
              true);
        }

        static void figure_settle_wreck(figure& f) {
            f.map_figure_remove();
            const water_dest spot = map_water_find_shipwreck_tile(f);
            if (spot.found) {
                f.tile = spot.tile;
                f.cc_coords.x = 15 * f.tile.x() + 7;
                f.cc_coords.y = 15 * f.tile.y() + 7;
            }
            f.map_figure_add();
        }

        static tile2i river_entry() { return scenario().map.river_entry_point; }
        static tile2i river_exit() { return scenario().map.river_exit_point; }
        static void figure_set_resource(figure& f, int32_t resource) { f.set_resource((e_resource)resource); }

        static city_plagues_t& plagues() { return city_plagues(); }
        static int32_t flood_season_month() { return floods().season_month; }
        static void play_soundtrack(const char* key) { events::emit(event_sound_track{key ? key : ""}); }
        static void log_info(const char* text) { logs::info("%s", text ? text : ""); }

        static tile2i closest_road_to(const tile2i& tile, int32_t radius) {
            const tile2i road = map_closest_road_within_radius(tile, 1, radius);
            return tile2i(road.x(), road.y());
        }

        static tile2i nearest_terrain(const tile2i& from, int32_t terrain, int32_t rings) {
            static constexpr int dx[4] = {1, 0, -1, 0};
            static constexpr int dy[4] = {0, 1, 0, -1};
            for (int ring = 0; ring <= rings; ring++) {
                int x = from.x() - ring;
                int y = from.y() - ring;
                for (int side = 0; side < 4; side++) {
                    for (int i = 0; i < 2 * ring + 1; i++) {
                        const tile2i t(x, y);
                        if (
                          map_grid_is_inside(t, 1) && map_terrain_is(t, terrain) && !map_terrain_is(t, TERRAIN_DIKE)) {
                            return t;
                        }
                        x += dx[side];
                        y += dy[side];
                    }
                    x -= dx[side];
                    y -= dy[side];
                }
            }
            return tile2i::invalid;
        }

        static bool figure_route_add(figure& f) {
            f.figure_route_add();
            return f.routing_path_id > 0;
        }

        static void figure_roam_from(figure& f, building& b) {
            f.set_home(b.id);
            f.init_roaming_from_building(b.figure_roam_direction);
            b.figure_roam_direction = b.figure_roam_direction + 2 > 6 ? 0 : b.figure_roam_direction + 2;
        }
        static void figure_restart_animation(figure& f) { f.animctx.restart(); }

        static int32_t figure_animation_image(const figure& f) {
            return f.animctx.start_frame() + f.animctx.current_frame();
        }

        static bool building_slot_holds(const building& b, e_building_slot slot, const figure& f) {
            return b.has_figure(slot, f.id);
        }

        static void building_fill_slot(building& b, e_building_slot slot, const figure& f) { b.set_figure(slot, f.id); }

        static void farm_update_tiles(building& b) {
            if (auto* farm = b.dcast_farm()) {
                farm->update_tiles_image();
            }
        }

        static void farm_dismiss_laborer(building& b) {
            auto* farm = b.dcast_farm();
            if (!farm || b.num_workers <= 0) {
                return;
            }
            auto& d = farm->runtime_data();
            d.labor_days_left = 0;
            b.num_workers = 0;
            figure* laborer = figure_get(d.worker_id);
            if (d.worker_id && laborer->is_alive() && laborer->type == FIGURE_LABORER) {
                laborer->poof();
            }
            d.worker_id = 0;
        }

        static bool building_is_lived_in(const building& b) {
            const auto* house = const_cast<building&>(b).dcast_house();
            return house && house->is_valid() && house->hsize();
        }

        static void house_infest(building& b, int32_t days) {
            auto* house = b.dcast_house();
            auto& d = house->runtime_data();
            events::emit(event_create_homeless{b.tile, house->house_population(), SOURCE_LOCATION});
            d.population = 0;
            d.frog_infest_days = (uint8_t)days;
        }
    };

} // namespace

namespace das {

    struct PlaguesAnnotation : ManagedStructureAnnotation<city_plagues_t, false, false> {
        PlaguesAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Plagues", ml) {
            addField<DAS_BIND_MANAGED_FIELD(locusts_countdown)>("locusts_countdown", "locusts_countdown");
            addField<DAS_BIND_MANAGED_FIELD(frogs_countdown)>("frogs_countdown", "frogs_countdown");
            addField<DAS_BIND_MANAGED_FIELD(mummies_max)>("mummies_max", "mummies_max");
        }
    };

} // namespace das

void das_bind_nature(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_nature_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    const auto change_external = SideEffects::modifyExternal;

    module.addAnnotation(new PlaguesAnnotation(lib));
    addConstant(module, "MOVE_DEEPWATER", (int32_t)EMOVE_DEEPWATER);
    addConstant(module, "DIR_BOTTOM_LEFT", (int32_t)DIR_4_BOTTOM_LEFT);
    addConstant(module, "FIGURE_FLAG_CRIMINAL", (int32_t)e_figure_flag_criminal);

    addExtern<DAS_BIND_FUN(B::figure_fly_to)>(module, lib, "fly_to", change, "B::figure_fly_to")
      ->args({"f", "tile", "offset"});
    addExtern<DAS_BIND_FUN(B::figure_settle_wreck)>(module, lib, "settle_wreck", change, "B::figure_settle_wreck")
      ->args({"f"});

    addExtern<DAS_BIND_FUN(B::river_entry), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "river_entry", read,
      "B::river_entry");
    addExtern<DAS_BIND_FUN(B::river_exit), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "river_exit", read,
      "B::river_exit");
    addExtern<DAS_BIND_FUN(B::figure_set_resource)>(module, lib, "set_resource", SideEffects::modifyArgument,
      "B::figure_set_resource")
      ->args({"f", "resource"});

    addExtern<DAS_BIND_FUN(B::plagues), SimNode_ExtFuncCallRef>(module, lib, "plagues", change_external, "B::plagues");
    addExtern<DAS_BIND_FUN(B::flood_season_month)>(module, lib, "flood_season_month", read, "B::flood_season_month");
    addExtern<DAS_BIND_FUN(B::play_soundtrack)>(module, lib, "play_soundtrack", change_external, "B::play_soundtrack")
      ->args({"key"});
    addExtern<DAS_BIND_FUN(B::log_info)>(module, lib, "log_info", change_external, "B::log_info")->args({"text"});
    addExtern<DAS_BIND_FUN(B::closest_road_to), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "closest_road", read,
      "B::closest_road_to")
      ->args({"tile", "radius"});
    addExtern<DAS_BIND_FUN(B::nearest_terrain), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "nearest_terrain", read,
      "B::nearest_terrain")
      ->args({"from", "terrain", "rings"});

    addExtern<DAS_BIND_FUN(B::figure_route_add)>(module, lib, "route_add", change, "B::figure_route_add")->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_roam_from)>(module, lib, "roam_from", change, "B::figure_roam_from")
      ->args({"f", "b"});
    addExtern<DAS_BIND_FUN(B::figure_restart_animation)>(module, lib, "restart_animation", SideEffects::modifyArgument,
      "B::figure_restart_animation")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_animation_image)>(module, lib, "animation_image", read,
      "B::figure_animation_image")
      ->args({"f"});

    addExtern<DAS_BIND_FUN(B::building_slot_holds)>(module, lib, "slot_holds", read, "B::building_slot_holds")
      ->args({"b", "slot", "f"});
    addExtern<DAS_BIND_FUN(B::building_fill_slot)>(module, lib, "fill_slot", SideEffects::modifyArgument,
      "B::building_fill_slot")
      ->args({"b", "slot", "f"});
    addExtern<DAS_BIND_FUN(B::farm_update_tiles)>(module, lib, "update_farm_tiles", change, "B::farm_update_tiles")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::farm_dismiss_laborer)>(module, lib, "dismiss_laborer", change, "B::farm_dismiss_laborer")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_is_lived_in)>(module, lib, ".`is_lived_in", read, "B::building_is_lived_in")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::house_infest)>(module, lib, "infest", change, "B::house_infest")->args({"b", "days"});
}

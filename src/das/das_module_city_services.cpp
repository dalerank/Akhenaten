#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include <algorithm>

#include "building/building_house.h"
#include "building/building_storage_yard.h"
#include "city/city_architect_coverage.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "core/calc.h"
#include "das/das_types.h"
#include "figure/enemy_army.h"
#include "figure/figure.h"
#include "figuretype/figure_tomb_robber.h"
#include "grid/building.h"
#include "grid/random.h"
#include "grid/road_access.h"
#include "grid/routing/routing.h"

namespace {

    struct das_city_service_bindings {
        static constexpr int32_t NO_ROUTE = 10000;

        static int32_t roam_random_counter(const figure& f) { return f.roam_random_counter; }
        static void init_roaming(figure& f, int32_t direction) { f.init_roaming_from_building(direction); }

        static bool walk_to_building(figure& f, building& b, int32_t next_action, int32_t fail_action) {
            return f.do_gotobuilding(&b, true, TERRAIN_USAGE_ROADS, (short)next_action, (short)fail_action);
        }

        static bool city_is_threatened() {
            return city_figures().has_security_breach() || enemy_armies().total_enemy_formations() > 0;
        }

        static bool figure_is_enemy_soldier(figure& f) { return f.dcast()->dcast_enemy() && !f.is_boat(); }

        static figure* figure_nearby_hostile(figure& f, int32_t max_distance) {
            const nearby_result found = f.is_nearby(NEARBY_HOSTILE, max_distance);
            return (found.fid > 0 && found.distance <= max_distance) ? figure_get(found.fid) : nullptr;
        }

        static bool arrest_tomb_robber(figure& f) {
            auto* robber = (f.type == FIGURE_TOMB_ROBER) ? f.dcast<figure_tomb_robber>() : nullptr;
            return robber && robber->arrest();
        }

        static bool figure_target_alive(figure& f) { return f.target_is_alive(); }

        static void figure_follow_target(figure& f) {
            f.destination_tile = figure_get(f.target_figure_id)->tile;
            f.route_remove();
        }

        static building* figure_destination_yard(figure& f) {
            building* yard = f.has_destination() ? f.destination() : nullptr;
            return (yard && yard->dcast_storage_yard()) ? yard : nullptr;
        }

        static void building_queue_weapons(building& b, const building& station) {
            building_storage_yard* yard = b.dcast_storage_yard();
            if (!yard) {
                return;
            }
            auto& requests = yard->runtime_data().police_station_weapon_requests;
            if (std::find(requests.begin(), requests.end(), station.id) != requests.end()) {
                return;
            }
            const auto free_place = std::find(requests.begin(), requests.end(), 0);
            if (free_place != requests.end()) {
                *free_place = station.id;
            }
        }

        static int32_t tile_grid_offset(const tile2i& tile) { return tile.grid_offset(); }
        static int32_t tile_random(const tile2i& tile) { return map_random_get(tile); }
        static int32_t tile_damage(const tile2i& tile) { return map_get_building_damage(tile); }
        static void tile_set_damage(const tile2i& tile, int32_t value) {
            map_building_damage_set(tile.grid_offset(), value);
        }
        static int32_t tile_distance(const tile2i& a, const tile2i& b) { return calc_maximum_distance(a, b); }

        static tile2i tile_closest_road(const tile2i& tile, int32_t size, int32_t radius) {
            const tile2i road = map_closest_road_within_radius(tile, size, radius);
            return tile2i(road.x(), road.y());
        }

        static int32_t tile_first_reachable(const tile2i& tile, const das::TArray<int32_t>& offsets) {
            return routing().citizen_find_first_of_any(tile, (const int*)offsets.data, (int)offsets.size) - 1;
        }

        static void architect_visit(const tile2i& tile, int32_t radius) {
            city_architect_coverage().visit(tile, radius);
        }

        static void each_building(const das::TBlock<void, building&>& block, das::Context* context,
          das::LineInfoArg* at) {
            buildings_valid_do([&](building& b) { das::das_invoke<void>::invoke<building&>(context, at, block, b); });
        }

        static void each_building_of_type(e_building_type type, const das::TBlock<void, building&>& block,
          das::Context* context, das::LineInfoArg* at) {
            buildings_valid_do([&](building& b) { das::das_invoke<void>::invoke<building&>(context, at, block, b); },
              type);
        }

        static int32_t closest_route(building& home, e_building_type first, e_building_type last,
          const das::TBlock<int32_t, building&>& weight, das::Context* context, das::LineInfoArg* at) {
            int32_t found = NO_ROUTE;
            return city_buildings().closest_route(
              home,
              [&](building& b) {
                  if (b.type < first || b.type > last) {
                      return false;
                  }
                  found = das::das_invoke<int32_t>::invoke<building&>(context, at, weight, b);
                  return found < NO_ROUTE;
              },
              [&](building&) { return found; });
        }

        static bool building_touches_road(const building& b) { return map_has_road_access(b.tile, b.size); }
        static bool building_damage_proof(const building& b) { return !!b.damage_proof; }

        static void building_set_slot_figure(building& b, e_building_slot slot, const figure& f) {
            b.set_figure(slot, f.id);
        }

        static void building_set_bad_noble_teeth(building& b, int32_t value) {
            if (auto* house = b.dcast_house()) {
                house->runtime_data().nobles_with_bad_teeth = (uint8_t)value;
            }
        }

        static void building_note_tax_collector(building& b, const building& office, int32_t coverage) {
            if (auto* house = b.dcast_house()) {
                house->runtime_data().tax_collector_id = office.id;
                house->runtime_data().tax_coverage = (uint8_t)coverage;
            }
        }
    };

} // namespace

void das_bind_city_services(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_city_service_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    const auto change_external = SideEffects::modifyExternal;

    addConstant(module, "NO_ROUTE", (int32_t)B::NO_ROUTE);

    addExtern<DAS_BIND_FUN(B::roam_random_counter)>(module, lib, ".`roam_random_counter", read,
      "B::roam_random_counter")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::init_roaming)>(module, lib, "init_roaming", change, "B::init_roaming")
      ->args({"f", "direction"});
    addExtern<DAS_BIND_FUN(B::walk_to_building)>(module, lib, "walk_to_building", change, "B::walk_to_building")
      ->args({"f", "b", "next_action", "fail_action"});

    addExtern<DAS_BIND_FUN(B::city_is_threatened)>(module, lib, "city_is_threatened", read, "B::city_is_threatened");
    addExtern<DAS_BIND_FUN(B::figure_is_enemy_soldier)>(module, lib, ".`is_enemy_soldier", read,
      "B::figure_is_enemy_soldier")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_nearby_hostile)>(module, lib, "nearby_hostile", read, "B::figure_nearby_hostile")
      ->args({"f", "max_distance"});
    addExtern<DAS_BIND_FUN(B::arrest_tomb_robber)>(module, lib, "arrest_tomb_robber", change, "B::arrest_tomb_robber")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_target_alive)>(module, lib, ".`target_alive", read, "B::figure_target_alive")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_follow_target)>(module, lib, "follow_target", change, "B::figure_follow_target")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_destination_yard)>(module, lib, ".`destination_yard", read,
      "B::figure_destination_yard")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::building_queue_weapons)>(module, lib, "queue_weapons", SideEffects::modifyArgument,
      "B::building_queue_weapons")
      ->args({"b", "station"});

    addExtern<DAS_BIND_FUN(B::tile_grid_offset)>(module, lib, ".`grid_offset", SideEffects::none, "B::tile_grid_offset")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_random)>(module, lib, ".`random", read, "B::tile_random")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_damage)>(module, lib, ".`damage", read, "B::tile_damage")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_set_damage)>(module, lib, "set_damage", change_external, "B::tile_set_damage")
      ->args({"tile", "value"});
    addExtern<DAS_BIND_FUN(B::tile_distance)>(module, lib, "distance_to", SideEffects::none, "B::tile_distance")
      ->args({"a", "b"});
    addExtern<DAS_BIND_FUN(B::tile_closest_road), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "closest_road", read,
      "B::tile_closest_road")
      ->args({"tile", "size", "radius"});
    addExtern<DAS_BIND_FUN(B::tile_first_reachable)>(module, lib, "first_reachable", change_external,
      "B::tile_first_reachable")
      ->args({"tile", "offsets"});
    addExtern<DAS_BIND_FUN(B::architect_visit)>(module, lib, "architect_visit", change_external, "B::architect_visit")
      ->args({"tile", "radius"});

    addExtern<DAS_BIND_FUN(B::each_building)>(module, lib, "each_building", change_external, "B::each_building")
      ->args({"block", "context", "at"});
    addExtern<DAS_BIND_FUN(B::each_building_of_type)>(module, lib, "each_building", change_external,
      "B::each_building_of_type")
      ->args({"type", "block", "context", "at"});
    addExtern<DAS_BIND_FUN(B::closest_route)>(module, lib, "closest_route", change, "B::closest_route")
      ->args({"home", "first", "last", "weight", "context", "at"});
    addExtern<DAS_BIND_FUN(B::building_touches_road)>(module, lib, ".`touches_road", read, "B::building_touches_road")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_damage_proof)>(module, lib, ".`damage_proof", read, "B::building_damage_proof")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_set_slot_figure)>(module, lib, "set_slot_figure", SideEffects::modifyArgument,
      "B::building_set_slot_figure")
      ->args({"b", "slot", "f"});
    addExtern<DAS_BIND_FUN(B::building_set_bad_noble_teeth)>(module, lib, ".`nobles_with_bad_teeth`clone",
      SideEffects::modifyArgument, "B::building_set_bad_noble_teeth")
      ->args({"b", "value"});
    addExtern<DAS_BIND_FUN(B::building_note_tax_collector)>(module, lib, "note_tax_collector",
      SideEffects::modifyArgument, "B::building_note_tax_collector")
      ->args({"b", "office", "coverage"});
}

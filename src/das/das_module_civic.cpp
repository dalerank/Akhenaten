#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_artisans_guild.h"
#include "building/building_house.h"
#include "building/building_impl.h"
#include "building/building_storage_yard.h"
#include "building/monument_mastaba_engine.h"
#include "building/monument_royal_tomb.h"
#include "building/monuments.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_health.h"
#include "city/city_resource.h"
#include "core/calc.h"
#include "core/hvector.h"
#include "das/das_types.h"
#include "empire/empire.h"
#include "figure/figure.h"
#include "figuretype/figure_worker.h"
#include "grid/building.h"
#include "grid/grid.h"

MAKE_TYPE_FACTORY(building_static_params, building_static_params);
DAS_BASE_BIND_ENUM_FACTORY(e_trade_status, "TradeStatus")
DAS_BASE_BIND_ENUM_CAST(e_trade_status, "TradeStatus")

namespace {

    struct das_civic_bindings {
        static bool could_import_resource(e_resource r) { return empire().can_import_resource(r, false); }
        static e_trade_status trade_status(e_resource r) { return city_resource().trade_status[r]; }
        static int32_t city_stored(e_resource r) { return city_resource().stored(r); }
        static int32_t count_total_industry(e_resource r) { return city_building_stats().count_industry_total(r); }

        static void add_mortuary_workers(int32_t amount) { city_health().add_mortuary_workers(amount); }

        static building* nearest_storage_yard(building& b, e_resource resource, int32_t above) {
            constexpr int far_away = 10000;
            building* nearest = nullptr;
            int min_distance = far_away;
            buildings_valid_do(
              [&](building& other) {
                  const auto* yard = other.dcast_storage_yard();
                  if (!yard || !other.has_road_access || other.distance_from_entry <= 0
                      || other.road_network_id != b.road_network_id || yard->amount(resource) <= above) {
                      return;
                  }
                  const int distance
                    = calc_distance_with_penalty(other.tile, b.tile, other.distance_from_entry, b.distance_from_entry);
                  if (distance < min_distance) {
                      min_distance = distance;
                      nearest = &other;
                  }
              },
              BUILDING_STORAGE_YARD);
            return nearest;
        }

        static int32_t count_adjacent_buildings(building& b, e_building_type type) {
            const building_id own_id = b.main()->id;
            hvector<building_id, 64> found;
            for (const auto& tile : map_grid_get_adjacent_tiles_sm(&b, 1)) {
                const building* part = building_get(map_building_at(tile));
                if (part->id <= 0 || part->state != BUILDING_STATE_VALID) {
                    continue;
                }
                const building* main = part->main();
                if (main && main->type == type && main->id != own_id
                    && std::find(found.begin(), found.end(), main->id) == found.end()) {
                    found.push_back(main->id);
                }
            }
            return (int32_t)found.size();
        }

        static void each_house(const das::TBlock<void, building&>& block, das::Context* context, das::LineInfoArg* at) {
            buildings_house_do([&](building_house* house) {
                das::das_invoke<void>::invoke<building&>(context, at, block, house->base);
            });
        }

        static void each_house_near(const tile2i& tile, int32_t radius, const das::TBlock<void, building&>& block,
          das::Context* context, das::LineInfoArg* at) {
            buildings_house_do([&](building_house* house) {
                if (calc_maximum_distance(tile, house->base.tile) <= radius) {
                    das::das_invoke<void>::invoke<building&>(context, at, block, house->base);
                }
            });
        }

        static bool building_has_nobles(building& b) {
            const auto* house = b.dcast_house();
            return house && house->is_nobles();
        }

        static int32_t building_bad_noble_teeth(building& b) {
            const auto* house = b.dcast_house();
            return house ? house->runtime_data().nobles_with_bad_teeth : 0;
        }

        static bool building_spawned_worker(const building& b) { return b.spawned_worker_this_month != 0; }
        static void building_set_spawned_worker(building& b, bool value) { b.spawned_worker_this_month = value; }

        static building* monument_in_radius(const tile2i& tile, int32_t radius, int32_t index) {
            const auto monuments = city_buildings().find_monuments_in_radius(tile, radius);
            return index >= 0 && index < (int32_t)monuments.size() ? building_get(monuments[index]) : nullptr;
        }

        static int32_t tile_distance_sq(const tile2i& a, const tile2i& b) {
            const int dx = b.x() - a.x();
            const int dy = b.y() - a.y();
            return dx * dx + dy * dy;
        }

        static bool monument_needs_workers(const building& b) {
            const building_monument* monument = const_cast<building&>(b).dcast_monument();
            return monument && monument->need_workers();
        }

        static int32_t monument_waiting_mason(building& b) { return monument_find_mason_waiting(&b); }

        static figure* building_create_figure_with_destination(building& b, e_figure_type type, building& destination,
          int32_t action, e_building_slot slot) {
            figure* f = b.dcast()->create_figure_with_destination(type, &destination, (e_figure_action)action, slot);
            return (f && f->id > 0) ? f : nullptr;
        }

        static void building_add_workers(building& b, const figure& f) { b.dcast()->add_workers(f.id); }
        static void building_remove_worker(building& b, const figure& f) { b.dcast()->remove_worker(f.id); }
        static building* find_artisan_site(e_resource material) {
            return building_artisans_guild::find_monument_task(material);
        }
        static bool is_royal_tomb(building& b) { return b.dcast_royal_tomb() != nullptr; }
        static bool assign_tomb_worker(building& b, figure& f) {
            auto* tomb = b.dcast_royal_tomb();
            return tomb && tomb->check_work_for_figure(f.type, f.id, true);
        }
        static bool work_on_tomb(building& b, figure& f) {
            auto* tomb = b.dcast_royal_tomb();
            return !tomb || tomb->work_tick(f);
        }
        static bool deliver_resource(building& b, e_resource resource, int32_t amount) {
            building_monument* monument = b.dcast_monument();
            return monument && monument->deliver_resource(resource, amount);
        }
        static building* work_camp_nearest_farm(const building& b) { return figure_worker::nearest_farm(b); }
        static void work_camp_spawn_laborer(building& b) { figure_worker::spawn_from_camp(b); }

        static void worker_assign_brick_delivery(figure& f, building& monument, int32_t mason_id) {
            figure_worker::assign_brick_delivery(f, monument, (figure_id)mason_id);
        }
    };

} // namespace

void das_bind_civic(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_civic_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    addExtern<DAS_BIND_FUN(B::could_import_resource)>(module, lib, "could_import_resource", read,
      "B::could_import_resource")
      ->args({"resource"});
    addExtern<DAS_BIND_FUN(B::trade_status)>(module, lib, "trade_status", read, "B::trade_status")->args({"resource"});
    addExtern<DAS_BIND_FUN(B::city_stored)>(module, lib, "city_stored", read, "B::city_stored")->args({"resource"});
    addExtern<DAS_BIND_FUN(B::count_total_industry)>(module, lib, "count_total_industry", read,
      "B::count_total_industry")
      ->args({"resource"});
    addExtern<DAS_BIND_FUN(B::add_mortuary_workers)>(module, lib, "add_mortuary_workers", SideEffects::modifyExternal,
      "B::add_mortuary_workers")
      ->args({"amount"});
    addExtern<DAS_BIND_FUN(B::nearest_storage_yard)>(module, lib, "nearest_storage_yard", read,
      "B::nearest_storage_yard")
      ->args({"b", "resource", "above"});
    addExtern<DAS_BIND_FUN(B::count_adjacent_buildings)>(module, lib, "count_adjacent_buildings", read,
      "B::count_adjacent_buildings")
      ->args({"b", "type"});
    addExtern<DAS_BIND_FUN(B::each_house)>(module, lib, "each_house", SideEffects::modifyExternal, "B::each_house")
      ->args({"block", "context", "at"});
    addExtern<DAS_BIND_FUN(B::each_house_near)>(module, lib, "each_house_near", SideEffects::modifyExternal,
      "B::each_house_near")
      ->args({"tile", "radius", "block", "context", "at"});
    addExtern<DAS_BIND_FUN(B::building_has_nobles)>(module, lib, ".`has_nobles", read, "B::building_has_nobles")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_bad_noble_teeth)>(module, lib, ".`nobles_with_bad_teeth", read,
      "B::building_bad_noble_teeth")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_spawned_worker)>(module, lib, ".`spawned_worker_this_month", read,
      "B::building_spawned_worker")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_set_spawned_worker)>(module, lib, ".`spawned_worker_this_month`clone",
      SideEffects::modifyArgument, "B::building_set_spawned_worker")
      ->args({"b", "value"});
    addExtern<DAS_BIND_FUN(B::monument_in_radius)>(module, lib, "monument_in_radius", read, "B::monument_in_radius")
      ->args({"tile", "radius", "index"});
    addExtern<DAS_BIND_FUN(B::tile_distance_sq)>(module, lib, "distance_sq", SideEffects::none, "B::tile_distance_sq")
      ->args({"a", "b"});
    addExtern<DAS_BIND_FUN(B::monument_needs_workers)>(module, lib, "monument_needs_workers", read,
      "B::monument_needs_workers")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::monument_waiting_mason)>(module, lib, "monument_waiting_mason", change,
      "B::monument_waiting_mason")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_create_figure_with_destination)>(module, lib, "create_figure_with_destination",
      change, "B::building_create_figure_with_destination")
      ->args({"b", "type", "destination", "action", "slot"});
    addExtern<DAS_BIND_FUN(B::building_add_workers)>(module, lib, "add_workers", change, "B::building_add_workers")
      ->args({"b", "f"});
    addExtern<DAS_BIND_FUN(B::building_remove_worker)>(module, lib, "remove_worker", change,
      "B::building_remove_worker")
      ->args({"b", "f"});
    addExtern<DAS_BIND_FUN(B::find_artisan_site)>(module, lib, "find_artisan_site", SideEffects::modifyExternal,
      "B::find_artisan_site")
      ->args({"material"});
    addExtern<DAS_BIND_FUN(B::is_royal_tomb)>(module, lib, ".`is_royal_tomb", read, "B::is_royal_tomb")->args({"b"});
    addExtern<DAS_BIND_FUN(B::assign_tomb_worker)>(module, lib, "assign_tomb_worker", change, "B::assign_tomb_worker")
      ->args({"b", "f"});
    addExtern<DAS_BIND_FUN(B::work_on_tomb)>(module, lib, "work_on_tomb", change, "B::work_on_tomb")->args({"b", "f"});
    addExtern<DAS_BIND_FUN(B::deliver_resource)>(module, lib, "deliver_resource", change, "B::deliver_resource")
      ->args({"b", "resource", "amount"});
    addExtern<DAS_BIND_FUN(B::work_camp_nearest_farm)>(module, lib, "work_camp_nearest_farm", read,
      "B::work_camp_nearest_farm")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::work_camp_spawn_laborer)>(module, lib, "work_camp_spawn_laborer", change,
      "B::work_camp_spawn_laborer")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::worker_assign_brick_delivery)>(module, lib, "assign_brick_delivery", change,
      "B::worker_assign_brick_delivery")
      ->args({"f", "monument", "mason_id"});
    addConstant(module, "LABORER_GOING_OUT", (int32_t)ACTION_9_LABORER_GOING_OUT);
}

#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_bricklayers_guild.h"
#include "building/building_garden.h"
#include "building/building_impl.h"
#include "building/building_stonemason_guild.h"
#include "building/monument_mastaba_engine.h"
#include "building/monuments.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_resource.h"
#include "das/das_types.h"
#include "empire/empire.h"
#include "figure/figure.h"
#include "figuretype/figure_worker.h"

MAKE_TYPE_FACTORY(building_static_params, building_static_params);
MAKE_TYPE_FACTORY(animations_t, animations_t);
DAS_BASE_BIND_ENUM_FACTORY(e_trade_status, "TradeStatus")
DAS_BASE_BIND_ENUM_CAST(e_trade_status, "TradeStatus")

namespace {

    struct das_civic_bindings {
        template <typename T>
        static void staff_tier(building_static_params& p, int32_t percent, int32_t figures) {
            auto& tiers = static_cast<typename T::static_params&>(p).staff_tiers;
            if (!tiers.full()) {
                tiers.push_back({(uint8_t)percent, (uint8_t)figures});
            }
        }

        static bool could_import_resource(e_resource r) { return empire().can_import_resource(r, false); }
        static e_trade_status trade_status(e_resource r) { return city_resource().trade_status[r]; }
        static int32_t city_stored(e_resource r) { return city_resource().stored(r); }
        static int32_t count_total_industry(e_resource r) { return city_building_stats().count_industry_total(r); }

        static animations_t& garden_variants(building_static_params& p, int32_t size) {
            auto& garden = static_cast<building_garden::static_params&>(p);
            return size >= 3 ? garden.variants3 : size == 2 ? garden.variants2 : garden.variants1;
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
    addExtern<DAS_BIND_FUN(B::staff_tier<building_stonemason_guild>)>(module, lib, "stonemason_staff_tier",
      SideEffects::modifyArgument, "B::staff_tier<building_stonemason_guild>")
      ->args({"p", "percent", "figures"});
    addExtern<DAS_BIND_FUN(B::staff_tier<building_bricklayers_guild>)>(module, lib, "bricklayer_staff_tier",
      SideEffects::modifyArgument, "B::staff_tier<building_bricklayers_guild>")
      ->args({"p", "percent", "figures"});
    addExtern<DAS_BIND_FUN(B::could_import_resource)>(module, lib, "could_import_resource", read,
      "B::could_import_resource")
      ->args({"resource"});
    addExtern<DAS_BIND_FUN(B::trade_status)>(module, lib, "trade_status", read, "B::trade_status")->args({"resource"});
    addExtern<DAS_BIND_FUN(B::city_stored)>(module, lib, "city_stored", read, "B::city_stored")->args({"resource"});
    addExtern<DAS_BIND_FUN(B::count_total_industry)>(module, lib, "count_total_industry", read,
      "B::count_total_industry")
      ->args({"resource"});
    addExtern<DAS_BIND_FUN(B::garden_variants), SimNode_ExtFuncCallRef>(module, lib, "garden_variants",
      SideEffects::modifyArgument, "B::garden_variants")
      ->args({"p", "size"});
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

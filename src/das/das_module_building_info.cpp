#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building.h"
#include "building/building_bazaar.h"
#include "building/building_dock.h"
#include "building/building_house.h"
#include "building/building_industry_office.h"
#include "building/building_shipyard.h"
#include "building/monuments.h"
#include "city/city_buildings.h"
#include "city/city_resource.h"
#include "das/das_types.h"
#include "grid/grid.h"

using house_data = building_house::runtime_data_t;
using shipyard_data = building_shipyard::runtime_data_t;

MAKE_TYPE_FACTORY(HouseData, house_data);
MAKE_TYPE_FACTORY(ShipyardData, shipyard_data);
MAKE_TYPE_FACTORY(model_house, model_house);

namespace {

    struct das_building_info_bindings {
        static building_house* house(const building& b) { return const_cast<building&>(b).dcast_house(); }

        static house_data* data_of_house(const building& b) {
            building_house* h = house(b);
            return h ? &h->runtime_data() : nullptr;
        }
        template <auto Field>
        static int32_t house_value(const house_data& h) {
            return (int32_t)(h.*Field);
        }
        static int32_t house_level(const building& b) {
            const building_house* h = house(b);
            return h ? h->house_level() : 0;
        }
        static int32_t house_room(const building& b) {
            const building_house* h = house(b);
            return h ? h->population_room() : 0;
        }
        static const model_house& house_model(int32_t level) { return building_house::get_model(level); }

        static int32_t influence_value(const building& b) { return b.des_influence.value; }
        static int32_t influence_step(const building& b) { return b.des_influence.step_size; }
        static int32_t influence_radius(const building& b) { return b.des_influence.radius; }
        static int32_t well_access(const building& b) { return b.has_well_access; }
        static int32_t desirability(const building& b) { return b.current_desirability; }

        static das::int4 tiles_around(const tile2i& tile, int32_t size, int32_t radius) {
            const grid_area area = map_grid_get_area(tile, size, radius);
            return {area.tmin_x, area.tmin_y, area.tmax_x, area.tmax_y};
        }

        static building_monument* monument(const building& b) {
            building* main = const_cast<building&>(b).main();
            return building_monument_is_alive(b) && b.is_monument() ? main->dcast_monument() : nullptr;
        }
        static bool monument_known(const building& b) { return monument(b) != nullptr; }
        static int32_t monument_stage(const building& b) {
            const building_monument* m = monument(b);
            return m ? m->runtime_data().phase : -99;
        }
        static int32_t monument_stages(const building& b) {
            const building_monument* m = monument(b);
            return m ? m->phases() : 0;
        }
        static int32_t monument_material_pct(const building& b) {
            const building_monument* m = monument(b);
            return m ? m->material_pct_min() : 100;
        }
        static bool monument_needs_stonemason(const building& b) {
            building_monument* m = monument(b);
            return m && m->need_stonemason();
        }
        static bool monument_has_free_spot(const building& b, e_figure_type type) {
            const building_monument* m = monument(b);
            return m && m->has_free_spot(type);
        }
        static tile2i monument_access_point(const building& b) {
            const building_monument* m = monument(b);
            return m ? m->access_point() : tile2i::invalid;
        }
        static int32_t monument_resource_need(const building& b, e_resource resource) {
            const building_monument* m = monument(b);
            return m ? m->needs_resource(resource) : 0;
        }
        static int32_t monument_resource_pct(const building& b, e_resource resource) {
            const building_monument* m = monument(b);
            return m ? m->resource_pct(resource) : 0;
        }
        static int32_t monument_workers(const building& b) {
            const building_monument* m = monument(b);
            return m ? m->workers_assigned() : 0;
        }
        static int32_t monument_worker_slots(const building& b) {
            const building_monument* m = monument(b);
            return m ? m->workers_slots() : 0;
        }
        static int32_t monument_workers_onsite(const building& b, e_figure_type type) {
            const building_monument* m = monument(b);
            return m ? m->workers_onsite(type) : 0;
        }

        static int32_t main_id(const building& b) { return b.main()->id; }

        static shipyard_data* shipyard(const building& b) {
            building_shipyard* s = const_cast<building&>(b).dcast_shipyard();
            return s ? &s->runtime_data() : nullptr;
        }

        static bool dock_accepts_any_goods(const building& b) {
            const building_dock* dock = const_cast<building&>(b).dcast_dock();
            return dock && dock->accepts_any_goods();
        }
        static bool dock_has_trade_ship(const building& b) {
            building_dock* dock = const_cast<building&>(b).dcast_dock();
            return dock && dock->runtime_data().trade_ship > 0;
        }

        static formation* formation_of(const building& b) {
            formation* f = b.formation_id > 0 ? formations().get(b.formation_id) : nullptr;
            return f && f->id && f->in_use ? f : nullptr;
        }

        static int32_t buildings_near(const tile2i& tile, e_building_type type, int32_t radius) {
            int32_t count = 0;
            buildings_valid_do([&](building& b) { count += b.tile.dist(tile) < radius ? 1 : 0; }, type);
            return count;
        }

        static int32_t managed_industry_count(const building& b) {
            auto* office = building_get_ex<building_industry_office>(b.id);
            return office ? (int32_t)city_buildings()
                              .find_manageable_industry_in_radius(b.tile, b.size, office->management_radius())
                              .size()
                          : 0;
        }

        static bool listed(const resource_list& goods, e_resource resource) {
            for (const auto& r : goods) {
                if (r.type == resource) {
                    return true;
                }
            }
            return false;
        }
        static bool resource_available(e_resource resource) {
            city_resource().determine_available();
            return listed(city_resource().available(), resource);
        }
        static bool food_available(e_resource resource) {
            city_resource().determine_available();
            return listed(city_resource().available_foods(), resource);
        }
        static bool market_good_available(e_resource resource) {
            city_resource().determine_available();
            return listed(city_resource().available_market_goods(), resource);
        }
        static bool bazaar_accepts(const building& b, int32_t resource) {
            const building_bazaar* bazaar = const_cast<building&>(b).dcast_bazaar();
            return bazaar && bazaar->res_accepted((e_resource)resource);
        }
        static bool dock_accepts(const building& b, int32_t resource) {
            const building_dock* dock = const_cast<building&>(b).dcast_dock();
            return dock && dock->is_trade_accepted((e_resource)resource);
        }
    };

} // namespace

namespace das {

    struct ShipyardDataAnnotation : ManagedStructureAnnotation<shipyard_data, false, false> {
        ShipyardDataAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("ShipyardData", ml) {
            addField<DAS_BIND_MANAGED_FIELD(process_type)>("process_type", "process_type");
            addField<DAS_BIND_MANAGED_FIELD(reparing)>("repairing", "reparing");
        }
    };

    template <auto Field>
    static void add_info_house_value(Module& module, ModuleLibrary& lib, const char* name) {
        addExtern<DAS_BIND_FUN(das_building_info_bindings::house_value<Field>)>(module, lib, name, SideEffects::none,
          "das_building_info_bindings::house_value")
          ->args({"house"});
    }

    template <typename FuncT, FuncT fn>
    static void add_building_info(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args) {
        addExtern<FuncT, fn>(module, lib, name, SideEffects::accessExternal, name)->args(args);
    }

} // namespace das

void das_bind_building_info(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_building_info_bindings;

    module.addAnnotation(new ShipyardDataAnnotation(lib));

    add_info_house_value<&house_data::fancy_bazaar_access>(module, lib, ".`fancy_bazaar_access");
    add_info_house_value<&house_data::water_supply>(module, lib, ".`water_supply");
    add_info_house_value<&house_data::house_happiness>(module, lib, ".`happiness");
    add_info_house_value<&house_data::no_space_to_expand>(module, lib, ".`no_space_to_expand");
    add_info_house_value<&house_data::frog_infest_days>(module, lib, ".`frog_infest_days");

    add_building_info<DAS_BIND_FUN(B::data_of_house)>(module, lib, ".`house", {"b"});
    add_building_info<DAS_BIND_FUN(B::house_level)>(module, lib, ".`house_level", {"b"});
    add_building_info<DAS_BIND_FUN(B::house_room)>(module, lib, ".`house_room", {"b"});
    addExtern<DAS_BIND_FUN(B::house_model), SimNode_ExtFuncCallRef>(module, lib, "house_model",
      SideEffects::accessExternal, "B::house_model")
      ->args({"level"});
    add_building_info<DAS_BIND_FUN(B::influence_value)>(module, lib, ".`influence_value", {"b"});
    add_building_info<DAS_BIND_FUN(B::influence_step)>(module, lib, ".`influence_step", {"b"});
    add_building_info<DAS_BIND_FUN(B::influence_radius)>(module, lib, ".`influence_radius", {"b"});
    add_building_info<DAS_BIND_FUN(B::well_access)>(module, lib, ".`has_well_access", {"b"});
    add_building_info<DAS_BIND_FUN(B::desirability)>(module, lib, ".`current_desirability", {"b"});
    add_building_info<DAS_BIND_FUN(B::tiles_around)>(module, lib, "tiles_around", {"tile", "size", "radius"});

    add_building_info<DAS_BIND_FUN(B::monument_known)>(module, lib, ".`has_monument", {"b"});
    add_building_info<DAS_BIND_FUN(B::monument_stage)>(module, lib, ".`monument_stage", {"b"});
    add_building_info<DAS_BIND_FUN(B::monument_stages)>(module, lib, ".`monument_stages", {"b"});
    add_building_info<DAS_BIND_FUN(B::monument_material_pct)>(module, lib, ".`monument_material_pct", {"b"});
    add_building_info<DAS_BIND_FUN(B::monument_needs_stonemason)>(module, lib, ".`monument_needs_stonemason", {"b"});
    add_building_info<DAS_BIND_FUN(B::monument_has_free_spot)>(module, lib, "monument_has_free_spot", {"b", "type"});
    addExtern<DAS_BIND_FUN(B::monument_access_point), SimNode_ExtFuncCallAndCopyOrMove>(module, lib,
      ".`monument_access_point", SideEffects::accessExternal, "B::monument_access_point")
      ->args({"b"});
    add_building_info<DAS_BIND_FUN(B::monument_resource_need)>(module, lib, "monument_resource_need",
      {"b", "resource"});
    add_building_info<DAS_BIND_FUN(B::monument_resource_pct)>(module, lib, "monument_resource_pct", {"b", "resource"});
    add_building_info<DAS_BIND_FUN(B::monument_workers)>(module, lib, ".`monument_workers", {"b"});
    add_building_info<DAS_BIND_FUN(B::monument_worker_slots)>(module, lib, ".`monument_worker_slots", {"b"});
    add_building_info<DAS_BIND_FUN(B::monument_workers_onsite)>(module, lib, "monument_workers_onsite", {"b", "type"});

    add_building_info<DAS_BIND_FUN(B::main_id)>(module, lib, ".`main_id", {"b"});
    add_building_info<DAS_BIND_FUN(B::shipyard)>(module, lib, ".`shipyard", {"b"});
    add_building_info<DAS_BIND_FUN(B::dock_accepts_any_goods)>(module, lib, ".`dock_accepts_any_goods", {"b"});
    add_building_info<DAS_BIND_FUN(B::dock_has_trade_ship)>(module, lib, ".`dock_has_trade_ship", {"b"});
    add_building_info<DAS_BIND_FUN(B::formation_of)>(module, lib, ".`formation", {"b"});
    add_building_info<DAS_BIND_FUN(B::buildings_near)>(module, lib, "buildings_near", {"tile", "type", "radius"});
    add_building_info<DAS_BIND_FUN(B::managed_industry_count)>(module, lib, ".`managed_industry_count", {"b"});
    add_building_info<DAS_BIND_FUN(B::resource_available)>(module, lib, "resource_available", {"resource"});
    add_building_info<DAS_BIND_FUN(B::food_available)>(module, lib, "food_available", {"resource"});
    add_building_info<DAS_BIND_FUN(B::market_good_available)>(module, lib, "market_good_available", {"resource"});
    add_building_info<DAS_BIND_FUN(B::bazaar_accepts)>(module, lib, "bazaar_accepts", {"b", "resource"});
    add_building_info<DAS_BIND_FUN(B::dock_accepts)>(module, lib, "dock_accepts", {"b", "resource"});
}

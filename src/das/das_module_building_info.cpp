#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building.h"
#include "building/building_bazaar.h"
#include "building/building_dock.h"
#include "building/building_house.h"
#include "building/building_shipyard.h"
#include "building/monument_alexandria_library.h"
#include "building/monument_caesareum.h"
#include "building/monument_mausoleum.h"
#include "building/monument_pharos_lighthouse.h"
#include "building/monument_pyramid.h"
#include "building/monument_royal_tomb.h"
#include "building/monument_sphinx.h"
#include "building/monument_sun_temple.h"
#include "building/monuments.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "city/city_resource.h"
#include "das/das_types.h"
#include "grid/grid.h"

using house_data = building_house::runtime_data_t;
using shipyard_data = building_shipyard::runtime_data_t;

struct monument_site_progress {
    int32_t stage = 0;
    int32_t status = 0;
    int32_t percent = 0;
    int32_t stonemasons = 0;
    int32_t stonemasons_waiting = 0;
    int32_t laborers = 0;
    int32_t carpenters = 0;
    int32_t artisans = 0;
    int32_t blocks_left = 0;
    int32_t rough_parts = 0;
    int32_t material = 0;
    int32_t material_total = 0;
    int32_t material_kind = RESOURCE_NONE;
    int32_t carpentry_pct = 0;
    int32_t masonry_pct = 0;
    int32_t stage_text = 0;
    bool courtyard_done = false;
    bool walls_done = false;
    int32_t tomb_size = 0;
    int32_t lamps = 0;
    bool dark = false;
    bool wants_stonemason = false;
    bool wants_artisan = false;
    bool preexisting = false;
    bool goals_reached = false;
};

MAKE_TYPE_FACTORY(HouseData, house_data);
MAKE_TYPE_FACTORY(ShipyardData, shipyard_data);
MAKE_TYPE_FACTORY(MonumentProgress, monument_site_progress);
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

        static desirability_t::influence_t influence(const building& b) {
            return b.params().desirability.to_influence();
        }
        static int32_t influence_value(const building& b) { return influence(b).value; }
        static int32_t influence_step(const building& b) { return influence(b).step_size; }
        static int32_t influence_radius(const building& b) { return influence(b).radius; }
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

        static int32_t monument_variant(const building& b) {
            const building_monument* m = monument(b);
            return m ? m->runtime_data().variant : 0;
        }
        static bool monument_polishing(const building& b) {
            building_monument* m = monument(b);
            const building_pyramid* pyramid = m ? m->dcast_pyramid() : nullptr;
            return pyramid && pyramid->is_polishing();
        }

        static void read_progress(const building_sphinx& sphinx, monument_site_progress& p) {
            p.stage = sphinx.stage();
            sphinx.work_percentages(p.carpentry_pct, p.masonry_pct);
        }
        static void read_progress(const building_sun_temple& temple, monument_site_progress& p) {
            int slots[SUN_TEMPLE_PROGRESS_SLOTS] = {};
            p.percent = temple.get_progress(slots);
            p.status = slots[SUN_TEMPLE_PROGRESS_STATUS];
            p.stonemasons = slots[SUN_TEMPLE_PROGRESS_STONEMASONS];
            p.stonemasons_waiting = slots[SUN_TEMPLE_PROGRESS_STONEMASONS_WAITING];
            p.laborers = slots[SUN_TEMPLE_PROGRESS_LABORERS];
            p.carpenters = slots[SUN_TEMPLE_PROGRESS_CARPENTERS];
            p.material = slots[SUN_TEMPLE_PROGRESS_MATERIAL];
            p.material_total = slots[SUN_TEMPLE_PROGRESS_MATERIAL_TOTAL];
            const int walls = SUN_TEMPLE_FORECOURT_DONE | SUN_TEMPLE_ENCLOSURE_DONE;
            p.walls_done = (temple.work_flags() & walls) == walls;
            p.courtyard_done = temple.work_flags() & SUN_TEMPLE_COURTYARD_DONE;
        }
        static void read_progress(const building_mausoleum& mausoleum, monument_site_progress& p) {
            int slots[MAUSOLEUM_PROGRESS_SLOTS] = {};
            p.percent = mausoleum.get_progress(slots);
            p.status = slots[MAUSOLEUM_PROGRESS_STATUS];
            p.stonemasons = slots[MAUSOLEUM_PROGRESS_STONEMASONS];
            p.stonemasons_waiting = slots[MAUSOLEUM_PROGRESS_STONEMASONS_WAITING];
            p.laborers = slots[MAUSOLEUM_PROGRESS_LABORERS];
            p.carpenters = slots[MAUSOLEUM_PROGRESS_CARPENTERS];
            p.blocks_left = slots[MAUSOLEUM_PROGRESS_BLOCKS_LEFT];
            p.rough_parts = slots[MAUSOLEUM_PROGRESS_PARTS_BELOW_2];
            p.material = slots[MAUSOLEUM_PROGRESS_MATERIAL];
            p.material_total = slots[MAUSOLEUM_PROGRESS_MATERIAL_TOTAL];
        }
        static void read_progress(const building_caesareum& caesareum, monument_site_progress& p) {
            caesareum_progress report;
            p.percent = caesareum.get_progress(&report);
            p.stage = report.stage;
            p.stonemasons = report.stonemasons;
            p.stonemasons_waiting = report.stonemasons_waiting;
            p.laborers = report.laborers;
            p.carpenters = report.carpenters;
            p.material = report.material;
            p.material_kind = report.stage < building_caesareum::STAGE_GRANITE ? RESOURCE_MARBLE : RESOURCE_GRANITE;
        }
        static void read_progress(const building_alexandria_library& library, monument_site_progress& p) {
            int slots[LIBRARY_PROGRESS_SLOTS] = {};
            p.percent = library.get_progress(slots);
            p.stage = library.part_stage();
            p.carpenters = slots[LIBRARY_PROGRESS_CARPENTERS];
            p.material = slots[LIBRARY_PROGRESS_MATERIAL];
            p.material_total = slots[LIBRARY_PROGRESS_MATERIAL_TOTAL];
            p.material_kind = building_alexandria_library::material_for_stage(p.stage);
        }
        static void read_progress(const building_pharos_lighthouse& lighthouse, monument_site_progress& p) {
            building_pharos_lighthouse::progress_info report;
            p.percent = lighthouse.get_progress(&report);
            p.stage = report.stage;
            p.stonemasons = report.stonemasons;
            p.stonemasons_waiting = report.stonemasons_waiting;
            p.carpenters = report.carpenters;
            p.material = report.material;
            p.material_total = report.material_total;
            const auto& stages = lighthouse.lighthouse_params().stages;
            p.stage_text = p.stage < (int)stages.size() ? stages[p.stage].text : 0;
        }
        static void read_progress(const building_royal_tomb& tomb, monument_site_progress& p) {
            const auto report = tomb.get_progress();
            p.percent = report.percent;
            p.stonemasons = report.stonemasons;
            p.laborers = report.laborers;
            p.artisans = report.artisans;
            p.lamps = report.stock;
            p.tomb_size = building_royal_tomb::size_index(tomb.base.type);
            p.dark = tomb.is_idle();
            p.wants_stonemason = tomb.has_chamber_at(ROYAL_TOMB_STAGE_STONEMASONS, ROYAL_TOMB_STAGE_STONEMASONS);
            p.wants_artisan = tomb.has_chamber_at(ROYAL_TOMB_STAGE_STONEMASONS + 1, ROYAL_TOMB_STAGE_ARTISANS_LAST);
            p.preexisting = tomb.is_preexisting();
            p.goals_reached = building_royal_tomb::goals_reached();
        }
        static monument_site_progress monument_progress(const building& b) {
            monument_site_progress p;
            building_monument* m = monument(b);
            if (!m) {
                return p;
            }
            if (auto* sphinx = m->dcast_sphinx()) {
                read_progress(*sphinx, p);
            } else if (auto* temple = m->dcast_sun_temple()) {
                read_progress(*temple, p);
            } else if (auto* mausoleum = m->dcast_mausoleum()) {
                read_progress(*mausoleum, p);
            } else if (auto* caesareum = m->dcast_caesareum()) {
                read_progress(*caesareum, p);
            } else if (auto* library = m->dcast_alexandria_library()) {
                read_progress(*library, p);
            } else if (auto* lighthouse = m->dcast_pharos_lighthouse()) {
                read_progress(*lighthouse, p);
            } else if (auto* tomb = m->dcast_royal_tomb()) {
                read_progress(*tomb, p);
            }
            return p;
        }

        static bool figure_heading_to(e_figure_type type, e_building_type destination) {
            for (int i = 1; i < MAX_FIGURES; ++i) {
                figure* f = figure_get(i);
                const building* goal = f && f->is_alive() && f->type == type ? f->destination() : nullptr;
                if (goal && goal->type == destination) {
                    return true;
                }
            }
            return false;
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
        static const building_bazaar* bazaar_of(const building& b) { return const_cast<building&>(b).dcast_bazaar(); }
        static bool bazaar_accepts(const building& b, int32_t resource) {
            const building_bazaar* bazaar = bazaar_of(b);
            return bazaar && bazaar->res_accepted((e_resource)resource);
        }
        static bool bazaar_accepts_slot(const building& b, int32_t slot) {
            const building_bazaar* bazaar = bazaar_of(b);
            return bazaar && bazaar->idx_accepted((uint8_t)slot);
        }
        static int32_t bazaar_stock(const building& b, e_resource resource) {
            const building_bazaar* bazaar = bazaar_of(b);
            return bazaar ? bazaar->get_resource_amount(resource) : 0;
        }
        static int32_t bazaar_slot_stock(const building& b, int32_t slot) {
            const building_bazaar* bazaar = bazaar_of(b);
            return bazaar ? bazaar->get_idx_amount((uint8_t)slot) : 0;
        }
        static int32_t bazaar_food_types(const building& b) {
            const building_bazaar* bazaar = bazaar_of(b);
            return bazaar ? bazaar->food_types_in_inventory() : 0;
        }
        static int32_t bazaar_desired_variety(const building& b) {
            const building_bazaar* bazaar = bazaar_of(b);
            return bazaar ? bazaar->desired_variety() : 0;
        }
        static int32_t bazaar_min_variety(const building& b) {
            const building_bazaar* bazaar = bazaar_of(b);
            return bazaar ? bazaar->min_variety() : 0;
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

    struct MonumentProgressAnnotation : ManagedStructureAnnotation<monument_site_progress, false, false> {
        MonumentProgressAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("MonumentProgress", ml) {
            addField<DAS_BIND_MANAGED_FIELD(stage)>("stage", "stage");
            addField<DAS_BIND_MANAGED_FIELD(status)>("status", "status");
            addField<DAS_BIND_MANAGED_FIELD(percent)>("percent", "percent");
            addField<DAS_BIND_MANAGED_FIELD(stonemasons)>("stonemasons", "stonemasons");
            addField<DAS_BIND_MANAGED_FIELD(stonemasons_waiting)>("stonemasons_waiting", "stonemasons_waiting");
            addField<DAS_BIND_MANAGED_FIELD(laborers)>("laborers", "laborers");
            addField<DAS_BIND_MANAGED_FIELD(carpenters)>("carpenters", "carpenters");
            addField<DAS_BIND_MANAGED_FIELD(artisans)>("artisans", "artisans");
            addField<DAS_BIND_MANAGED_FIELD(blocks_left)>("blocks_left", "blocks_left");
            addField<DAS_BIND_MANAGED_FIELD(rough_parts)>("rough_parts", "rough_parts");
            addField<DAS_BIND_MANAGED_FIELD(material)>("material", "material");
            addField<DAS_BIND_MANAGED_FIELD(material_total)>("material_total", "material_total");
            addField<DAS_BIND_MANAGED_FIELD(material_kind)>("material_kind", "material_kind");
            addField<DAS_BIND_MANAGED_FIELD(carpentry_pct)>("carpentry_pct", "carpentry_pct");
            addField<DAS_BIND_MANAGED_FIELD(masonry_pct)>("masonry_pct", "masonry_pct");
            addField<DAS_BIND_MANAGED_FIELD(stage_text)>("stage_text", "stage_text");
            addField<DAS_BIND_MANAGED_FIELD(courtyard_done)>("courtyard_done", "courtyard_done");
            addField<DAS_BIND_MANAGED_FIELD(walls_done)>("walls_done", "walls_done");
            addField<DAS_BIND_MANAGED_FIELD(tomb_size)>("tomb_size", "tomb_size");
            addField<DAS_BIND_MANAGED_FIELD(lamps)>("lamps", "lamps");
            addField<DAS_BIND_MANAGED_FIELD(dark)>("dark", "dark");
            addField<DAS_BIND_MANAGED_FIELD(wants_stonemason)>("wants_stonemason", "wants_stonemason");
            addField<DAS_BIND_MANAGED_FIELD(wants_artisan)>("wants_artisan", "wants_artisan");
            addField<DAS_BIND_MANAGED_FIELD(preexisting)>("preexisting", "preexisting");
            addField<DAS_BIND_MANAGED_FIELD(goals_reached)>("goals_reached", "goals_reached");
        }

        bool hasNonTrivialCtor() const override { return false; }
        bool isPod() const override { return true; }
        bool isRawPod() const override { return true; }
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
    module.addAnnotation(new MonumentProgressAnnotation(lib));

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

    add_building_info<DAS_BIND_FUN(B::monument_variant)>(module, lib, ".`monument_variant", {"b"});
    add_building_info<DAS_BIND_FUN(B::monument_polishing)>(module, lib, ".`monument_polishing", {"b"});
    addExtern<DAS_BIND_FUN(B::monument_progress), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, ".`monument_progress",
      SideEffects::accessExternal, "B::monument_progress")
      ->args({"b"});
    add_building_info<DAS_BIND_FUN(B::figure_heading_to)>(module, lib, "figure_heading_to", {"type", "destination"});

    add_building_info<DAS_BIND_FUN(B::main_id)>(module, lib, ".`main_id", {"b"});
    add_building_info<DAS_BIND_FUN(B::shipyard)>(module, lib, ".`shipyard", {"b"});
    add_building_info<DAS_BIND_FUN(B::dock_accepts_any_goods)>(module, lib, ".`dock_accepts_any_goods", {"b"});
    add_building_info<DAS_BIND_FUN(B::dock_has_trade_ship)>(module, lib, ".`dock_has_trade_ship", {"b"});
    add_building_info<DAS_BIND_FUN(B::formation_of)>(module, lib, ".`formation", {"b"});
    add_building_info<DAS_BIND_FUN(B::buildings_near)>(module, lib, "buildings_near", {"tile", "type", "radius"});
    add_building_info<DAS_BIND_FUN(B::resource_available)>(module, lib, "resource_available", {"resource"});
    add_building_info<DAS_BIND_FUN(B::food_available)>(module, lib, "food_available", {"resource"});
    add_building_info<DAS_BIND_FUN(B::market_good_available)>(module, lib, "market_good_available", {"resource"});
    add_building_info<DAS_BIND_FUN(B::bazaar_accepts)>(module, lib, "bazaar_accepts", {"b", "resource"});
    add_building_info<DAS_BIND_FUN(B::bazaar_accepts_slot)>(module, lib, "bazaar_accepts_slot", {"b", "slot"});
    add_building_info<DAS_BIND_FUN(B::bazaar_stock)>(module, lib, "bazaar_stock", {"b", "resource"});
    add_building_info<DAS_BIND_FUN(B::bazaar_slot_stock)>(module, lib, "bazaar_slot_stock", {"b", "slot"});
    add_building_info<DAS_BIND_FUN(B::bazaar_food_types)>(module, lib, ".`bazaar_food_types", {"b"});
    add_building_info<DAS_BIND_FUN(B::bazaar_desired_variety)>(module, lib, ".`bazaar_desired_variety", {"b"});
    add_building_info<DAS_BIND_FUN(B::bazaar_min_variety)>(module, lib, ".`bazaar_min_variety", {"b"});
    add_building_info<DAS_BIND_FUN(B::dock_accepts)>(module, lib, "dock_accepts", {"b", "resource"});
}

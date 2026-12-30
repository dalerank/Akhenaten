#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_farm.h"
#include "building/building_granary.h"
#include "building/construction/build_planner.h"
#include "building/planner_preview.h"
#include "city/buildings.h"
#include "city/city_floods.h"
#include "city/city_religion.h"
#include "das/das_types.h"
#include "game/simulation_time.h"
#include "grid/floodplain.h"

using farm_data = building_farm::runtime_data_t;

MAKE_TYPE_FACTORY(PlannerPreview, das_planner_preview);
MAKE_TYPE_FACTORY(FarmData, farm_data);
DAS_BASE_BIND_ENUM_FACTORY(e_labor_state, "LaborState")
DAS_BASE_BIND_ENUM_CAST(e_labor_state, "LaborState")

namespace {

    struct das_farm_bindings {
        static void preview_draw_from_below(das_planner_preview& p, das::int2 pixel, int32_t image) {
            if (p.ctx) {
                ghost_draw::draw_from_below(*p.ctx, image, {pixel.x, pixel.y}, COLOR_MASK_GREEN);
            }
        }

        static int32_t tile_farm_image(const tile2i& tile, e_building_type type) {
            return building_farm::get_farm_image(type, tile);
        }

        static farm_data* building_farm_data(const building& b) {
            auto* farm = const_cast<building&>(b).dcast_farm();
            return farm ? &farm->runtime_data() : nullptr;
        }

        static void building_set_progress_max(building& b, int32_t value) { b.progress_max = (uint16_t)value; }
        static e_resource building_second_output(const building& b) { return b.output.resource_second; }
        static int32_t building_granary_space(const building& b) {
            auto* granary = const_cast<building&>(b).dcast_granary();
            return granary ? granary->freespace() : 0;
        }
        static int32_t model_laborers(e_building_type type) { return building_static_params::get(type).laborers; }

        static bool tile_is_irrigated_for_farm(const tile2i& tile) { return map_is_irrigated_for_farm(tile); }
        static int32_t tile_fertility(const tile2i& tile) {
            return map_get_fertility(tile.grid_offset(), FERT_WITH_MALUS);
        }
        static int32_t tile_full_fertility(const tile2i& tile) {
            return map_get_fertility(tile.grid_offset(), FERT_NO_MALUS);
        }
        static void tile_set_soil_depletion(const tile2i& tile, int32_t malus) {
            map_soil_set_depletion(tile.grid_offset(), malus);
        }

        static int32_t game_day() { return simtime().day; }
        static int32_t flood_cycle() { return floods().current_cycle(); }
        static int32_t flood_start_cycle() { return floods().start_cycle(); }
        static bool osiris_blesses_harvest() { return city_gods().osiris_double_farm_yield_days > 0; }
        static void osiris_blessing_used() { city_gods().osiris_double_farm_yield_used = true; }

        static void count_industry(e_resource resource, bool active) {
            city_building_stats().increase_industry_count(resource, active);
        }
    };

} // namespace

namespace das {

    struct FarmDataAnnotation : ManagedStructureAnnotation<farm_data, false, false> {
        FarmDataAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("FarmData", ml) {
            addField<DAS_BIND_MANAGED_FIELD(is_floodplain)>("is_floodplain", "is_floodplain");
            addField<DAS_BIND_MANAGED_FIELD(ready_production)>("ready_production", "ready_production");
            addField<DAS_BIND_MANAGED_FIELD(worker_id)>("worker_id", "worker_id");
            addField<DAS_BIND_MANAGED_FIELD(labor_days_left)>("labor_days_left", "labor_days_left");
            addField<DAS_BIND_MANAGED_FIELD(labor_state)>("labor_state", "labor_state");
            addField<DAS_BIND_MANAGED_FIELD(work_camp_id)>("work_camp_id", "work_camp_id");
        }
    };

} // namespace das

void das_bind_farms(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_farm_bindings;
    const auto read = SideEffects::accessExternal;
    const auto write = SideEffects::modifyExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;

    module.addAnnotation(new FarmDataAnnotation(lib));

    addExtern<DAS_BIND_FUN(B::preview_draw_from_below)>(module, lib, "draw_from_below", change,
      "B::preview_draw_from_below")
      ->args({"p", "pixel", "image"});
    addExtern<DAS_BIND_FUN(B::tile_farm_image)>(module, lib, "farm_image", read, "B::tile_farm_image")
      ->args({"tile", "type"});
    addExtern<DAS_BIND_FUN(B::building_farm_data)>(module, lib, "farm", read, "B::building_farm_data")->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_set_progress_max)>(module, lib, ".`progress_max`clone", change,
      "B::building_set_progress_max")
      ->args({"b", "value"});
    addExtern<DAS_BIND_FUN(B::building_second_output)>(module, lib, ".`output_resource_second", read,
      "B::building_second_output")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_granary_space)>(module, lib, "granary_space", read, "B::building_granary_space")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::model_laborers)>(module, lib, "model_laborers", read, "B::model_laborers")
      ->args({"type"});
    addExtern<DAS_BIND_FUN(B::tile_is_irrigated_for_farm)>(module, lib, "irrigated_for_farm", read,
      "B::tile_is_irrigated_for_farm")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_fertility)>(module, lib, "fertility", read, "B::tile_fertility")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_full_fertility)>(module, lib, "full_fertility", read, "B::tile_full_fertility")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_set_soil_depletion)>(module, lib, "set_soil_depletion", write,
      "B::tile_set_soil_depletion")
      ->args({"tile", "malus"});
    addExtern<DAS_BIND_FUN(B::game_day)>(module, lib, "game_day", read, "B::game_day");
    addExtern<DAS_BIND_FUN(B::flood_cycle)>(module, lib, "flood_cycle", read, "B::flood_cycle");
    addExtern<DAS_BIND_FUN(B::flood_start_cycle)>(module, lib, "flood_start_cycle", read, "B::flood_start_cycle");
    addExtern<DAS_BIND_FUN(B::osiris_blesses_harvest)>(module, lib, "osiris_blesses_harvest", read,
      "B::osiris_blesses_harvest");
    addExtern<DAS_BIND_FUN(B::osiris_blessing_used)>(module, lib, "osiris_blessing_used", write,
      "B::osiris_blessing_used");
    addExtern<DAS_BIND_FUN(B::count_industry)>(module, lib, "count_industry", write, "B::count_industry")
      ->args({"resource", "active"});

    addConstant(module, "TERRAIN_IRRIGATION_RANGE", (int32_t)TERRAIN_IRRIGATION_RANGE);
}

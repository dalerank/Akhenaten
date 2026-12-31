#pragma once

#include "daScript/daScript.h"
#include "daScript/simulate/bind_enum.h"

#include "building/building.h"
#include "city/city_finance.h"
#include "core/animation.h"
#include "core/point.h"
#include "das/das_vm.h"
#include "figure/figure.h"
#include "figure/formation.h"
#include "game/resource.h"
#include "game/simulation_time.h"

#include <array>
#include <string>
#include <vector>

MAKE_TYPE_FACTORY(Tile, tile2i);
MAKE_TYPE_FACTORY(Figure, figure);
MAKE_TYPE_FACTORY(Building, building);
MAKE_TYPE_FACTORY(Formation, formation);
MAKE_TYPE_FACTORY(AnimContext, animation_context);

DAS_BASE_BIND_ENUM_FACTORY(e_figure_type, "FigureType")
DAS_BASE_BIND_ENUM_CAST(e_figure_type, "FigureType")
DAS_BASE_BIND_ENUM_FACTORY(e_enemy_type, "EnemyType")
DAS_BASE_BIND_ENUM_CAST(e_enemy_type, "EnemyType")
DAS_BASE_BIND_ENUM_FACTORY(e_building_type, "BuildingType")
DAS_BASE_BIND_ENUM_CAST(e_building_type, "BuildingType")
DAS_BASE_BIND_ENUM_FACTORY(e_destroy_reason, "DestroyReason")
DAS_BASE_BIND_ENUM_CAST(e_destroy_reason, "DestroyReason")
DAS_BASE_BIND_ENUM_FACTORY(e_building_flag, "BuildingFlag")
DAS_BASE_BIND_ENUM_CAST(e_building_flag, "BuildingFlag")
DAS_BASE_BIND_ENUM_FACTORY(e_building_slot, "BuildingSlot")
DAS_BASE_BIND_ENUM_CAST(e_building_slot, "BuildingSlot")
DAS_BASE_BIND_ENUM_FACTORY(e_finance_request_type, "FinanceRequestType")
DAS_BASE_BIND_ENUM_CAST(e_finance_request_type, "FinanceRequestType")
DAS_BASE_BIND_ENUM_FACTORY(e_resource, "Resource")
DAS_BASE_BIND_ENUM_CAST(e_resource, "Resource")
DAS_BASE_BIND_ENUM_FACTORY(e_month, "Month")
DAS_BASE_BIND_ENUM_CAST(e_month, "Month")
DAS_BASE_BIND_ENUM_FACTORY(e_terrain_usage, "TerrainUsage")
DAS_BASE_BIND_ENUM_CAST(e_terrain_usage, "TerrainUsage")

struct das_hook_spec {
    pcstr name;
    int int_args;
    pcstr arg_handle = nullptr;
    das::Type result = das::Type::tVoid;

    static das::string int_arg_name(int index) { return index ? "value" + std::to_string(index + 1) : "value"; }

    das::string int_args_text() const {
        das::string text;
        for (int i = 0; i < int_args; i++) {
            text += (i ? "; " : "") + int_arg_name(i) + " : int";
        }
        return text;
    }

    das::string result_text() const { return das::das_to_string(result); }
};

extern const std::array<das_hook_spec, DAS_FIGURE_HOOKS> das_figure_hook_specs;
extern const std::array<das_hook_spec, DAS_BUILDING_HOOKS> das_building_hook_specs;
extern const std::array<das_hook_spec, DAS_OVERLAY_HOOKS> das_overlay_hook_specs;

struct das_es_kind {
    uint8_t id;
    pcstr annotation;
    pcstr handle;
    pcstr record_field;
    pcstr type_arg;
    pcstr types_arg;
    pcstr token_prefix;
    int types_count;
    pcstr (*token)(int type);
    const das_hook_spec* hooks;
    int hooks_count;
    pcstr root_struct;

    int type_by_name(const das::string& name) const;
    das::string arg_handle(const das_hook_spec& spec, int type) const;
};

extern const das_es_kind das_figure_es;
extern const das_es_kind das_building_es;
extern const das_es_kind das_overlay_es;

struct das_es_target {
    const das_es_kind* kind = nullptr;
    std::vector<int> types;
    int hook = -1;
    das::string base;

    bool parse(const das::AnnotationArgumentList& args, das::string& err);
    bool parse_types(const das_es_kind& record, const das::AnnotationArgumentList& args, das::string& err);

private:
    bool add_type(const das_es_kind& record, const das::AnnotationArgument& arg, pcstr annotation, das::string& err);
};

void das_bind_enums(das::Module& module);
void das_bind_values(das::Module& module, das::ModuleLibrary& lib);
das::EnumerationPtr das_enum_for(const std::type_info& type);
das::string das_config_type_name(pcstr cpp_name);
void das_bind_config(das::Module& module, das::ModuleLibrary& lib);
void das_bind_tables(das::Module& module, das::ModuleLibrary& lib);
void das_bind_reference(das::Module& module, das::ModuleLibrary& lib);
void das_bind_city_state(das::Module& module, das::ModuleLibrary& lib);
void das_bind_console(das::Module& module, das::ModuleLibrary& lib);
void das_bind_debug(das::Module& module, das::ModuleLibrary& lib);
void das_bind_debug_overlays(das::Module& module, das::ModuleLibrary& lib);
void das_bind_debug_windows(das::Module& module, das::ModuleLibrary& lib);
void das_bind_cheats(das::Module& module, das::ModuleLibrary& lib);
void das_bind_gatherers(das::Module& module, das::ModuleLibrary& lib);
void das_bind_city_services(das::Module& module, das::ModuleLibrary& lib);
void das_bind_civic(das::Module& module, das::ModuleLibrary& lib);
void das_bind_houses(das::Module& module, das::ModuleLibrary& lib);
void das_bind_docks(das::Module& module, das::ModuleLibrary& lib);
void das_bind_farms(das::Module& module, das::ModuleLibrary& lib);
void das_bind_roads(das::Module& module, das::ModuleLibrary& lib);
void das_bind_services(das::Module& module, das::ModuleLibrary& lib);
void das_bind_walkers(das::Module& module, das::ModuleLibrary& lib);
void das_bind_animals(das::Module& module, das::ModuleLibrary& lib);
void das_bind_placement(das::Module& module, das::ModuleLibrary& lib);
void das_bind_monuments(das::Module& module, das::ModuleLibrary& lib);
void das_bind_buildings(das::Module& module, das::ModuleLibrary& lib);
void das_bind_overlays(das::Module& module, das::ModuleLibrary& lib);
void das_bind_windows(das::Module& module, das::ModuleLibrary& lib);
void das_bind_building_info(das::Module& module, das::ModuleLibrary& lib);
void das_bind_figure_info(das::Module& module, das::ModuleLibrary& lib);
void das_bind_controls(das::Module& module, das::ModuleLibrary& lib);
void das_bind_advisors(das::Module& module, das::ModuleLibrary& lib);
void das_bind_menus(das::Module& module, das::ModuleLibrary& lib);
void das_bind_empire(das::Module& module, das::ModuleLibrary& lib);
void das_bind_hud(das::Module& module, das::ModuleLibrary& lib);
void das_bind_government(das::Module& module, das::ModuleLibrary& lib);
void das_bind_orders(das::Module& module, das::ModuleLibrary& lib);
void das_bind_build_menu(das::Module& module, das::ModuleLibrary& lib);
void das_bind_missions(das::Module& module, das::ModuleLibrary& lib);
void das_bind_mission_scripts(das::Module& module, das::ModuleLibrary& lib);
void das_bind_mission_events(das::Module& module);
void das_bind_nature(das::Module& module, das::ModuleLibrary& lib);
void das_bind_ceremonies(das::Module& module, das::ModuleLibrary& lib);
void das_bind_crime(das::Module& module, das::ModuleLibrary& lib);
void das_bind_migrants(das::Module& module, das::ModuleLibrary& lib);
inline std::vector<int> das_numbers(const das::TArray<int32_t>& list) {
    const int32_t* values = (const int32_t*)list.data;
    return {values, values + list.size};
}

template <typename T>
std::vector<T> das_strings(const das::TArray<char*>& list) {
    std::vector<T> result;
    for (uint32_t i = 0; i < list.size; i++) {
        const char* text = ((char* const*)list.data)[i];
        result.emplace_back(text ? text : "");
    }
    return result;
}

void das_bind_military(das::Module& module, das::ModuleLibrary& lib);
void das_bind_estates(das::Module& module, das::ModuleLibrary& lib);
void das_bind_features(das::Module& module, das::ModuleLibrary& lib);
void das_bind_venues(das::Module& module, das::ModuleLibrary& lib);
void das_bind_ferries(das::Module& module, das::ModuleLibrary& lib);
void das_bind_fishing(das::Module& module, das::ModuleLibrary& lib);
void das_bind_stores(das::Module& module, das::ModuleLibrary& lib);
void das_bind_saved_state(das::Module& module, das::ModuleLibrary& lib);
void das_bind_clouds(das::Module& module, das::ModuleLibrary& lib);
void das_bind_hooks(das::Module& module);
const das::Function* das_window_method(const das::Structure& st, const das::Structure::FieldDeclaration& field);

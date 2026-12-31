#pragma once

#include "building/building_type.h"
#include "core/config_reflect.h"
#include "core/config_registry.h"
#include "core/bstring.h"
#include "core/point.h"
#include "core/variant.h"
#include "figure/figure_type.h"
#include "overlays/city_overlay_fwd.h"

#include <atomic>
#include <cstdint>
#include <initializer_list>
#include <memory>
#include <new>
#include <optional>
#include <string>

class console_args;
class console_output;
class building;
class das_script;
class figure;
struct building_static_params;
struct city_overlay_params;
struct city_overlay_view;
struct building_planner_need_rule;
struct figure_static_params;
struct formation;
struct das_planner_preview;
struct mission_script_t;

enum e_das_figure_hook : uint8_t {
    DAS_FIGURE_CREATE,
    DAS_FIGURE_POST_LOAD,
    DAS_FIGURE_ACTION,
    DAS_FIGURE_ANIMATION,
    DAS_FIGURE_IMAGE,
    DAS_FIGURE_ACQUIRE_ATTACK,
    DAS_FIGURE_HERD_MOVED,
    DAS_FIGURE_HERD_REST,
    DAS_FIGURE_MOVE_TO,
    DAS_FIGURE_HERD_SCARE,
    DAS_FIGURE_DAMAGED,
    DAS_FIGURE_CONFIG,
    DAS_FIGURE_SETUP_PHRASE,
    DAS_FIGURE_UPDATE_DAY,
    DAS_FIGURE_BEFORE_POOF,
    DAS_FIGURE_START_RAID,
    DAS_FIGURE_HERD_SPAWN,
    DAS_FIGURE_HERD_UPDATE,
    DAS_FIGURE_BEFORE_ACTION,
    DAS_FIGURE_ROAMING,
    DAS_FIGURE_PROVIDE_SERVICE,
    DAS_FIGURE_DESTROY,
    DAS_FIGURE_KILL,
    DAS_FIGURE_DYING,
    DAS_FIGURE_START_ANIMATION,
    DAS_FIGURE_FLIGHT,

    DAS_FIGURE_HOOKS
};

enum e_das_building_hook : uint8_t {
    DAS_BUILDING_ON_CREATE,
    DAS_BUILDING_ON_PLACE_CHECKS,
    DAS_BUILDING_ON_BEFORE_COLLAPSE,
    DAS_BUILDING_ON_DESTROY,
    DAS_BUILDING_SPAWN_FIGURE,
    DAS_BUILDING_UPDATE_DAY,
    DAS_BUILDING_UPDATE_MONTH,
    DAS_BUILDING_UPDATE_YEAR,
    DAS_BUILDING_UPDATE_ANIMATION,
    DAS_BUILDING_UPDATE_GRAPHIC,
    DAS_BUILDING_UPDATE_PRODUCTION,
    DAS_BUILDING_PRODUCE_UPTICK_PER_DAY,
    DAS_BUILDING_CONFIG,
    DAS_BUILDING_ON_BEFORE_FLOODED,
    DAS_BUILDING_FIRE_RISK,
    DAS_BUILDING_ADD_RESOURCE,
    DAS_BUILDING_PLANNER_NEEDS,
    DAS_BUILDING_CONSUME_FOOD_WEEKLY,
    DAS_BUILDING_ADD_GOLD,
    DAS_BUILDING_GHOST_PREVIEW,
    DAS_BUILDING_GHOST_ALLOW_TILE,
    DAS_BUILDING_SETUP_PREVIEW_GRAPHICS,
    DAS_BUILDING_SETUP_BUILDING_VARIANT,
    DAS_BUILDING_NEXT_BUILDING_VARIANT,
    DAS_BUILDING_UPDATE_RELATIVE_ORIENTATION,
    DAS_BUILDING_UPDATE_BUILDING_VARIANT,
    DAS_BUILDING_CAN_PLACE,
    DAS_BUILDING_FINALIZE_CHECK,
    DAS_BUILDING_HIGHLIGHT_WAYPOINTS,
    DAS_BUILDING_CAN_CONSTRUCTION_START,
    DAS_BUILDING_CONSTRUCTION_UPDATE,
    DAS_BUILDING_CONSTRUCTION_PLACE,
    DAS_BUILDING_GHOST_BLOCKED,
    DAS_BUILDING_DRAW_TOOLTIP,
    DAS_BUILDING_ON_TICK,
    DAS_BUILDING_ON_UNDO,
    DAS_BUILDING_UPDATE_COUNT,
    DAS_BUILDING_ON_PLACE_UPDATE_TILES,
    DAS_BUILDING_UPDATE_MAP_ORIENTATION,
    DAS_BUILDING_UPDATE_PREPRODUCTION,
    DAS_BUILDING_INPUT_CONSUMED,
    DAS_BUILDING_COMPLETE_CONSTRUCTION,
    DAS_BUILDING_ON_PLACE,
    DAS_BUILDING_ON_POST_LOAD,
    DAS_BUILDING_ON_MAP_START,
    DAS_BUILDING_FINALIZE_COST,
    DAS_BUILDING_SAVED_BYTES,
    DAS_BUILDING_NEEDS_WORKER,
    DAS_BUILDING_WORK_TICK,
    DAS_BUILDING_ON_PHASE_CHANGED,
    DAS_BUILDING_DRAW_ORNAMENTS,
    DAS_BUILDING_DRAW_VISITOR_PATHS,

    DAS_BUILDING_HOOKS
};

enum e_das_overlay_hook : uint8_t {
    DAS_OVERLAY_CONFIG,
    DAS_OVERLAY_TILE_TOOLTIP,
    DAS_OVERLAY_BUILDING_TOOLTIP,
    DAS_OVERLAY_COLUMN_HEIGHT,
    DAS_OVERLAY_COLUMN_COLOR,
    DAS_OVERLAY_SHOW_FIGURE,
    DAS_OVERLAY_SHOW_BUILDING,
    DAS_OVERLAY_BUILDING_MASK,
    DAS_OVERLAY_DRAW_CUSTOM_TOP,

    DAS_OVERLAY_HOOKS
};

enum e_das_load : uint8_t {
    DAS_LOAD_OK,
    DAS_LOAD_BUILTIN,
    DAS_LOAD_FAILED,
};

struct das_game_t;

struct das_config_table {
    pcstr name;
    config_reflect::field_info (*type)();
    const das_config_table* next;

    static inline const das_config_table* tail = nullptr;
    static const das_config_table* find(pcstr name);
};

struct das_table_reset_tag;
using das_table_reset = FuncLinkedList<void (*)(), das_table_reset_tag>;

struct das_vm_t {
    e_das_load init(pcstr scripts_folder);
    const std::string& load_error() const { return error; }
    void shutdown();
    void request_reload() { reload_pending = true; }
    void request_refresh() { refresh_pending = true; }
    void request_debugger(bool enabled);
    bool take_refresh_request() { return refresh_pending.exchange(false); }
    bool reload();
    bool figure_call(e_das_figure_hook hook, figure& f, int32_t arg = 0);
    bool herd_call(e_das_figure_hook hook, formation& herd);
    bool figure_call_int(e_das_figure_hook hook, figure& f, int32_t& result);
    bool figure_derives(e_figure_type type, pcstr das_struct) const;
    bool building_call(e_das_building_hook hook, building& b, int32_t arg = 0, int32_t arg2 = 0);
    bool building_call_int(e_das_building_hook hook, building& b, int32_t arg, int32_t& result);
    bool building_derives(e_building_type type, pcstr das_struct) const;
    bool has_building_hook(e_building_type type, e_das_building_hook hook) const;
    bool has_building_config(e_building_type type) const;
    bool building_config(e_building_type type, building_static_params& params);
    void building_planner_needs(e_building_type type, building_planner_need_rule& needs);
    bool has_figure_config(e_figure_type type) const;
    bool figure_config(e_figure_type type, figure_static_params& params);
    bool has_overlay_config(e_overlay type) const;
    bool overlay_config(e_overlay type, city_overlay_params& params);
    std::optional<int32_t> overlay_call(e_das_overlay_hook hook, e_overlay type, city_overlay_view& view);
    bool config_table(pcstr name, void* table);
    void load_tables();
    std::unique_ptr<das_script> open_file(pcstr file, bool persistent_heap = false);
    bool config_file(pcstr file, pcstr name, void* table);
    bool building_preview(e_das_building_hook hook, e_building_type type, das_planner_preview& preview);
    int run_file(pcstr path);
    void console_call(pcstr name, console_args& args, console_output& out);
    void draw_tile_overlay(const xstring& name, tile2i tile, vec2i pixel);
    void draw_screen_overlay(const xstring& name);
    void draw_figure_overlay(figure& f);
    void game_event(const xstring& name, const bvariant_map& payload);
    bvariant script_call(pcstr name, std::initializer_list<bvariant> args = {});
    bvariant script_call(pcstr name, const bvariant* args, size_t count);
    bool load_test(pcstr path, das_script& script);
    bool has_mission(int id) const;
    std::shared_ptr<const mission_script_t> mission_script(int id);
    void start_mission(int id);
    xstring mission_goal_tooltip(int id);
    void reload_missions();
    int check_missions(int shard, int shards);

private:
    das_game_t* game = nullptr;
    std::string error;
    std::atomic<bool> reload_pending = false;
    std::atomic<bool> refresh_pending = true;

    std::unique_ptr<das_game_t> load_game(pcstr scripts_folder);
};

das_vm_t& das_vm();

template <typename T>
struct das_config_table_of : das_config_table {
    explicit das_config_table_of(pcstr table_name) : das_config_table{table_name, &table_type, tail} { tail = this; }

    static config_reflect::field_info table_type() { return config_reflect::describe<T>("", 0); }

    static void load(pcstr table_name, T& table) {
        table.~T();
        new (&table) T{};
        das_vm().config_table(table_name, &table);
    }

    static bool load_file(pcstr file, pcstr table_name, T& table) {
        table = T{};
        return das_vm().config_file(file, table_name, &table);
    }
};

#define DAS_CONFIG_TABLE(a)                                                          \
    a;                                                                               \
    static das_config_table_of<decltype(a)> ANK_CONFIG_CC1(das_table, __LINE__)(#a); \
    ANK_DECLARE_CONFIG_ITERATOR(config_load_##a);                                    \
    void config_load_##a() {                                                         \
        das_config_table_of<decltype(a)>::load(#a, a);                               \
    }

#define DAS_CONFIG_ACCESSOR(accessor)                                                                              \
    static das_config_table_of<std::decay_t<decltype(accessor())>> ANK_CONFIG_CC1(das_table, __LINE__)(#accessor); \
    ANK_DECLARE_CONFIG_ITERATOR(config_load_##accessor);                                                           \
    void config_load_##accessor() {                                                                                \
        das_config_table_of<std::decay_t<decltype(accessor())>>::load(#accessor, accessor());                      \
    }

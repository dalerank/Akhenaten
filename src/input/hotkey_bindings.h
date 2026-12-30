#pragma once

#include "input/keys.h"
#include "building/building_type.h"
#include "city/constants.h"
#include "core/svector.h"
#include "core/xstring.h"
#include "core/tokenum.h"
#include "overlays/city_overlay_fwd.h"

#include <array>

enum e_hotkey_action {
    HOTKEY_NONE = 0,
    HOTKEY_ARROW_UP,
    HOTKEY_ARROW_DOWN,
    HOTKEY_ARROW_LEFT,
    HOTKEY_ARROW_RIGHT,
    HOTKEY_TOGGLE_PAUSE,
    HOTKEY_TOGGLE_OVERLAY,
    HOTKEY_CYCLE_LEGION,
    HOTKEY_INCREASE_GAME_SPEED,
    HOTKEY_DECREASE_GAME_SPEED,
    HOTKEY_ROTATE_MAP_LEFT,
    HOTKEY_ROTATE_MAP_RIGHT,
    HOTKEY_ROTATE_MAP_NORTH,
    HOTKEY_BUILD_CLEAR_LAND,
    HOTKEY_BUILD_VACANT_HOUSE,
    HOTKEY_BUILD_ROAD,
    HOTKEY_BUILD_PLAZA,
    HOTKEY_BUILD_GARDENS,
    HOTKEY_BUILD_FIREHOUSE,
    HOTKEY_BUILD_ARCHITECT,
    HOTKEY_BUILD_APOTHECARY,
    HOTKEY_BUILD_GRANARY,
    HOTKEY_BUILD_STORAGE_YARD,
    HOTKEY_BUILD_BAZAAR,
    HOTKEY_BUILD_WALL,
    HOTKEY_BUILD_GATEHOUSE,
    HOTKEY_BUILD_WATERLIFT,
    HOTKEY_BUILD_CANAL,
    HOTKEY_BUILD_WATER_SUPPLY,
    HOTKEY_BUILD_ROADBLOCK,
    HOTKEY_COPY_BUILD,
    HOTKEY_SHOW_ADVISOR_LABOR,
    HOTKEY_SHOW_ADVISOR_MILITARY,
    HOTKEY_SHOW_ADVISOR_KINGDOME,
    HOTKEY_SHOW_ADVISOR_RATINGS,
    HOTKEY_SHOW_ADVISOR_TRADE,
    HOTKEY_SHOW_ADVISOR_POPULATION,
    HOTKEY_SHOW_ADVISOR_HEALTH,
    HOTKEY_SHOW_ADVISOR_EDUCATION,
    HOTKEY_SHOW_ADVISOR_ENTERTAINMENT,
    HOTKEY_SHOW_ADVISOR_RELIGION,
    HOTKEY_SHOW_ADVISOR_FINANCIAL,
    HOTKEY_SHOW_ADVISOR_CHIEF,
    HOTKEY_SHOW_ADVISOR_MONUMENTS,
    HOTKEY_SHOW_ADVISOR_HOUSING,
    HOTKEY_SHOW_OVERLAY_WATER,
    HOTKEY_SHOW_OVERLAY_FIRE,
    HOTKEY_SHOW_OVERLAY_DAMAGE,
    HOTKEY_SHOW_OVERLAY_CRIME,
    HOTKEY_SHOW_OVERLAY_PROBLEMS,
    HOTKEY_SHOW_OVERLAY_TAX_INCOME,
    // OG Cleopatra: Y / Z / H
    HOTKEY_SHOW_OVERLAY_MALARIA_RISK,
    HOTKEY_SHOW_OVERLAY_DISEASE,
    HOTKEY_SHOW_OVERLAY_HIDE_CLIFFS,
    HOTKEY_EDITOR_TOGGLE_BATTLE_INFO,
    HOTKEY_LOAD_FILE,
    HOTKEY_SAVE_FILE,
    HOTKEY_QUICKSAVE,
    HOTKEY_QUICKLOAD,
    HOTKEY_ROTATE_BUILDING,
    HOTKEY_CHANGE_BUILDING_VARIANT,
    HOTKEY_GO_TO_BOOKMARK_1,
    HOTKEY_GO_TO_BOOKMARK_2,
    HOTKEY_GO_TO_BOOKMARK_3,
    HOTKEY_GO_TO_BOOKMARK_4,
    HOTKEY_SET_BOOKMARK_1,
    HOTKEY_SET_BOOKMARK_2,
    HOTKEY_SET_BOOKMARK_3,
    HOTKEY_SET_BOOKMARK_4,
    HOTKEY_CENTER_WINDOW,
    HOTKEY_TOGGLE_FULLSCREEN,
    HOTKEY_SAVE_SCREENSHOT,
    HOTKEY_SAVE_CITY_SCREENSHOT,
    HOTKEY_TOGGLE_FLAT_BUILDINGS,
    HOTKEY_LEGION_CHARGE,
    HOTKEY_LEGION_RETURN_TO_FORT,
    HOTKEY_LEGION_HOLD_LOOSE,
    HOTKEY_LEGION_MOP_UP,
    HOTKEY_LEGION_ENGAGE,
    HOTKEY_LEGION_TOGGLE_LAYOUT,
    HOTKEY_LEGION_HOLD_TIGHT,
    HOTKEY_TRANSPORT_HOLD,
    HOTKEY_TRANSPORT_EVADE,
    HOTKEY_TRANSPORT_TO_LEGION,
    HOTKEY_TRANSPORT_REPAIR,
    HOTKEY_TRANSPORT_RETURN,
    HOTKEY_WARSHIP_HOLD,
    HOTKEY_WARSHIP_PATROL,
    HOTKEY_WARSHIP_HUNT,
    HOTKEY_WARSHIP_REPAIR,
    HOTKEY_WARSHIP_RETURN,
    //
    HOTKEY_DEBUG_RENDER_UP,
    HOTKEY_DEBUG_RENDER_DOWN,
    //
    HOTKEY_MAX_ITEMS
};

using e_hotkey_action_tokens_t = token_holder<e_hotkey_action, HOTKEY_NONE, HOTKEY_MAX_ITEMS>;

enum e_hotkey_window {
    HOTKEY_WINDOW_OTHER = 0,
    HOTKEY_WINDOW_CITY,
    HOTKEY_WINDOW_LEGION,
    HOTKEY_WINDOW_TRANSPORT,
    HOTKEY_WINDOW_WARSHIP,
    HOTKEY_WINDOW_ADVISORS,
    HOTKEY_WINDOW_LEGION_INFO,
    HOTKEY_WINDOW_TRANSPORT_INFO,
    HOTKEY_WINDOW_WARSHIP_INFO,
    HOTKEY_WINDOW_MAX
};

using e_hotkey_window_tokens_t = token_holder<e_hotkey_window, HOTKEY_WINDOW_OTHER, HOTKEY_WINDOW_MAX>;

struct hotkey_mapping_state {
    e_key key = KEY_NONE;
    e_key_mode modifiers = KEY_MOD_NONE;
};

struct hotkey_mapping {
    xstring name;
    hotkey_mapping_state state;
    hotkey_mapping_state alt;
    e_hotkey_action action = HOTKEY_NONE;
    bool repeat = false;
    e_advisor advisor = ADVISOR_NONE;
    e_building_type building = BUILDING_NONE;
    e_overlay overlay = OVERLAY_NONE;
    uint32_t windows = 0;

    hotkey_mapping() : name("unknown") {}
};

struct hotkey_match {
    svector<const hotkey_mapping*, 8> fired;
    svector<e_hotkey_action, 4> arrows;
    bool enter = false;
    bool escape = false;
};

class hotkey_bindings_t {
public:
    void load();
    void save();
    void init_defaults();
    const hotkey_mapping* hotkey_default(e_hotkey_action action) const;
    const hotkey_mapping* hotkey_for_action(e_hotkey_action action) const;
    void set_hotkey(const hotkey_mapping& mapping);
    hotkey_match match(e_key key, e_key_mode modifiers, bool pressed, bool repeat, e_hotkey_window window) const;

private:
    void load_defaults();
    void load_file();

    std::array<hotkey_mapping, 128> _hotkeys = {};
    std::array<hotkey_mapping, 128> _defaults = {};
};

hotkey_bindings_t& hotkey_bindings();

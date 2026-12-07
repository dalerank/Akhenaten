#include "hotkey_bindings.h"

#include "input/keys.h"
#include "input/hotkey.h"
#include "core/app_events.h"
#include "game/game_events.h"
#include "js/js_events.h"
#include "js/js_game.h"
#include "core/profiler.h"

struct event_hotkey_editor_result {
    int action;
    int is_alt;
    int key;
    int modifiers;
};
ANK_SCRIPT_EVENT(event_hotkey_editor_result, action, is_alt, key, modifiers)

struct event_hotkey_editor_key {
    int key;
    int modifiers;
    int pressed;
};
ANK_SCRIPT_EVENT(event_hotkey_editor_key, key, modifiers, pressed)

ANK_SCRIPT_EVENT(event_hotkey_fired, action)
ANK_SCRIPT_EVENT(event_hotkey_overlay, value)
ANK_SCRIPT_EVENT(event_toggle_overlay, value)
ANK_SCRIPT_EVENT(event_toggle_flat_buildings, value)
ANK_SCRIPT_EVENT(event_toggle_legion, value)
ANK_SCRIPT_EVENT(event_editor_toggle_battle_info, value)
ANK_SCRIPT_EVENT(event_debug_tile_change, value)
ANK_SCRIPT_EVENT(event_debug_render_change, value)
ANK_SCRIPT_EVENT(event_app_center_screen, value)
ANK_SCRIPT_EVENT(event_app_screenshot, value)
ANK_SCRIPT_EVENT(event_app_city_screenshot, value)

static bvariant_map hotkey_mapping_to_js(const hotkey_mapping* mapping) {
    bvariant_map result;
    if (!mapping) {
        result["key"] = (int32_t)KEY_NONE;
        result["modifiers"] = (int32_t)KEY_MOD_NONE;
        result["alt_key"] = (int32_t)KEY_NONE;
        result["alt_modifiers"] = (int32_t)KEY_MOD_NONE;
        return result;
    }
    result["key"] = (int32_t)mapping->state.key;
    result["modifiers"] = (int32_t)mapping->state.modifiers;
    result["alt_key"] = (int32_t)mapping->alt.key;
    result["alt_modifiers"] = (int32_t)mapping->alt.modifiers;
    return result;
}

bvariant_map __hotkey_read_mapping(int action, int use_defaults) {
    const hotkey_mapping* mapping = use_defaults
                                      ? hotkey_bindings().hotkey_default(static_cast<e_hotkey_action>(action))
                                      : hotkey_bindings().hotkey_for_action(static_cast<e_hotkey_action>(action));
    return hotkey_mapping_to_js(mapping);
}
ANK_FUNCTION_2(__hotkey_read_mapping)

void __hotkey_set_mapping(int action, int key, int modifiers, int alt_key, int alt_modifiers) {
    hotkey_mapping mapping = *hotkey_bindings().hotkey_for_action(static_cast<e_hotkey_action>(action));
    mapping.state.key = (e_key)key;
    mapping.state.modifiers = (e_key_mode)modifiers;
    mapping.alt.key = (e_key)alt_key;
    mapping.alt.modifiers = (e_key_mode)alt_modifiers;
    hotkey_bindings().set_hotkey(mapping);
}
ANK_FUNCTION_5(__hotkey_set_mapping)

void __hotkey_save_and_install() {
    hotkey_bindings().save();
    hotkey_bindings().install();
}
ANK_FUNCTION(__hotkey_save_and_install)

xstring __hotkey_key_display_name(int key, int modifiers) {
    const uint8_t* name = key_combination_display_name(key, modifiers);
    return name ? xstring((pcstr)name) : xstring();
}
ANK_FUNCTION_2(__hotkey_key_display_name)

e_hotkey_action_tokens_t ANK_CONFIG_ENUM(e_hotkey_action_tokens);

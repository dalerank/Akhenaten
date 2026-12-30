#include "hotkey_bindings.h"

#include "input/keys.h"
#include "input/hotkey.h"
#include "game/game_events.h"
#include "game/script_event.h"
#include "core/script_native.h"
#include "core/profiler.h"

struct event_hotkey_editor_result {
    int action;
    int is_alt;
    int key;
    int modifiers;
};
ANK_SCRIPT_EVENT(event_hotkey_editor_result, action, is_alt, key, modifiers)

ANK_SCRIPT_EVENT(event_hotkey_editor_key, key, modifiers, pressed)

void __hotkey_set_mapping(int action, int key, int modifiers, int alt_key, int alt_modifiers) {
    hotkey_mapping mapping = *hotkey_bindings().hotkey_for_action(static_cast<e_hotkey_action>(action));
    mapping.state.key = (e_key)key;
    mapping.state.modifiers = (e_key_mode)modifiers;
    mapping.alt.key = (e_key)alt_key;
    mapping.alt.modifiers = (e_key_mode)alt_modifiers;
    hotkey_bindings().set_hotkey(mapping);
}
ANK_FUNCTION(__hotkey_set_mapping)

void __hotkey_save() {
    hotkey_bindings().save();
}
ANK_FUNCTION(__hotkey_save)

xstring __hotkey_key_display_name(int key, int modifiers) {
    return xstring(key_combination_display_name(key, modifiers).c_str());
}
ANK_FUNCTION(__hotkey_key_display_name)

e_hotkey_action_tokens_t ANK_CONFIG_ENUM(e_hotkey_action_tokens);
e_hotkey_window_tokens_t ANK_CONFIG_ENUM(e_hotkey_window_tokens);

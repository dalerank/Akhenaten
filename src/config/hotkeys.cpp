#include "hotkeys.h"

#include "input/hotkey.h"
#include "input/keyboard.h"
#include "core/vfs/vfs.h"
#include "core/log.h"
#include "game/game_events.h"
#include "js/js_register.h"
#include "core/svector.h"
#include "core/archive.h"
#include "core/core.h"

#include <iterator>
#include <stdio.h>
#include <string.h>

#define MAX_LINE 100
#define MAX_MAPPINGS HOTKEY_MAX_ITEMS * 2

static const char *CONF_HOTKEYS = "hotkeys.conf";

void ANK_REGISTER_CONFIG_ITERATOR(config_load_game_hotkeys) {
    game_hotkeys::load();
}

struct hotkey_default_row {
    e_hotkey_action action = HOTKEY_NONE;
    xstring name;
    svector<xstring, 2> keys;
};
ANK_CONFIG_STRUCT(hotkey_default_row, action, name, keys)

struct hotkey_defaults_t {
    svector<hotkey_default_row, HOTKEY_MAX_ITEMS> mappings;
};
ANK_CONFIG_STRUCT(hotkey_defaults_t, mappings)

namespace game_hotkeys {
    std::array<hotkey_mapping, 128> _hotkeys = {};
    std::array<hotkey_mapping, 128> _defaults = {};

    void load_defaults();
    void set_mapping(bool alt, e_key key, e_key_mode modifiers, e_hotkey_action action);
    void set_layout_mapping(pcstr name, e_key default_key, e_key_mode modifiers, e_hotkey_action action);
}

void game_hotkeys::load_defaults() {
    _defaults.fill(hotkey_mapping{});
    hotkey_defaults_t config;
    const bool ok = g_config_arch.r("hotkey_defaults", config);
    verify_no_crash_var(ok, "Variable not exist in config: %s", "hotkey_defaults");
    for (const hotkey_default_row& row : config.mappings) {
        if (row.action <= HOTKEY_NONE || row.action >= HOTKEY_MAX_ITEMS) {
            logs::warn("[hotkeys] %s has no action", row.name.c_str());
            continue;
        }
        hotkey_mapping& mapping = _defaults[row.action];
        mapping.name = row.name;
        mapping.action = row.action;
        hotkey_mapping_state* states[] = {&mapping.state, &mapping.alt};
        for (size_t i = 0; i < row.keys.size() && i < std::size(states); ++i) {
            if (!key_combination_from_name(row.keys[i].c_str(), states[i]->key, states[i]->modifiers)) {
                logs::warn("[hotkeys] %s: unknown key %s", row.name.c_str(), row.keys[i].c_str());
            }
        }
    }
}

void game_hotkeys::set_mapping(bool alt, e_key key, e_key_mode modifiers, e_hotkey_action action) {
    hotkey_mapping& mapping = _hotkeys[action];

    auto &state = alt ? mapping.alt : mapping.state;

    state.key = key;
    state.modifiers = modifiers;
    mapping.action = action;
}

void game_hotkeys::set_layout_mapping(pcstr name, e_key default_key, e_key_mode modifiers, e_hotkey_action action) {
    e_key key = keyboard_t::key_for_symbol(name);
    if (key == KEY_NONE) {
        logs::info("No key found on layout for: %s", name);
        key = default_key;
    }
    set_mapping(false, key, modifiers, action);
}

void game_hotkeys::init_defaults(void) {
    _hotkeys = _defaults;
}

const hotkey_mapping* game_hotkeys::hotkey_for_action(e_hotkey_action action) {
    return &_hotkeys[action];
}

void game_hotkeys::set_hotkey(const hotkey_mapping &mapping) {
    if (mapping.action < 0 || mapping.action >= HOTKEY_MAX_ITEMS) {
        return;
    }

    _hotkeys[mapping.action].state.key = mapping.state.key;
    _hotkeys[mapping.action].state.modifiers = mapping.state.modifiers;

    _hotkeys[mapping.action].alt.key = mapping.alt.key;
    _hotkeys[mapping.action].alt.modifiers = mapping.alt.modifiers;
}

const hotkey_mapping* game_hotkeys::hotkey_default(e_hotkey_action action) {
    if ((int)action < 0 || action >= HOTKEY_MAX_ITEMS) {
        return nullptr;
    }

    return &_defaults[action];
}

void game_hotkeys::load() {
    load_defaults();
    init_defaults();
    
    g_config_arch.r_objects("game_hotkeys", [&] (xstring key, archive arch) {
        auto value = arch.to_array_str();

        if (value.empty()) {
            return;
        }

        auto it = std::find_if(_hotkeys.begin(), _hotkeys.end(), [key] (const hotkey_mapping &m) {
            return m.name == key;
        });

        if (it == _hotkeys.end()) {
            return;
        }

        e_key vkey;
        e_key_mode vmodifiers;

        hotkey_mapping_state* states[] = { &it->state, &it->alt };
        for (size_t i = 0; i < value.size() && i < std::size(states); ++i) {
            if (key_combination_from_name(value[i].c_str(), vkey, vmodifiers)) {
                states[i]->key = vkey;
                states[i]->modifiers = vmodifiers;
            }
        }
    });

    // Cleopatra overlays claim bare Y/Z/H. Old conf may still bind vacant house /
    // plaza there — move those build shortcuts to Ctrl+H / Ctrl+Z when they collide.
    auto &hide = _hotkeys[HOTKEY_SHOW_OVERLAY_HIDE_CLIFFS];
    auto &vacant = _hotkeys[HOTKEY_BUILD_VACANT_HOUSE];
    if (hide.state.key == KEY_H && hide.state.modifiers == KEY_MOD_NONE
        && vacant.state.key == KEY_H && vacant.state.modifiers == KEY_MOD_NONE) {
        vacant.state.modifiers = KEY_MOD_CTRL;
    }
    auto &disease = _hotkeys[HOTKEY_SHOW_OVERLAY_DISEASE];
    auto &plaza = _hotkeys[HOTKEY_BUILD_PLAZA];
    if (disease.state.key == KEY_Z && disease.state.modifiers == KEY_MOD_NONE
        && plaza.state.key == KEY_Z && plaza.state.modifiers == KEY_MOD_NONE) {
        plaza.state.modifiers = KEY_MOD_CTRL;
    }

    install();
}

void game_hotkeys::install() {
    events::emit(event_hotkey_bindings_changed{ 0 });
}

static void write_js_string(FILE* fp, pcstr str) {
    fputc('"', fp);
    for (; *str; ++str) {
        if (*str == '\\' || *str == '"') {
            fputc('\\', fp);
        }
        fputc(*str, fp);
    }
    fputc('"', fp);
}

void game_hotkeys::save() {
    vfs::path fs_file = vfs::path(CONF_HOTKEYS).resolve();
    FILE *fp = vfs::file_open_os(fs_file, "wt");
    if (!fp) {
        logs::error("Unable to write hotkey configuration file %s", CONF_HOTKEYS);
        return;
    }

    fprintf(fp, "var game_hotkeys = {\n");
    for (int i = 0; i < HOTKEY_MAX_ITEMS; ++i) {
        const hotkey_mapping &m = _hotkeys[i];
        if (m.name.empty() || m.name == "unknown") {
            continue;
        }

        fprintf(fp, "  %s: [", m.name.c_str());
        write_js_string(fp, key_combination_name(m.state.key, m.state.modifiers));
        fprintf(fp, ", ");
        write_js_string(fp, key_combination_name(m.alt.key, m.alt.modifiers));
        fprintf(fp, "],\n");
    }
    fprintf(fp, "}\n");
    vfs::file_close_os(fp);
}

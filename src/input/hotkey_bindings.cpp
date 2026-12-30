#include "hotkey_bindings.h"

#include "input/hotkey.h"
#include "core/vfs/vfs.h"
#include "core/log.h"
#include "core/text_file.h"
#include "game/game_events.h"
#include "core/svector.h"
#include "core/config_reflect.h"
#include "core/config_registry.h"
#include "core/core.h"
#include "core/xvalue.h"
#include "das/das_vm.h"

#include <iterator>
#include <stdio.h>
#include <string.h>

static const char* CONF_HOTKEYS = "hotkeys.conf";
static const char* HOTKEYS_TABLE = "game_hotkeys";

void ANK_REGISTER_CONFIG_ITERATOR(config_load_game_hotkeys) {
    hotkey_bindings().load();
}

struct hotkey_default_row {
    e_hotkey_action action = HOTKEY_NONE;
    xstring name;
    svector<xstring, 2> keys;
    bool repeat = false;
    e_advisor advisor = ADVISOR_NONE;
    e_building_type building = BUILDING_NONE;
    e_overlay overlay = OVERLAY_NONE;
    svector<e_hotkey_window, HOTKEY_WINDOW_MAX> windows;
};
ANK_CONFIG_STRUCT(hotkey_default_row, action, name, keys, repeat, advisor, building, overlay, windows)

struct hotkey_defaults_t {
    svector<hotkey_default_row, HOTKEY_MAX_ITEMS> mappings;
};
ANK_CONFIG_STRUCT(hotkey_defaults_t, mappings)

static das_config_table_of<hotkey_defaults_t> hotkey_defaults_table("hotkey_defaults");

hotkey_bindings_t& hotkey_bindings() {
    return xvalue<hotkey_bindings_t>::ref();
}

static void warn_duplicate_defaults(const std::array<hotkey_mapping, 128>& defaults) {
    struct warned_key {
        hotkey_mapping_state state;
        e_hotkey_action first;
        e_hotkey_action second;
    };
    static svector<warned_key, 32> warned;

    struct bound_key {
        const hotkey_mapping* mapping;
        hotkey_mapping_state state;
    };
    svector<bound_key, HOTKEY_MAX_ITEMS * 2> bound;
    for (const hotkey_mapping& mapping : defaults) {
        for (const hotkey_mapping_state& state : {mapping.state, mapping.alt}) {
            if (state.key == KEY_NONE) {
                continue;
            }
            for (const bound_key& other : bound) {
                if (other.state.key != state.key || other.state.modifiers != state.modifiers
                    || other.mapping == &mapping
                    || !((!other.mapping->windows && !mapping.windows) || (other.mapping->windows & mapping.windows))) {
                    continue;
                }
                const bool already = std::any_of(warned.begin(), warned.end(), [&](const warned_key& w) {
                    return w.state.key == state.key && w.state.modifiers == state.modifiers
                           && w.first == other.mapping->action && w.second == mapping.action;
                });
                if (!already && warned.size() < warned.capacity()) {
                    warned.push_back({state, other.mapping->action, mapping.action});
                    logs::warn("[hotkeys] default key %s is bound to both %s and %s",
                      key_combination_name(state.key, state.modifiers).c_str(), other.mapping->name.c_str(),
                      mapping.name.c_str());
                }
            }
            bound.push_back({&mapping, state});
        }
    }
}

void hotkey_bindings_t::load_defaults() {
    _defaults.fill(hotkey_mapping{});
    hotkey_defaults_t config;
    hotkey_defaults_table.load(hotkey_defaults_table.name, config);
    for (const hotkey_default_row& row : config.mappings) {
        if (row.action <= HOTKEY_NONE || row.action >= HOTKEY_MAX_ITEMS) {
            logs::warn("[hotkeys] %s has no action", row.name.c_str());
            continue;
        }
        hotkey_mapping& mapping = _defaults[row.action];
        mapping.name = row.name;
        mapping.action = row.action;
        mapping.repeat = row.repeat;
        mapping.advisor = row.advisor;
        mapping.building = row.building;
        mapping.overlay = row.overlay;
        mapping.windows = 0;
        for (e_hotkey_window window : row.windows) {
            mapping.windows |= 1u << window;
        }
        hotkey_mapping_state* states[] = {&mapping.state, &mapping.alt};
        for (size_t i = 0; i < row.keys.size() && i < std::size(states); ++i) {
            if (!key_combination_from_name(row.keys[i].c_str(), states[i]->key, states[i]->modifiers)) {
                logs::warn("[hotkeys] %s: unknown key %s", row.name.c_str(), row.keys[i].c_str());
            }
        }
    }

    warn_duplicate_defaults(_defaults);
}

void hotkey_bindings_t::init_defaults() {
    _hotkeys = _defaults;
}

const hotkey_mapping* hotkey_bindings_t::hotkey_for_action(e_hotkey_action action) const {
    return &_hotkeys[action];
}

void hotkey_bindings_t::set_hotkey(const hotkey_mapping& mapping) {
    if (mapping.action < 0 || mapping.action >= HOTKEY_MAX_ITEMS) {
        return;
    }

    _hotkeys[mapping.action].state.key = mapping.state.key;
    _hotkeys[mapping.action].state.modifiers = mapping.state.modifiers;

    _hotkeys[mapping.action].alt.key = mapping.alt.key;
    _hotkeys[mapping.action].alt.modifiers = mapping.alt.modifiers;
}

const hotkey_mapping* hotkey_bindings_t::hotkey_default(e_hotkey_action action) const {
    if ((int)action < 0 || action >= HOTKEY_MAX_ITEMS) {
        return nullptr;
    }

    return &_defaults[action];
}

void hotkey_bindings_t::load_file() {
    vfs::reader file = vfs::file_open(vfs::path(CONF_HOTKEYS).resolve(), "rb");
    if (!file) {
        return;
    }
    text_file_t text;
    text_value table;
    text.read({(const char*)file->data(), (size_t)file->size()}, HOTKEYS_TABLE, table);
    text.log_issues(CONF_HOTKEYS);

    for (size_t row = 0; row < table.keys.size(); ++row) {
        const std::string& name = table.keys[row];
        const std::vector<text_value>& keys = table.items[row].items;
        const auto it = std::find_if(_hotkeys.begin(), _hotkeys.end(),
          [&name](const hotkey_mapping& m) { return !m.name.empty() && name == m.name.c_str(); });
        if (it == _hotkeys.end()) {
            continue;
        }

        hotkey_mapping_state* states[] = {&it->state, &it->alt};
        for (size_t i = 0; i < std::size(states); ++i) {
            if (i >= keys.size() || keys[i].text.empty()) {
                *states[i] = hotkey_mapping_state{};
                continue;
            }

            hotkey_mapping_state parsed;
            if (key_combination_from_name(keys[i].text.c_str(), parsed.key, parsed.modifiers)) {
                *states[i] = parsed;
            } else {
                logs::warn("[hotkeys] %s: unknown key %s", name.c_str(), keys[i].text.c_str());
            }
        }
    }
}

void hotkey_bindings_t::load() {
    load_defaults();
    init_defaults();

    load_file();

    // Cleopatra overlays claim bare Y/Z/H. Old conf may still bind vacant house /
    // plaza there — move those build shortcuts to Ctrl+H / Ctrl+Z when they collide.
    auto& hide = _hotkeys[HOTKEY_SHOW_OVERLAY_HIDE_CLIFFS];
    auto& vacant = _hotkeys[HOTKEY_BUILD_VACANT_HOUSE];
    if (hide.state.key == KEY_H && hide.state.modifiers == KEY_MOD_NONE && vacant.state.key == KEY_H
        && vacant.state.modifiers == KEY_MOD_NONE) {
        vacant.state.modifiers = KEY_MOD_CTRL;
    }
    auto& disease = _hotkeys[HOTKEY_SHOW_OVERLAY_DISEASE];
    auto& plaza = _hotkeys[HOTKEY_BUILD_PLAZA];
    if (disease.state.key == KEY_Z && disease.state.modifiers == KEY_MOD_NONE && plaza.state.key == KEY_Z
        && plaza.state.modifiers == KEY_MOD_NONE) {
        plaza.state.modifiers = KEY_MOD_CTRL;
    }
}

static bool hotkey_action_is_arrow(e_hotkey_action action) {
    return action == HOTKEY_ARROW_UP || action == HOTKEY_ARROW_DOWN || action == HOTKEY_ARROW_LEFT
           || action == HOTKEY_ARROW_RIGHT;
}

hotkey_match hotkey_bindings_t::match(e_key key, e_key_mode modifiers, bool pressed, bool repeat,
  e_hotkey_window window) const {
    hotkey_match result;
    if (key == KEY_NONE) {
        return result;
    }

    for (const hotkey_mapping& mapping : _hotkeys) {
        if (mapping.action == HOTKEY_NONE) {
            continue;
        }

        const bool arrow = hotkey_action_is_arrow(mapping.action);
        const bool allowed = !mapping.windows || (mapping.windows & (1u << window));
        for (const hotkey_mapping_state& state : {mapping.state, mapping.alt}) {
            if (state.key != key) {
                continue;
            }
            if (arrow) {
                result.arrows.push_back(mapping.action);
                break;
            }
            if (allowed && pressed && state.modifiers == modifiers && (!repeat || mapping.repeat)) {
                result.fired.push_back(&mapping);
                break;
            }
        }
    }

    const bool window_specific = std::any_of(result.fired.begin(), result.fired.end(),
      [](const hotkey_mapping* mapping) { return mapping->windows != 0; });
    if (window_specific) {
        std::erase_if(result.fired, [](const hotkey_mapping* mapping) { return mapping->windows == 0; });
    }

    if (pressed && modifiers == KEY_MOD_NONE) {
        result.enter = (key == KEY_ENTER);
        result.escape = (key == KEY_ESCAPE);
    }
    return result;
}

static void write_string(FILE* fp, pcstr str) {
    fputc('"', fp);
    for (; *str; ++str) {
        if (*str == '\\' || *str == '"') {
            fputc('\\', fp);
        }
        fputc(*str, fp);
    }
    fputc('"', fp);
}

void hotkey_bindings_t::save() {
    vfs::path fs_file = vfs::path(CONF_HOTKEYS).resolve();
    FILE* fp = vfs::file_open_os(fs_file, "wt");
    if (!fp) {
        logs::error("Unable to write hotkey configuration file %s", CONF_HOTKEYS);
        return;
    }

    fprintf(fp, "var %s = {\n", HOTKEYS_TABLE);
    for (int i = 0; i < HOTKEY_MAX_ITEMS; ++i) {
        const hotkey_mapping& m = _hotkeys[i];
        if (m.name.empty() || m.name == "unknown") {
            continue;
        }

        fprintf(fp, "  %s: [", m.name.c_str());
        write_string(fp, key_combination_name(m.state.key, m.state.modifiers).c_str());
        fprintf(fp, ", ");
        write_string(fp, key_combination_name(m.alt.key, m.alt.modifiers).c_str());
        fprintf(fp, "],\n");
    }
    fprintf(fp, "}\n");
    vfs::file_close_os(fp);
}

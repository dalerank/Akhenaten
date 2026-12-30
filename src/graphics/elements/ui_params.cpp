#include "ui_params.h"

#include "game/game_environment.h"

#include <algorithm>

ui::element_params* ui::window_params::find(const xstring& name) {
    const auto it
      = std::find_if(elements.begin(), elements.end(), [&](const element_params& e) { return e.name == name; });
    return it == elements.end() ? nullptr : &*it;
}

void ui::window_params::remove_children(const xstring& parent) {
    for (size_t i = 0; i < elements.size();) {
        if (elements[i].parent != parent) {
            i++;
            continue;
        }
        const xstring child = elements[i].name;
        elements.erase(elements.begin() + i);
        remove_children(child);
        i = 0;
    }
}

ui::element_params& ui::window_params::add(const element_params& added) {
    if (find(added.name)) {
        remove_children(added.name);
        element_params& old = *find(added.name);
        old = added;
        return old;
    }

    size_t at = elements.size();
    if (!added.parent.empty()) {
        const auto is_inside = [&](const element_params& e) {
            for (const element_params* p = &e; p && !p->parent.empty(); p = find(p->parent)) {
                if (p->parent == added.parent) {
                    return true;
                }
            }
            return false;
        };
        for (size_t i = 0; i < elements.size(); i++) {
            if (elements[i].name == added.parent || is_inside(elements[i])) {
                at = i + 1;
            }
        }
    }
    return *elements.insert(elements.begin() + at, added);
}

e_font ui::window_params::inherited_font(const element_params& element) const {
    for (const element_params* e = &element; !e->parent.empty();) {
        const auto it = std::find_if(elements.begin(), elements.end(),
          [&](const element_params& p) { return p.name == e->parent; });
        if (it == elements.end()) {
            break;
        }
        if (it->default_font != FONT_INVALID) {
            return it->default_font;
        }
        e = &*it;
    }
    return default_font;
}

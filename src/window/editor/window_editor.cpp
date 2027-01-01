#include "window_editor.h"

#include "window/autoconfig_window.h"

static constexpr pcstr editor_map_section = "window_editor_map";

void window_editor_map_draw_all() {
    window_editor_map_draw_panels();
    if (autoconfig_window* map = autoconfig_window::find(editor_map_section)) {
        map->draw_foreground(UiFlags_None);
    }
}

void window_editor_map_draw_panels() {
    if (autoconfig_window* map = autoconfig_window::find(editor_map_section)) {
        map->draw_background(UiFlags_None);
    }
}

void window_editor_map_show() {
    autoconfig_window::show(editor_map_section);
}

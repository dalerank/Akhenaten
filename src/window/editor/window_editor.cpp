#include "window_editor.h"

#include "editor/editor.h"
#include "editor/tool.h"
#include "graphics/image.h"
#include "graphics/elements/generic_button.h"
#include "graphics/elements/ui.h"
#include "input/input.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/elements/menu.h"
#include "graphics/screen.h"
#include "graphics/text.h"
#include "graphics/view/view.h"
#include "graphics/window.h"
#include "game/game_config.h"
#include "window/autoconfig_window.h"
#include "widget/map_editor.h"
#include "widget/sidebar/editor.h"
#include "window/editor/attributes.h"
#include "window/popup_dialog.h"
#include "graphics/render_device.h"

static void sidebar_hud_draw(void (*draw)()) {
    const int sidebar_x = sidebar_common_get_x_offset_expanded();
    ui::hud_scope hud("sidebar", {sidebar_x, TOP_MENU_HEIGHT},
      {screen_width() - sidebar_x, screen_height() - TOP_MENU_HEIGHT});
    draw();
}

struct window_editor_map : window_base {
    window_editor_map() {
        id = "window_editor_map";
        sim_time_runs = true;
    }

    int city_view_dirty = 0;

    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
    void draw_cancel_construction();
    void clear_city_view();
};

static window_editor_map g_window_editor_map;

static void editor_menu_call(pcstr method) {
    if (autoconfig_window* menu = autoconfig_window::find("top_menu_editor_submenu")) {
        menu->call_script(method, {});
    }
}

void window_editor_map::draw_background(int) {
    g_render.clear_screen();
    sidebar_hud_draw(widget_sidebar_editor_draw_background);
    ui::hud_scope hud("top_menu", {0, 0}, {screen_width(), TOP_MENU_HEIGHT});
    editor_menu_call("draw_bar");
}

void window_editor_map::draw_cancel_construction() {
    if (!input::is_touch() || !editor_tool().is_active()) {
        return;
    }
    vec2i view_size = camera().size_pixels;
    view_size.x -= 4 * 16;
    ui::panel({view_size.x - 4, 40}, {3, 2}, UiFlags_PanelInner);
    ui::eimage(image_id_from_group(GROUP_OK_CANCEL_SCROLL_BUTTONS) + 4, vec2i{view_size.x, 44});
    city_view_dirty = 1;
}

void window_editor_map::clear_city_view() {
    if (city_view_dirty) {
        g_render.clear_screen();
    }

    city_view_dirty = 0;
}

void window_editor_map::draw_foreground(int) {
    clear_city_view();
    ui::world_item();
    sidebar_hud_draw(widget_sidebar_editor_draw_foreground);
    widget_map_editor_draw();
    if (window_manager().window_is("window_editor_map"))
        draw_cancel_construction();
}

void window_editor_map::handle_input() {
    editor_menu_call("handle_bar");
    widget_map_editor_handle_input();
}

void window_editor_map_draw_all(void) {
    g_window_editor_map.draw_background(0);
    g_window_editor_map.draw_foreground(0);
}

void window_editor_map_draw_panels(void) {
    g_window_editor_map.draw_background(0);
}

void window_editor_map_draw(void) {
    widget_map_editor_draw();
}

void window_editor_map_show(void) {
    window_manager().show(g_window_editor_map.stack_ref());
}

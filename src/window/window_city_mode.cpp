#include "window/window_city_mode.h"

#include "graphics/elements/menu.h"
#include "graphics/elements/ui.h"
#include "graphics/screen.h"
#include "graphics/window.h"
#include "js/js_register.h"
#include "widget/top_menu.h"
#include "widget/widget_city.h"
#include "widget/widget_figure_follow.h"
#include "widget/widget_sidebar.h"
#include "window/window_city.h"
#include "window/window_city_military.h"
#include "window/window_city_transport.h"
#include "window/window_city_warship.h"
#include "window/window_warnings.h"
#include "city/city_figures.h"
#include "figuretype/figure_transport_ship.h"
#include "figuretype/figure_war_ship.h"
#include "graphics/view/view.h"
#include "input/hotkey.h"
#include "input/input.h"
#include "input/touch.h"
#include "widget/camera_scroll.h"
#include "widget/widget_minimap.h"

static city_mode_t g_city_mode;

struct window_city_mode : window_base {
    explicit window_city_mode(e_city_mode mode) : kind(mode) {
        id = city_mode_window_id(mode);
        sim_time_runs = true;
        city_sounds = true;
    }

    e_city_mode kind;

    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
    void draw_tooltip(tooltip_context* c) override;
};

const city_mode_t& city_mode_selected() {
    return g_city_mode;
}

city_mode_t city_mode_active() {
    if (g_city_mode.mode != CITY_MODE_NORMAL && window_manager().window_is(city_mode_window_id(g_city_mode.mode))) {
        return g_city_mode;
    }
    return {};
}

xstring city_mode_window_id(e_city_mode mode) {
    switch (mode) {
    case CITY_MODE_LEGION:
        return "window_city_military";
    case CITY_MODE_WARSHIP:
        return "window_city_warship";
    case CITY_MODE_TRANSPORT:
        return "window_city_transport";
    default:
        return "window_city";
    }
}

void window_city_mode::draw_background(int flags) {
    window_city::instance().draw_background(flags);
}

void window_city_mode::draw_tooltip(tooltip_context* c) {
    screen_city().draw_tooltip(c);
}

void window_city_mode::draw_foreground(int) {
    {
        ui::hud_scope hud("top_menu", {0, 0}, {screen_width(), TOP_MENU_HEIGHT});
        top_menu_draw();
    }
    ui::world_item();
    window_city_draw();
    {
        const int sidebar_x = widget_sidebar_city_offset_x();
        ui::hud_scope hud("sidebar", {sidebar_x, TOP_MENU_HEIGHT},
          {screen_width() - sidebar_x, screen_height() - TOP_MENU_HEIGHT});
        if (kind == CITY_MODE_LEGION) {
            widget_sidebar_city_draw_foreground_military();
        } else {
            widget_sidebar_city_draw_foreground();
        }
    }
    window_city::instance().draw_panels();
    figure_follow().draw_panel();
}

static bool city_mode_target_alive(const city_mode_t& selected) {
    if (selected.mode == CITY_MODE_LEGION) {
        return true;
    }

    figure* f = ::figure_get(selected.target_id);
    if (!f || f->state != FIGURE_STATE_ALIVE) {
        return false;
    }
    if (selected.mode == CITY_MODE_WARSHIP) {
        return smart_cast<figure_warship>(f) != nullptr;
    }
    return smart_cast<figure_transport_ship>(f) != nullptr;
}

static bool city_mode_click(const city_mode_t& selected, tile2i tile) {
    switch (selected.mode) {
    case CITY_MODE_LEGION:
        return window_city_military_click(selected.target_id, tile);
    case CITY_MODE_WARSHIP:
        return window_city_warship_click(selected.target_id, tile);
    case CITY_MODE_TRANSPORT:
        return window_city_transport_click(selected.target_id, selected.pick, tile);
    default:
        return false;
    }
}

city_order_t city_mode_order_at(tile2i tile) {
    const city_mode_t selected = city_mode_active();
    switch (selected.mode) {
    case CITY_MODE_LEGION:
        return window_city_military_order_at(selected.target_id, tile);
    case CITY_MODE_WARSHIP:
        return window_city_warship_order_at(selected.target_id, tile);
    case CITY_MODE_TRANSPORT:
        return window_city_transport_order_at(selected.target_id, selected.pick, tile);
    default:
        return {};
    }
}

static void city_mode_leave() {
    screen_city().capture_input = false;
    screen_city().highlighted_formation = 0;
    window_city_show();
}

void window_city_mode::handle_input() {
    if (figure_follow().handle_escape() || figure_follow().handle_mouse()) {
        return;
    }

    screen_city_t& screen = screen_city();
    screen.current_tile = screen.update_city_view_coords(input::mouse_pos());

    if (!camera().sidebar_collapsed && widget_minimap_handle_mouse()) {
        return;
    }

    if (input::is_touch() || hotkey_state().escape_pressed) {
        const touch_t* t = touch_input().earliest();
        if (!t->in_use) {
            return;
        }

        screen.handle_touch_scroll(t, true);
    }

    camera_scroll_update();

    if (input::released(input::mouse_button::right) || hotkey_state().escape_pressed) {
        warning_manager().clear_all();
        city_mode_leave();
        return;
    }

    const city_mode_t selected = city_mode_selected();
    if (!city_mode_target_alive(selected)) {
        city_mode_leave();
        return;
    }

    screen.current_tile = screen.update_city_view_coords(input::mouse_pos());
    if (selected.mode == CITY_MODE_TRANSPORT && selected.pick == TRANSPORT_PICK_FORMATION) {
        screen.highlighted_formation = window_city_transport_embark_formation(screen.current_tile);
    }

    const bool left_down = !input::is_touch() && input::pressed(input::mouse_button::left) && ui::world_has_mouse();
    const bool touch_click
      = input::is_touch() && input::released(input::mouse_button::left) && touch_input().earliest()->was_click();
    if ((left_down || touch_click) && city_mode_click(selected, screen.current_tile)) {
        city_mode_leave();
    }
}

void window_city_mode_show(const city_mode_t& mode) {
    const bool switching_mode = city_mode_active().mode != CITY_MODE_NORMAL;
    g_city_mode = mode;

    auto window = std::make_shared<window_city_mode>(mode.mode);
    if (switching_mode) {
        window_manager().replace_top(std::move(window));
    } else {
        window_manager().show(std::move(window));
    }
}

city_mode_t city_mode_at(tile2i tile) {
    if (!tile.valid()) {
        return {};
    }
    if (const int formation_id = window_city_military_at(tile)) {
        return {CITY_MODE_LEGION, formation_id};
    }
    if (const int figure_id = window_city_warship_at(tile)) {
        return {CITY_MODE_WARSHIP, figure_id};
    }
    if (const int figure_id = window_city_transport_at(tile)) {
        return {CITY_MODE_TRANSPORT, figure_id, TRANSPORT_PICK_MOVE};
    }
    return {};
}

bool city_mode_select_at(tile2i tile) {
    const city_mode_t mode = city_mode_at(tile);
    if (mode.mode == CITY_MODE_NORMAL) {
        return false;
    }
    window_city_mode_show(mode);
    return true;
}

#include "window_city.h"
#include "core/xvalue.h"
#include "city/city_finance.h"
#include "window/message_dialog.h"

#include "overlays/city_overlay.h"
#include "building/construction/build_planner.h"
#include "city/city_message.h"
#include "game/game_events.h"
#include "city/city.h"
#include "city/city_victory.h"
#include "window/window_warnings.h"
#include "core/profiler.h"
#include "graphics/render_stats.h"
#include "graphics/painter.h"
#include "game/simulation_time.h"
#include "figure/formation.h"
#include "graphics/font.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/image.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "js/js_register.h"
#include "graphics/view/lookup.h"
#include "grid/grid.h"
#include "scenario/scenario.h"
#include "scenario/criteria.h"
#include "scenario/invasion_auto_resolve.h"
#include "widget/top_menu.h"
#include "widget/widget_sidebar.h"
#include "widget/widget_city.h"
#include "widget/widget_figure_follow.h"
#include "window/window_city_mode.h"
#include "window/window_advisors.h"
#include "core/log.h"
#include "graphics/elements/button.h"
#include "graphics/elements/image_button.h"
#include "graphics/elements/ui.h"
#include "graphics/elements/menu.h"
#include "graphics/screen.h"
#include "core/image_groups.h"
#include "input/hotkey.h"
#include "input/input.h"
#include "input/touch.h"
#include "input/scroll.h"
#include "platform/platform.h"


void window_city::button_cancel_construction() {
    logs::info("[build-btn] CANCEL callback build_type=%d in_progress=%d", (int)city_planner().build_type,
      city_planner().in_progress ? 1 : 0);
    city_planner().construction_cancel();
    logs::info("[build-btn] CANCEL done build_type=%d", (int)city_planner().build_type);
}

void window_city::button_confirm_construction() {
    logs::info("[build-btn] CONFIRM callback build_type=%d in_progress=%d draggable=%d sel=%d cur=%d",
      (int)city_planner().build_type, city_planner().in_progress ? 1 : 0, city_planner().draggable() ? 1 : 0,
      screen_city().selected_tile.grid_offset(), screen_city().current_tile.grid_offset());
    screen_city().confirm_construction_placement();
    logs::info("[build-btn] CONFIRM done build_type=%d in_progress=%d", (int)city_planner().build_type,
      city_planner().in_progress ? 1 : 0);
}

// Hit boxes match the 3x2 panels (48x32); the drawn image stays 39x26.
struct construction_button_t {
    vec2i pos;
    vec2i size;
    int image_offset;
};

static const construction_button_t construction_buttons[] = {
  {{-4, -4}, {48, 32}, 4},
  {{-4, 32}, {48, 32}, 0},
};

static int construction_button_pressed = -1;

static bool construction_buttons_visible() {
    return (platform.is_android() || input::is_touch()) && city_planner().build_type;
}

static vec2i construction_buttons_base_pos() {
    return {camera().size_pixels.x - 4 * 16, 44};
}

static int construction_buttons_count() {
    return platform.is_android() ? 2 : 1;
}

int window_city::construction_button_at(vec2i pt) {
    const vec2i base = construction_buttons_base_pos();
    const int count = construction_buttons_count();
    const int padding = 12; // Touch padding for touchscreen interactions
    for (int i = 0; i < count; i++) {
        const construction_button_t& btn = construction_buttons[i];
        const int x0 = base.x + btn.pos.x - padding;
        const int x1 = base.x + btn.pos.x + btn.size.x + padding;
        const int y0 = base.y + btn.pos.y - padding;
        const int y1 = base.y + btn.pos.y + btn.size.y + padding;
        if (pt.x >= x0 && pt.x < x1 && pt.y >= y0 && pt.y < y1)
            return i;
    }
    return -1;
}

bool is_in_construction_buttons_region(vec2i pt) {
    if (!construction_buttons_visible())
        return false;
    const vec2i base = construction_buttons_base_pos();
    const int count = construction_buttons_count();
    const int x0 = base.x - 20;
    const int x1 = base.x + 60;
    const int y0 = 20;
    const int y1 = (count > 1 ? 124 : 80);
    return pt.x >= x0 && pt.x < x1 && pt.y >= y0 && pt.y < y1;
}


void window_city::draw_background(int flags) {
    OZZY_PROFILER_FUNCTION();
    autoconfig_window::draw_background(flags);
}

void window_city::draw_paused_panel() {
    ui::dispatch_autoconfig_es_event(&window_city::instance(), __func__, {});
}

void window_city_draw_time_left_panel() {
    if (scenario().win_criteria.time_limit.enabled && !scenario().has_won) {
        const int end_year = city_victory_end_year();
        int years;
        if (end_year <= simtime().year + 1) {
            years = 0;
        } else {
            years = end_year - simtime().year - 1;
        }
        int total_months = 12 - simtime().month + simulation_time_t::months_in_year * years;
        ui::draw::small_panel(vec2i{1, 25}, 15, 1, COLOR_MASK_NONE);
        const int width = ui::text_abs(ui::str(6, 2), {6, 29}, FONT_NORMAL_BLACK_ON_LIGHT);
        ui::number_abs(total_months, '@', " ", {6 + width, 29}, FONT_NORMAL_BLACK_ON_LIGHT);
        //        city_view_dirty = 1;
    } else if (scenario().win_criteria.survival_time.enabled && !scenario().has_won) {
        int years;
        if (scenario_criteria().max_year() <= simtime().year + 1) {
            years = 0;
        } else {
            years = scenario_criteria().max_year() - simtime().year - 1;
        }
        int total_months
          = simulation_time_t::months_in_year - simtime().month + simulation_time_t::months_in_year * years;
        ui::draw::small_panel(vec2i{1, 25}, 15, 1, COLOR_MASK_NONE);
        const int width = ui::text_abs(ui::str(6, 3), {6, 29}, FONT_NORMAL_BLACK_ON_LIGHT);
        ui::number_abs(total_months, '@', " ", {6 + width, 29}, FONT_NORMAL_BLACK_ON_LIGHT);
    }
}

void window_city::draw_construction_buttons() {
    if (!construction_buttons_visible()) {
        return;
    }

    const vec2i base = construction_buttons_base_pos();
    const int count = construction_buttons_count();
    ui::draw::inner_panel(vec2i{base.x - 4, 40}, vec2i{3, 2});
    if (count > 1) {
        ui::draw::inner_panel(vec2i{base.x - 4, 76}, vec2i{3, 2});
    }
    for (int i = 0; i < count; i++) {
        const construction_button_t& btn = construction_buttons[i];
        const int pressed = construction_button_pressed == i ? 2 : 0;
        ui::image_abs(image_id_from_group(GROUP_OK_CANCEL_SCROLL_BUTTONS) + btn.image_offset + pressed, base + btn.pos);
    }
}

bool window_city::handle_construction_buttons() {
    if (!construction_buttons_visible()) {
        construction_button_pressed = -1;
        return false;
    }

    const vec2i base = construction_buttons_base_pos();
    // touch_input().earliest() hides fingers for ~150ms (start_delayed). Button downs
    // in that window never latched; use the raw finger and decide by start_point.
    const touch_t* t = (input::is_touch() || platform.is_android()) ? touch_input().earliest_raw() : nullptr;
    if (!t || !t->in_use) {
        construction_button_pressed = -1;
        return false;
    }

    auto fire = [] (int which) {
        if (which == 0)
            button_cancel_construction();
        else if (which == 1)
            button_confirm_construction();
    };

    const int hit_start = construction_button_at(t->start_point);
    const int hit_cur = construction_button_at(t->current_point);
    const bool in_region = is_in_construction_buttons_region(t->start_point)
                        || is_in_construction_buttons_region(t->current_point);

    if (t->has_started || t->has_ended) {
        logs::info("[build-btn] touch start=(%d,%d) cur=(%d,%d) hit_start=%d hit_cur=%d in_region=%d "
                   "started=%d ended=%d moved=%d click=%d base=(%d,%d) view=(%d,%d) "
                   "btns={cancel:(%d,%d,%dx%d) confirm:(%d,%d,%dx%d)} build=%d progress=%d",
          t->start_point.x, t->start_point.y, t->current_point.x, t->current_point.y, hit_start, hit_cur,
          in_region ? 1 : 0, t->has_started, t->has_ended, t->has_moved, t->was_click(), base.x, base.y,
          camera().size_pixels.x, camera().size_pixels.y, base.x, base.y, construction_buttons[0].size.x,
          construction_buttons[0].size.y, base.x + construction_buttons[1].pos.x,
          base.y + construction_buttons[1].pos.y, construction_buttons[1].size.x, construction_buttons[1].size.y,
          (int)city_planner().build_type, city_planner().in_progress ? 1 : 0);
    }

    // Whole gesture: only steal if finger began on or in region of buttons.
    if (hit_start < 0 && !in_region) {
        construction_button_pressed = -1;
        return false;
    }

    const int active_btn = (hit_start >= 0) ? hit_start : (hit_cur >= 0 ? hit_cur : -1);

    construction_button_pressed = active_btn;

    if (t->has_ended) {
        construction_button_pressed = -1;
        if (active_btn >= 0) {
            logs::info("[build-btn] gesture click which=%d start=(%d,%d) end=(%d,%d)", active_btn, t->start_point.x,
                       t->start_point.y, t->current_point.x, t->current_point.y);
            fire(active_btn);
        }
    }
    return true;
}

bool window_city_draw_construction_cost_and_size() {
    if (!city_planner().in_progress) {
        return false;
    }

    if (scroll_state().in_progress()) {
        return false;
    }

    int size_x, size_y;
    int cost = city_planner().total_cost;
    int has_size = city_planner().get_total_drag_size(&size_x, &size_y);
    if (!cost && !has_size) {
        return false;
    }

    ui::draw::clip(camera().offset, camera().size_pixels);
    screen_tile screen = camera().selected_tile;
    int inverted_scale = calc_percentage<int>(100, camera_zoom().get_percentage());
    int x = calc_adjust_with_percentage(screen.x, inverted_scale);
    int y = calc_adjust_with_percentage(screen.y, inverted_scale);

    if (cost) {
        color color;
        if (cost <= city_finance().treasury()) // Color blind friendly
            color = scenario().is_desert() ? COLOR_FONT_ORANGE : COLOR_FONT_ORANGE_LIGHT;
        else
            color = COLOR_FONT_RED;
        ui::number_abs(cost, '@', " ", {x + 58 + 1, y + 1}, FONT_SMALL_PLAIN, COLOR_BLACK);
        ui::number_abs(cost, '@', " ", {x + 58, y}, FONT_SMALL_PLAIN, color);
    }

    if (has_size) {
        int width = -text_get_width(string_from_ascii("  "), FONT_SMALL_PLAIN);
        width += ui::number_abs(size_x, '@', "x", {x - 15 + 1, y + 25 + 1}, FONT_SMALL_PLAIN, COLOR_BLACK);
        ui::number_abs(size_x, '@', "x", {x - 15, y + 25}, FONT_SMALL_PLAIN, COLOR_FONT_YELLOW);
        ui::number_abs(size_y, '@', " ", {x - 15 + width + 1, y + 25 + 1}, FONT_SMALL_PLAIN, COLOR_BLACK);
        ui::number_abs(size_y, '@', " ", {x - 15 + width, y + 25}, FONT_SMALL_PLAIN, COLOR_FONT_YELLOW);
    }

    ui::draw::clip_reset();
    return true;
}

void window_city::draw_foreground(UiFlags flags) {
    OZZY_PROFILER_FUNCTION();

    ui::world_item();
    window_city_draw();
    const size_t sidebar_commands = ui::command_mark();
    {
        const int sidebar_x = widget_sidebar_city_offset_x();
        ui::hud_scope hud("sidebar", {sidebar_x, TOP_MENU_HEIGHT},
          {screen_width() - sidebar_x, screen_height() - TOP_MENU_HEIGHT});
        render_stats::phase_scope phase(render_stats::phase_sidebar);
        widget_sidebar_city_draw_foreground();
    }
    const size_t top_menu_commands = ui::command_mark();
    {
        ui::hud_scope hud("top_menu", {0, 0}, {screen_width(), TOP_MENU_HEIGHT});
        render_stats::phase_scope phase(render_stats::phase_top_menu);
        top_menu_draw_bar();
    }
    ui::move_commands_below(top_menu_commands, sidebar_commands);
    ui::dispatch_autoconfig_es_event(this, __func__, {});

    if (window_is_city_view()) {
        draw_paused_panel();
        window_city_draw_time_left_panel();
        draw_construction_buttons();
        figure_follow().draw_panel();
    }

    window_city_draw_construction_cost_and_size();
    if (window_manager().window_is("window_city")) {
        window_city_message_process_queue();
    }
}

static void cycle_legion(void) {
    static int current_legion_id = 1;
    if (window_manager().window_is("window_city")) {
        int legion_id = current_legion_id;
        current_legion_id = 0;
        for (int i = 1; i < MAX_FORMATIONS; i++) {
            legion_id++;
            if (legion_id > MAX_BATALIONS)
                legion_id = 1;

            const formation* m = formations().get(legion_id);
            if (m->in_use && !m->is_herd && m->own_batalion) {
                if (current_legion_id == 0) {
                    current_legion_id = legion_id;
                    break;
                }
            }
        }

        if (current_legion_id > 0) {
            const formation* m = formations().get(current_legion_id);
            camera().go_to_mappoint(m->home);
        }
    }
}

bool city_has_loaded = false;

void window_city::handle_input() {
    if (hotkey_state().escape_pressed && city_planner().build_type) {
        city_planner().construction_cancel();
        city_has_loaded = true;
        return;
    }

    if (figure_follow().handle_escape()) {
        city_has_loaded = true;
        return;
    }

    if (!city_planner().in_progress) {
        ui::dispatch_autoconfig_es_event(this, "handle_top_menu", {});
    }

    if (handle_construction_buttons()) {
        city_has_loaded = true;
        return;
    }

    if (figure_follow().handle_mouse()) {
        city_has_loaded = true;
        return;
    }

    screen_city().handle_input();
    city_has_loaded = true;
}

void window_city::draw_all() {
    draw_background(UiFlags_None);
    draw_foreground(UiFlags_None);
}

void window_city_draw_all() {
    window_city::instance().draw_all();
}

void window_city_draw_panels() {
    window_city::instance().draw_background(UiFlags_None);
}

bool window_is_city_view() {
    return window_manager().window_is("window_city") || city_mode_active().mode != CITY_MODE_NORMAL;
}

void window_city_draw() {
    OZZY_PROFILER_FUNCTION();
    figure_follow().capture_if_due();
    painter ctx = make_painter();
    screen_city().draw(ctx);

    warning_manager().draw_foreground(0);
}

void window_city::init_city() {
    widget_sidebar_city_init();
}

static void window_city_subscribe_events() {
    events::subscribe([] (event_toggle_legion ev) {
        cycle_legion();
    });
    events::subscribe([](event_invasion_quick_battle_ui ev) {
        if (ev.open) {
            autoconfig_window::show("invasion_quick_battle_window");
        } else if (window_manager().window_is("invasion_quick_battle_window")) {
            window_city_show();
        }
    });
}
static events::session_subscriber g_window_city_session(&window_city_subscribe_events);

window_city &window_city::instance() {
    return xvalue<window_city>::ref();
}

[[maybe_unused]] static const window_city& g_window_city = window_city::instance();

window_city::window_city() {
    set_stack_flags();
}

void window_city::set_stack_flags() {
    sim_time_runs = true;
    stack_root = true;
    city_sounds = true;
}

void window_city::setup(const ui::window_params& p) {
    autoconfig_window::setup(p);
    set_stack_flags();
}

void window_city::draw_tooltip(tooltip_context* c) {
    screen_city().draw_tooltip(c);
}

void window_city::show() {
    instance().init_city();
    window_manager().show(instance().stack_ref());
    city_has_loaded = false;
}

void window_city_show() {
    window_city::show();
}

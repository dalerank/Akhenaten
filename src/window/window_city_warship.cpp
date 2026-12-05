#include "window_city_warship.h"

#include "window_city.h"
#include "city/city_warnings.h"
#include "widget/widget_city.h"
#include "widget/widget_minimap.h"
#include "widget/sidebar/common.h"
#include "widget/widget_sidebar.h"
#include "widget/widget_figure_follow.h"
#include "graphics/window.h"
#include "js/js_register.h"
#include "grid/point.h"

static int selected_warship_figure_id;

static void draw_foreground_warship(int) {
    js_call_event_handlers("top_menu_draw", {});
    window_city_draw();
    widget_sidebar_city_draw_foreground();
    window_city::instance().draw_paused_panel();
    window_city_draw_time_left_panel();
    figure_follow().draw_panel();
}

void window_city_warship_show(int warship_figure_id) {
    selected_warship_figure_id = warship_figure_id;

    static window_type window = {"window_city_warship",
      [](int flags) { window_city::instance().draw_background(flags); }, draw_foreground_warship,
      [](auto m, auto h) {
          window_city_handle_hotkeys(h);
          if (figure_follow().handle_escape(h) || figure_follow().handle_mouse(m)) {
              return;
          }
          screen_city().handle_input_warship(m, h, selected_warship_figure_id);
      },
      [](auto c) { screen_city().draw_tooltip(c); }};
    window.sim_time_runs = true;
    window.city_sounds = true;

    window_show(&window);
}

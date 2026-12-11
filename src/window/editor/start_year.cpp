#include "start_year.h"

#include "graphics/font.h"
#include "graphics/elements/button.h"
#include "graphics/elements/ui.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/screen.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "input/input.h"
#include "scenario/editor.h"
#include "scenario/scenario.h"
#include "window/editor/window_editor.h"
#include "window/editor/starting_conditions.h"
#include "window/numeric_input.h"

static void button_era();
static void button_year();

struct window_editor_start_year : window_base {
    window_editor_start_year() { id = "window_editor_start_year"; }

    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_editor_start_year g_window_editor_start_year;

void window_editor_start_year::draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
}

void window_editor_start_year::draw_foreground(int) {
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{128, 44}, {20, 10}, UiFlags_PanelOuter);

    ui::label(44, 13, {138, 56}, FONT_LARGE_BLACK_ON_LIGHT, UiFlags_AlignCentered, 320);
    ui::label(13, 3, {128, 178}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 320);

    int start_year = scenario().start_year;
    if (ui::border_button({158, 100}, {100, 30}).clicked) {
        button_era();
        start_year = scenario().start_year;
    }
    ui::label(20, start_year >= 0 ? 1 : 0, {158, 110}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 100);

    if (ui::border_button({278, 100}, {120, 30}).clicked) {
        button_year();
    }
    ui::label_number_centered(start_year >= 0 ? start_year : -start_year, '@', " ", {278, 110}, 120,
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::end_widget();
}

void window_editor_start_year::handle_input() {
    if (ui::handle_input())
        return;

    if (input_go_back_requested())
        window_editor_starting_conditions_show();
}

static void button_era() {
    scenario_editor().set_start_year(-scenario().start_year);
}

static void set_year(int value) {
    if (scenario().start_year < 0)
        value = -value;

    scenario_editor().set_start_year(value);
}

static void button_year() {
    window_numeric_input_show(screen_state().dialog_offset.x + 140, screen_state().dialog_offset.y + 80, 4, 9999,
      set_year);
}

void window_editor_start_year_show(void) {
    g_window_manager.show(g_window_editor_start_year.stack_ref());
}

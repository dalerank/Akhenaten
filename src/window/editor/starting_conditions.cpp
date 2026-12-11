#include "starting_conditions.h"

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
#include "window/editor/attributes.h"
#include "window/editor/window_editor.h"
#include "window/editor/start_year.h"
#include "window/numeric_input.h"
#include "window/select_list.h"

static void button_rank();
static void button_start_year();
static void button_initial_funds();
static void button_rescue_loan();
static void button_wheat();
static void button_flotsam();
static void button_milestone(int milestone_pct);

struct window_editor_starting_conditions : window_base {
    window_editor_starting_conditions() { id = "window_editor_starting_conditions"; }

    int dialog_milestone_pct = 0;

    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_editor_starting_conditions g_window_editor_starting_conditions;

void window_editor_starting_conditions::draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
}

void window_editor_starting_conditions::draw_foreground(int) {
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{0, 28}, {30, 28}, UiFlags_PanelOuter);

    ui::label(44, 88, {32, 45}, FONT_LARGE_BLACK_ON_LIGHT);
    ui::label(13, 3, {12, 448}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 480);

    ui::label(44, 108, {32, 85}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({262, 76}, {200, 30}).clicked) {
        button_rank();
    }
    ui::label(32, scenario().player_rank, {262, 85}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 200);

    ui::label(44, 89, {32, 125}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({262, 116}, {200, 30}).clicked) {
        button_start_year();
    }
    ui::label_year(scenario().start_year, {330, 125}, FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 39, {32, 165}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({262, 156}, {200, 30}).clicked) {
        button_initial_funds();
    }
    ui::label_number_centered(scenario().finance.initial_funds, '@', " ", {262, 165}, 200, FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 68, {32, 205}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({262, 196}, {200, 30}).clicked) {
        button_rescue_loan();
    }
    ui::label_number_centered(scenario().finance.rescue_loan, '@', " ", {262, 205}, 200, FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 43, {32, 245}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({262, 236}, {200, 30}).clicked) {
        button_wheat();
    }
    ui::label(18, scenario().kingdom_supplies_grain ? 1 : 0, {262, 245}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 200);

    ui::label(44, 80, {32, 285}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({262, 276}, {200, 30}).clicked) {
        button_flotsam();
    }
    ui::label(18, scenario().env.flotsam_enabled, {262, 285}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 200);

    ui::label(44, 91, {32, 325}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({262, 316}, {200, 30}).clicked) {
        button_milestone(25);
    }
    int width
      = ui::label_number(scenario_editor().milestone_year(25), '+', " ", {297, 327}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + scenario_editor().milestone_year(25), {307 + width, 327}, FONT_SMALL_PLAIN);

    ui::label(44, 92, {32, 365}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({262, 356}, {200, 30}).clicked) {
        button_milestone(50);
    }
    width = ui::label_number(scenario_editor().milestone_year(50), '+', " ", {297, 367}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + scenario_editor().milestone_year(50), {307 + width, 367}, FONT_SMALL_PLAIN);

    ui::label(44, 93, {32, 405}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({262, 396}, {200, 30}).clicked) {
        button_milestone(75);
    }
    width = ui::label_number(scenario_editor().milestone_year(75), '+', " ", {297, 407}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + scenario_editor().milestone_year(75), {307 + width, 407}, FONT_SMALL_PLAIN);

    ui::end_widget();
}

void window_editor_starting_conditions::handle_input() {
    if (ui::handle_input())
        return;
    if (input_go_back_requested())
        window_editor_attributes_show();
}

static void button_rank() {
    window_select_list_show(screen_state().dialog_offset.x + 40, screen_state().dialog_offset.y + 56, 32, 10,
      [](int value) { scenario_editor().set_player_rank(value); });
}

static void button_start_year() {
    window_editor_start_year_show();
}

static void button_initial_funds() {
    window_numeric_input_show(screen_state().dialog_offset.x + 120, screen_state().dialog_offset.y + 56, 5, 99999,
      [](int value) { scenario_editor().set_initial_funds(value); });
}

static void button_rescue_loan() {
    window_numeric_input_show(screen_state().dialog_offset.x + 120, screen_state().dialog_offset.y + 56, 5, 99999,
      [](int value) { scenario_editor().set_rescue_loan(value); });
}

static void button_wheat() {
    scenario_editor().toggle_kingdom_supplies_grain();
}

static void button_flotsam() {
    scenario_editor().toggle_flotsam();
}

static void set_milestone_year(int value) {
    scenario_editor().set_milestone_year(g_window_editor_starting_conditions.dialog_milestone_pct, value);
}

static void button_milestone(int milestone_pct) {
    g_window_editor_starting_conditions.dialog_milestone_pct = milestone_pct;
    window_numeric_input_show(screen_state().dialog_offset.x + 120, screen_state().dialog_offset.y + 210, 3, 999,
      set_milestone_year);
}

void window_editor_starting_conditions_show(void) {
    g_window_manager.show(g_window_editor_starting_conditions.stack_ref());
}

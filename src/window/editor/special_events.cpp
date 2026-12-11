#include "special_events.h"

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
#include "window/numeric_input.h"

static void button_earthquake_severity();
static void button_earthquake_year();
static void button_gladiator_toggle();
static void button_gladiator_year();
static void button_sea_trade_toggle();
static void button_land_trade_toggle();
static void button_raise_wages_toggle();
static void button_lower_wages_toggle();
static void button_contamination_toggle();
static void button_iron_mine_toggle();
static void button_clay_pit_toggle();


struct window_editor_special_events : window_base {
    window_editor_special_events() { id = "window_editor_special_events"; }

    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_editor_special_events g_window_editor_special_events;

void window_editor_special_events::draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
}

void window_editor_special_events::draw_foreground(int) {
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{16, 32}, {30, 26}, UiFlags_PanelOuter);

    ui::label(38, 0, {32, 48}, FONT_LARGE_BLACK_ON_LIGHT);
    ui::label(13, 3, {16, 424}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 480);

    // table header
    ui::label(38, 11, {236, 92}, FONT_SMALL_PLAIN);
    ui::label(38, 12, {346, 92}, FONT_SMALL_PLAIN);

    // earthquake
    ui::label(38, 1, {36, 112}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({216, 106}, {100, 24}).clicked) {
        button_earthquake_severity();
    }
    ui::label(40, scenario_editor().earthquake_severity(), {216, 112}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 100);

    if (ui::border_button({326, 106}, {150, 24}).clicked) {
        button_earthquake_year();
    }
    int width = ui::label_number(scenario_editor().earthquake_year(), '+', " ", {346, 112}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + scenario_editor().earthquake_year(), {356 + width, 112},
      FONT_NORMAL_BLACK_ON_LIGHT);

    // gladiator revolt
    ui::label(38, 2, {36, 142}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({216, 136}, {100, 24}).clicked) {
        button_gladiator_toggle();
    }
    ui::label(18, scenario_editor().gladiator_revolt_enabled(), {216, 142}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 100);

    if (ui::border_button({326, 136}, {150, 24}).clicked) {
        button_gladiator_year();
    }
    width
      = ui::label_number(scenario_editor().gladiator_revolt_year(), '+', " ", {346, 142}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + scenario_editor().gladiator_revolt_year(), {356 + width, 142},
      FONT_NORMAL_BLACK_ON_LIGHT);

    // random events
    ui::label(38, 4, {36, 202}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({216, 196}, {100, 24}).clicked) {
        button_sea_trade_toggle();
    }
    ui::label(18, scenario_editor().sea_trade_problem_enabled(), {216, 202}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 100);
    ui::label(38, 13, {346, 204}, FONT_SMALL_PLAIN);

    ui::label(38, 5, {36, 232}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({216, 226}, {100, 24}).clicked) {
        button_land_trade_toggle();
    }
    ui::label(18, scenario_editor().land_trade_problem_enabled(), {216, 232}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 100);
    ui::label(38, 13, {346, 234}, FONT_SMALL_PLAIN);

    ui::label(38, 6, {36, 262}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({216, 256}, {100, 24}).clicked) {
        button_raise_wages_toggle();
    }
    ui::label(18, scenario_editor().raise_wages_enabled(), {216, 262}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 100);
    ui::label(38, 13, {346, 264}, FONT_SMALL_PLAIN);

    ui::label(38, 7, {36, 292}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({216, 286}, {100, 24}).clicked) {
        button_lower_wages_toggle();
    }
    ui::label(18, scenario_editor().lower_wages_enabled(), {216, 292}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 100);
    ui::label(38, 13, {346, 294}, FONT_SMALL_PLAIN);

    ui::label(38, 8, {36, 322}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({216, 316}, {100, 24}).clicked) {
        button_contamination_toggle();
    }
    ui::label(18, scenario_editor().contaminated_water_enabled(), {216, 322}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 100);
    ui::label(38, 13, {346, 324}, FONT_SMALL_PLAIN);

    ui::label(38, 9, {36, 352}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({216, 346}, {100, 24}).clicked) {
        button_iron_mine_toggle();
    }
    ui::label(18, scenario_editor().iron_mine_collapse_enabled(), {216, 352}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 100);
    ui::label(38, 13, {346, 354}, FONT_SMALL_PLAIN);

    ui::label(38, 10, {36, 382}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({216, 376}, {100, 24}).clicked) {
        button_clay_pit_toggle();
    }
    ui::label(18, scenario_editor().clay_pit_flooded_enabled(), {216, 382}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 100);
    ui::label(38, 13, {346, 384}, FONT_SMALL_PLAIN);

    ui::end_widget();
}

void window_editor_special_events::handle_input() {
    if (ui::handle_input())
        return;
    if (input_go_back_requested())
        window_editor_attributes_show();
}

static void button_earthquake_severity() {
    scenario_editor().earthquake_cycle_severity();
}

static void button_earthquake_year() {
    window_numeric_input_show(screen_state().dialog_offset.x + 190, screen_state().dialog_offset.y + 100, 3, 999,
      [](int value) { scenario_editor().earthquake_set_year(value); });
}

static void button_gladiator_toggle() {
    scenario_editor().gladiator_revolt_toggle_enabled();
}

static void button_gladiator_year() {
    window_numeric_input_show(screen_state().dialog_offset.x + 190, screen_state().dialog_offset.y + 100, 3, 999,
      [](int value) { scenario_editor().gladiator_revolt_set_year(value); });
}

static void button_sea_trade_toggle() {
    scenario_editor().sea_trade_problem_toggle_enabled();
}

static void button_land_trade_toggle() {
    scenario_editor().land_trade_problem_toggle_enabled();
}

static void button_raise_wages_toggle() {
    scenario_editor().raise_wages_toggle_enabled();
}

static void button_lower_wages_toggle() {
    scenario_editor().lower_wages_toggle_enabled();
}

static void button_contamination_toggle() {
    scenario_editor().contaminated_water_toggle_enabled();
}

static void button_iron_mine_toggle() {
    scenario_editor().iron_mine_collapse_toggle_enabled();
}

static void button_clay_pit_toggle() {
    scenario_editor().clay_pit_flooded_toggle_enabled();
}

void window_editor_special_events_show(void) {
    g_window_manager.show(g_window_editor_special_events.stack_ref());
}

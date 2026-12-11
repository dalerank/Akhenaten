#include "win_criteria.h"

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

enum E_RATING {
    RATING_CULTURE,
    RATING_PROSPERITY,
    RATING_MONUMENT,
    RATING_KINGDOM
};

static void button_rating_toggle(int rating);
static void button_rating_value(int rating);
static void button_time_limit_toggle();
static void button_time_limit_years();
static void button_survival_toggle();
static void button_survival_years();
static void button_population_toggle();
static void button_population_value();
static void button_open_play_toggle();


struct window_editor_win_criteria : window_base {
    window_editor_win_criteria() { id = "window_editor_win_criteria"; }

    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_editor_win_criteria g_window_editor_win_criteria;

void window_editor_win_criteria::draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
}

void window_editor_win_criteria::draw_foreground(int) {
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{16, 32}, {38, 26}, UiFlags_PanelOuter);

    ui::label(44, 48, {26, 42}, FONT_LARGE_BLACK_ON_LIGHT);
    ui::label(13, 3, {16, 424}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 608);

    const bool is_open_play = scenario().is_open_play;
    // advanced feature: open play
    ui::label(44, 107, {66, 101}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({316, 92}, {80, 30}).clicked) {
        button_open_play_toggle();
    }
    ui::label(18, is_open_play, {316, 101}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 80);

    ui::label(44, 50, {66, 141}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({316, 132}, {80, 30}).clicked) {
        button_rating_toggle(RATING_CULTURE);
    }
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.culture.target(), {316, 141}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 80);
    if (ui::border_button({416, 132}, {180, 30}).clicked) {
        button_rating_value(RATING_CULTURE);
    }
    ui::label_number_centered(scenario().win_criteria.culture.target(), '@', " ", {416, 141}, 180,
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 51, {66, 181}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({316, 172}, {80, 30}).clicked) {
        button_rating_toggle(RATING_PROSPERITY);
    }
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.prosperity.target(), {316, 181},
      FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 80);
    if (ui::border_button({416, 172}, {180, 30}).clicked) {
        button_rating_value(RATING_PROSPERITY);
    }
    ui::label_number_centered(scenario().win_criteria.prosperity.target(), '@', " ", {416, 181}, 180,
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 52, {66, 221}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({316, 212}, {80, 30}).clicked) {
        button_rating_toggle(RATING_MONUMENT);
    }
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.monuments.target(), {316, 221}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 80);
    if (ui::border_button({416, 212}, {180, 30}).clicked) {
        button_rating_value(RATING_MONUMENT);
    }
    ui::label_number_centered(scenario().win_criteria.monuments.target(), '@', " ", {416, 221}, 180,
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 53, {66, 261}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({316, 252}, {80, 30}).clicked) {
        button_rating_toggle(RATING_KINGDOM);
    }
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.kingdom.target(), {316, 261}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 80);
    if (ui::border_button({416, 252}, {180, 30}).clicked) {
        button_rating_value(RATING_KINGDOM);
    }
    ui::label_number_centered(scenario().win_criteria.kingdom.target(), '@', " ", {416, 261}, 180,
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 54, {66, 301}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({316, 292}, {80, 30}).clicked) {
        button_time_limit_toggle();
    }
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.time_limit.enabled, {316, 301}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 80);
    if (ui::border_button({416, 292}, {180, 30}).clicked) {
        button_time_limit_years();
    }
    int width
      = ui::label_number(scenario().win_criteria.time_limit.years, '+', " ", {436, 301}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + scenario().win_criteria.time_limit.years, {446 + width, 301},
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 55, {66, 341}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({316, 332}, {80, 30}).clicked) {
        button_survival_toggle();
    }
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.survival_time.enabled, {316, 341},
      FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 80);
    if (ui::border_button({416, 332}, {180, 30}).clicked) {
        button_survival_years();
    }
    width
      = ui::label_number(scenario().win_criteria.survival_time.years, '+', " ", {436, 341}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + scenario().win_criteria.survival_time.years, {446 + width, 341},
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 56, {66, 381}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({316, 372}, {80, 30}).clicked) {
        button_population_toggle();
    }
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.population.target(), {316, 381},
      FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 80);
    if (ui::border_button({416, 372}, {180, 30}).clicked) {
        button_population_value();
    }
    ui::label_number_centered(scenario().win_criteria.population.target(), '@', " ", {416, 381}, 180,
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::end_widget();
}

void window_editor_win_criteria::handle_input() {
    if (ui::handle_input())
        return;
    if (input_go_back_requested())
        window_editor_attributes_show();
}

static void button_rating_toggle(int rating) {
    switch (rating) {
    case RATING_CULTURE:
        scenario_editor().toggle_culture();
        break;
    case RATING_PROSPERITY:
        scenario_editor().toggle_prosperity();
        break;
    case RATING_MONUMENT:
        scenario_editor().toggle_monument();
        break;
    case RATING_KINGDOM:
        scenario_editor().toggle_kingdom();
        break;
    }
}

static void button_rating_value(int rating) {
    void (*callback)(int);
    switch (rating) {
    case RATING_CULTURE:
        callback = [](int value) { scenario_editor().set_culture(value); };
        break;
    case RATING_PROSPERITY:
        callback = [](int value) { scenario_editor().set_prosperity(value); };
        break;
    case RATING_MONUMENT:
        callback = [](int value) { scenario_editor().set_monument(value); };
        break;
    case RATING_KINGDOM:
        callback = [](int value) { scenario_editor().set_kingdom(value); };
        break;
    default:
        return;
    }
    window_numeric_input_show(screen_state().dialog_offset.x + 280, screen_state().dialog_offset.y + 100, 3, 100,
      callback);
}

static void button_time_limit_toggle() {
    scenario_editor().toggle_time_limit();
}

static void button_time_limit_years() {
    window_numeric_input_show(screen_state().dialog_offset.x + 280, screen_state().dialog_offset.y + 200, 3, 999,
      [](int value) { scenario_editor().set_time_limit(value); });
}

static void button_survival_toggle() {
    scenario_editor().toggle_survival_time();
}

static void button_survival_years() {
    window_numeric_input_show(screen_state().dialog_offset.x + 280, screen_state().dialog_offset.y + 200, 3, 999,
      [](int value) { scenario_editor().set_survival_time(value); });
}

static void button_population_toggle() {
    scenario_editor().toggle_population();
}

static void button_population_value() {
    window_numeric_input_show(screen_state().dialog_offset.x + 280, screen_state().dialog_offset.y + 200, 5, 99999,
      [](int value) { scenario_editor().set_population(value); });
}

static void button_open_play_toggle() {
    scenario_editor().toggle_open_play();
}

void window_editor_win_criteria_show(void) {
    g_window_manager.show(g_window_editor_win_criteria.stack_ref());
}

#include "win_criteria.h"

#include "graphics/font.h"
#include "graphics/elements/button.h"
#include "graphics/elements/ui.h"
#include "graphics/elements/generic_button.h"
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

static void button_rating_toggle(int rating, int param2);
static void button_rating_value(int rating, int param2);
static void button_time_limit_toggle(int param1, int param2);
static void button_time_limit_years(int param1, int param2);
static void button_survival_toggle(int param1, int param2);
static void button_survival_years(int param1, int param2);
static void button_population_toggle(int param1, int param2);
static void button_population_value(int param1, int param2);
static void button_open_play_toggle(int param1, int param2);

static generic_button buttons[] = {
  {316, 132, 80, 30, button_rating_toggle, button_none, RATING_CULTURE},
  {416, 132, 180, 30, button_rating_value, button_none, RATING_CULTURE},
  {316, 172, 80, 30, button_rating_toggle, button_none, RATING_PROSPERITY},
  {416, 172, 180, 30, button_rating_value, button_none, RATING_PROSPERITY},
  {316, 212, 80, 30, button_rating_toggle, button_none, RATING_MONUMENT},
  {416, 212, 180, 30, button_rating_value, button_none, RATING_MONUMENT},
  {316, 252, 80, 30, button_rating_toggle, button_none, RATING_KINGDOM},
  {416, 252, 180, 30, button_rating_value, button_none, RATING_KINGDOM},
  {316, 292, 80, 30, button_time_limit_toggle, button_none},
  {416, 292, 180, 30, button_time_limit_years, button_none},
  {316, 332, 80, 30, button_survival_toggle, button_none},
  {416, 332, 180, 30, button_survival_years, button_none},
  {316, 372, 80, 30, button_population_toggle, button_none},
  {416, 372, 180, 30, button_population_value, button_none},
  {316, 92, 80, 30, button_open_play_toggle, button_none},
};

static int focus_button_id;

static void draw_background(int) {
    window_editor_map_draw_all();
}

static void draw_foreground(int) {
    ui::begin_widget(screen_state().dialog_offset);

    ui::panel(vec2i{16, 32}, {38, 26}, UiFlags_PanelOuter);

    ui::label(44, 48, {26, 42}, FONT_LARGE_BLACK_ON_LIGHT);
    ui::label(13, 3, {16, 424}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 608);

    const bool is_open_play = scenario().is_open_play;
    // advanced feature: open play
    ui::label(44, 107, {66, 101}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::button_border({316, 92}, {80, 30}, focus_button_id == 15);
    ui::label(18, is_open_play, {316, 101}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 80);
    // button_border_draw(416, 92, 180, 30, focus_button_id == 16);
    // text_draw_number_centered(scenario().open_play_scenario_id, 416, 101, 180, FONT_NORMAL_BLACK);

    ui::label(44, 50, {66, 141}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::button_border({316, 132}, {80, 30}, focus_button_id == 1);
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.culture.target(), {316, 141}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 80);
    ui::button_border({416, 132}, {180, 30}, focus_button_id == 2);
    ui::label_number_centered(scenario().win_criteria.culture.target(), '@', " ", {416, 141}, 180,
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 51, {66, 181}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::button_border({316, 172}, {80, 30}, focus_button_id == 3);
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.prosperity.target(), {316, 181},
      FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 80);
    ui::button_border({416, 172}, {180, 30}, focus_button_id == 4);
    ui::label_number_centered(scenario().win_criteria.prosperity.target(), '@', " ", {416, 181}, 180,
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 52, {66, 221}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::button_border({316, 212}, {80, 30}, focus_button_id == 5);
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.monuments.target(), {316, 221}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 80);
    ui::button_border({416, 212}, {180, 30}, focus_button_id == 6);
    ui::label_number_centered(scenario().win_criteria.monuments.target(), '@', " ", {416, 221}, 180,
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 53, {66, 261}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::button_border({316, 252}, {80, 30}, focus_button_id == 7);
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.kingdom.target(), {316, 261}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 80);
    ui::button_border({416, 252}, {180, 30}, focus_button_id == 8);
    ui::label_number_centered(scenario().win_criteria.kingdom.target(), '@', " ", {416, 261}, 180,
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 54, {66, 301}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::button_border({316, 292}, {80, 30}, focus_button_id == 9);
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.time_limit.enabled, {316, 301}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 80);
    ui::button_border({416, 292}, {180, 30}, focus_button_id == 10);
    int width
      = ui::label_number(scenario().win_criteria.time_limit.years, '+', " ", {436, 301}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + scenario().win_criteria.time_limit.years, {446 + width, 301},
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 55, {66, 341}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::button_border({316, 332}, {80, 30}, focus_button_id == 11);
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.survival_time.enabled, {316, 341},
      FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 80);
    ui::button_border({416, 332}, {180, 30}, focus_button_id == 12);
    width
      = ui::label_number(scenario().win_criteria.survival_time.years, '+', " ", {436, 341}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + scenario().win_criteria.survival_time.years, {446 + width, 341},
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 56, {66, 381}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::button_border({316, 372}, {80, 30}, focus_button_id == 13);
    ui::label(18, is_open_play ? 0 : scenario().win_criteria.population.target(), {316, 381},
      FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 80);
    ui::button_border({416, 372}, {180, 30}, focus_button_id == 14);
    ui::label_number_centered(scenario().win_criteria.population.target(), '@', " ", {416, 381}, 180,
      FONT_NORMAL_BLACK_ON_LIGHT);

    ui::end_widget();
}

static void handle_input(const mouse* m, const hotkeys* h) {
    const mouse dialog_mouse = m->in_dialog();
    if (generic_buttons_handle_mouse(&dialog_mouse, {0, 0}, buttons, 15, &focus_button_id, nullptr))
        return;
    if (input_go_back_requested(m, h))
        window_editor_attributes_show();
}

static void button_rating_toggle(int rating, int param2) {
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

static void button_rating_value(int rating, int param2) {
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

static void button_time_limit_toggle(int param1, int param2) {
    scenario_editor().toggle_time_limit();
}

static void button_time_limit_years(int param1, int param2) {
    window_numeric_input_show(screen_state().dialog_offset.x + 280, screen_state().dialog_offset.y + 200, 3, 999,
      [](int value) { scenario_editor().set_time_limit(value); });
}

static void button_survival_toggle(int param1, int param2) {
    scenario_editor().toggle_survival_time();
}

static void button_survival_years(int param1, int param2) {
    window_numeric_input_show(screen_state().dialog_offset.x + 280, screen_state().dialog_offset.y + 200, 3, 999,
      [](int value) { scenario_editor().set_survival_time(value); });
}

static void button_population_toggle(int param1, int param2) {
    scenario_editor().toggle_population();
}

static void button_population_value(int param1, int param2) {
    window_numeric_input_show(screen_state().dialog_offset.x + 280, screen_state().dialog_offset.y + 200, 5, 99999,
      [](int value) { scenario_editor().set_population(value); });
}

static void button_open_play_toggle(int param1, int param2) {
    scenario_editor().toggle_open_play();
}

void window_editor_win_criteria_show(void) {
    window_type window = {
        "window_editor_win_criteria",
        draw_background,
        draw_foreground,
        handle_input
    };
    window_show(&window);
}

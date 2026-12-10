#include "edit_request.h"

#include "game/resource.h"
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
#include "window/editor/requests.h"
#include "window/numeric_input.h"
#include "window/select_list.h"

static void button_year();
static void button_amount();
static void button_resource();
static void button_deadline_years();
static void button_kingdom();
static void button_delete();
static void button_save();

struct edit_request_data_t {
    int id;
    editor_request request;

    void reset() { *this = {}; }
};

static edit_request_data_t g_edit_request_data;

static void init(int id) {
    auto& data = g_edit_request_data;
    data.id = id;
    scenario_editor().request_get(id, &data.request);
}

static void draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
}

static void draw_foreground(int) {
    auto& data = g_edit_request_data;
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{0, 100}, {38, 11}, UiFlags_PanelOuter);
    ui::label(44, 21, {14, 114}, FONT_LARGE_BLACK_ON_LIGHT);

    if (ui::border_button({30, 152}, {60, 25}).clicked) {
        button_year();
    }
    ui::label_number_centered(data.request.year, '+', " ", {30, 158}, 60, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + data.request.year, {110, 158}, FONT_NORMAL_BLACK_ON_LIGHT);

    ui::label(44, 72, {250, 158}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({330, 152}, {80, 25}).clicked) {
        button_amount();
    }
    ui::label_number_centered(data.request.amount, '@', " ", {330, 158}, 80, FONT_NORMAL_BLACK_ON_LIGHT);

    if (ui::border_button({430, 152}, {100, 25}).clicked) {
        button_resource();
    }
    ui::label(23, data.request.resource, {430, 158}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 100);

    ui::label(44, 24, {40, 196}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({70, 190}, {140, 25}).clicked) {
        button_deadline_years();
    }
    ui::label_amount(8, 8, data.request.deadline_years, {80, 196}, FONT_NORMAL_BLACK_ON_LIGHT, " ");

    ui::label(44, 73, {300, 196}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({400, 190}, {80, 25}).clicked) {
        button_kingdom();
    }
    ui::label_number_centered(data.request.kingdom, '+', " ", {400, 196}, 80, FONT_NORMAL_BLACK_ON_LIGHT);

    if (ui::border_button({300, 234}, {100, 25}).clicked) {
        button_save();
    }
    ui::label(18, 3, {300, 240}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 100);

    if (ui::border_button({10, 234}, {250, 25}).clicked) {
        button_delete();
    }
    ui::label(44, 25, {10, 240}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);

    ui::end_widget();
}

static void handle_input(const mouse* m, const hotkeys* h) {
    auto& data = g_edit_request_data;
    if (ui::handle_input())
        return;
    if (input_go_back_requested(m, h))
        button_save();
}

static void set_year(int value) {
    auto& data = g_edit_request_data;
    data.request.year = value;
}

static void button_year() {
    window_numeric_input_show(screen_state().dialog_offset.x + 100, screen_state().dialog_offset.y + 50, 3, 999,
      set_year);
}

static void set_amount(int value) {
    auto& data = g_edit_request_data;
    data.request.amount = value;
}

static void button_amount() {
    auto& data = g_edit_request_data;
    int max_amount = 999;
    int max_digits = 3;
    if (data.request.resource == RESOURCE_DEBEN) {
        max_amount = 30000;
        max_digits = 5;
    }
    window_numeric_input_show(screen_state().dialog_offset.x + 190, screen_state().dialog_offset.y + 50, max_digits,
      max_amount, set_amount);
}

static void set_resource(int resource) {
    auto& data = g_edit_request_data;
    data.request.resource = (e_resource)resource;
    if (data.request.amount > 999)
        data.request.amount = 999;
}

static void button_resource() {
    window_select_list_show(screen_state().dialog_offset.x + 210, screen_state().dialog_offset.y + 40, 23, 17,
      set_resource);
}

static void set_deadline_years(int value) {
    auto& data = g_edit_request_data;
    data.request.deadline_years = value;
}

static void button_deadline_years() {
    window_numeric_input_show(screen_state().dialog_offset.x + 220, screen_state().dialog_offset.y + 100, 3, 999,
      set_deadline_years);
}

static void set_kingdom(int value) {
    auto& data = g_edit_request_data;
    data.request.kingdom = value;
}

static void button_kingdom() {
    window_numeric_input_show(screen_state().dialog_offset.x + 260, screen_state().dialog_offset.y + 100, 3, 100,
      set_kingdom);
}

static void button_delete() {
    auto& data = g_edit_request_data;
    scenario_editor().request_delete(data.id);
    window_editor_requests_show();
}

static void button_save() {
    auto& data = g_edit_request_data;
    scenario_editor().request_save(data.id, &data.request);
    window_editor_requests_show();
}

void window_editor_edit_request_show(int id) {
    window_type window = {
        "window_editor_edit_request",
        draw_background,
        draw_foreground,
        handle_input
    };
    init(id);
    window_show(&window);
}

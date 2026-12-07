#include "edit_demand_change.h"

#include "core/string.h"
#include "empire/empire.h"
#include "empire/type.h"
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
#include "io/gamefiles/lang.h"
#include "scenario/editor.h"
#include "scenario/scenario.h"
#include "window/editor/demand_changes.h"
#include "window/editor/window_editor.h"
#include "window/numeric_input.h"
#include "window/select_list.h"

#define MAX_ROUTES 20
#define NAME_LENGTH 50

static void button_year(int param1, int param2);
static void button_resource(int param1, int param2);
static void button_route(int param1, int param2);
static void button_toggle_rise(int param1, int param2);
static void button_delete(int param1, int param2);
static void button_save(int param1, int param2);

static generic_button buttons[] = {{30, 152, 60, 25, button_year, button_none},
                                   {190, 152, 120, 25, button_resource, button_none},
                                   {420, 152, 200, 25, button_route, button_none},
                                   {350, 192, 100, 25, button_toggle_rise, button_none},
                                   {30, 230, 250, 25, button_delete, button_none},
                                   {320, 230, 100, 25, button_save, button_none}};

static pcstr UNKNOWN = "???";
static uint8_t route_display_names[MAX_ROUTES][NAME_LENGTH];

struct edit_demand_change_data_t {
    int id;
    editor_demand_change demand_change;
    int focus_button_id;
    int route_ids[MAX_ROUTES];
    std::array<xstring, MAX_ROUTES> route_names;
    int num_routes;

    void reset() { *this = {}; }
};

static edit_demand_change_data_t g_edit_demand_change_data;

static void create_display_name(int route_id, pcstr city_name) {
    pstr dst = (pstr)route_display_names[route_id];
    int offset = string_from_int((uint8_t*)dst, route_id, 0);
    dst[offset++] = ' ';
    dst[offset++] = '-';
    dst[offset++] = ' ';
    strcpy(dst + offset, city_name);
}

static void init(int id) {
    auto& data = g_edit_demand_change_data;
    data.id = id;
    scenario_editor().demand_change_get(id, &data.demand_change);

    data.num_routes = 0;
    for (int i = 1; i < MAX_ROUTES; i++) {
        int city_id = empire().get_city_for_trade_route(i);
        empire_city* city = empire().city(city_id);
        if (city && (city->type == EMPIRE_CITY_PHARAOH || city->type == EMPIRE_CITY_EGYPTIAN_TRADING)) {
            create_display_name(i, localization().get_string(21, city->name_id));

            data.route_ids[data.num_routes] = i;
            data.route_names[data.num_routes] = (pcstr)route_display_names[i];
            data.num_routes++;
        } else {
            create_display_name(i, UNKNOWN);
        }
    }
}

static void draw_background(int) {
    window_editor_map_draw_all();
}

static void draw_foreground(int) {
    auto& data = g_edit_demand_change_data;
    ui::begin_widget(screen_state().dialog_offset);

    ui::panel(vec2i{0, 100}, {40, 11}, UiFlags_PanelOuter);
    ui::label(44, 94, {20, 114}, FONT_LARGE_BLACK_ON_LIGHT);

    ui::button_border({30, 152}, {60, 25}, data.focus_button_id == 1);
    ui::label_number_centered(data.demand_change.year, '+', " ", {30, 158}, 60, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + data.demand_change.year, {100, 158}, FONT_NORMAL_BLACK_ON_LIGHT);

    ui::button_border({190, 152}, {120, 25}, data.focus_button_id == 2);
    ui::label(23, data.demand_change.resource, {190, 158}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 120);

    ui::label(44, 97, {330, 158}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::button_border({420, 152}, {200, 25}, data.focus_button_id == 3);
    ui::label((pcstr)route_display_names[data.demand_change.route_id], {420, 158}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 200);

    ui::label(44, 100, {60, 198}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::button_border({350, 192}, {100, 25}, data.focus_button_id == 4);
    ui::label(44, data.demand_change.is_rise ? 99 : 98, {350, 198}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered,
      100);

    ui::button_border({30, 230}, {250, 25}, data.focus_button_id == 5);
    ui::label(44, 101, {30, 236}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);

    ui::button_border({320, 230}, {100, 25}, data.focus_button_id == 6);
    ui::label(18, 3, {320, 236}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 100);

    ui::end_widget();
}

static void handle_input(const mouse* m, const hotkeys* h) {
    auto& data = g_edit_demand_change_data;
    const mouse dialog_mouse = m->in_dialog();
    if (generic_buttons_handle_mouse(&dialog_mouse, {0, 0}, buttons, 6, &data.focus_button_id, nullptr))
        return;
    if (input_go_back_requested(m, h))
        button_save(0, 0);
}

static void set_year(int value) {
    auto& data = g_edit_demand_change_data;
    data.demand_change.year = value;
}

static void button_year(int param1, int param2) {
    window_numeric_input_show(screen_state().dialog_offset.x + 100, screen_state().dialog_offset.y + 50, 3, 999,
      set_year);
}

static void set_resource(int value) {
    auto& data = g_edit_demand_change_data;
    data.demand_change.resource = value;
}

static void button_resource(int param1, int param2) {
    window_select_list_show(screen_state().dialog_offset.x + 320, screen_state().dialog_offset.y + 40, 23, 16,
      set_resource);
}

static void set_route_id(int index) {
    auto& data = g_edit_demand_change_data;
    data.demand_change.route_id = data.route_ids[index];
}

static void button_route(int param1, int param2) {
    auto& data = g_edit_demand_change_data;
    window_select_list_show_text(screen_state().dialog_offset.x + 200, screen_state().dialog_offset.y + 50,
      make_span(data.route_names), set_route_id);
}

static void button_toggle_rise(int param1, int param2) {
    auto& data = g_edit_demand_change_data;
    data.demand_change.is_rise = !data.demand_change.is_rise;
}

static void button_delete(int param1, int param2) {
    auto& data = g_edit_demand_change_data;
    scenario_editor().demand_change_delete(data.id);
    window_editor_demand_changes_show();
}

static void button_save(int param1, int param2) {
    auto& data = g_edit_demand_change_data;
    scenario_editor().demand_change_save(data.id, &data.demand_change);
    window_editor_demand_changes_show();
}

void window_editor_edit_demand_change_show(int id) {
    window_type window = {
        "window_editor_edit_demand_change",
        draw_background,
        draw_foreground,
        handle_input
    };
    init(id);
    window_show(&window);
}

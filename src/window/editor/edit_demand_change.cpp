#include "edit_demand_change.h"

#include "core/string.h"
#include "empire/empire.h"
#include "empire/type.h"
#include "graphics/font.h"
#include "graphics/elements/button.h"
#include "graphics/elements/ui.h"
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

static void button_year();
static void button_resource();
static void button_route();
static void button_toggle_rise();
static void button_delete();
static void button_save();

static pcstr UNKNOWN = "???";
static uint8_t route_display_names[MAX_ROUTES][NAME_LENGTH];

struct window_editor_edit_demand_change : window_base {
    window_editor_edit_demand_change() { id = "window_editor_edit_demand_change"; }

    int demand_change_id;
    editor_demand_change demand_change;
    int route_ids[MAX_ROUTES];
    std::array<xstring, MAX_ROUTES> route_names;
    int num_routes;

    void init(int item_id);
    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_editor_edit_demand_change g_window_editor_edit_demand_change;

static void create_display_name(int route_id, pcstr city_name) {
    pstr dst = (pstr)route_display_names[route_id];
    int offset = string_from_int((uint8_t*)dst, route_id, 0);
    dst[offset++] = ' ';
    dst[offset++] = '-';
    dst[offset++] = ' ';
    strcpy(dst + offset, city_name);
}

void window_editor_edit_demand_change::init(int item_id) {
    demand_change_id = item_id;
    scenario_editor().demand_change_get(item_id, &demand_change);

    num_routes = 0;
    for (int i = 1; i < MAX_ROUTES; i++) {
        int city_id = empire().get_city_for_trade_route(i);
        empire_city* city = empire().city(city_id);
        if (city && (city->type == EMPIRE_CITY_PHARAOH || city->type == EMPIRE_CITY_EGYPTIAN_TRADING)) {
            create_display_name(i, localization().get_string(21, city->name_id));

            route_ids[num_routes] = i;
            route_names[num_routes] = (pcstr)route_display_names[i];
            num_routes++;
        } else {
            create_display_name(i, UNKNOWN);
        }
    }
}

void window_editor_edit_demand_change::draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
}

void window_editor_edit_demand_change::draw_foreground(int) {
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{0, 100}, {40, 11}, UiFlags_PanelOuter);
    ui::label(44, 94, {20, 114}, FONT_LARGE_BLACK_ON_LIGHT);

    if (ui::border_button({30, 152}, {60, 25}).clicked) {
        button_year();
    }
    ui::label_number_centered(demand_change.year, '+', " ", {30, 158}, 60, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + demand_change.year, {100, 158}, FONT_NORMAL_BLACK_ON_LIGHT);

    if (ui::border_button({190, 152}, {120, 25}).clicked) {
        button_resource();
    }
    ui::label(23, demand_change.resource, {190, 158}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 120);

    ui::label(44, 97, {330, 158}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({420, 152}, {200, 25}).clicked) {
        button_route();
    }
    ui::label((pcstr)route_display_names[demand_change.route_id], {420, 158}, FONT_NORMAL_BLACK_ON_LIGHT,
      UiFlags_AlignCentered, 200);

    ui::label(44, 100, {60, 198}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({350, 192}, {100, 25}).clicked) {
        button_toggle_rise();
    }
    ui::label(44, demand_change.is_rise ? 99 : 98, {350, 198}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 100);

    if (ui::border_button({30, 230}, {250, 25}).clicked) {
        button_delete();
    }
    ui::label(44, 101, {30, 236}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);

    if (ui::border_button({320, 230}, {100, 25}).clicked) {
        button_save();
    }
    ui::label(18, 3, {320, 236}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 100);

    ui::end_widget();
}

void window_editor_edit_demand_change::handle_input() {
    if (ui::handle_input())
        return;
    if (input_go_back_requested())
        button_save();
}

static void set_year(int value) {
    auto& data = g_window_editor_edit_demand_change;
    data.demand_change.year = value;
}

static void button_year() {
    window_numeric_input_show(screen_state().dialog_offset.x + 100, screen_state().dialog_offset.y + 50, 3, 999,
      set_year);
}

static void set_resource(int value) {
    auto& data = g_window_editor_edit_demand_change;
    data.demand_change.resource = value;
}

static void button_resource() {
    window_select_list_show(screen_state().dialog_offset.x + 320, screen_state().dialog_offset.y + 40, 23, 16,
      set_resource);
}

static void set_route_id(int index) {
    auto& data = g_window_editor_edit_demand_change;
    data.demand_change.route_id = data.route_ids[index];
}

static void button_route() {
    auto& data = g_window_editor_edit_demand_change;
    window_select_list_show_text(screen_state().dialog_offset.x + 200, screen_state().dialog_offset.y + 50,
      make_span(data.route_names), set_route_id);
}

static void button_toggle_rise() {
    auto& data = g_window_editor_edit_demand_change;
    data.demand_change.is_rise = !data.demand_change.is_rise;
}

static void button_delete() {
    auto& data = g_window_editor_edit_demand_change;
    scenario_editor().demand_change_delete(data.demand_change_id);
    window_editor_demand_changes_show();
}

static void button_save() {
    auto& data = g_window_editor_edit_demand_change;
    scenario_editor().demand_change_save(data.demand_change_id, &data.demand_change);
    window_editor_demand_changes_show();
}

void window_editor_edit_demand_change_show(int id) {
    g_window_editor_edit_demand_change.init(id);
    g_window_manager.show(g_window_editor_edit_demand_change.stack_ref());
}

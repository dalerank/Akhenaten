#include "attributes.h"

#include "core/string.h"
#include "core/custom_span.hpp"
#include "game/file_editor.h"
#include "game/resource.h"
#include "graphics/font.h"
#include "graphics/elements/arrow_button.h"
#include "graphics/elements/ui.h"
#include "graphics/elements/button.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/image.h"
#include "graphics/image_groups.h"
#include "graphics/screen.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "input/input.h"
#include "io/gamefiles/lang.h"
#include "scenario/editor.h"
#include "scenario/scenario.h"
#include "widget/input_box.h"
#include "widget/widget_minimap.h"
#include "widget/sidebar/editor.h"
#include "window/editor/allowed_buildings.h"
#include "window/editor/demand_changes.h"
#include "window/editor/invasions.h"
#include "window/editor/window_editor.h"
#include "window/editor/price_changes.h"
#include "window/editor/requests.h"
#include "window/editor/special_events.h"
#include "window/editor/starting_conditions.h"
#include "window/editor/win_criteria.h"
#include "window/select_list.h"

static void button_starting_conditions();
static void button_requests();
static void button_enemy();
static void button_invasions();
static void button_allowed_buildings();
static void button_win_criteria();
static void button_special_events();
static void button_price_changes();
static void button_demand_changes();
static void button_generate_map();
static void change_climate();
static void change_image(int forward);


struct window_editor_attributes : window_base {
    window_editor_attributes() { id = "window_editor_attributes"; }

    input_box scenario_description_input = {92, 40, 19, 2, FONT_NORMAL_WHITE_ON_DARK};
    int is_paused;
    bstring64 subtitle;

    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_editor_attributes g_window_editor_attributes;

static void start(void) {
    auto& data = g_window_editor_attributes;
    if (data.is_paused)
        input_box_resume(&data.scenario_description_input);
    else {
        data.subtitle = scenario().subtitle.c_str();
        input_box_start(&data.scenario_description_input, (uint8_t*)data.subtitle.data(), MAX_SUBTITLE - 1, 1);
    }
}

static void stop(int paused) {
    auto& data = g_window_editor_attributes;
    if (paused)
        input_box_pause(&data.scenario_description_input);
    else {
        input_box_stop(&data.scenario_description_input);
    }
    data.is_paused = paused;
    scenario_editor().update_subtitle(data.subtitle.c_str());
}

void window_editor_attributes::draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
    widget_sidebar_editor_buttons(2);
}

void window_editor_attributes::draw_foreground(int) {
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{0, 28}, {30, 28}, UiFlags_PanelOuter);

    input_box_draw(&scenario_description_input);
    ui::register_input_box(&scenario_description_input);

    if (ui::border_button({212, 76}, {250, 30}).clicked) {
        button_starting_conditions();
    }
    ui::label(44, 88, {212, 85}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);

    ui::label(44, 76, {32, 125}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({212, 116}, {250, 30}).clicked) {
        change_climate();
    }
    ui::label(44, 77 + scenario().climate, {212, 125}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);

    ui::label(44, 40, {32, 165}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({212, 156}, {250, 30}).clicked) {
        button_requests();
    }

    editor_request request;
    scenario_editor().request_get(0, &request);
    if (request.resource) {
        ui::label_year(scenario().start_year + request.year, {222, 165}, FONT_NORMAL_BLACK_ON_LIGHT);
        int width = ui::label_number(request.amount, '@', " ", {312, 165}, FONT_NORMAL_BLACK_ON_LIGHT);
        int offset = request.resource + resource_image_offset(request.resource, RESOURCE_IMAGE_ICON);
        ui::eimage(image_id_from_group(GROUP_EDITOR_RESOURCE_ICONS) + offset, {322 + width, 160});
    } else {
        ui::label(44, 19, {212, 165}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);
    }

    ui::label(44, 41, {32, 205}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({212, 196}, {250, 30}).clicked) {
        button_enemy();
    }
    ui::label(37, scenario().enemy_id, {212, 205}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);

    ui::label(44, 42, {32, 245}, FONT_NORMAL_BLACK_ON_LIGHT);
    if (ui::border_button({212, 236}, {250, 30}).clicked) {
        button_invasions();
    }

    editor_invasion invasion;
    scenario_editor().invasion_get(0, &invasion);
    if (invasion.type) {
        ui::label_year(scenario().start_year + invasion.year, {222, 245}, FONT_NORMAL_BLACK_ON_LIGHT);
        int width = ui::label_number(invasion.amount, '@', " ", {302, 245}, FONT_NORMAL_BLACK_ON_LIGHT);
        ui::label(34, invasion.type, {302 + width, 245}, FONT_NORMAL_BLACK_ON_LIGHT);
    } else {
        ui::label(44, 20, {212, 245}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);
    }

    if (ui::border_button({212, 276}, {250, 30}).clicked) {
        button_allowed_buildings();
    }
    ui::label(44, 44, {212, 285}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);

    if (ui::border_button({212, 316}, {250, 30}).clicked) {
        button_win_criteria();
    }
    ui::label(44, 45, {212, 325}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);

    if (ui::border_button({212, 356}, {250, 30}).clicked) {
        button_special_events();
    }
    ui::label(44, 49, {212, 365}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);

    if (ui::border_button({212, 396}, {250, 30}).clicked) {
        button_price_changes();
    }
    ui::label(44, 95, {212, 405}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);

    if (ui::border_button({212, 436}, {250, 30}).clicked) {
        button_demand_changes();
    }
    ui::label(44, 94, {212, 445}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);

    if (ui::border_button({18, 248}, {184, 26}).clicked) {
        button_generate_map();
    }
    ui::label(ui::str_from_key("#editor_generate_map"), {18, 254}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered,
      184);

    ui::button_border({18, 278}, {184, 144}, 0);
    ui::eimage(image_id_from_group(GROUP_EDITOR_SCENARIO_IMAGE) + scenario().image_id, {20, 280});

    if (ui::arrow_image_button(19, {20, 424}, 24).clicked) {
        change_image(0);
    }
    if (ui::arrow_image_button(21, {44, 424}, 24).clicked) {
        change_image(1);
    }

    ui::end_widget();
}

void window_editor_attributes::handle_input() {
    if (ui::handle_input())
        return;
    if (input_go_back_requested()) {
        stop(0);
        window_editor_map_show();
    }
}

static void button_starting_conditions() {
    stop(1);
    window_editor_starting_conditions_show();
}

static void button_requests() {
    stop(1);
    window_editor_requests_show();
}

static void set_enemy(int enemy) {
    scenario_editor().set_enemy(enemy);
    start();
}

static void button_enemy() {
    stop(1);
    window_select_list_show(screen_state().dialog_offset.x + 12, screen_state().dialog_offset.y + 40, 37, 20,
      set_enemy);
}

static void button_invasions() {
    stop(1);
    window_editor_invasions_show();
}

static void button_allowed_buildings() {
    stop(1);
    window_editor_allowed_buildings_show();
}

static void button_win_criteria() {
    stop(1);
    window_editor_win_criteria_show();
}

static void button_special_events() {
    stop(1);
    window_editor_special_events_show();
}

static void button_price_changes() {
    stop(1);
    window_editor_price_changes_show();
}

static void button_demand_changes() {
    stop(1);
    window_editor_demand_changes_show();
}

static xstring s_landscape_sizes[6];

static void landscape_size_selected(int size) {
    if (size < 0 || size > 5)
        return;
    stop(0);
    game_file_editor_generate_scenario(size);
    window_editor_map_show();
}

static void button_generate_map() {
    for (int i = 0; i < 6; i++) {
        s_landscape_sizes[i] = localization().get_string(44, 121 + i);
    }
    stop(1);
    window_select_list_show_text(screen_state().dialog_offset.x + 50, screen_state().dialog_offset.y + 50,
      make_span(s_landscape_sizes), landscape_size_selected);
}

static void change_climate() {
    scenario_editor().cycle_climate();
    //    image_load_main_paks(scenario().climate, 1, 0);
    widget_minimap_invalidate();
}

static void change_image(int forward) {
    scenario_editor().cycle_image(forward);
}

void window_editor_attributes_show(void) {
    start();
    g_window_manager.show(g_window_editor_attributes.stack_ref());
}

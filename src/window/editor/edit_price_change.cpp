#include "edit_price_change.h"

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
#include "window/editor/price_changes.h"
#include "window/numeric_input.h"
#include "window/select_list.h"

static void button_year();
static void button_resource();
static void button_toggle_rise();
static void button_amount();
static void button_delete();
static void button_save();

struct window_editor_edit_price_change : window_base {
    window_editor_edit_price_change() { id = "window_editor_edit_price_change"; }

    int price_change_id;
    editor_price_change price_change;

    void init(int item_id);
    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_editor_edit_price_change g_window_editor_edit_price_change;

void window_editor_edit_price_change::init(int item_id) {
    price_change_id = item_id;
    scenario_editor().price_change_get(item_id, &price_change);
}

void window_editor_edit_price_change::draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
}

void window_editor_edit_price_change::draw_foreground(int) {
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{0, 100}, {38, 11}, UiFlags_PanelOuter);
    ui::label(44, 95, {20, 114}, FONT_LARGE_BLACK_ON_LIGHT);

    if (ui::border_button({30, 152}, {60, 25}).clicked) {
        button_year();
    }
    ui::label_number_centered(price_change.year, '+', " ", {30, 158}, 60, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + price_change.year, {100, 158}, FONT_NORMAL_BLACK_ON_LIGHT);

    if (ui::border_button({240, 152}, {120, 25}).clicked) {
        button_resource();
    }
    ui::label(23, price_change.resource, {240, 158}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 120);

    if (ui::border_button({100, 192}, {200, 25}).clicked) {
        button_toggle_rise();
    }
    ui::label(44, price_change.is_rise ? 104 : 103, {100, 198}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 200);

    if (ui::border_button({350, 192}, {100, 25}).clicked) {
        button_amount();
    }
    ui::label_number_centered(price_change.amount, '@', " ", {350, 198}, 100, FONT_NORMAL_BLACK_ON_LIGHT);

    if (ui::border_button({30, 230}, {250, 25}).clicked) {
        button_delete();
    }
    ui::label(44, 105, {30, 236}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);

    if (ui::border_button({320, 230}, {100, 25}).clicked) {
        button_save();
    }
    ui::label(18, 3, {320, 236}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 100);

    ui::end_widget();
}

void window_editor_edit_price_change::handle_input() {
    if (ui::handle_input()) {
        return;
    }

    if (input_go_back_requested()) {
        button_save();
    }
}

static void set_year(int value) {
    auto& data = g_window_editor_edit_price_change;
    data.price_change.year = value;
}

static void button_year() {
    window_numeric_input_show(screen_state().dialog_offset.x + 100, screen_state().dialog_offset.y + 50, 3, 999,
      set_year);
}

static void set_resource(int value) {
    auto& data = g_window_editor_edit_price_change;
    data.price_change.resource = (e_resource)value;
}

static void button_resource() {
    window_select_list_show(screen_state().dialog_offset.x + 25, screen_state().dialog_offset.y + 40, 23, 16,
      set_resource);
}

static void button_toggle_rise() {
    auto& data = g_window_editor_edit_price_change;
    data.price_change.is_rise = !data.price_change.is_rise;
}

static void set_amount(int value) {
    auto& data = g_window_editor_edit_price_change;
    data.price_change.amount = value;
}

static void button_amount() {
    window_numeric_input_show(screen_state().dialog_offset.x + 460, screen_state().dialog_offset.y + 50, 2, 99,
      set_amount);
}

static void button_delete() {
    auto& data = g_window_editor_edit_price_change;
    scenario_editor().price_change_delete(data.price_change_id);
    window_editor_price_changes_show();
}

static void button_save() {
    auto& data = g_window_editor_edit_price_change;
    scenario_editor().price_change_save(data.price_change_id, &data.price_change);
    window_editor_price_changes_show();
}

void window_editor_edit_price_change_show(int id) {
    g_window_editor_edit_price_change.init(id);
    g_window_manager.show(g_window_editor_edit_price_change.stack_ref());
}

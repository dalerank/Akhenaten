#include "edit_invasion.h"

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
#include "scenario/types.h"
#include "window/editor/invasions.h"
#include "window/editor/window_editor.h"
#include "window/numeric_input.h"
#include "window/select_list.h"

static void button_year();
static void button_amount();
static void button_type();
static void button_from();
static void button_attack();
static void button_delete();
static void button_save();

struct window_editor_edit_invasion : window_base {
    window_editor_edit_invasion() { id = "window_editor_edit_invasion"; }

    int invasion_id;
    editor_invasion invasion;

    void init(int item_id);
    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_editor_edit_invasion g_window_editor_edit_invasion;

void window_editor_edit_invasion::init(int item_id) {
    invasion_id = item_id;
    scenario_editor().invasion_get(item_id, &invasion);
}

void window_editor_edit_invasion::draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
}

void window_editor_edit_invasion::draw_foreground(int) {
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{0, 100}, {38, 11}, UiFlags_PanelOuter);
    ui::label(44, 22, {14, 114}, FONT_LARGE_BLACK_ON_LIGHT);

    if (ui::border_button({30, 152}, {60, 25}).clicked) {
        button_year();
    }
    ui::label_number_centered(invasion.year, '+', " ", {30, 158}, 60, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::label_year(scenario().start_year + invasion.year, {100, 158}, FONT_NORMAL_BLACK_ON_LIGHT);

    if (ui::border_button({200, 152}, {80, 25}).clicked) {
        button_amount();
    }
    ui::label_number_centered(invasion.amount, '@', " ", {200, 158}, 80, FONT_NORMAL_BLACK_ON_LIGHT);

    if (ui::border_button({320, 152}, {200, 25}).clicked) {
        button_type();
    }
    ui::label(34, invasion.type, {320, 158}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 200);

    if (invasion.type != INVASION_TYPE_DISTANT_BATTLE) {
        ui::label(44, 27, {40, 196}, FONT_NORMAL_BLACK_ON_LIGHT);
        if (ui::border_button({130, 190}, {190, 25}).clicked) {
            button_from();
        }
        ui::label(35, invasion.from, {130, 196}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 190);

        if (ui::border_button({341, 190}, {220, 25}).clicked) {
            button_attack();
        }
        ui::label(36, invasion.attack_type, {341, 196}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 220);
    }

    if (ui::border_button({310, 230}, {100, 25}).clicked) {
        button_save();
    }
    ui::label(18, 3, {310, 236}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 100);

    if (ui::border_button({20, 230}, {250, 25}).clicked) {
        button_delete();
    }
    ui::label(44, 26, {20, 236}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 250);

    ui::end_widget();
}

void window_editor_edit_invasion::handle_input() {
    if (ui::handle_input())
        return;
    if (input_go_back_requested())
        button_save();
}

static void set_year(int value) {
    auto& data = g_window_editor_edit_invasion;
    data.invasion.year = value;
}

static void button_year() {
    window_numeric_input_show(screen_state().dialog_offset.x + 100, screen_state().dialog_offset.y + 50, 3, 999,
      set_year);
}

static void set_amount(int value) {
    auto& data = g_window_editor_edit_invasion;
    data.invasion.amount = value;
}

static void button_amount() {
    window_numeric_input_show(screen_state().dialog_offset.x + 60, screen_state().dialog_offset.y + 50, 3, 200,
      set_amount);
}

static void set_type(int value) {
    auto& data = g_window_editor_edit_invasion;
    data.invasion.type = value == 3 ? 4 : value;
}

static void button_type() {
    window_select_list_show(screen_state().dialog_offset.x + 100, screen_state().dialog_offset.y + 120, 34, 4,
      set_type);
}

static void set_from(int value) {
    auto& data = g_window_editor_edit_invasion;
    data.invasion.from = value;
}

static void button_from() {
    auto& data = g_window_editor_edit_invasion;
    if (data.invasion.type != INVASION_TYPE_DISTANT_BATTLE)
        window_select_list_show(screen_state().dialog_offset.x + 330, screen_state().dialog_offset.y + 50, 35, 9,
          set_from);
}

static void set_attack(int value) {
    auto& data = g_window_editor_edit_invasion;
    data.invasion.attack_type = (e_formation_attack_type)value;
}

static void button_attack() {
    auto& data = g_window_editor_edit_invasion;
    if (data.invasion.type != INVASION_TYPE_DISTANT_BATTLE)
        window_select_list_show(screen_state().dialog_offset.x + 120, screen_state().dialog_offset.y + 120, 36, 5,
          set_attack);
}

static void button_delete() {
    auto& data = g_window_editor_edit_invasion;
    scenario_editor().invasion_delete(data.invasion_id);
    window_editor_invasions_show();
}

static void button_save() {
    auto& data = g_window_editor_edit_invasion;
    scenario_editor().invasion_save(data.invasion_id, &data.invasion);
    window_editor_invasions_show();
}

void window_editor_edit_invasion_show(int id) {
    g_window_editor_edit_invasion.init(id);
    g_window_manager.show(g_window_editor_edit_invasion.stack_ref());
}

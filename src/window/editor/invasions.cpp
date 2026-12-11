#include "invasions.h"

#include "graphics/font.h"
#include "graphics/elements/ui.h"
#include "graphics/screen.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "input/input.h"
#include "scenario/editor.h"
#include "scenario/scenario.h"
#include "window/editor/attributes.h"
#include "window/editor/edit_invasion.h"
#include "window/editor/window_editor.h"

static void button_invasion(int id);

struct window_editor_invasions : window_base {
    window_editor_invasions() { id = "window_editor_invasions"; }

    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_editor_invasions g_window_editor_invasions;

void window_editor_invasions::draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
}

void window_editor_invasions::draw_foreground(int) {
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{0, 0}, {40, 30}, UiFlags_PanelOuter);
    ui::label(44, 15, {20, 12}, FONT_LARGE_BLACK_ON_LIGHT);
    ui::label(13, 3, {0, 456}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 640);
    ui::text_multiline(ui::str(152, 2), vec2i{32, 376}, 576, FONT_NORMAL_BLACK_ON_LIGHT, 0);

    for (int i = 0; i < 20; i++) {
        int x, y;
        if (i < 10) {
            x = 20;
            y = 42 + 30 * i;
        } else {
            x = 320;
            y = 42 + 30 * (i - 10);
        }
        if (ui::border_button({x, y}, {290, 25}).clicked) {
            button_invasion(i);
        }
        editor_invasion invasion;
        scenario_editor().invasion_get(i, &invasion);
        if (invasion.type) {
            ui::label_number(invasion.year, '+', " ", {x + 6, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
            ui::label_year(scenario().start_year + invasion.year, {x + 60, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
            int width = ui::label_number(invasion.amount, '@', " ", {x + 120, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
            ui::label(34, invasion.type, {x + 115 + width, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
        } else {
            ui::label(44, 23, {x, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 290);
        }
    }

    ui::end_widget();
}

void window_editor_invasions::handle_input() {
    if (ui::handle_input())
        return;
    if (input_go_back_requested())
        window_editor_attributes_show();
}

static void button_invasion(int id) {
    window_editor_edit_invasion_show(id);
}

void window_editor_invasions_show(void) {
    g_window_manager.show(g_window_editor_invasions.stack_ref());
}

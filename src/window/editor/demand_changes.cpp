#include "demand_changes.h"

#include "game/resource.h"
#include "graphics/font.h"
#include "graphics/image.h"
#include "graphics/elements/button.h"
#include "graphics/elements/ui.h"
#include "graphics/screen.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/view/view.h"
#include "graphics/image_groups.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "input/input.h"
#include "scenario/editor.h"
#include "scenario/scenario.h"
#include "window/editor/attributes.h"
#include "window/editor/edit_demand_change.h"
#include "window/editor/window_editor.h"

static void button_demand_change(int id);

struct window_editor_demand_changes : window_base {
    window_editor_demand_changes() { id = "window_editor_demand_changes"; }

    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_editor_demand_changes g_window_editor_demand_changes;

void window_editor_demand_changes::draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
}

void window_editor_demand_changes::draw_foreground(int) {
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{0, 0}, {40, 23}, UiFlags_PanelOuter);
    ui::label(44, 94, {20, 14}, FONT_LARGE_BLACK_ON_LIGHT);
    ui::label(13, 3, {0, 342}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 640);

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
            button_demand_change(i);
        }
        editor_demand_change demand_change;
        scenario_editor().demand_change_get(i, &demand_change);
        if (demand_change.year) {
            ui::label_number(demand_change.year, '+', " ", {x + 10, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
            ui::label_year(scenario().start_year + demand_change.year, {x + 35, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
            int offset = demand_change.resource + resource_image_offset(demand_change.resource, RESOURCE_IMAGE_ICON);
            ui::eimage(image_id_from_group(GROUP_EDITOR_RESOURCE_ICONS) + offset, vec2i{x + 115, y + 3});
            int width = ui::text(ui::str(44, 97), {x + 140, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
            width += ui::label_number(demand_change.route_id, '@', " ", {x + 140 + width, y + 6},
              FONT_NORMAL_BLACK_ON_LIGHT);
            ui::label(44, demand_change.is_rise ? 99 : 98, {x + 140 + width, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
        } else {
            ui::label(44, 96, {x, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 290);
        }
    }

    ui::end_widget();
}

void window_editor_demand_changes::handle_input() {
    if (ui::handle_input())
        return;
    if (input_go_back_requested())
        window_editor_attributes_show();
}

static void button_demand_change(int id) {
    window_editor_edit_demand_change_show(id);
}

void window_editor_demand_changes_show(void) {
    g_window_manager.show(g_window_editor_demand_changes.stack_ref());
}

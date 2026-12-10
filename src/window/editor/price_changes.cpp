#include "price_changes.h"

#include "game/resource.h"
#include "graphics/font.h"
#include "graphics/image.h"
#include "graphics/elements/button.h"
#include "graphics/elements/ui.h"
#include "graphics/screen.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/image_groups.h"
#include "graphics/view/view.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "input/input.h"
#include "scenario/editor.h"
#include "scenario/scenario.h"
#include "window/editor/attributes.h"
#include "window/editor/edit_price_change.h"
#include "window/editor/window_editor.h"

static void button_price_change(int id);

static void draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
}

static void draw_foreground(int) {
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{0, 0}, {40, 30}, UiFlags_PanelOuter);
    ui::label(44, 95, {20, 12}, FONT_LARGE_BLACK_ON_LIGHT);
    ui::label(13, 3, {0, 456}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 640);
    ui::text_multiline(ui::str(152, 3), vec2i{32, 376}, 576, FONT_NORMAL_BLACK_ON_LIGHT, 0);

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
            button_price_change(i);
        }
        editor_price_change price_change;
        scenario_editor().price_change_get(i, &price_change);
        if (price_change.year) {
            ui::label_number(price_change.year, '+', " ", {x + 10, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
            ui::label_year(scenario().start_year + price_change.year, {x + 65, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
            int offset = price_change.resource + resource_image_offset(price_change.resource, RESOURCE_IMAGE_ICON);
            ui::eimage(image_id_from_group(GROUP_EDITOR_RESOURCE_ICONS) + offset, vec2i{x + 140, y + 3});
            int width
              = ui::text(ui::str(44, price_change.is_rise ? 104 : 103), {x + 170, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
            ui::label_number(price_change.amount, '@', " ", {x + 170 + width, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
        } else {
            ui::label(44, 102, {x, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 290);
        }
    }

    ui::end_widget();
}

static void handle_input(const mouse* m, const hotkeys* h) {
    if (ui::handle_input())
        return;
    if (input_go_back_requested(m, h))
        window_editor_attributes_show();
}

static void button_price_change(int id) {
    window_editor_edit_price_change_show(id);
}

void window_editor_price_changes_show(void) {
    static window_type window = {
        "window_editor_price_changes",
        draw_background,
        draw_foreground,
        handle_input
    };
    window_show(&window);
}

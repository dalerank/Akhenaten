#include "requests.h"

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
#include "window/editor/edit_request.h"
#include "window/editor/window_editor.h"

static void button_request(int id);

struct window_editor_requests : window_base {
    window_editor_requests() { id = "window_editor_requests"; }

    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_editor_requests g_window_editor_requests;

void window_editor_requests::draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
}

void window_editor_requests::draw_foreground(int) {
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{0, 0}, {40, 30}, UiFlags_PanelOuter);
    ui::label(44, 14, {20, 12}, FONT_LARGE_BLACK_ON_LIGHT);
    ui::label(13, 3, {0, 456}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 640);
    ui::text_multiline(ui::str(152, 1), vec2i{32, 376}, 576, FONT_NORMAL_BLACK_ON_LIGHT, 0);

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
            button_request(i);
        }
        editor_request request;
        scenario_editor().request_get(i, &request);
        if (request.resource) {
            ui::label_number(request.year, '+', " ", {x + 20, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
            ui::label_year(scenario().start_year + request.year, {x + 80, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
            int width = ui::label_number(request.amount, '@', " ", {x + 180, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT);
            int offset = request.resource + resource_image_offset(request.resource, RESOURCE_IMAGE_ICON);
            ui::eimage(image_id_from_group(GROUP_EDITOR_RESOURCE_ICONS) + offset, vec2i{x + 190 + width, y + 3});
        } else {
            ui::label(44, 23, {x, y + 6}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 290);
        }
    }

    ui::end_widget();
}

void window_editor_requests::handle_input() {
    if (ui::handle_input())
        return;

    if (input_go_back_requested())
        window_editor_attributes_show();
}

static void button_request(int id) {
    window_editor_edit_request_show(id);
}

void window_editor_requests_show(void) {
    g_window_manager.show(g_window_editor_requests.stack_ref());
}

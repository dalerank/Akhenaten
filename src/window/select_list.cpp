#include "select_list.h"

#include "graphics/color.h"
#include "graphics/elements/button.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/elements/ui.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "input/input.h"

constexpr int MAX_ITEMS_PER_LIST = 20;

enum E_MODE {
    MODE_TEXT,
    MODE_GROUP,
};

static void select_item(int id);

struct select_list_t {
    int x;
    int y;
    int mode;
    int group;
    int num_items;
    xspan<xstring> items;
    void (*callback)(int);
};

select_list_t g_select_list;

static int select_list_item_count() {
    auto &data = g_select_list;
    if (data.mode == MODE_GROUP) {
        return data.num_items;
    }
    return (int)data.items.size();
}

static void init_group(int x, int y, int group, int num_items, void (*callback)(int)) {
    auto &data = g_select_list;
    data.x = x;
    data.y = y;
    data.mode = MODE_GROUP;
    data.group = group;
    data.num_items = num_items;
    data.items = {};
    data.callback = callback;
}

static void init_text(int x, int y, const xspan<xstring> &items, void (*callback)(int)) {
    auto &data = g_select_list;
    data.x = x;
    data.y = y;
    data.mode = MODE_TEXT;
    data.num_items = (int)items.size();
    data.items = items;
    data.callback = callback;
}

static void draw_item(int item_id, int x, int y, int selected) {
    auto &data = g_select_list;

    color color = selected ? COLOR_FONT_BLUE : COLOR_BLACK;
    if (data.mode == MODE_GROUP) {
        ui::text_centered_abs(ui::str(data.group, item_id), {data.x + x, data.y + y}, 190, FONT_SMALL_PLAIN, color);
        return;
    }

    if (data.items[item_id].empty()) {
        return;
    }
    ui::text_centered_abs(data.items[item_id].c_str(), {data.x + x, data.y + y}, 190, FONT_SMALL_PLAIN, color);
}

static void draw_foreground(int) {
    auto &data = g_select_list;
    const int count = select_list_item_count();
    assert(count <= MAX_ITEMS_PER_LIST);
    ui::panel_abs({data.x, data.y}, {13, (20 * count + 24) / 16});
    for (int i = 0; i < count; i++) {
        const ui::button_state item = ui::invisible_button({data.x + 5, data.y + 8 + 20 * i}, {190, 18});
        draw_item(i, 5, 11 + 20 * i, item.hovered);
        if (item.clicked) {
            select_item(i);
        }
    }
}

static void handle_input(const mouse* m, const hotkeys* h) {
    if (ui::handle_mouse(m))
        return;
    if (input_go_back_requested(m, h))
        window_go_back();
}

void select_item(int id) {
    auto &data = g_select_list;
    window_go_back();
    if (data.callback) {
        data.callback(id);
    }
}

void window_select_list_show(int x, int y, int group, int num_items, void (*callback)(int)) {
    window_type window = {
        "window_select_list",
        window_draw_underlying_window,
        draw_foreground,
        handle_input
    };
    init_group(x, y, group, num_items, callback);
    window_show(&window);
}

void window_select_list_show_text(int x, int y, const xspan<xstring>& items, void (*callback)(int)) {
    window_type window = {
        "window_select_list",
        window_draw_underlying_window,
        draw_foreground,
        handle_input
    };
    init_text(x, y, items, callback);
    window_show(&window);
}

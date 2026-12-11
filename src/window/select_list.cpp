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

struct window_select_list : window_base {
    window_select_list() { id = "window_select_list"; }

    int x;
    int y;
    int mode;
    int group;
    int num_items;
    xspan<xstring> items;
    void (*callback)(int);

    int item_count() const;
    void init_group(int px, int py, int text_group, int count, void (*on_select)(int));
    void init_text(int px, int py, const xspan<xstring>& texts, void (*on_select)(int));
    void draw_item(int item_id, int item_x, int item_y, int selected);
    void select_item(int item_id);
    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_select_list g_window_select_list;

int window_select_list::item_count() const {
    if (mode == MODE_GROUP) {
        return num_items;
    }
    return (int)items.size();
}

void window_select_list::init_group(int px, int py, int text_group, int count, void (*on_select)(int)) {
    x = px;
    y = py;
    mode = MODE_GROUP;
    group = text_group;
    num_items = count;
    items = {};
    callback = on_select;
}

void window_select_list::init_text(int px, int py, const xspan<xstring>& texts, void (*on_select)(int)) {
    x = px;
    y = py;
    mode = MODE_TEXT;
    num_items = (int)texts.size();
    items = texts;
    callback = on_select;
}

void window_select_list::draw_item(int item_id, int item_x, int item_y, int selected) {
    color color = selected ? COLOR_FONT_BLUE : COLOR_BLACK;
    if (mode == MODE_GROUP) {
        ui::text_centered_abs(ui::str(group, item_id), {x + item_x, y + item_y}, 190, FONT_SMALL_PLAIN, color);
        return;
    }

    if (items[item_id].empty()) {
        return;
    }
    ui::text_centered_abs(items[item_id].c_str(), {x + item_x, y + item_y}, 190, FONT_SMALL_PLAIN, color);
}

void window_select_list::draw_background(int flags) {
    window_draw_underlying_window(flags);
}

void window_select_list::draw_foreground(int) {
    const int count = item_count();
    assert(count <= MAX_ITEMS_PER_LIST);
    ui::panel_abs({x, y}, {13, (20 * count + 24) / 16});
    for (int i = 0; i < count; i++) {
        const ui::button_state item = ui::invisible_button({x + 5, y + 8 + 20 * i}, {190, 18});
        draw_item(i, 5, 11 + 20 * i, item.hovered);
        if (item.clicked) {
            select_item(i);
        }
    }
}

void window_select_list::handle_input() {
    if (ui::handle_input())
        return;
    if (input_go_back_requested())
        window_go_back();
}

void window_select_list::select_item(int item_id) {
    window_go_back();
    if (callback) {
        callback(item_id);
    }
}

void window_select_list_show(int x, int y, int group, int num_items, void (*callback)(int)) {
    g_window_select_list.init_group(x, y, group, num_items, callback);
    g_window_manager.show(g_window_select_list.stack_ref());
}

void window_select_list_show_text(int x, int y, const xspan<xstring>& items, void (*callback)(int)) {
    g_window_select_list.init_text(x, y, items, callback);
    g_window_manager.show(g_window_select_list.stack_ref());
}

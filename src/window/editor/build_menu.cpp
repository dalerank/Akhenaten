#include "build_menu.h"

#include "editor/tool.h"
#include "graphics/elements/ui.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/view/view.h"
#include "graphics/window.h"
#include "input/input.h"
#include "widget/map_editor.h"
#include "widget/sidebar/editor.h"
#include "window/editor/window_editor.h"

static void button_menu_item(int index);

static const int Y_MENU_OFFSETS[16] = {
  0,
  322,
  306,
  274,
  258,
  226,
  210,
  178,
  162,
  130,
  114,
  82,
  66,
  34,
  18,
  -30,
};

#define MAX_ITEMS_PER_MENU 15
static const int MENU_TYPES[MENU_NUM_ITEMS][MAX_ITEMS_PER_MENU] = {
  {0, 1, 2, 3, 4, -1},
  {5, 6, -1},
  {7, 8, 9, -1},
  {10, 11, 12, 13, 14, 15, 16, 17, -1},
  {18, 19, -1},
  {20, 21, 22, -1},
  {23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, -1},
};

struct window_editor_build_menu : window_base {
    window_editor_build_menu() { id = "window_editor_build_menu"; }

    int selected_submenu;
    int num_items;
    int y_offset;

    void init(int submenu);
    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_editor_build_menu g_window_editor_build_menu;

static int count_items(int submenu) {
    int count = 0;
    for (int i = 0; i < MAX_ITEMS_PER_MENU && MENU_TYPES[submenu][i] >= 0; i++) {
        count++;
    }
    return count;
}

void window_editor_build_menu::init(int submenu) {
    selected_submenu = submenu;
    num_items = count_items(submenu);
    y_offset = Y_MENU_OFFSETS[num_items];
}

void window_editor_build_menu::draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_panels();
    }
    widget_sidebar_editor_buttons(17);
}

static int get_sidebar_x_offset(void) {
    vec2i view_pos = camera().offset;
    vec2i view_size = camera().size_pixels;
    return view_pos.x + view_size.x;
}

static void draw_menu_buttons(void) {
    auto& data = g_window_editor_build_menu;
    int x_offset = get_sidebar_x_offset();
    for (int i = 0; i < data.num_items; i++) {
        const vec2i pos{x_offset - 170, data.y_offset + 110 + 24 * i};
        const ui::button_state item = ui::invisible_button(pos, {160, 20});
        ui::draw::small_panel(pos, 10, item.hovered ? 1 : 2, COLOR_MASK_NONE);
        ui::label(48, MENU_TYPES[data.selected_submenu][i], pos + vec2i{0, 3}, FONT_NORMAL_BLACK_ON_DARK,
          UiFlags_AlignCentered, 160);
        if (item.clicked) {
            button_menu_item(i);
        }
    }
}

void window_editor_build_menu::draw_foreground(int) {
    window_editor_map_draw();
    draw_menu_buttons();
}

void window_editor_build_menu::handle_input() {
    if (ui::handle_input())
        return;

    if (input_go_back_requested())
        window_editor_map_show();
}

static void button_menu_item(int index) {
    auto& data = g_window_editor_build_menu;
    widget_map_editor_clear_current_tile();

    switch (data.selected_submenu) {
    case MENU_BRUSH_SIZE:
        editor_tool().set_brush_size(index + 1);
        break;
    case MENU_ELEVATION:
        switch (index) {
        case 0:
            editor_tool().set_type(TOOL_RAISE_LAND);
            break;
        case 1:
            editor_tool().set_type(TOOL_LOWER_LAND);
            break;
        case 2:
            editor_tool().set_type(TOOL_ACCESS_RAMP);
            break;
        }
        break;
    case MENU_PEOPLE_POINTS:
        switch (index) {
        case 0:
            editor_tool().set_type(TOOL_ENTRY_POINT);
            break;
        case 1:
            editor_tool().set_type(TOOL_EXIT_POINT);
            break;
        }
        break;
    case MENU_RIVER_POINTS:
        switch (index) {
        case 0:
            editor_tool().set_type(TOOL_RIVER_ENTRY_POINT);
            break;
        case 1:
            editor_tool().set_type(TOOL_RIVER_EXIT_POINT);
            break;
        }
        break;
    case MENU_NATIVE_BUILDINGS:
        switch (index) {
        case 0:
            editor_tool().set_type(TOOL_NATIVE_HUT);
            break;
        case 1:
            editor_tool().set_type(TOOL_NATIVE_CENTER);
            break;
        case 2:
            editor_tool().set_type(TOOL_NATIVE_FIELD);
            break;
        }
        break;

    case MENU_INVASION_POINTS:
        editor_tool().set_with_id(TOOL_INVASION_POINT, index);
        break;

    case MENU_ANIMAL_POINTS:
        if (index < 8)
            editor_tool().set_with_id(TOOL_FISHING_POINT, index);
        else {
            editor_tool().set_with_id(TOOL_HERD_POINT, index - 8);
        }
        break;
    }

    window_editor_map_show();
}

void window_editor_build_menu_show(int submenu) {
    g_window_editor_build_menu.init(submenu);
    g_window_manager.show(g_window_editor_build_menu.stack_ref());
}

int window_editor_build_menu_open_submenu() {
    return g_window_manager.window_is("window_editor_build_menu") ? g_window_editor_build_menu.selected_submenu : -1;
}

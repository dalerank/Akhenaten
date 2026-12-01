#include "editor.h"

#include "editor/tool.h"
#include "graphics/image.h"
#include "graphics/graphics.h"
#include "graphics/elements/image_button.h"
#include "graphics/elements/ui.h"
#include "graphics/view/view.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/image_groups.h"
#include "graphics/screen.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "scenario/editor.h"
#include "scenario/editor_events.h"
#include "scenario/editor_map.h"
#include "scenario/scenario.h"
#include "widget/map_editor.h"
#include "widget/widget_minimap.h"
#include "widget/sidebar/common.h"
#include "window/editor/attributes.h"
#include "window/editor/build_menu.h"
#include "window/editor/window_editor.h"
#include "game/game.h"

#define MINIMAP_Y_OFFSET 30

static void button_build_tool(int tool, int param2);
static void button_build_menu(int submenu, int param2);

static void button_attributes(int show, int param2);

static image_button buttons_build[] = {
  {7, 123, 71, 23, IB_NORMAL, GROUP_EDITOR_SIDEBAR_BUTTONS, 45, button_attributes, button_none, 0, 0, 1},
  {84, 123, 71, 23, IB_NORMAL, GROUP_EDITOR_SIDEBAR_BUTTONS, 48, button_attributes, button_none, 1, 0, 1},
  {13, 267, 39, 26, IB_NORMAL, GROUP_EDITOR_SIDEBAR_BUTTONS, 0, button_build_tool, button_none, TOOL_GRASS, 0, 1},
  {63, 267, 39, 26, IB_NORMAL, GROUP_EDITOR_SIDEBAR_BUTTONS, 3, button_build_tool, button_none, TOOL_TREES, 0, 1},
  {113, 267, 39, 26, IB_NORMAL, GROUP_EDITOR_SIDEBAR_BUTTONS, 6, button_build_tool, button_none, TOOL_WATER, 0, 1},
  {13, 303, 39, 26, IB_BUILD, GROUP_EDITOR_SIDEBAR_BUTTONS, 21, button_build_menu, button_none, MENU_ELEVATION, 0, 1},
  {63, 303, 39, 26, IB_NORMAL, GROUP_EDITOR_SIDEBAR_BUTTONS, 12, button_build_tool, button_none, TOOL_SHRUB, 0, 1},
  {113, 303, 39, 26, IB_NORMAL, GROUP_EDITOR_SIDEBAR_BUTTONS, 15, button_build_tool, button_none, TOOL_ROCKS, 0, 1},
  {13, 339, 39, 26, IB_NORMAL, GROUP_EDITOR_SIDEBAR_BUTTONS, 18, button_build_tool, button_none, TOOL_MEADOW, 0, 1},
  {63, 339, 39, 26, IB_NORMAL, GROUP_EDITOR_SIDEBAR_BUTTONS, 30, button_build_tool, button_none, TOOL_ROAD, 0, 1},
  {113, 339, 39, 26, IB_BUILD, GROUP_EDITOR_SIDEBAR_BUTTONS, 24, button_build_menu, button_none, MENU_BRUSH_SIZE, 0, 1},
  {13, 375, 39, 26, IB_NORMAL, GROUP_EDITOR_SIDEBAR_BUTTONS, 9, button_build_tool, button_none, TOOL_EARTHQUAKE_POINT, 0, 1},
  {63, 375, 39, 26, IB_BUILD, GROUP_EDITOR_SIDEBAR_BUTTONS, 39, button_build_menu, button_none, MENU_INVASION_POINTS, 0, 1},
  {113, 375, 39, 26, IB_BUILD, GROUP_EDITOR_SIDEBAR_BUTTONS, 42, button_build_menu, button_none, MENU_PEOPLE_POINTS, 0, 1},
  {13, 411, 39, 26, IB_BUILD, GROUP_EDITOR_SIDEBAR_BUTTONS, 33, button_build_menu, button_none, MENU_RIVER_POINTS, 0, 1},
  {63, 411, 39, 26, IB_BUILD, GROUP_EDITOR_SIDEBAR_BUTTONS, 27, button_build_menu, button_none, MENU_NATIVE_BUILDINGS, 0, 1},
  {113, 411, 39, 26, IB_BUILD, GROUP_EDITOR_SIDEBAR_BUTTONS, 51, button_build_menu, button_none, MENU_ANIMAL_POINTS, 0, 1},
};

int sidebar_common_get_x_offset_expanded() {
    return screen_width() - 186;
}

static void draw_buttons(void) {
    image_buttons_push_commands({sidebar_common_get_x_offset_expanded(), TOP_MENU_HEIGHT}, buttons_build, 17);
}

static void draw_status(void) {
    int x_offset = sidebar_common_get_x_offset_expanded();
    ui::panel({x_offset + 1, 175}, {10, 7}, UiFlags_PanelInner);
    int text_offset = x_offset + 6;

    int selected_tool = editor_tool().type();
    int brush_size = editor_tool().brush_size() - 1;
    ui::label(49, selected_tool, {text_offset, 178}, FONT_NORMAL_WHITE_ON_DARK);
    switch (selected_tool) {
    case TOOL_GRASS:
    case TOOL_TREES:
    case TOOL_WATER:
    case TOOL_SHRUB:
    case TOOL_ROCKS:
    case TOOL_MEADOW:
    case TOOL_RAISE_LAND:
    case TOOL_LOWER_LAND:
        ui::label(48, brush_size, {text_offset, 194}, FONT_NORMAL_BLACK_ON_DARK);
        break;
    default:
        break;
    }

    tile2i entry = scenario().map.entry_point;
    tile2i exit = scenario().map.exit_point;
    int people_text;
    e_font people_font = FONT_NORMAL_YELLOW;
    if (entry.x() == -1) {
        people_text = (exit.x() == -1) ? 60 : 59;
    } else if (exit.x() == -1) {
        people_text = 61;
    } else {
        people_text = 62;
        people_font = FONT_NORMAL_BLACK_ON_DARK;
    }
    ui::label(44, people_text, {text_offset, 224}, people_font);

    entry = scenario().map.river_entry_point;
    exit = scenario().map.river_exit_point;
    if (entry.x() != -1 || exit.x() != -1) {
        if (entry.x() == -1)
            ui::label(44, 137, {text_offset, 239}, FONT_NORMAL_YELLOW);
        else if (exit.x() == -1)
            ui::label(44, 138, {text_offset, 239}, FONT_NORMAL_YELLOW);
        else {
            ui::label(44, 67, {text_offset, 239}, FONT_NORMAL_BLACK_ON_DARK);
        }
    }

    int invasion_points_land = scenario_editor_count_invasion_points();
    if (invasion_points_land == 1)
        ui::label(44, 64, {text_offset, 254}, FONT_NORMAL_BLACK_ON_DARK);
    else if (invasion_points_land > 1) {
        int width = ui::label_number(invasion_points_land, '@', " ", {text_offset - 2, 254}, FONT_NORMAL_BLACK_ON_DARK);
        ui::label(44, 65, {text_offset + width - 8, 254}, FONT_NORMAL_BLACK_ON_DARK);
    } else {
        editor_invasion first_invasion;
        scenario_editor().invasion_get(0, &first_invasion);
        if (first_invasion.type)
            ui::label(44, 63, {text_offset, 254}, FONT_NORMAL_YELLOW);
    }

    if (scenario_editor_earthquake_severity() > 0) {
        tile2i earthquake = scenario_editor_earthquake_point();
        if (!earthquake.valid()) {
            ui::label(44, 57, {text_offset, 269}, FONT_NORMAL_YELLOW);
        } else {
            ui::label(44, 58, {text_offset, 269}, FONT_NORMAL_BLACK_ON_DARK);
        }
    }
}

void widget_sidebar_editor_draw_background() {
    image_desc side_panel{ PACK_GENERAL, 121 };
    image_desc relief_block{ PACK_GENERAL, 121, 4 };
    int image_base = side_panel.tid();
    int x_offset = sidebar_common_get_x_offset_expanded();
    ui::eimage(image_base, {x_offset, TOP_MENU_HEIGHT});
    draw_buttons();
    widget_minimap_draw({x_offset + MINIMAP_X_OFFSET, MINIMAP_Y_OFFSET}, 1);
    draw_status();
    sidebar_common_draw_relief({ x_offset, SIDEBAR_MAIN_SECTION_HEIGHT + TOP_MENU_HEIGHT }, relief_block);
}

void widget_sidebar_editor_draw_foreground(void) {
    draw_buttons();
    widget_minimap_draw({sidebar_common_get_x_offset_expanded() + MINIMAP_X_OFFSET, MINIMAP_Y_OFFSET}, 0);
}

int widget_sidebar_editor_handle_mouse(const mouse* m) {
    if (widget_minimap_handle_mouse(m))
        return 1;

    return image_buttons_handle_mouse(m, {sidebar_common_get_x_offset_expanded(), TOP_MENU_HEIGHT}, buttons_build, 17, 0);
}

int widget_sidebar_editor_handle_mouse_build_menu(const mouse* m) {
    return image_buttons_handle_mouse(m, {sidebar_common_get_x_offset_expanded(), TOP_MENU_HEIGHT}, buttons_build, 17, 0);
}

int widget_sidebar_editor_handle_mouse_attributes(const mouse* m) {
    return image_buttons_handle_mouse(m, {sidebar_common_get_x_offset_expanded(), TOP_MENU_HEIGHT}, buttons_build, 2, 0);
}

static void button_attributes(int show, int param2) {
    if (show) {
        if (!g_window_manager.window_is("window_editor_attributes"))
            window_editor_attributes_show();

    } else {
        if (!g_window_manager.window_is("window_editor_map"))
            window_editor_map_show();
    }
}

static void button_build_tool(int tool, int param2) {
    widget_map_editor_clear_current_tile();
    editor_tool().set_type(tool);
    if (g_window_manager.window_is("window_editor_build_menu"))
        window_editor_map_show();

}

static void button_build_menu(int submenu, int param2) {
    window_editor_build_menu_show(submenu);
}

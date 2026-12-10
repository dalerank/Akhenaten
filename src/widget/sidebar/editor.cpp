#include "editor.h"

#include "editor/tool.h"
#include "graphics/image.h"
#include "graphics/font.h"
#include "graphics/elements/ui.h"
#include "graphics/view/view.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/image_groups.h"
#include "graphics/screen.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "scenario/editor.h"
#include "scenario/scenario.h"
#include "widget/map_editor.h"
#include "widget/widget_minimap.h"
#include "widget/sidebar/common.h"
#include "window/editor/attributes.h"
#include "window/editor/build_menu.h"
#include "window/editor/window_editor.h"

#define MINIMAP_Y_OFFSET 30

static void button_build_tool(int tool);
static void button_build_menu(int submenu);
static void button_attributes(int show);

enum e_sidebar_action { SIDEBAR_ATTRIBUTES, SIDEBAR_TOOL, SIDEBAR_MENU };

struct sidebar_button_t {
    vec2i pos;
    vec2i size;
    int image_offset;
    e_sidebar_action action;
    int param;
};

static const sidebar_button_t sidebar_buttons[] = {
  {{7, 123}, {71, 23}, 45, SIDEBAR_ATTRIBUTES, 0},
  {{84, 123}, {71, 23}, 48, SIDEBAR_ATTRIBUTES, 1},
  {{13, 267}, {39, 26}, 0, SIDEBAR_TOOL, TOOL_GRASS},
  {{63, 267}, {39, 26}, 3, SIDEBAR_TOOL, TOOL_TREES},
  {{113, 267}, {39, 26}, 6, SIDEBAR_TOOL, TOOL_WATER},
  {{13, 303}, {39, 26}, 21, SIDEBAR_MENU, MENU_ELEVATION},
  {{63, 303}, {39, 26}, 12, SIDEBAR_TOOL, TOOL_SHRUB},
  {{113, 303}, {39, 26}, 15, SIDEBAR_TOOL, TOOL_ROCKS},
  {{13, 339}, {39, 26}, 18, SIDEBAR_TOOL, TOOL_MEADOW},
  {{63, 339}, {39, 26}, 30, SIDEBAR_TOOL, TOOL_ROAD},
  {{113, 339}, {39, 26}, 24, SIDEBAR_MENU, MENU_BRUSH_SIZE},
  {{13, 375}, {39, 26}, 9, SIDEBAR_TOOL, TOOL_EARTHQUAKE_POINT},
  {{63, 375}, {39, 26}, 39, SIDEBAR_MENU, MENU_INVASION_POINTS},
  {{113, 375}, {39, 26}, 42, SIDEBAR_MENU, MENU_PEOPLE_POINTS},
  {{13, 411}, {39, 26}, 33, SIDEBAR_MENU, MENU_RIVER_POINTS},
  {{63, 411}, {39, 26}, 27, SIDEBAR_MENU, MENU_NATIVE_BUILDINGS},
  {{113, 411}, {39, 26}, 51, SIDEBAR_MENU, MENU_ANIMAL_POINTS},
};

int sidebar_common_get_x_offset_expanded() {
    return screen_width() - 186;
}

void widget_sidebar_editor_buttons(int interactive_count) {
    const vec2i base{sidebar_common_get_x_offset_expanded(), TOP_MENU_HEIGHT};
    const int open_submenu = window_editor_build_menu_open_submenu();
    int index = 0;
    for (const sidebar_button_t& b : sidebar_buttons) {
        const image_desc image{GROUP_EDITOR_SIDEBAR_BUTTONS, (int16_t)b.image_offset};
        if (index++ >= interactive_count) {
            ui::image_abs(image.tid(), base + b.pos);
            continue;
        }

        const bool selected = b.action == SIDEBAR_MENU && b.param == open_submenu;
        if (!ui::sprite_button(image, base + b.pos, b.size, selected ? UiFlags_Selected : UiFlags_None).clicked) {
            continue;
        }

        switch (b.action) {
        case SIDEBAR_ATTRIBUTES:
            button_attributes(b.param);
            break;
        case SIDEBAR_TOOL:
            button_build_tool(b.param);
            break;
        case SIDEBAR_MENU:
            button_build_menu(b.param);
            break;
        }
    }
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

    int invasion_points_land = scenario_editor().count_invasion_points();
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

    if (scenario_editor().earthquake_severity() > 0) {
        tile2i earthquake = scenario_editor().earthquake_point();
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
    widget_sidebar_editor_buttons(0);
    widget_minimap_draw({x_offset + MINIMAP_X_OFFSET, MINIMAP_Y_OFFSET}, 1);
    draw_status();
    sidebar_common_draw_relief({ x_offset, SIDEBAR_MAIN_SECTION_HEIGHT + TOP_MENU_HEIGHT }, relief_block);
}

void widget_sidebar_editor_draw_foreground(void) {
    widget_sidebar_editor_buttons((int)std::size(sidebar_buttons));
    widget_minimap_draw({sidebar_common_get_x_offset_expanded() + MINIMAP_X_OFFSET, MINIMAP_Y_OFFSET}, 0);
}

int widget_sidebar_editor_handle_mouse(const mouse* m) {
    if (widget_minimap_handle_mouse(m))
        return 1;

    return ui::handle_mouse(m);
}

static void button_attributes(int show) {
    if (show) {
        if (!g_window_manager.window_is("window_editor_attributes"))
            window_editor_attributes_show();

    } else {
        if (!g_window_manager.window_is("window_editor_map"))
            window_editor_map_show();
    }
}

static void button_build_tool(int tool) {
    widget_map_editor_clear_current_tile();
    editor_tool().set_type(tool);
    if (g_window_manager.window_is("window_editor_build_menu"))
        window_editor_map_show();
}

static void button_build_menu(int submenu) {
    window_editor_build_menu_show(submenu);
}

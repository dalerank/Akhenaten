#include "allowed_buildings.h"

#include "graphics/font.h"
#include "graphics/color.h"
#include "graphics/elements/button.h"
#include "graphics/elements/ui.h"
#include "graphics/screen.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/window.h"
#include "input/input.h"
#include "building/building_type.h"
#include "city/city.h"
#include "empire/empire.h"
#include "scenario/editor.h"
#include "scenario/scenario.h"
#include "window/editor/attributes.h"
#include "window/editor/window_editor.h"
#include "window/popup_dialog.h"

static void toggle_building(int id);

struct window_editor_allowed_buildings : window_base {
    window_editor_allowed_buildings() { id = "window_editor_allowed_buildings"; }

    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_editor_allowed_buildings g_window_editor_allowed_buildings;

void window_editor_allowed_buildings::draw_background(int) {
    {
        ui::passive_scope passive;
        window_editor_map_draw_all();
    }
}

static bool empire_city_sells(e_resource resource) {
    for (const auto& city : empire().get_cities()) {
        if (city.in_use && city.sells_resource[resource]) {
            return true;
        }
    }
    return false;
}

void editor_check_zoo_resources(void) {
    if (popup_dialog::is_open()) {
        return;
    }
    if (!scenario().allowed_buildings[BUILDING_ZOO]) {
        return;
    }
    // Straw ignores other cities' grain; only our city producing grain counts.
    const bool straw = empire_city_sells(RESOURCE_STRAW) || empire().can_produce_resource(RESOURCE_GRAIN);
    if (empire_city_sells(RESOURCE_GAMEMEAT) && straw) {
        return;
    }
    scenario().allowed_buildings[BUILDING_ZOO] = false;
    scenario().is_saved = 0;
    popup_dialog::show_ok("#building_removed_zoo");
}

void window_editor_allowed_buildings::draw_foreground(int) {
    editor_check_zoo_resources();
    ui::begin_widget(screen_state().dialog_offset);
    ui::panel(vec2i{16, 32}, {38, 26}, UiFlags_PanelOuter);

    ui::label(44, 47, {26, 42}, FONT_LARGE_BLACK_ON_LIGHT);
    ui::label(13, 3, {16, 424}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 608);
    for (int i = 1; i <= 47; i++) {
        int x, y;
        if (i <= 16) {
            x = 25;
            y = 82 + 20 * (i - 1);
        } else if (i <= 32) {
            x = 224;
            y = 82 + 20 * (i - 17);
        } else {
            x = 423;
            y = 82 + 20 * (i - 33);
        }
        if (ui::border_button({x, y}, {190, 18}).clicked) {
            toggle_building(i);
        }
        if (scenario_editor().is_building_allowed(i))
            ui::label(67, i, {x, y + 4}, FONT_NORMAL_BLACK_ON_LIGHT, UiFlags_AlignCentered, 190);
        else {
            ui::label_colored(ui::str(67, i), {x, y + 4}, FONT_SMALL_PLAIN, COLOR_FONT_RED, 190);
        }
    }

    ui::end_widget();
}

void window_editor_allowed_buildings::handle_input() {
    if (ui::handle_input())
        return;

    if (input_go_back_requested())
        window_editor_attributes_show();
}

void toggle_building(int id) {
    scenario_editor().toggle_building_allowed(id);
}

void window_editor_allowed_buildings_show() {
    g_window_manager.show(g_window_editor_allowed_buildings.stack_ref());
}

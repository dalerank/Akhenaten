module window_editor_map

require drop_menu
require editor_menu

let CANCEL_BUTTON_LEFT = -64

[window(kind=window)]
struct WindowEditorMap : WindowBase {
    city_view_dirty : bool

    function config(var ui : WindowParams) {
        ui {
            stack_root = true
            sim_time_runs = true

            Dummy background {}
        }
    }

    function draw_background() {
        ui_clear_screen()
        self.sidebar_layer() $() {
            ui_widget_sidebar_editor_draw_background()
        }
        ui_hud_layer("top_menu", int2(0), int2(sw(0), MENU_BAR_HEIGHT)) $() {
            var menu = editor_menu()
            if (menu != null) {
                menu.draw_bar()
            }
        }
    }

    function draw() {
        if (city_view_dirty) {
            ui_clear_screen()
            city_view_dirty = false
        }
        ui_world_item()
        self.sidebar_layer() $() {
            ui_widget_sidebar_editor_draw_foreground()
        }
        ui_widget_map_editor_draw()
        if (ui_window_is("window_editor_map")) {
            self.draw_cancel_button()
        }
    }

    function sidebar_layer(contents : block<() : void>) {
        let left = ui_widget_sidebar_editor_offset_x()
        ui_hud_layer("sidebar", int2(left, MENU_BAR_HEIGHT), int2(sw(-left), sh(-MENU_BAR_HEIGHT)), contents)
    }

    function draw_cancel_button() {
        if (!mouse_is_touch() || !editor_tool_is_active()) {
            return
        }
        let x = camera_view_rect().z + CANCEL_BUTTON_LEFT
        ui_panel(int2(x - 4, 40), int2(3, 2), UI_PANEL_INNER)
        ui_draw_image(image_id(Pack.general, 96, 4), int2(x, 44))
        city_view_dirty = true
    }

    function handle_input() {
        var menu = editor_menu()
        if (menu != null) {
            menu.handle_bar()
        }
        ui_widget_map_editor_handle_input()
    }
}

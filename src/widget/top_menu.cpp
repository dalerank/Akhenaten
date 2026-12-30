#include "widget/top_menu.h"

#include "core/script_native.h"
#include "window/autoconfig_window.h"

static bvariant top_menu_call(pcstr method) {
    autoconfig_window* menu = autoconfig_window::find("top_menu_submenu");
    return menu ? menu->call_script(method, {}) : bvariant();
}

void top_menu_draw() {
    top_menu_call("draw_all");
}

void top_menu_draw_bar() {
    top_menu_call("draw_bar");
}

void top_menu_draw_over_bar() {
    top_menu_call("draw_over_bar");
}

bool top_menu_handle_input() {
    return top_menu_call("handle_bar").to_bool();
}

void top_menu_clear() {
    top_menu_call("clear");
}

void __top_menu_draw() {
    top_menu_draw();
}
ANK_FUNCTION(__top_menu_draw)
void __top_menu_draw_over_bar() {
    top_menu_draw_over_bar();
}
ANK_FUNCTION(__top_menu_draw_over_bar)
bool __top_menu_handle_input() {
    return top_menu_handle_input();
}
ANK_FUNCTION(__top_menu_handle_input)
void __top_menu_clear() {
    top_menu_clear();
}
ANK_FUNCTION(__top_menu_clear)

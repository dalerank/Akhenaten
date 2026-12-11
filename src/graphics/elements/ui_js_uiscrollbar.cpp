#include "ui_js.h"

#include "mujs/mujs.h"
#include "mujs/jsvalue.h"

#include <algorithm>

static void jsB_UIScrollbar_call(js_State *J) {
    js_typeerror(J, "UIScrollbar is not callable");
}

static void jsB_UIScrollbar_construct(js_State *J) {
    js_typeerror(J, "UIScrollbar cannot be constructed");
}

static void ui_proxy_get_scrollbar_value(js_State* J) {
    ui::element* elem = ui::GET_ELEM(J);
    auto* sb = elem ? elem->dcast_escrollbar() : nullptr;
    js_pushnumber(J, sb ? sb->value() : 0);
}

static void ui_proxy_set_scrollbar_value(js_State* J) {
    ui::element* elem = ui::GET_ELEM(J);
    auto* sb = elem ? elem->dcast_escrollbar() : nullptr;
    if (sb) {
        sb->scrollbar.scroll_position = std::clamp(js_tointeger(J, 1), 0, sb->scrollbar.max_scroll_position);
    }
    J->pushundefined();
}

static void ui_proxy_get_scrollbar_max_value(js_State* J) {
    ui::element* elem = ui::GET_ELEM(J);
    auto* sb = elem ? elem->dcast_escrollbar() : nullptr;
    js_pushnumber(J, sb ? sb->scrollbar.max_scroll_position : 0);
}

static void ui_proxy_set_scrollbar_max_value(js_State* J) {
    ui::element* elem = ui::GET_ELEM(J);
    auto* sb = elem ? elem->dcast_escrollbar() : nullptr;
    if (sb) {
        sb->max_value(js_tointeger(J, 1));
    }
    J->pushundefined();
}

ANK_REGISTER_UI_ELEMENT_PROTO(js_register_ui_element_scrollbar);

void js_register_ui_element_scrollbar(js_State *J) {
    ui_js_proto p(J);
    p.accessor(ui_proxy_get_scrollbar_value, ui_proxy_set_scrollbar_value, "value");
    p.accessor(ui_proxy_get_scrollbar_max_value, ui_proxy_set_scrollbar_max_value, "max_value");

    J->newcconstructor(jsB_UIScrollbar_call, jsB_UIScrollbar_construct, (js_StringNode)ui::escrollbar::skind()._get(), 0);
    js_defglobal(J, (js_StringNode)ui::escrollbar::skind()._get(), JS_DONTENUM);

    js_ui_register_element_proto(ui::escrollbar::skind(), p.proto);
}

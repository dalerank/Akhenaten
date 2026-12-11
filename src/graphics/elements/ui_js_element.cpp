#include "ui_js.h"
#include "ui_internal.h"

#include "mujs/mujs.h"
#include "mujs/jsvalue.h"

static void jsB_UIElement_call(js_State *J) {
    js_typeerror(J, "UIElement is not callable");
}

static void jsB_UIElement_construct(js_State *J) {
    js_typeerror(J, "UIElement cannot be constructed");
}

ui_js_proto::ui_js_proto(js_State* state, js_Object* parent)
  : J(state), proto(jsV_newobject(state, JS_COBJECT, parent)) {
    js_pushobject(J, proto);
}

ui_js_proto::ui_js_proto(js_State* state) : ui_js_proto(state, ui::ui_state().element_base_proto) {
}

void ui_js_proto::accessor(js_CFunction get, js_CFunction set, pcstr name) {
    J->newcfunction(get ? get : ui::proxy_noop, js_intern(""), 0);
    J->newcfunction(set, js_intern(""), 1);
    js_defaccessor(J, -3, js_intern(name), 0);
}

void ui_js_proto::function(js_CFunction fn, pcstr name, int nargs) {
    J->newcfunction(fn, js_intern(name), nargs);
    js_setproperty(J, -2, js_intern(name));
}

js_Object* ui_js_proto::push_base(js_State* state) {
    ui_js_proto base(state, state->Object_prototype);
    base.accessor(ui::proxy_get_pos, ui::proxy_set_pos, "pos");
    base.accessor(ui::proxy_get_screen_pos, ui::proxy_noop, "screen_pos");
    base.accessor(ui::proxy_get_size, ui::proxy_set_size, "size");
    base.accessor(ui::proxy_get_enabled, ui::proxy_set_enabled, "enabled");
    return base.proto;
}

ANK_REGISTER_UI_ELEMENT_PROTO(js_register_ui_element);

void js_register_ui_element(js_State *J) {
    ui_js_proto p(J);
    p.accessor(ui::proxy_get_text, ui::proxy_set_text, "text");
    p.accessor(ui::proxy_get_readonly, ui::proxy_set_readonly, "readonly");
    p.accessor(ui::proxy_get_font, ui::proxy_set_font, "font");
    p.accessor(ui::proxy_get_text_color, ui::proxy_set_text_color, "text_color");
    p.accessor(ui::proxy_noop, ui::proxy_set_image, "image");
    p.accessor(ui::proxy_get_selected, ui::proxy_set_selected, "selected");
    p.accessor(ui::proxy_noop, ui::proxy_set_tooltip, "tooltip");

    p.accessor(nullptr, ui::proxy_set_ondraw, "ondraw");

    J->newcconstructor(jsB_UIElement_call, jsB_UIElement_construct, (js_StringNode)ui::element::skind()._get(), 0);
    js_defglobal(J, (js_StringNode)ui::element::skind()._get(), JS_DONTENUM);

    js_ui_register_element_proto(ui::element::skind(), p.proto);
}

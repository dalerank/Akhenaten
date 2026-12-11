#include "ui_js.h"

#include "mujs/mujs.h"
#include "mujs/jsvalue.h"

static void jsB_UILabel_call(js_State *J) {
    js_typeerror(J, "UILabel is not callable");
}

static void jsB_UILabel_construct(js_State *J) {
    js_typeerror(J, "UILabel cannot be constructed");
}

ANK_REGISTER_UI_ELEMENT_PROTO(js_register_ui_element_label);

void js_register_ui_element_label(js_State *J) {
    ui_js_proto p(J);
    p.accessor(ui::proxy_get_text, ui::proxy_set_text, "text");
    p.accessor(ui::proxy_get_readonly, ui::proxy_set_readonly, "readonly");
    p.accessor(ui::proxy_get_font, ui::proxy_set_font, "font");
    p.accessor(ui::proxy_get_text_color, ui::proxy_set_text_color, "text_color");
    p.accessor(ui::proxy_noop, ui::proxy_set_tooltip, "tooltip");
    p.accessor(nullptr, ui::proxy_set_ondraw, "ondraw");
    J->newcconstructor(jsB_UILabel_call, jsB_UILabel_construct, (js_StringNode)ui::elabel::skind()._get(), 0);
    js_defglobal(J, (js_StringNode)ui::elabel::skind()._get(), JS_DONTENUM);

    js_ui_register_element_proto(ui::elabel::skind(), p.proto);
}

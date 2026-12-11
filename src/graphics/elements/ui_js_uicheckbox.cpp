#include "ui_js.h"

#include "mujs/mujs.h"
#include "mujs/jsvalue.h"

static void jsB_UICheckbox_call(js_State *J) {
    js_typeerror(J, "UICheckbox is not callable");
}

static void jsB_UICheckbox_construct(js_State *J) {
    js_typeerror(J, "UICheckbox cannot be constructed");
}

ANK_REGISTER_UI_ELEMENT_PROTO(js_register_ui_element_checkbox);

void js_register_ui_element_checkbox(js_State *J) {
    ui_js_proto p(J);
    p.accessor(ui::proxy_get_text, ui::proxy_set_text, "text");
    p.accessor(ui::proxy_get_readonly, ui::proxy_set_readonly, "readonly");
    p.accessor(ui::proxy_get_darkened, ui::proxy_set_darkened, "darkened");
    p.accessor(ui::proxy_get_font, ui::proxy_set_font, "font");
    p.accessor(ui::proxy_get_text_color, ui::proxy_set_text_color, "text_color");
    p.accessor(ui::proxy_get_selected, ui::proxy_set_selected, "selected");
    p.accessor(ui::proxy_noop, ui::proxy_set_tooltip, "tooltip");
    p.accessor(ui::proxy_get_selected, ui::proxy_set_selected, "checked");

    p.accessor(nullptr, ui::proxy_set_textfn, "textfn");
    p.accessor(nullptr, ui::proxy_set_checkedfn, "checkedfn");

    J->newcconstructor(jsB_UICheckbox_call, jsB_UICheckbox_construct, (js_StringNode)ui::echeckbox::skind()._get(), 0);
    js_defglobal(J, (js_StringNode)ui::echeckbox::skind()._get(), JS_DONTENUM);

    js_ui_register_element_proto(ui::echeckbox::skind(), p.proto);
}

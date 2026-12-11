#include "ui_js.h"
#include "ui_einput.h"

#include "mujs/mujs.h"
#include "mujs/jsvalue.h"

static void jsB_UITextInput_call(js_State *J) {
    js_typeerror(J, "UITextInput is not callable");
}

static void jsB_UITextInput_construct(js_State *J) {
    js_typeerror(J, "UITextInput cannot be constructed");
}

ANK_REGISTER_UI_ELEMENT_PROTO(js_register_ui_element_input);

void js_register_ui_element_input(js_State *J) {
    ui_js_proto p(J);
    p.accessor(ui::proxy_get_value, ui::proxy_set_value, "value");
    p.accessor(ui::proxy_get_readonly, ui::proxy_set_readonly, "readonly");

    J->newcconstructor(jsB_UITextInput_call, jsB_UITextInput_construct, (js_StringNode)ui::einput::skind()._get(), 0);
    js_defglobal(J, (js_StringNode)ui::einput::skind()._get(), JS_DONTENUM);

    js_ui_register_element_proto(ui::einput::skind(), p.proto);
}

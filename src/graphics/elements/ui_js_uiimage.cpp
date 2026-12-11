#include "ui_js.h"

#include "mujs/mujs.h"
#include "mujs/jsvalue.h"

static void jsB_UIImage_call(js_State *J) {
    js_typeerror(J, "UIImage is not callable");
}

static void jsB_UIImage_construct(js_State *J) {
    js_typeerror(J, "UIImage cannot be constructed");
}

ANK_REGISTER_UI_ELEMENT_PROTO(js_register_ui_element_image);

void js_register_ui_element_image(js_State *J) {
    ui_js_proto p(J);
    p.accessor(ui::proxy_get_readonly, ui::proxy_set_readonly, "readonly");
    p.accessor(ui::proxy_get_image_tid, ui::proxy_set_image_tid, "image");
    p.accessor(ui::proxy_noop, ui::proxy_set_tooltip, "tooltip");
    p.accessor(nullptr, ui::proxy_set_ondraw, "ondraw");

    J->newcconstructor(jsB_UIImage_call, jsB_UIImage_construct, (js_StringNode)ui::eimg::skind()._get(), 0);
    js_defglobal(J, (js_StringNode)ui::eimg::skind()._get(), JS_DONTENUM);

    js_ui_register_element_proto(ui::eimg::skind(), p.proto);
}

#include "ui_js.h"

#include "mujs/mujs.h"
#include "mujs/jsvalue.h"

static void jsB_UIImageButton_call(js_State *J) {
    js_typeerror(J, "UIImageButton is not callable");
}

static void jsB_UIImageButton_construct(js_State *J) {
    js_typeerror(J, "UIImageButton cannot be constructed");
}

ANK_REGISTER_UI_ELEMENT_PROTO(js_register_ui_element_image_button);
void js_register_ui_element_image_button(js_State *J) {
    ui_js_proto p(J);
    p.accessor(ui::proxy_get_text, ui::proxy_set_text, "text");
    p.accessor(ui::proxy_get_readonly, ui::proxy_set_readonly, "readonly");
    p.accessor(ui::proxy_get_darkened, ui::proxy_set_darkened, "darkened");
    p.accessor(ui::proxy_get_font, ui::proxy_set_font, "font");
    p.accessor(ui::proxy_get_text_color, ui::proxy_set_text_color, "text_color");
    p.accessor(ui::proxy_get_image_tid, ui::proxy_set_image_tid, "image");
    p.accessor(ui::proxy_get_texture_id, ui::proxy_set_texture_id, "texture_id");
    p.accessor(ui::proxy_get_selected, ui::proxy_set_selected, "selected");
    p.accessor(ui::proxy_noop, ui::proxy_set_tooltip, "tooltip");

    p.accessor(nullptr, ui::proxy_set_textfn, "textfn");
    p.accessor(nullptr, ui::proxy_set_ondraw, "ondraw");

    J->newcconstructor(jsB_UIImageButton_call, jsB_UIImageButton_construct, (js_StringNode)ui::eimage_button::skind()._get(), 0);
    js_defglobal(J, (js_StringNode)ui::eimage_button::skind()._get(), JS_DONTENUM);

    js_ui_register_element_proto(ui::eimage_button::skind(), p.proto);
}

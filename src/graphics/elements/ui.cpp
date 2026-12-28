#include "ui.h"
#include "ui_internal.h"

#include "core/xvalue.h"

#include "button.h"
#include "core/string.h"
#include "generic_button.h"
#include "arrow_button.h"
#include "image_button.h"
#include "rich_text.h"
#include "lang_text.h"
#include "panel.h"
#include "graphics/text.h"
#include "graphics/font.h"
#include "graphics/render_device.h"
#include "core/svector.h"
#include "core/log.h"
#include "graphics/img_flags.h"
#include "core/hvector.h"
#include "graphics/elements/tooltip.h"
#include "graphics/image.h"
#include "resource/icons.h"
#include "game/localization.h"
#include "js/js_game.h"
#include "js/js.h"
#include "das/das_vm.h"
#include "ui_scope_property.h"
#include "graphics/elements/scroll_list_panel.h"
#include "graphics/elements/ui_einput.h"
#include "input/keyboard.h"
#include "graphics/screen.h"
#include "graphics/elements/ui_imgui.h"
#include "graphics/window.h"

#include <algorithm>
#include <cstring>
#include <string>


namespace ui {


    const xstring element::TEXTFN{"textfn"};
    const xstring element::CHECKEDFN{"checkedfn"};
    const xstring element::ONINPUT{"oninput"};
    const xstring element::ONDRAW{"ondraw"};
    const xstring element::ONDRAW_EVENT{"ondraw_event"};
    const xstring element::ONCLICK_EVENT{"onclick_event"};
    const xstring element::ONRCLICK_EVENT{"onrclick_event"};
    const xstring element::ONDOUBLECLICK_EVENT{"ondoubleclick_event"};
    const xstring element::ONINPUT_EVENT{"oninput_event"};
    const xstring element::ONACCEPT_EVENT{"onaccept_event"};
    const xstring element::ONRENDER_ITEM{"onrender_item"};
    const xstring element::ONHOVER_EVENT{"onhover_event"};
    const xstring element::ONUNHOVER_EVENT{"onunhover_event"};
    const xstring element::EMPTY_JS_REF{};

    const tooltip_context& get_tooltip() {
        return ui_state().tooltip;
    }

    void set_tooltip(const xstring& text) {
        // Unresolved empty textid placeholders are not real tips.
        pcstr t = text.c_str();
        if (!t || !*t || !strcmp(t, "{0.0}") || !strcmp(t, "#0.0")) {
            ui_state().tooltip.text = "";
            return;
        }
        ui_state().tooltip.text = text;
    }

    void fire_ui_hover_edge(ui::element& el, const bool hover_now, bool& hover_prev) {
        if (hover_now == hover_prev) {
            return;
        }
        ui::widget* w = ui::get_current_widget();
        bvariant_map::scoped s;
        if (ui::egeneric_button* btn = el.dcast_generic_button()) {
            (*s)["param1"] = bvariant((int32_t)btn->param1);
            (*s)["param2"] = bvariant((int32_t)btn->param2);
        } else if (ui::eimage_button* img = el.dcast_image_button()) {
            (*s)["param1"] = bvariant((int32_t)img->param1);
            (*s)["param2"] = bvariant((int32_t)img->param2);
        }
        if (hover_now) {
            const xstring& ev = el.event_name(ui::element::ONHOVER_EVENT);
            if (!ev.empty()) {
                ui::dispatch_autoconfig_es_event(w, ev, *s);
            }
        } else {
            const xstring& ev = el.event_name(ui::element::ONUNHOVER_EVENT);
            if (!ev.empty()) {
                ui::dispatch_autoconfig_es_event(w, ev, *s);
            }
        }
        hover_prev = hover_now;
    }

    ui_state_t& ui_state() {
        return xvalue<ui_state_t>::ref();
    }

    bstring128 stack_window_name(int depth_below_top) {
        bstring128 name;
        name.printf("##ui%d:%s", window_manager().shown_depth - 1 - depth_below_top,
          window_manager().shown_id_at_depth(depth_below_top).c_str());
        return name;
    }

    uint32_t current_input_window() {
        return imgui_window_id(stack_window_name(0).c_str());
    }

    void scroll_list_by_keyboard() {
        if (!imgui_text_field_focused()) {
            return;
        }
        scrollable_list* list = ui_state().keyboard_list;
        if (!list || !ui_state().input_window || ui_state().input_window != current_input_window()) {
            return;
        }
        const int lines = imgui_list_scroll_keys(list->view_items());
        if (lines) {
            list->scroll_by(lines);
        }
    }

    bool push_widget(widget* w) {
        if (get_current_widget() == w) {
            return false;
        }
        ui_state().current_widget_stack.push(w);
        return true;
    }

    void pop_widget(bool pushed) {
        if (pushed && !ui_state().current_widget_stack.empty()) {
            ui_state().current_widget_stack.pop();
        }
    }

} // namespace ui

static das_config_table_of<image_desc> resource_icons_table("resource_icons");

void ANK_REGISTER_CONFIG_ITERATOR(config_load_resource_icons) {
    resource_icons_table.load(resource_icons_table.name, ui::ui_state().resource_icons);
}

namespace {
    using element_factory = ui::element::ptr (*)();

    template <typename T>
    ui::element::ptr make_element() {
        return std::make_shared<T>();
    }

    ui::element::ptr make_large_button() {
        auto button = std::make_shared<ui::egeneric_button>();
        button->mode = 1;
        return button;
    }

    element_factory element_factory_of(const xstring& type) {
        static const std::unordered_map<xstring, element_factory> factories = {
          {"outer_panel", make_element<ui::eouter_panel>},
          {"inner_panel", make_element<ui::einner_panel>},
          {"scrollbar", make_element<ui::escrollbar>},
          {"scrollable_list", make_element<ui::escrollable_list>},
          {"background", make_element<ui::ebackground>},
          {"image", make_element<ui::eimg>},
          {"image_queue", make_element<ui::eimg_queue>},
          {"label", make_element<ui::elabel>},
          {"text", make_element<ui::etext>},
          {"generic_button", make_element<ui::egeneric_button>},
          {"large_button", make_large_button},
          {"checkbox", make_element<ui::echeckbox>},
          {"image_button", make_element<ui::eimage_button>},
          {"resource_icon", make_element<ui::eresource_icon>},
          {"arrow_button", make_element<ui::earrow_button>},
          {"border", make_element<ui::eborder>},
          {"input", make_element<ui::einput>},
        };
        const auto it = factories.find(type);
        return it != factories.end() ? it->second : nullptr;
    }
} // namespace

ui::element::ptr ui::element::create(const xstring& type) {
    const element_factory factory = element_factory_of(type);
    return factory ? factory() : nullptr;
}

bool ui::element::is_type(const xstring& type) {
    return element_factory_of(type) != nullptr;
}

void ui::begin_widget(vec2i offset, bool relative) {
    if (relative) {
        vec2i top = ui_state()._offset.empty() ? vec2i{0, 0} : ui_state()._offset.top();
        offset += top;
    }
    ui_state()._offset.push(offset);
}

void ui::fill_rect(vec2i offset, vec2i size, color c) {
    const vec2i goffset = ui_state().offset();
    ui::draw::fill_rect(goffset + offset, size, c);
}

void ui::draw_rect(vec2i pos, vec2i size, color c) {
    const vec2i goffset = ui_state().offset();
    ui::draw::rect(goffset + pos, size, c);
}

void ui::image_abs(int image_id, vec2i abs_pos) {
    ui::draw::image(image_id, abs_pos);
}

void ui::image_abs(int image_id, vec2i abs_pos, color mask) {
    ui::draw::image(image_id, abs_pos, mask);
}

void ui::panel_abs(vec2i pos, vec2i size_blocks, UiFlags flags) {
    if (!!(flags & UiFlags_PanelInner)) {
        ui::draw::inner_panel(pos, size_blocks);
    } else {
        ui::draw::outer_panel(pos, size_blocks);
    }
}

static int text_advance(pcstr str, e_font font) {
    const font_definition* def = fonts().definition(font);
    if (!str || !*str || !def) {
        return 0;
    }
    return text_get_width((const uint8_t*)str, font) + def->space_width;
}

static bstring64 number_text(int value, char prefix, pcstr postfix) {
    bstring64 s;
    if (prefix) {
        s.printf("%c%d%s", prefix, value, postfix);
    } else {
        s.printf("%d%s", value, postfix);
    }
    return s;
}

int ui::text_abs(pcstr str, vec2i pos, e_font font, color clr) {
    ui::draw::text_colored(str ? str : "", pos, font, clr, 0);
    return text_advance(str, font);
}

void ui::text_centered_abs(pcstr str, vec2i pos, int box_width, e_font font, color clr) {
    ui::draw::text_colored(str ? str : "", pos, font, clr, box_width);
}

int ui::number_abs(int value, char prefix, pcstr postfix, vec2i pos, e_font font, color clr) {
    return text_abs(number_text(value, prefix, postfix).c_str(), pos, font, clr);
}

void ui::number_centered_abs(int value, char prefix, pcstr postfix, vec2i pos, int box_width, e_font font, color clr) {
    text_centered_abs(number_text(value, prefix, postfix).c_str(), pos, box_width, font, clr);
}

void ui::text_multiline(pcstr text, vec2i pos, int width, e_font font, color clr) {
    const vec2i goffset = ui_state().offset();
    ui::draw::text_multiline(text, goffset + pos, width, font, clr);
}

vec2i ui::current_offset() {
    return ui_state().offset();
}

void ui::begin_frame() {
    text_cursor().consume_capture();
    // assert(ui_state()._offset.size() == 0);
    scroll_list_by_keyboard();
    ++ui_state().frame;
    ui_state().reset();
    ui_state().world_mouse = false;
    ui_state().cursor = CURSOR_LOOK_ARROW;
    imgui_discard_pass();
    ui_state().tooltip.set(0, "");
    ui_state().tooltip.high_priority = 0;
}

void ui::end_widget() {
    if (!ui_state()._offset.empty()) {
        ui_state()._offset.pop();
    }
}

ui::widget* ui::get_current_widget() {
    return ui_state().current_widget_stack.empty() ? nullptr : ui_state().current_widget_stack.top();
}

/** Window config objects may declare [es=ParentType]; used as ES handler fallback. */
const js_StringNode key_es = js_intern("es");
const js_StringNode key_true = js_intern("true");

static xstring js_window_es_parent(pcstr section) {
    if (!section || !*section) {
        return {};
    }
    js_State* J = js_vm_state();
    if (!J || js_vm_have_error()) {
        return {};
    }

    js_getglobal(J, section);
    if (!J->isobject(-1)) {
        js_pop(J, 1);
        return {};
    }

    if (!js_hasobject_modifier(J, -1, key_es)) {
        js_pop(J, 1);
        return {};
    }

    const js_StringNode val = js_getobject_modifier(J, -1, key_es);
    js_pop(J, 1);
    if (!val || val == key_true) {
        return {};
    }
    return xstring(js_strnode_cstr(val));
}

void ui::dispatch_autoconfig_es_event(widget* root, xstring sub_event, const bvariant_map& payload) {
    if (!root || !sub_event || !*sub_event) {
        return;
    }
    const xstring sec = root->get_section();
    if (sec.empty()) {
        return;
    }

    if (root->script) {
        root->section_event(sec, sub_event, payload);
        return;
    }

    const xstring ev = js_helpers::es_hash_str(sec, sub_event).c_str();
    if (js_has_event_handlers(ev)) {
        root->event(ev, payload);
        return;
    }

    const xstring parent = js_window_es_parent(sec.c_str());
    if (parent.empty() || parent == sec) {
        return;
    }

    const xstring parent_ev = js_helpers::es_hash_str(parent, sub_event).c_str();
    if (js_has_event_handlers(parent_ev)) {
        root->event(parent_ev, payload);
        return;
    }
    das_vm().script_call("window_default_event", {bvariant(parent), bvariant(sub_event)});
}

void ui::element_click(xstring es_event, const ui::button_onclick_cb& func, const ui::button_onclick_simple_cb& sfunc,
  int param1, int param2, vec2i func_params) {
    if (!es_event.empty()) {
        ui::dispatch_autoconfig_es_event(ui::get_current_widget(), es_event,
          bvariant_map{{"param1", (int32_t)param1}, {"param2", (int32_t)param2}});
        return;
    }
    if (func) {
        func(func_params.x, func_params.y);
    }
    if (sfunc) {
        sfunc();
    }
}

bool ui::handle_input() {
    if (imgui_ui_has_mouse()) {
        return true;
    }
    return ui_state().accept_input && ui_state().accept_input->handle_accept();
}

ui::stack_window_scope::stack_window_scope(int depth_below_top) {
    const bool top = depth_below_top == 0;
    id = imgui_window_begin(stack_window_name(depth_below_top).c_str(), top);
    ui_state().layer_inputs.push_back(top);
    if (top) {
        ui_state().input_window = id;
        ui_state().input_windows.push_back(id);
    }
}

ui::stack_window_scope::~stack_window_scope() {
    ui_state().layer_inputs.pop_back();
    imgui_window_end(id);
}

ui::passive_scope::passive_scope() {
    id = imgui_passive_window_begin();
    ui_state().layer_inputs.push_back(false);
}

ui::passive_scope::~passive_scope() {
    ui_state().layer_inputs.pop_back();
    imgui_window_end(id);
}

ui::hud_scope::hud_scope(pcstr name, vec2i pos, vec2i size) {
    const bool inputs = ui_state().layer_takes_input();
    id = imgui_hud_window_begin(name, inputs, pos, size);
    ui_state().layer_inputs.push_back(inputs);
    if (inputs && id) {
        ui_state().input_windows.push_back(id);
    }
}

ui::hud_scope::~hud_scope() {
    ui_state().layer_inputs.pop_back();
    imgui_window_end(id);
}

void ui::world_item() {
    if (ui_state().layer_takes_input()) {
        ui_state().world_mouse = imgui_world_item("##world");
    }
}

bool ui::world_has_mouse() {
    return ui_state().world_mouse;
}

void ui::window_cursor(e_cursor_look look) {
    if (ui_state().layer_takes_input() && ui_state().cursor == CURSOR_LOOK_ARROW) {
        ui_state().cursor = look;
    }
}

e_cursor_look ui::cursor_look() {
    return ui_state().cursor;
}

void ui::clear_active_elements() {
    ui_state().keyboard_list = nullptr;
    ui_state().accept_input = nullptr;
}

void ui::stop_active_input() {
    if (ui_state().active_input) {
        ui_state().active_input->stop_input();
        ui_state().active_input = nullptr;
    }
}

void ui::set_active_text_input(einput* w) {
    ui_state().active_input = w;
}

pcstr ui::str(int group, int id) {
    return (pcstr)localization().get_string(group, id);
}

pcstr ui::str_from_key(pcstr key) {
    return localization().text_from_key(key);
}

pcstr ui::resource_name(e_resource r) {
    return (pcstr)localization().get_string(23, r);
}

generic_button ui::link(pcstr label, vec2i pos, vec2i size, e_font font, UiFlags flags) {
    const vec2i offset = ui_state().offset();

    universal_button added = add_button(generic_button{offset.x + pos.x, offset.y + pos.y, size.x + 4, size.y + 4});
    auto& gbutton = added.g_button;
    const bool focused = added.hovered;

    ui::draw::text_centered(label, offset + pos, size.x, focused ? FONT_NORMAL_YELLOW : font);

    return gbutton;
}

template <typename T>
void splitStringByNewline(const std::string& str, T& result) {
    size_t start = 0;
    size_t end = str.find('\n');

    while (end != std::string::npos) {
        result.push_back(str.substr(start, end - start));
        start = end + 1;
        end = str.find('\n', start);
    }

    result.push_back(str.substr(start));
}

generic_button ui::button(pcstr label, vec2i pos, vec2i size, fonts_vec fonts, UiFlags flags) {
    const bool darkened = !!(flags & UiFlags_Darkened);
    const bool hasbody = !(flags & UiFlags_NoBody);
    const bool hasborder = !(flags & UiFlags_NoBorder);
    const bool thinborder = !!(flags & UiFlags_ThinBorder);
    const bool splittext = !!(flags & UiFlags_SplitText);
    const bool alingxcenter = !!(flags & UiFlags_AlignXCentered);
    const bool alignleft = !!(flags & UiFlags_AlignLeft);
    const bool readonly = !!(flags & UiFlags_Readonly);
    const bool small_panel = !!(flags & UiFlags_PanelSmall);
    const bool selected = !!(flags & UiFlags_Selected);

    const vec2i offset = ui_state().offset();

    generic_button area{offset.x + pos.x, offset.y + pos.y, size.x + 4, size.y + 4};
    area.clip = g_render.clip_rectangle();
    universal_button added = add_button(area, !readonly && !darkened);
    generic_button& gbutton = added.g_button;
    gbutton.hovered = (added.hovered || selected) && !readonly;

    if (small_panel) {
        ui::draw::small_panel(offset + pos, size.x / 16, gbutton.hovered ? 1 : 2, darkened ? 0xffe0e0e0u : 0xffffffffu);
    } else if (hasbody) {
        if (thinborder) {
            ui::draw::rect(offset + pos, size, 0xff000000);
        } else {
            ui::draw::button_border(offset + pos, size, gbutton.hovered && !darkened);
        }
    } else if (hasborder) {
        if (gbutton.hovered && !darkened) {
            if (thinborder) {
                ui::draw::rect(offset + pos, size, 0xff000000);
            } else {
                ui::draw::button_border(offset + pos, size, true);
            }
        }
    }

    e_font font = fonts[gbutton.hovered ? 1 : 0];
    if (font == FONT_INVALID) {
        font = fonts[0];
    }

    const int symbolh = ::fonts().definition(font)->line_height;
    if (splittext) {
        svector<bstring128, 4> labels;
        string_to_array_t(labels, label, '\n');

        int labels_num = static_cast<int>(labels.size());
        int starty = offset.y + pos.y + (size.y - (symbolh + 2) * labels_num) / 2 + 4;

        for (const auto& str : labels) {
            if (alingxcenter) {
                ui::draw::text_centered(str.c_str(), vec2i{offset.x + pos.x + 1, starty}, size.x, font);
            } else {
                ui::draw::text(str.c_str(), vec2i{offset.x + pos.x + 8, starty}, font);
            }
            starty += symbolh + 2;
        }
    } else if (label) {
        const bool alingycenter = !!(flags & UiFlags_AlignYCentered);
        const bool rich = !!(flags & UiFlags_Rich);
        if (rich) {
            int symbolw = text_get_width("H", font);
            int lines_num = std::max<int>(1, (int)strlen(label) * symbolw / size.x);
            int centering_y_offset = (size.y - lines_num * symbolh) / 2;
            ui::draw::rich_text(label, offset + pos + vec2i(0, centering_y_offset), font, size.x, lines_num, {}, true);
        } else {
            const bool left_aligned = alingycenter || alignleft;
            vec2i txt_pos;
            int bw = 0;
            if (alingycenter) {
                txt_pos = {offset.x + pos.x + 8, offset.y + pos.y + (size.y - symbolh) / 2 + 2};
            } else if (alignleft) {
                txt_pos = {offset.x + pos.x + 8, offset.y + pos.y + 8};
            } else if (alingxcenter) {
                txt_pos = {offset.x + pos.x + 1, offset.y + pos.y + 4};
                bw = size.x;
            } else {
                txt_pos = {offset.x + pos.x + 1, offset.y + pos.y + (size.y - symbolh) / 2};
                bw = size.x;
            }
            if (left_aligned) {
                ui::draw::text(label, txt_pos, font, bw);
            } else {
                ui::draw::text_centered(label, txt_pos, bw, font);
            }
        }
    }

    if (darkened) {
        ui::draw::shade_rect(offset + pos, size, 0x80);
    }

    return gbutton;
}

generic_button ui::large_button(pcstr label, vec2i pos, vec2i size, e_font font, UiFlags flags) {
    const vec2i offset = ui_state().offset();

    universal_button added = add_button(generic_button{offset.x + pos.x, offset.y + pos.y, size.x + 4, size.y + 4},
      !(flags & UiFlags_Readonly));
    auto& gbutton = added.g_button;
    const bool subdued = !!(flags & (UiFlags_Darkened | UiFlags_Readonly));
    const bool selected = !!(flags & UiFlags_Selected);
    // type 1 = hover/selected panel chrome; red focus ring matches original Explore History.
    const int focused = subdued ? 0 : ((selected || added.hovered) ? 1 : 0);

    ui::draw::large_label(label, offset + pos, size, focused, font);

    if (selected && !subdued) {
        ui::draw::button_border(offset + pos, size, true);
    }

    if (subdued) {
        ui::draw::shade_rect(offset + pos, size, 0x80);
    }

    return gbutton;
}

ui::button_state ui::sprite_button(image_desc desc, vec2i pos, vec2i size, UiFlags flags) {
    const vec2i p = ui_state().offset() + pos;
    const bool enabled = !(flags & UiFlags_Readonly);
    universal_button b = add_button(image_button{
      p.x, p.y, size.x, size.y, IB_NORMAL, (uint32_t)desc.pack, (uint32_t)desc.id, desc.offset, 0, 0, enabled});
    const button_state state{b.hovered, b.i_button.take_click(), b.i_button.take_rclick()};

    int image_id = image_id_from_group(desc.pack, desc.id) + desc.offset;
    if (!enabled) {
        image_id += 3;
    } else if ((state.hovered && b.held) || !!(flags & UiFlags_Selected)) {
        image_id += 2;
    } else if (state.hovered) {
        image_id += 1;
    }
    image_abs(image_id, p);
    return state;
}

static constexpr int text_field_item = 4;

void ui::register_input_box(input_box* box) {
    const vec2i p = screen_state().dialog_offset + vec2i{box->x, box->y};
    const vec2i size{box->width_blocks * INPUT_BOX_BLOCK_SIZE, box->height_blocks * INPUT_BOX_BLOCK_SIZE};
    const imgui_button_state field = imgui_text_field(text_field_item, p, size, g_render.clip_rectangle(), box->text);
    if (field.hovered) {
        ui_state().cursor = CURSOR_LOOK_TEXT;
    }
    if (field.left_pressed) {
        input_box_focus(box);
    } else if (imgui_mouse_released()) {
        keyboard().hide_virtual();
    }
    ui::einput* host = box->host_input;
    if (host && ui_state().takes_input(imgui_current_window())
        && keyboard().is_capturing_buffer((const uint8_t*)host->_buffer.c_str())) {
        ui_state().accept_input = host;
    }
}

ui::button_state ui::invisible_button(vec2i pos, vec2i size) {
    const vec2i offset = ui_state().offset();
    universal_button b = add_button(generic_button{offset.x + pos.x, offset.y + pos.y, size.x, size.y});
    return {b.hovered, b.g_button.clicked(), b.g_button.rclicked()};
}

ui::button_state ui::border_button(vec2i pos, vec2i size) {
    const button_state b = invisible_button(pos, size);
    button_border(pos, size, b.hovered);
    return b;
}

ui::button_state ui::arrow_image_button(int image_id, vec2i pos, int size) {
    const vec2i offset = ui_state().offset();
    universal_button b = add_button(arrow_button{offset.x + pos.x, offset.y + pos.y, image_id, size});
    b.a_button.state = (b.hovered && b.held) ? 1 : 0;
    arrow_buttons_draw(b.a_button, false);
    return {b.hovered, b.a_button.clicked(), false};
}

image_button ui::img_button(image_desc desc, vec2i pos, vec2i size, const img_button_offsets offsets, UiFlags flags) {
    const vec2i state_offset = ui_state().offset();

    universal_button added
      = add_button(image_button{state_offset.x + pos.x, state_offset.y + pos.y, size.x + 4, size.y + 4, IB_NORMAL,
                     (uint32_t)desc.pack, (uint32_t)desc.id, offsets.data[0], 0, 0, !(flags & UiFlags_Readonly)},
        !(flags & (UiFlags_Darkened | UiFlags_Grayscale)));
    auto& ibutton = added.i_button;

    const bool grayscaled = !!(flags & UiFlags_Grayscale);
    const bool darkened = !!(flags & UiFlags_Darkened);
    const bool force_pressed = !!(flags & UiFlags_Selected);
    ibutton.hovered = !(darkened || grayscaled) && added.hovered;
    ibutton.pressed = ibutton.hovered && added.held;

    int image_id = image_id_from_group(ibutton.image_collection, ibutton.image_group) + ibutton.image_offset;
    if (image_id >= 0 && image_get(image_id)) {
        if (ibutton.enabled) {
            const int offset = (ibutton.pressed || force_pressed) ? 2 : ibutton.hovered ? 1 : 0;
            image_id += offset ? offsets.data[offset] : 0;
        } else {
            image_id += offsets.data[3];
        }

        if (!!(flags & UiFlags_Composite)) {
            ui::draw::image_isometric(image_id, state_offset + pos, COLOR_MASK_NONE);
        } else {
            ui::draw::image(image_id, state_offset + pos, COLOR_WHITE, 1.0f,
              (ImgFlags)(grayscaled ? ImgFlag_Grayscale : ImgFlag_None));
        }
    }

    return ibutton;
}

int ui::label(int group, int number, vec2i pos, e_font font, UiFlags flags, int box_width) {
    pcstr str = (pcstr)localization().get_string(group, number);
    return label(str, pos, font, flags, box_width);
}

int ui::label(pcstr label, vec2i pos, e_font font, UiFlags flags, int box_width) {
    const vec2i offset = ui_state().offset();
    if (!!(flags & UiFlags_AlignCentered)) {
        ui::draw::text_centered(label ? label : "", offset + pos, box_width, font);
        return box_width;
    } else if (!!(flags & UiFlags_LabelMultiline)) {
        ui::draw::text_multiline(label ? label : "", offset + pos, box_width, font, 0);
        // Height is only known at flush; same as elabel multiline and ui::text_multiline.
        return 0;
    } else if (!!(flags & UiFlags_Rich)) {
        rich_text_t rich_text;
        rich_text.set_fonts(font, FONT_NORMAL_YELLOW);
        const int measured = rich_text.draw(label, offset + pos, box_width, 10, /*measure_only*/ true);
        ui::draw::rich_text(label ? label : "", offset + pos, font, box_width, 10);
        return measured;
    } else {
        ui::draw::text(label ? label : "", offset + pos, font, box_width);
        return text_get_width(label, font);
    }
}

int ui::label_amount(int group, int number, int amount, vec2i pos, e_font font, pcstr postfix) {
    const vec2i at = ui_state().offset() + pos;
    const int amount_offset = (amount == 1 || amount == -1) ? 0 : 1;
    const int number_width
      = amount >= 0 ? number_abs(amount, ' ', postfix, at, font) : number_abs(-amount, '-', postfix, at, font);
    return number_width
           + text_abs(localization().get_string(group, number + amount_offset), at + vec2i{number_width, 0}, font);
}

int ui::label_percent(int amount, vec2i pos, e_font font) {
    return number_abs(amount, '@', "%", ui_state().offset() + pos, font);
}

int ui::label_number(int value, char prefix, pcstr postfix, vec2i pos, e_font font) {
    return number_abs(value, prefix, postfix, ui_state().offset() + pos, font);
}

void ui::label_number_centered(int value, char prefix, pcstr postfix, vec2i pos, int box_width, e_font font) {
    number_centered_abs(value, prefix, postfix, ui_state().offset() + pos, box_width, font);
}

int ui::text(pcstr str, vec2i pos, e_font font, color clr) {
    return text_abs(str, ui_state().offset() + pos, font, clr);
}

int ui::label_year(int year, vec2i pos, e_font font) {
    const vec2i offset = ui_state().offset();
    ui::draw::year(year, offset + pos, font);
    return 0;
}

int ui::label_colored(textid tx, vec2i pos, e_font font, color color, int box_width) {
    const vec2i offset = ui_state().offset();
    pcstr str = localization().get_string(tx);
    ui::draw::text_colored(str ? str : "", offset + pos, font, color, box_width);
    return box_width > 0 ? box_width : text_get_width(str, font);
}

int ui::label_colored(pcstr tx, vec2i pos, e_font font, color color, int box_width) {
    const vec2i offset = ui_state().offset();
    ui::draw::text_colored(tx ? tx : "", offset + pos, font, color, box_width);
    return box_width > 0 ? box_width : text_get_width(tx, font);
}

const image_t* ui::eimage(int imgid, vec2i pos) {
    const vec2i offset = ui_state().offset();
    ui::draw::image(imgid, pos + offset);
    return image_get(imgid);
}

const image_t* ui::eimage(int imgid, vec2i pos, UiFlags flags) {
    const vec2i offset = ui_state().offset();
    ImgFlags img_flags = ImgFlag_None;
    if (!!(flags & UiFlags_Grayscale)) {
        img_flags |= ImgFlag_Grayscale;
    }
    if (!!(flags & UiFlags_Mirrored)) {
        img_flags |= ImgFlag_Mirrored;
    }
    ui::draw::image(imgid, pos + offset, COLOR_MASK_NONE, 1.f, (ImgFlags)img_flags);
    return image_get(imgid);
}

const image_t* ui::eimage(image_desc imgd, vec2i pos) {
    const vec2i offset = ui_state().offset();
    const int tid = imgd.tid();
    ui::draw::image(tid, pos + offset);
    return image_get(tid);
}

void ui::panel(vec2i pos, vec2i size, UiFlags flags) {
    const vec2i offset = ui_state().offset();
    if (!!(flags & UiFlags_PanelOuter)) {
        ui::draw::outer_panel(offset + pos, size);
    } else if (!!(flags & UiFlags_PanelInner)) {
        ui::draw::inner_panel(offset + pos, size);
    } else if (!!(flags & UiFlags_PanelSmall)) {
        ui::draw::small_panel(offset + pos, size.x, size.y, COLOR_MASK_NONE);
    }
}

void ui::button_border(vec2i pos, vec2i size, bool focused) {
    const vec2i offset = ui_state().offset();
    ui::draw::button_border(offset + pos, size, focused);
}

void ui::line(bool hline, vec2i npos, int size, color c) {
    const vec2i offset = ui_state().offset();
    if (hline) {
        ui::draw::hline(npos + offset, size, c);
    } else {
        ui::draw::vline(npos + offset, size, c);
    }
}

void ui::border(vec2i pos, vec2i size, color c) {
    const vec2i offset = ui_state().offset();
    ui::draw::rect(offset + pos, size, c);
}

void ui::cursor_capture(int cursor_position, int offset_start, int offset_end) {
    ui::draw::cursor_capture(cursor_position, offset_start, offset_end);
}

void ui::cursor_consume() {
    ui::draw::cursor_consume();
}

void ui::draw_cursor_insert(vec2i screen_pos) {
    ui::draw::cursor_insert(screen_pos);
}

void ui::draw_cursor_block(vec2i screen_pos, int width) {
    ui::draw::cursor_block(screen_pos, width);
}

void ui::icon(vec2i pos, e_resource res, UiFlags flags) {
    const vec2i offset = ui_state().offset();
    const int image_id = image_id_resource_icon(res);
    const ImgFlag_ img_flags = !!(flags & UiFlags_Grayscale) ? ImgFlag_Grayscale : ImgFlag_None;
    ui::draw::image(image_id, offset + pos, COLOR_WHITE, 1.0f, (ImgFlags)img_flags);
    if (!!(flags & UiFlags_Outline)) {
        const image_t* img = image_get(image_id);
        ui::draw_rect(pos - vec2i{1, 1}, vec2i{img->width, img->height} + vec2i{2, 2}, COLOR_BLACK);
    }
}

arrow_button ui::arw_button(vec2i pos, bool down, bool tiny, UiFlags_ flags) {
    const vec2i offset = ui_state().offset();

    int size = tiny ? 17 : 24;
    arrow_button arrow{offset.x + pos.x, offset.y + pos.y, -1, size};
    arrow.allow_repeat = !!(flags & UiFlags_AllowRepeat);
    universal_button added = add_button(arrow, !(flags & (UiFlags_Darkened | UiFlags_Readonly)));
    auto& abutton = added.a_button;

    const bool hovered = !(flags & UiFlags_Darkened) && (added.hovered || !!(flags & UiFlags_Selected));
    const bool down_visual = hovered && added.held;
    abutton.state = (hovered ? (down_visual ? 2 : 1) : 0);
    abutton.state |= (down ? 0x10 : 0);

    arrow_buttons_draw(abutton, tiny);

    const bool darkened = !!(flags & UiFlags_Darkened);
    if (darkened) {
        ui::draw::shade_rect(offset + pos, vec2i{size, size}, 0x80);
    }

    return abutton;
}

static constexpr int scrollbar_dot_item = 3;

static bool scroll_button(vec2i pos) {
    arrow_button button{pos.x, pos.y, -1, scrollbar_button_size().x};
    button.scroll_repeat = true;
    button.hsize = scrollbar_button_size().y;
    return ui::add_button(button).a_button.clicked();
}

void ui::scrollbar_input(scrollbar_t& scr, vec2i offset, ::rect wheel_area) {
    scr.offset = offset;
    if (scr.max_scroll_position <= 0 || scr.input_frame == ui_state().frame) {
        return;
    }
    scr.input_frame = ui_state().frame;

    if (scroll_button(offset + scr.pos)) {
        scrollbar_scroll(&scr, -1);
    }
    if (scroll_button(offset + scrollbar_down_button_pos(&scr))) {
        scrollbar_scroll(&scr, 1);
    }

    const float wheel = imgui_take_wheel(wheel_area);
    if (wheel != 0.0f) {
        scrollbar_scroll(&scr, (int)std::lround(-3.0f * wheel));
    }
    const ::rect track = scr.dot_track();
    const imgui_button_state dot = imgui_button(scrollbar_dot_item, track.mn, {track.w() + 1, track.h() + 1},
      ::rect{{0, 0}, {0, 0}}, imgui_press::left_on_click);
    if (dot.hovered) {
        ui_state().cursor = CURSOR_LOOK_HAND;
    }
    if (dot.held) {
        scr.drag_dot_to(imgui_mouse_pos().y);
    }
}

scrollbar_t& ui::scrollbar(scrollbar_t& scr, vec2i pos, int& value, vec2i size) {
    const vec2i offset = ui_state().offset();

    scrollbar_input(scr, offset);
    scrollbar_draw(offset, &scr);

    return scr;
}


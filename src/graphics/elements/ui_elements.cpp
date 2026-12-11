#include "ui.h"
#include "ui_internal.h"

#include "button.h"
#include "core/string.h"
#include "graphics/animation.h"
#include "generic_button.h"
#include "arrow_button.h"
#include "image_button.h"
#include "rich_text.h"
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
#include "ui_scope_property.h"
#include "graphics/elements/scroll_list_panel.h"
#include "core/profiler.h"
#include "graphics/elements/ui_einput.h"
#include "input/keyboard.h"
#include "graphics/screen.h"
#include "window/message_dialog.h"
#include "graphics/elements/ui_imgui.h"

#include <algorithm>
#include <optional>
#include <string>

ui::element::~element() {
    _js_refs.clear();
}

void ui::element::invoke_draw_callbacks(UiFlags flags) {
    const xstring& js = js_ref(ONDRAW);
    if (!js.empty()) {
        bvariant_map::scoped m;
        (*m)["flags"] = (int32_t)flags;
        (*m)["active_id"] = bvariant(id.c_str());
        js_call_function(js, *m);
    }

    const xstring& ondraw_event = event_name(ONDRAW_EVENT);
    if (!ondraw_event.empty()) {
        bvariant_map::scoped m;
        (*m)["flags"] = (int32_t)flags;
        (*m)["active_id"] = bvariant(id.c_str());
        dispatch_autoconfig_es_event(get_current_widget(), ondraw_event, *m);
    }

    if (_draw_callback) {
        _draw_callback(this, flags);
    }
}

void ui::element::set_ref(const xstring& key, const xstring& ref) {
    auto it = _js_refs.find(key);
    xstring old;
    if (it != _js_refs.end()) {
        old = it->second;
    }
    if (ref == old) {
        return;
    }
    if (ref.empty()) {
        if (it != _js_refs.end()) {
            _js_refs.erase(it);
        }
    } else if (it != _js_refs.end()) {
        it->second = ref;
    } else {
        _js_refs.insert({key, ref});
    }
}

const xstring& ui::element::js_ref(const xstring& key) const {
    auto it = _js_refs.find(key);
    if (it == _js_refs.end()) {
        return EMPTY_JS_REF;
    }
    return it->second;
}

void ui::element::set_event(const xstring& key, const xstring& ref) {
    _events[key] = ref;
}


const xstring& ui::element::event_name(const xstring& kind) const {
    auto it = _events.find(kind);
    if (it == _events.end()) {
        return EMPTY_JS_REF;
    }
    return it->second;
}

void ui::element::load(archive arch, element* parent, element::items& items) {
    debug_tag = arch.r_int("debug_tag");
    parent_id = parent ? parent->id : xstring();
    pos = arch.r_vec2i("pos");
    size = arch.r_size2i("size");
    set_event(ONDRAW_EVENT, arch.r_string(ONDRAW_EVENT));
    enabled = arch.r_bool("enabled", true);
    fill_width = arch.r_bool("fill_width", false);
    fill_height = arch.r_bool("fill_height", false);

    arch.r_section("margin", [this](archive m) {
        margin.bottom = m.r_int("bottom", margini::nomargin);
        margin.left = m.r_int("left", margini::nomargin);
        margin.right = m.r_int("right", margini::nomargin);
        margin.top = m.r_int("top", margini::nomargin);
        margin.centerx = m.r_int("centerx", margini::nomargin);
        margin.centery = m.r_int("centery", margini::nomargin);
        int i = 0;
    });

    ui_widget_load_elements(arch, "ui", this, items);
}

pcstr ui::element::text_from_key(pcstr key) {
    return localization().text_from_key(key);
}

void ui::element::update_pos(const margini& r) {
    if (margin.left > margini::nomargin) {
        pos.x = r.left + margin.left;
    }
    if (margin.bottom > margini::nomargin) {
        pos.y = r.bottom + margin.bottom;
    }
    if (margin.right > margini::nomargin) {
        pos.x = r.right + margin.right;
    }
    if (margin.top > margini::nomargin) {
        pos.y = r.top + margin.top;
    }
    if (margin.centerx > margini::nomargin) {
        pos.x = (r.right - r.left) / 2 + margin.centerx;
    }
    if (margin.centery > margini::nomargin) {
        pos.y = (r.bottom - r.top) / 2 + margin.centery;
    }
}

vec2i ui::element::screen_pos() const {
    return scr_pos;
}

void ui::eouter_panel::draw(UiFlags flags) {
    scr_pos = pos + ui::current_offset();
    ui::panel(pos, size, UiFlags_PanelOuter);
}

void ui::eouter_panel::load(archive arch, element* parent, items& elems) {
    element::load(arch, parent, elems);

    xstring type = arch.r_string("type");
    assert(type == "outer_panel");
}

void ui::einner_panel::draw(UiFlags flags) {
    scr_pos = pos + ui::current_offset();
    ui::panel(pos, size, UiFlags_PanelInner);
}

void ui::einner_panel::load(archive arch, element* parent, items& elems) {
    element::load(arch, parent, elems);

    xstring type = arch.r_string("type");
    assert(type == "inner_panel");
}

void ui::widget::draw(UiFlags flags) {
    vec2i bsize = ui["background"].pxsize();

    for (auto& e : elements) {
        if (!e->enabled) {
            continue;
        }

        margini current_margin{0, 0, bsize.x, bsize.y};
        vec2i poffset = {0, 0};
        bool use_poffset = false;
        if (!e->parent_id.empty()) {
            const auto& parent = ui[e->parent_id];
            const vec2i ebsize = parent.pxsize();
            // Parent must appear earlier in `elements` so scr_pos was set this frame (same as layout chain).
            poffset = parent.screen_pos();
            use_poffset = true;
            current_margin = {0, 0, ebsize.x, ebsize.y};
        }

        e->update_pos(current_margin);

        if (use_poffset) {
            ui_state()._offset.push(poffset);
        }
        const bool keyed = !e->id.empty();
        if (keyed) {
            imgui_push_id_scope(e->id.c_str());
        }
        e->draw(flags);
        if (keyed) {
            imgui_pop_id_scope();
        }
        if (use_poffset) {
            ui_state()._offset.pop();
        }
    }
}

void ui::widget::archive_load(archive arch) {
    elements.clear();
    pos = arch.r_vec2i("pos");
    e_font default_font = arch.r_type<e_font>("default_font", FONT_NORMAL_BLACK_ON_LIGHT);

    ui_widget_load_elements(arch, "ui", nullptr, elements);

    for (auto& e : elements) {
        if (e->font() == FONT_INVALID) {
            e->font(default_font);
        }
    }
}

void ui::widget::load(xstring section) {
    io.name = section;
    g_config_arch.r(section.c_str(), *this);
}

bool ui::widget::contains(const xstring& id) const {
    auto it
      = std::find_if(elements.begin(), elements.end(), [xid = xstring(id)](const auto& e) { return e->id == xid; });
    return (it != elements.end());
}

ui::element& ui::widget::operator[](const xstring& id) {
    auto it = std::find_if(elements.begin(), elements.end(), [xid = id](const auto& e) { return e->id == xid; });
    if (check_errors && it == elements.end()) {
        logs::error("No element with id:%s", id.c_str());
    }
    return (it != elements.end() ? **it : ui::ui_state().dummy_element);
}

void ui::widget::event(xstring evname, const bvariant_map& js_j) {
    OZZY_PROFILER_SECTION(_, evname.c_str())

    const bool pushed_current_layer = push_widget(this);

    bvariant_map::scoped enhanced_js_j_scoped;
    bvariant_map& enhanced_js_j = *enhanced_js_j_scoped;

    {
        OZZY_PROFILER_SECTION(_, "prepare table")
        enhanced_js_j = js_j;
        for (const auto& elem : elements) {
            if (!elem->id.empty()) {
                bstring64 elmid("__ui_elem_", elem->id.c_str());
                bstring64 elmkey("__ui_elem:", elem->id.c_str());
                enhanced_js_j[elmid.c_str()] = bvariant(elmkey.c_str());
            }
        }
    }
    js_call_event_handlers(evname, enhanced_js_j);

    pop_widget(pushed_current_layer);
}

void ui::widget::begin_widget(vec2i offset, bool relative) {
    OZZY_PROFILER_FUNCTION();

    check_errors = true;
    ui_state().current_widget_stack.push(this);
    ui::begin_widget(offset, relative);
}

void ui::widget::end_widget() {
    ui::end_widget();
    if (!ui_state().current_widget_stack.empty()) {
        ui_state().current_widget_stack.pop();
    }
}

void ui::widget::set_clip_rectangle(vec2i pos, vec2i size) {
    const vec2i offset = ui_state().offset();
    ui::draw::clip(pos + offset, size);
}

void ui::widget::set_clip_rectangle(const element& e) {
    const vec2i offset = ui_state().offset();
    ui::draw::clip(e.pos + offset, e.pxsize());
}

void ui::widget::reset_clip_rectangle() {
    ui::draw::clip_reset();
}

void ui::widget::line(bool hline, vec2i npos, int size, color c) {
    const vec2i offset = ui_state().offset();
    if (hline) {
        ui::draw::hline(npos + offset, size, c);
    } else {
        ui::draw::vline(npos + offset, size, c);
    }
}

void ui::eimg::draw(UiFlags flags) {
    scr_pos = pos + ui::current_offset();
    const image_t* img = nullptr;
    vec2i hit_pos = scr_pos;
    vec2i hit_size = size;
    float draw_scale = 1.f;

    if (isometric) {
        ui::draw::image_isometric(img_desc.tid(), scr_pos, COLOR_MASK_NONE);
        if (!_tooltip.empty() && (hit_size.x <= 0 || hit_size.y <= 0)) {
            img = image_get(img_desc);
            if (img) {
                hit_size = {img->width, img->height};
            }
        }
    } else {
        vec2i rpos = pos;
        img = (fit || centering.x > -1000 || centering.y > -1000 || !_tooltip.empty()) ? image_get(img_desc) : nullptr;

        // Shrink-to-fit: if the image is larger than the size box, scale it down
        // (preserving aspect ratio), anchored at the element position so previews
        // that already fit are left exactly where they are.
        if (fit && img && img->width > 0 && img->height > 0 && size.x > 0 && size.y > 0) {
            draw_scale = std::min({(float)size.x / img->width, (float)size.y / img->height, 1.f});
        } else if (centering.x > -1000 || centering.y > -1000) {
            if (img) {
                const vec2i psize = pxsize();
                rpos.x += (centering.x > -1000) ? ((psize.x - img->width) / 2 + centering.x) : 0;
                rpos.y += (centering.y > -1000) ? ((psize.y - img->height) / 2 + centering.y) : 0;
            }
        }

        hit_pos = rpos + ui::current_offset();
        if (draw_scale != 1.f && img) {
            hit_size = {(int)(img->width * draw_scale), (int)(img->height * draw_scale)};
            ui::draw::image(img_desc.tid(), hit_pos, COLOR_MASK_NONE, draw_scale);
        } else {
            if ((hit_size.x <= 0 || hit_size.y <= 0) && img) {
                hit_size = {img->width, img->height};
            }
            ui::eimage(img_desc, rpos);
        }
    }

    if (!_tooltip.empty() && hit_size.x > 0 && hit_size.y > 0) {
        _hover = imgui_hovering_rect(hit_pos, hit_size);
        if (_hover) {
            ui::set_tooltip(_tooltip);
        }
    }
}

void ui::eimg::load(archive arch, element* parent, items& elems) {
    element::load(arch, parent, elems);

    xstring type = arch.r_string("type");
    assert(type == "image");
    img_desc.pack = arch.r_int("pack");
    img_desc.id = arch.r_int("id");
    img_desc.offset = arch.r_int("offset");
    isometric = arch.r_bool("isometric");
    centering = arch.r_vec2i("centering", {-1001, -1001});
    fit = arch.r_bool("fit");
    _tooltip = arch.r_string("tooltip");
}

void ui::eimg::image(const image_desc& image) {
    img_desc = image;
}

void ui::eimg::image(const animation_t& anim) {
    img_desc = anim.to_desc();
}

void ui::eimg::image(int image) {
    img_desc.offset = image;
}

namespace {
    bool img_desc_same(const image_desc& a, const image_desc& b) {
        return a.pack == b.pack && a.id == b.id && a.offset == b.offset && a.path == b.path;
    }

    color alpha_mask(int alpha_0_255) {
        const int a = std::clamp(alpha_0_255, 0, 255);
        return (color(a) << COLOR_BITSHIFT_ALPHA) | 0x00ffffffu;
    }
} // namespace

void ui::eimg_queue::enqueue(const image_desc& desc) {
    if (!desc.valid()) {
        return;
    }

    // First texture appears immediately (window init / first selection).
    if (!showing.valid() && !fading) {
        showing = desc;
        return;
    }

    if (coalesce) {
        pending.clear();
        if (fading) {
            if (img_desc_same(incoming, desc)) {
                return;
            }
            // Retarget the in-flight fade so rapid hover stays responsive.
            incoming = desc;
            fade_start_ms = time_get_millis();
            return;
        }
        if (img_desc_same(showing, desc)) {
            return;
        }
        pending.push_back(desc);
        return;
    }

    const image_desc& latest = !pending.empty() ? pending.back() : (fading ? incoming : showing);
    if (img_desc_same(latest, desc)) {
        return;
    }
    if (pending.size() >= MAX_QUEUE) {
        pending.erase(pending.begin());
    }
    pending.push_back(desc);
}

void ui::eimg_queue::clear_queue() {
    pending.clear();
}

void ui::eimg_queue::begin_next() {
    if (pending.empty() || fading) {
        return;
    }
    incoming = pending.front();
    pending.erase(pending.begin());
    if (img_desc_same(incoming, showing)) {
        return;
    }
    fading = true;
    fade_start_ms = time_get_millis();
}

void ui::eimg_queue::update_fade() {
    if (!fading) {
        begin_next();
        return;
    }

    const int duration = std::max(1, fade_ms);
    const int elapsed = (int)(time_get_millis() - fade_start_ms);
    if (elapsed >= duration) {
        showing = incoming;
        incoming = {};
        fading = false;
        begin_next();
    }
}

void ui::eimg_queue::draw_one(image_desc desc, color mask) const {
    if (!desc.valid()) {
        return;
    }

    const int tid = desc.tid();
    vec2i rpos = pos;
    const image_t* img = (fit && size.x > 0 && size.y > 0) ? image_get(tid) : nullptr;
    float draw_scale = 1.f;
    if (fit && img && img->width > 0 && img->height > 0) {
        draw_scale = std::min((float)size.x / img->width, (float)size.y / img->height);
        if (!upscale) {
            draw_scale = std::min(draw_scale, 1.f);
        }
    }

    ui::draw::image(tid, rpos + ui::current_offset(), mask, draw_scale, ImgFlag_Alpha);
}

void ui::eimg_queue::draw(UiFlags flags) {
    scr_pos = pos + ui::current_offset();
    update_fade();

    if (!fading) {
        draw_one(showing, COLOR_MASK_NONE);
        return;
    }

    const int duration = std::max(1, fade_ms);
    const int elapsed = std::clamp((int)(time_get_millis() - fade_start_ms), 0, duration);
    const int alpha_in = (elapsed * 255) / duration;
    draw_one(showing, alpha_mask(255 - alpha_in));
    draw_one(incoming, alpha_mask(alpha_in));
}

void ui::eimg_queue::load(archive arch, element* parent, items& elems) {
    element::load(arch, parent, elems);

    xstring type = arch.r_string("type");
    assert(type == "image_queue");
    showing.pack = arch.r_int("pack");
    showing.id = arch.r_int("id");
    showing.offset = arch.r_int("offset");
    fit = arch.r_bool("fit");
    upscale = arch.r_bool("upscale");
    coalesce = arch.r_bool("coalesce", true);
    fade_ms = arch.r_int("fade_ms", 280);
}

void ui::eimg_queue::image(const image_desc& image) {
    enqueue(image);
}

void ui::eimg_queue::image(const animation_t& anim) {
    enqueue(anim.to_desc());
}

void ui::eimg_queue::image(int image) {
    image_desc d = showing;
    d.offset = (int16_t)image;
    enqueue(d);
}

void ui::ebackground::draw(UiFlags flags) {
    scr_pos = pos;
    ui::draw::background(img_desc.tid(), pos, 1.f, fit);
}

void ui::ebackground::load(archive arch, element* parent, items& elems) {
    element::load(arch, parent, elems);

    xstring type = arch.r_string("type");
    assert(type == "background");
    scale = arch.r_float("scale", 1.f);
    fit = arch.r_bool("fit", true);
    img_desc.pack = arch.r_int("pack");
    img_desc.id = arch.r_int("id");
    img_desc.offset = arch.r_int("offset");
    img_desc.path = arch.r_string("path");
}

void ui::eborder::load(archive arch, element* parent, items& elems) {
    element::load(arch, parent, elems);

    border = arch.r_int("border");
    colori = arch.r_int("color");
}

void ui::eborder::draw(UiFlags flags) {
    scr_pos = pos + ui_state().offset();
    switch (border) {
    default: // fallthrought
    case 0:
        ui::draw::button_border(scr_pos, size, false);
        break;

    case 1:
        ui::draw::rect(scr_pos, size, colori);
        break;
    }
}

void ui::einput::stop_input() {
    if (_started) {
        input_box_stop(&_box);
        _started = false;
    }
    if (ui_state().active_input == this) {
        ui_state().active_input = nullptr;
    }
}

void ui::einput::load(archive arch, element* parent, items& elems) {
    element::load(arch, parent, elems);
    _box.font = (e_font)arch.r_type<e_font>("font", FONT_NORMAL_WHITE_ON_DARK);
    if (size.x <= 0) {
        size.x = 20;
    }
    if (size.y <= 0) {
        size.y = 2;
    }
    _box.width_blocks = size.x;
    _box.height_blocks = size.y;
    _multiline = arch.r_bool("multiline", false);
    int max_len = arch.r_int("max_length", MAX_PLAYER_NAME - 1);
    constexpr int input_cap = 8192;
    if (max_len > input_cap - 2) {
        max_len = input_cap - 2;
    }
    _box.max_length = max_len;
    _box.multiline = _multiline ? 1 : 0;
    _allow_punctuation = arch.r_int("allow_punctuation", 1);
    _box.allow_punctuation = _allow_punctuation;
    _box.host_input = nullptr;
    set_ref(ONINPUT, arch.r_function("oninput"));
    set_event(ONINPUT_EVENT, arch.r_string(ONINPUT_EVENT.c_str()));
    set_event(ONACCEPT_EVENT, arch.r_string(ONACCEPT_EVENT.c_str()));
}

void ui::einput::draw(UiFlags flags) {
    scr_pos = ui_state().offset() + pos;
    _box.x = scr_pos.x - screen_state().dialog_offset.x;
    _box.y = scr_pos.y - screen_state().dialog_offset.y;
    _box.multiline = _multiline ? 1 : 0;
    _box.allow_punctuation = _allow_punctuation;
    _box.host_input = this;
    _box.text = (uint8_t*)_buffer.data();
    const bool is_readonly = readonly || !!(flags & UiFlags_Readonly);
    if (!_started && !is_readonly) {
        _started = true;
        if (!ui_state().active_input) {
            input_box_start(&_box, (uint8_t*)_buffer.data(), _box.max_length, _allow_punctuation);
            ui_state().active_input = this;
        }
        _last_buffer = _buffer;
    }

    if (!is_readonly) {
        register_input_box(&_box);
    }
    input_box_draw(&_box);

    if (_buffer != _last_buffer) {
        _last_buffer = _buffer;
        xstring value(get_value());
        xstring oninput_event = event_name(ONINPUT_EVENT);
        if (!oninput_event.empty()) {
            dispatch_autoconfig_es_event(get_current_widget(), oninput_event.c_str(), bvariant_map{{"value", value}});
        } else if (!js_ref(ONINPUT).empty()) {
            js_call_function(js_ref(ONINPUT), bvariant_map{{"value", value}});
        }
    }
}

bool ui::einput::handle_accept() {
    const xstring onaccept_event = event_name(ONACCEPT_EVENT);
    if (onaccept_event.empty() || !keyboard().is_capturing_buffer((const uint8_t*)_buffer.c_str())) {
        return false;
    }
    if (!keyboard().input_is_accepted()) {
        return false;
    }
    dispatch_autoconfig_es_event(get_current_widget(), onaccept_event, bvariant_map{{"value", xstring(get_value())}});
    return true;
}

pcstr ui::einput::get_value() const {
    return _buffer.c_str();
}

void ui::einput::set_value(pcstr utf8) {
    pcstr value = utf8 ? utf8 : "";
    if (_buffer == value) {
        return;
    }
    _buffer = value;
    if (_started) {
        input_box_refresh_text(&_box);
        _last_buffer = _buffer;
    }
}

void ui::eresource_icon::draw(UiFlags flags) {
    scr_pos = ui_state().offset() + pos;
    ui::draw::image(ui_state().resource_icons.tid() + res, scr_pos);
}

int image_id_resource_icon(int resource) {
    return ui::ui_state().resource_icons.tid() + resource;
}

void ui::eresource_icon::image(int image) {
    res = (e_resource)image;
}

void ui::eresource_icon::text(pcstr v) {
    if (v && *v) {
        res = resource_type(v);
    }
}

void ui::eresource_icon::load(archive arch, element* parent, items& elems) {
    element::load(arch, parent, elems);

    xstring type = arch.r_string("type");
    assert(type == "resource_icon");
    res = arch.r_type<e_resource>("resource");
    prop = arch.r_string("prop");
}

void ui::elabel::draw(UiFlags flags) {
    const vec2i offset = ui_state().offset();
    scr_pos = ui_state().offset() + pos;

    if (!js_ref(TEXTFN).empty()) {
        bvariant dyn = js_call_function(js_ref(TEXTFN), 0, 0);
        ui_scope_property holder;
        _text = ui::sformat<1024>(&holder, dyn.to_str().c_str());
    }

    const bool has_body = _body.x > 0;
    if (has_body) {
        ui::draw::small_panel(scr_pos, _body.x, _body.y, 0xffffffffu);
    }

    auto dpos = pos + (has_body ? vec2i{8, 4} : vec2i{0, 0});
    auto box_width = size.x;
    const vec2i text_pos = offset + dpos;

    const bool may_ellipsize = !(_flags & (UiFlags_LabelMultiline | UiFlags_Rich));
    int max_text_width = 0;
    if (has_body) {
        max_text_width = _body.x * DEFAULT_BLOCK_SIZE - 16;
    } else if (size.x > 0 && may_ellipsize) {
        max_text_width = size.x;
    }

    pcstr caption = _text.c_str() ? _text.c_str() : "";
    bool truncated = false;
    if (may_ellipsize && max_text_width > 0 && caption[0] && text_get_width(caption, _font) > max_text_width) {
        _draw_caption = caption;
        text_ellipsize((uint8_t*)_draw_caption.data(), _font, max_text_width);
        caption = _draw_caption.c_str();
        truncated = true;
    }

    if (!!(_flags & UiFlags_AlignCentered)) {
        ui::draw::text_centered(caption, text_pos, box_width, _font);
    } else if (!!(_flags & UiFlags_LabelMultiline)) {
        ui::draw::text_multiline(caption, text_pos, box_width, _font);
    } else if (!!(_flags & UiFlags_Rich)) {
        ui::draw::rich_text(_text.c_str(), offset, _font, box_width, 10, _text_margin);
    } else {
        ui::draw::text(caption, text_pos, _font, box_width);
    }

    xstring tip = _tooltip;
    if (tip.empty() && truncated) {
        tip = _text;
    }
    if (!tip.empty()) {
        const vec2i hit_size
          = has_body ? vec2i{_body.x * DEFAULT_BLOCK_SIZE, DEFAULT_BLOCK_SIZE}
                     : (size.x > 0 && size.y > 0 ? size : vec2i{text_get_width(caption, _font), DEFAULT_BLOCK_SIZE});
        _hover = imgui_hovering_rect(scr_pos, hit_size);
        if (_hover) {
            ui::set_tooltip(tip);
        }
    }

    invoke_draw_callbacks(flags);
}

void ui::elabel::load(archive arch, element* parent, items& elems) {
    element::load(arch, parent, elems);

    _text = arch.r_string("text");
    set_ref(TEXTFN, arch.r_function("textfn"));
    set_ref(ONDRAW, arch.r_function("ondraw"));
    if (_text[0] == '#') {
        _text = localization().text_from_key(_text.c_str());
    }

    if (!_text.empty() && strchr(_text.c_str(), '{')) {
        _format = _text.c_str();
    }
    _font = arch.r_type<e_font>("font", FONT_INVALID);
    _font_link = arch.r_type<e_font>("font_link", FONT_NORMAL_YELLOW);
    _font_hover = arch.r_type<e_font>("font_hover", FONT_INVALID);
    _body = arch.r_size2i("body");
    _color = arch.r_uint("color");
    _wrap = arch.r_int("wrap");
    _clip_area = arch.r_bool("clip_area");
    _shadow_color = arch.r_uint("shadow");
    _tooltip = arch.r_string("tooltip");
    arch.r("text_margin", _text_margin);

    xstring talign = arch.r_string("align");
    bool multiline = arch.r_bool("multiline");
    bool rich = arch.r_bool("rich");
    bool scroll = arch.r_bool("scroll", true);
    bool aligncenter = (talign == "center");
    bool alignleft = (talign == "left");
    bool alignycenter = (talign == "ycenter");
    bool alignxcenter = (talign == "xcenter");
    _flags = (aligncenter ? UiFlags_AlignCentered : UiFlags_None)
             | (alignycenter ? UiFlags_AlignYCentered : UiFlags_None)
             | (alignxcenter ? UiFlags_AlignXCentered : UiFlags_None) | (alignleft ? UiFlags_AlignLeft : UiFlags_None)
             | (multiline ? UiFlags_LabelMultiline : UiFlags_None) | (rich ? UiFlags_Rich : UiFlags_None)
             | (scroll ? UiFlags_None : UiFlags_NoScroll);
}

void ui::elabel::text(pcstr v) {
    if (!v) {
        _text = "";
        return;
    }
    if (strstr(v, "${")) {
        ui_scope_property holder;
        _text = ui::sformat<1024>(&holder, v).c_str();
    } else {
        _text = localization().text_from_key(v);
    }
}

void ui::elabel::text_color(color v) {
    _color = v;
}

void ui::elabel::font(int v) {
    _font = (e_font)v;
}

void ui::elabel::width(int v) {
    size.x = v;
    _wrap = v;
}

void ui::eimage_button::load(archive arch, element* parent, items& elems) {
    element::load(arch, parent, elems);

    xstring type = arch.r_string("type");
    assert(type == "image_button");

    scale = arch.r_float("scale", 1.f);
    composite = arch.r_bool("composite", false);
    param1 = arch.r_int("param1");
    param2 = arch.r_int("param2");
    img_desc.pack = arch.r_int("pack");
    img_desc.id = arch.r_int("id");
    img_desc.offset = arch.r_int("offset");
    img_desc.path = arch.r_string("path");
    border = arch.r_int("border");
    offsets.data[0] = img_desc.offset;
    offsets.data[1] = arch.r_int("offset_focused", 1);
    offsets.data[2] = arch.r_int("offset_pressed", 2);
    offsets.data[3] = arch.r_int("offset_disabled", 3);
    _tooltip = arch.r_string("tooltip");
    set_event(ONCLICK_EVENT, arch.r_string(ONCLICK_EVENT.c_str()));
    set_event(ONRCLICK_EVENT, arch.r_string(ONRCLICK_EVENT.c_str()));
    set_event(ONHOVER_EVENT, arch.r_string(ONHOVER_EVENT.c_str()));
    set_event(ONUNHOVER_EVENT, arch.r_string(ONUNHOVER_EVENT.c_str()));

    icon_texture = arch.r_string("icon_texture");
    dimmed = arch.r_bool("dimmed", false);
}

void ui::eimage_button::draw(UiFlags gflags) {
    scr_pos = ui_state().offset() + pos;

    vec2i tsize = size;
    const int resolved_image_id = img_desc.tid();
    if (resolved_image_id >= 0) {
        const image_t* img_ptr = image_get(resolved_image_id);
        if (img_ptr) {
            tsize.x = size.x > 0 ? size.x : img_ptr->width;
            tsize.y = size.y > 0 ? size.y : img_ptr->height;
        }
    }

    if (!enabled) {
        fire_ui_hover_edge(*this, false, _hover_prev);
        return;
    }

    UiFlags flags = gflags | (_selected ? UiFlags_Selected : UiFlags_None);
    flags |= (readonly ? UiFlags_Readonly : UiFlags_None);
    flags |= (!!(darkened & UiFlags_Grayscale) ? UiFlags_Grayscale : UiFlags_None);
    flags |= (composite ? UiFlags_Composite : UiFlags_None);
    if (darkened == 1 || !!(darkened & UiFlags_Darkened)) {
        flags |= UiFlags_Darkened;
    }

    std::optional<image_button> btn;
    if (resolved_image_id >= 0) {
        btn = ui::img_button(img_desc, pos, tsize, offsets, flags);
    } else if (texture_id > 0) {
        btn = ui::img_button({0, 0}, pos, size, offsets, flags);
        ui::draw::saved_texture(texture_id, scr_pos, size);
        tsize = size;
    } else if (SDL_Texture* icon = icon_texture_by_name(icon_texture)) {
        int icon_draw_flags = ImgFlag_Alpha;
        if (!!(flags & UiFlags_Grayscale)) {
            icon_draw_flags |= ImgFlag_Grayscale;
        }
        btn = ui::img_button({0, 0}, pos, size, offsets, flags);
        ui::draw::texture_icon(icon, scr_pos, size, dimmed ? ALPHA_MASK_SEMI_TRANSPARENT : COLOR_MASK_NONE, scale,
          (ImgFlags)icon_draw_flags);
        tsize = size;
    }

    if (!btn) {
        fire_ui_hover_edge(*this, false, _hover_prev);
        return;
    }

    if (_selected) {
        switch (border) {
        case 1:
            ui::draw::button_border(scr_pos - vec2i{4, 4}, tsize + vec2i{8, 8}, true);
            break;

        case 2:
            ui::draw::rect(scr_pos, size, 0xff000000);
            break;
        }
    }

    if (border == 3) {
        const vec2i off = ui_state().offset();
        const bool bd = !!(flags & UiFlags_Darkened);
        const bool gy = !!(flags & UiFlags_Grayscale);
        const bool hov = !(bd || gy) && imgui_hovering_rect(off + pos, tsize + vec2i{4, 4});
        ui::draw::button_border(off + pos, tsize, hov && !bd && !readonly);
    }

    if (!!(flags & UiFlags_Darkened)) {
        ui::draw::shade_rect(scr_pos, tsize, 0x80);
        fire_ui_hover_edge(*this, false, _hover_prev);
        return;
    }

    if (!!(flags & UiFlags_Grayscale)) {
        fire_ui_hover_edge(*this, false, _hover_prev);
        return;
    }

    if (readonly) {
        fire_ui_hover_edge(*this, false, _hover_prev);
        return;
    }

    if (!_tooltip.empty() && btn->hovered) {
        ui_state().tooltip.set(0, _tooltip);
    }

    const bool lclick = btn->take_click();
    const bool rclick = btn->take_rclick();
    fire_ui_hover_edge(*this, btn->hovered != 0, _hover_prev);

    if (lclick) {
        const xstring onclick_event = event_name(ONCLICK_EVENT);
        const xstring es_event = !onclick_event.empty() ? onclick_event : ((_func || _sfunc) ? xstring{} : id);
        element_click(es_event, _func, _sfunc, param1, param2, {param1, param2});
    } else if (rclick) {
        element_click(event_name(ONRCLICK_EVENT), _rfunc, _srfunc, param1, param2, {param1, param2});
    }
}

void ui::eimage_button::image(const animation_t& d) {
    img_desc = d.to_desc();
}

void ui::etext::load(archive arch, element* parent, items& elems) {
    elabel::load(arch, parent, elems);

    xstring type = arch.r_string("type");
    assert(type == "text");
}

void ui::etext::reset_scroll(int position) {
    if (rich_text) {
        rich_text->reset(position);
    }
}

void ui::escrollbar::draw(UiFlags flags) {
    scr_pos = ui_state().offset() + pos;
    ui::scrollbar(this->scrollbar, pos, this->scrollbar.scroll_position);
}

void ui::escrollbar::load(archive arch, element* parent, items& elems) {
    element::load(arch, parent, elems);

    xstring type = arch.r_string("type");
    assert(type == "scrollbar");

    scrollbar.pos = pos;
    scrollbar.height = size.y;
}

void ui::escrollable_list::clear() {
    if (!panel) {
        return;
    }

    panel->clear_entry_list();
}

void ui::escrollable_list::on_dblclick_item(const scrollable_list::entry_data* entry) {
    if (!entry) {
        return;
    }

    xstring ondblclick_event = event_name(ONDOUBLECLICK_EVENT);
    if (!ondblclick_event.empty()) {
        bvariant_map::scoped m;
        (*m)["text"] = bvariant(entry->text);
        (*m)["user_data"] = bvariant((int32_t)entry->user_data);
        dispatch_autoconfig_es_event(get_current_widget(), ondblclick_event.c_str(), *m);
    }
}

void ui::escrollable_list::on_render_item(int index, int flags, const scrollable_list::entry_data& entry, vec2i pos,
  e_font font) {
    if (!js_ref(ONRENDER_ITEM).empty()) {
        ensure_panel();
        const scrollable_list_ui_params& up = panel->ui_params;
        js_call_function(js_ref(ONRENDER_ITEM),
          {{"index", (int32_t)index}, {"flags", (int32_t)flags}, {"hover", (flags & 2) != 0},
            {"select", (flags & 1) != 0}, {"text", entry.text}, {"user_data", (int32_t)entry.user_data},
            {"x", (int32_t)pos.x}, {"y", (int32_t)pos.y}, {"sizex", (int32_t)up.buttons_size_x},
            {"sizey", (int32_t)up.buttons_size_y}, {"font", (int32_t)font}});
        return;
    }
}

void ui::escrollable_list::ensure_panel() {
    if (panel) {
        return;
    }

    panel = std::make_unique<scrollable_list>(params);

    if (!js_ref(ONRENDER_ITEM).empty()) {
        panel->set_custom_render_func([&](int index, int flags, const scrollable_list::entry_data& entry, vec2i pos,
                                        e_font font) { this->on_render_item(index, flags, entry, pos, font); });
    }

    xstring ondblclick_event = event_name(ONDOUBLECLICK_EVENT);
    if (!ondblclick_event.empty()) {
        panel->set_onclick_dbl_entry([&](const scrollable_list::entry_data* entry) { this->on_dblclick_item(entry); });
    }

    xstring onclick_event = event_name(ONCLICK_EVENT);
    if (!onclick_event.empty()) {
        panel->set_onclick_entry([this, onclick_event](scrollable_list::entry_data* e) {
            if (!e) {
                return;
            }
            bvariant_map::scoped m;
            (*m)["text"] = bvariant(e->text);
            (*m)["user_data"] = bvariant((int32_t)e->user_data);
            dispatch_autoconfig_es_event(get_current_widget(), onclick_event.c_str(), *m);
        });
    }

    xstring onrclick_event = event_name(ONRCLICK_EVENT);
    if (!onrclick_event.empty()) {
        panel->set_onrightclick_entry([onrclick_event](scrollable_list::entry_data* e) {
            if (!e) {
                return;
            }
            bvariant_map::scoped m;
            (*m)["text"] = bvariant(e->text);
            (*m)["user_data"] = bvariant((int32_t)e->user_data);
            dispatch_autoconfig_es_event(get_current_widget(), onrclick_event.c_str(), *m);
        });
    }
}

void ui::escrollable_list::add_item(pcstr item, uintptr_t user_data) {
    ensure_panel();
    panel->add_entry(item, user_data);
}

void ui::escrollable_list::select_item(pcstr item) {
    if (panel) {
        panel->select(item);
    }
}

void ui::escrollable_list::select_entry(int index) {
    if (panel) {
        panel->select_entry(index);
    }
}

void ui::escrollable_list::refresh_file_finder() {
    if (panel) {
        panel->refresh_file_finder();
    }
}

void ui::escrollable_list::set_use_file_finder(bool use) {
    params.use_file_finder = use;
    if (panel) {
        panel->set_file_finder_usage(use);
    }
}

void ui::escrollable_list::change_file_path(const xstring& dir, const xstring& ext) {
    params.files_dir = dir;
    params.file_ext = ext;
    ensure_panel();
    panel->change_file_path(dir, ext);
}

void ui::escrollable_list::append_files_with_extension(pcstr dir, pcstr ext) {
    ensure_panel();
    panel->append_files_with_extension(dir, ext);
}

void ui::escrollable_list::prioritize_files_prefix(pcstr prefix) {
    ensure_panel();
    panel->prioritize_files_prefix(prefix);
}

void ui::escrollable_list::scroll_to_selected() {
    ensure_panel();
    const int idx = panel->get_selected_entry_idx();
    if (idx >= 0) {
        panel->scroll_to_entry(idx);
    }
}

xstring ui::escrollable_list::selected_entry_text(int filename_syntax) const {
    return panel ? panel->get_selected_entry_text(filename_syntax) : "";
}


int ui::escrollable_list::items_count() const {
    return panel ? panel->items_count() : 0;
}

int ui::escrollable_list::view_items() const {
    return panel ? panel->view_items() : params.view_items;
}

void ui::escrollable_list::view_items(int value) {
    const int clamped_value = std::max(1, std::min(value, MAX_BUTTONS_IN_SCROLLABLE_LIST));
    params.view_items = clamped_value;
    if (panel) {
        panel->set_view_items(clamped_value);
    }
}

ui::escrollable_list::~escrollable_list() {
    ui_state().remove_scrollable_list(panel.get());
    // panel will be automatically destroyed by unique_ptr
}

void ui::escrollable_list::draw(UiFlags flags) {
    ensure_panel();

    scr_pos = ui_state().offset() + pos;
    panel->ui_params.blocks_x = size.x;
    panel->ui_params.blocks_y = size.y;
    panel->set_view_items(params.view_items);
    panel->ui_params.pos = scr_pos;

    begin_widget(scr_pos);
    panel->draw();
    end_widget();

    if (ui_state().takes_input(imgui_current_window())) {
        ui_state().keyboard_list = panel.get();
    }
}

void ui::escrollable_list::load(archive arch, element* parent, items& elems) {
    element::load(arch, parent, elems);

    xstring type = arch.r_string("type");
    assert(type == "scrollable_list");

    set_ref(ONRENDER_ITEM, arch.r_function("onrender_item"));
    set_event(ONCLICK_EVENT, arch.r_string(ONCLICK_EVENT.c_str()));
    set_event(ONRCLICK_EVENT, arch.r_string(ONRCLICK_EVENT.c_str()));
    set_event(ONDOUBLECLICK_EVENT, arch.r_string(ONDOUBLECLICK_EVENT.c_str()));

    params.files_dir = arch.r_string("dir");
    params.file_ext = arch.r_string("file_ext");
    params.use_file_finder = arch.r_bool("use_file_finder", false);
    params.view_items = arch.r_int("view_items", 10);
    params.pos = pos;
    params.blocks_x = size.x;
    params.blocks_y = size.y;
    params.buttons_size_x = arch.r_int("buttons_size_x", -1);
    params.buttons_size_y = arch.r_int("buttons_size_y", 16);
    params.buttons_margin_x = arch.r_int("buttons_margin_x", 2);
    params.buttons_margin_y = arch.r_int("buttons_margin_y", 10);
    params.text_padding_x = arch.r_int("text_padding_x", 6);
    params.text_padding_y = arch.r_int("text_padding_y", 0);
    params.text_max_width = arch.r_int("text_max_width", -1);
    params.text_centered = arch.r_bool("text_centered", false);
    params.scrollbar_margin_x = arch.r_int("scrollbar_margin_x", 0);
    params.scrollbar_margin_top = arch.r_int("scrollbar_margin_top", 0);
    params.scrollbar_margin_bottom = arch.r_int("scrollbar_margin_bottom", 0);
    params.scrollbar_dot_padding = arch.r_int("scrollbar_dot_padding", 0);
    params.thin_scrollbar = arch.r_bool("thin_scrollbar", false);
    params.draw_scrollbar_always = arch.r_bool("draw_scrollbar_always", false);
    params.draw_paneling = arch.r_bool("draw_paneling", true);
    params.font_asleep = (e_font)arch.r_int("font_asleep", FONT_NORMAL_BLACK_ON_DARK);
    params.font_focus = (e_font)arch.r_int("font_focus", FONT_NORMAL_YELLOW);
    params.font_selected = (e_font)arch.r_int("font_selected", FONT_NORMAL_WHITE_ON_DARK);
}

std::shared_ptr<ui::etext> ui::etext::acquire() {
    return std::make_shared<etext>();
}

static void rich_text_links(const rich_text_t& rt) {
    int clicked_message = -1;
    for (const rich_text_link_t& link : rt.links) {
        const generic_button area{link.x_min, link.y_min, link.x_max - link.x_min + 1, link.y_max - link.y_min + 1};
        if (ui::add_button(area).g_button.take_click()) {
            clicked_message = link.message_id;
        }
    }

    if (clicked_message < 0) {
        return;
    }
    const xstring next_id = localization().message_key(clicked_message);
    if (!next_id.empty() && next_id != "unknow_message") {
        window_message_dialog_follow_link(next_id);
    }
}

void ui::etext::draw(UiFlags flags) {
    scr_pos = ui_state().offset() + pos;
    if (!js_ref(TEXTFN).empty()) {
        bvariant dyn = js_call_function(js_ref(TEXTFN), 0, 0);
        ui_scope_property holder;
        _text = ui::sformat<1024>(&holder, dyn.to_str().c_str());
    }

    if (!!(_flags & UiFlags_LabelMultiline)) {
        int boxw = _wrap > 0 ? _wrap : size.x;
        if (boxw <= 0) {
            boxw = 9999;
        }
        if (!!(_flags & UiFlags_AlignCentered)) {
            ui::draw::text_multiline_centered(_text.c_str(), scr_pos, boxw, _font, _color);
        } else {
            ui::draw::text_multiline(_text.c_str(), scr_pos, boxw, _font, _color);
        }
    } else if (!!(_flags & UiFlags_AlignCentered)) {
        int additionaly = 0;
        if (pxsize().y > 0) {
            const int symbolh = fonts().definition(_font)->line_height;
            additionaly = ((size.y - symbolh) * 0.5f);
        }
        if (_shadow_color) {
            ui::draw::text_centered(_text.c_str(), scr_pos + vec2i(1, additionaly), size.x, _font, _shadow_color);
        }
        ui::draw::text_centered(_text.c_str(), scr_pos + vec2i{0, additionaly}, size.x, _font, _color);
    } else if (!!(_flags & UiFlags_AlignYCentered)) {
        const int symbolh = fonts().definition(_font)->line_height;
        if (_shadow_color) {
            ui::draw::text_colored(_text.c_str(), scr_pos + vec2i{1, (size.y - symbolh) / 2}, _font, _shadow_color);
        }
        ui::draw::text_colored(_text.c_str(), scr_pos + vec2i{0, (size.y - symbolh) / 2}, _font, _color);
    } else if (!!(_flags & UiFlags_Rich)) {
        const int symbolh = fonts().definition(_font)->line_height;
        int maxlines = pxsize().y > 0 ? std::max(1, pxsize().y / symbolh) : 0xff;

        int rwrap = _wrap <= 0 ? size.x : _wrap;
        rwrap = rwrap <= 0 ? 9999 : rwrap;

        if (!rich_text) {
            rich_text = std::make_unique<rich_text_t>();
        }

        rich_text->set_fonts(_font, _font_link);
        rich_text->set_margin(_text_margin);
        rich_text->init(_text.c_str(), scr_pos, size.x / 16, size.y / 16, /*adjust_width_on_no_scroll*/ true);

        if (!(_flags & UiFlags_NoScroll)) {
            scrollbar_input(*rich_text->scrollbar(), {-16, 0},
              ::rect{scr_pos, scr_pos + pxsize() + vec2i{scrollbar_button_size().x, 0}});
        }
        rich_text_links(*rich_text);

        // Clip text only. Scrollbar chrome sits past the right edge of the text box;
        // drawing it inside clip_area slices the track (arrows are deferred and looked fine).
        const bool want_scroll = !(_flags & UiFlags_NoScroll);
        if (_clip_area) {
            ui::draw::clip(scr_pos, pxsize());
        }

        ui::draw::rich(*rich_text, _text.c_str(), scr_pos, rwrap, maxlines, false);

        if (_clip_area) {
            ui::draw::clip_reset();
        }
        if (want_scroll) {
            ui::draw::rich_scrollbar(*rich_text);
        }
    } else {
        if (_shadow_color) {
            ui::draw::text_colored(_text.c_str(), scr_pos + vec2i{1, 0}, _font, _shadow_color);
        }
        ui::draw::text_colored(_text.c_str(), scr_pos, _font, _color);
    }

    invoke_draw_callbacks(flags);
}

void ui::earrow_button::load(archive arch, element* parent, items& elems) {
    element::load(arch, parent, elems);

    tiny = arch.r_bool("tiny");
    down = arch.r_bool("down");
    allow_repeat = arch.r_bool("allow_repeat", true);
    param1 = arch.r_int("param1");
    param2 = arch.r_int("param2");
    set_event(ONCLICK_EVENT, arch.r_string(ONCLICK_EVENT.c_str()));
    set_event(ONHOVER_EVENT, arch.r_string(ONHOVER_EVENT.c_str()));
    set_event(ONUNHOVER_EVENT, arch.r_string(ONUNHOVER_EVENT.c_str()));
}

void ui::earrow_button::draw(UiFlags flags) {
    scr_pos = ui_state().offset() + pos;
    const UiFlags_ arw_flags
      = (UiFlags_)(((int)flags & ~(int)UiFlags_AllowRepeat) | (allow_repeat ? (int)UiFlags_AllowRepeat : 0));
    arrow_button btn = ui::arw_button(pos, down, tiny, arw_flags);

    const bool clickable = !darkened && !readonly;
    const bool click = btn.clicked();
    const bool hover_now = clickable && ((btn.state & 3) != 0);
    fire_ui_hover_edge(*this, hover_now, _hover_prev);

    if (!click) {
        return;
    }
    const xstring onclick_event = event_name(ONCLICK_EVENT);
    if (clickable && !onclick_event.empty()) {
        element_click(onclick_event, {}, {}, param1, param2, {});
    } else if (_func || _sfunc) {
        element_click({}, _func, _sfunc, param1, param2, {0, 0});
    } else if (clickable && !id.empty()) {
        element_click(id, {}, {}, param1, param2, {});
    }
}

void ui::egeneric_button::draw(UiFlags gflags) {
    UiFlags flags = _flags | gflags | ((darkened == 1) ? UiFlags_Darkened : UiFlags_None)
                    | (!_border ? UiFlags_NoBorder : UiFlags_None) | (!_hbody ? UiFlags_NoBody : UiFlags_None)
                    | (_split ? UiFlags_SplitText : UiFlags_None) | (_selected ? UiFlags_Selected : UiFlags_None)
                    | (readonly ? UiFlags_Readonly : UiFlags_None);

    bstring256 button_text = _text.c_str();
    scr_pos = ui_state().offset() + pos;
    if (!js_ref(TEXTFN).empty()) {
        bvariant dyn = js_call_function(js_ref(TEXTFN), param1, param2);
        ui_scope_property holder;
        ui::format(button_text, &holder, dyn.to_str().c_str());
    }

    std::optional<generic_button> btn;
    switch (mode) {
    case 0:
        btn = ui::button(button_text, pos, size, {_font, _font_hover}, flags);
        break;

    case 1: {
        UiFlags lbflags = UiFlags_None;
        if (darkened) {
            lbflags |= UiFlags_Darkened;
        }
        if (readonly) {
            lbflags |= UiFlags_Readonly;
        }
        if (_selected) {
            lbflags |= UiFlags_Selected;
        }
        btn = ui::large_button(button_text, pos, size, _font, lbflags);
        break;
    }
    }

    // large_button: Darkened is shade-only so locked History periods stay selectable.
    const bool clickable = !readonly && (mode == 1 || !darkened);

    const bool lclick = btn->take_click() && clickable;
    const bool rclick = btn->take_rclick() && clickable;
    const vec2i func_params{btn->parameter1, btn->parameter2};

    _hover = imgui_hovering_rect(btn->pos(), btn->size());
    if (clickable && _hover && !_tooltip.empty()) {
        ui::set_tooltip(_tooltip);
    }

    const bool hover_now = clickable && _hover;
    fire_ui_hover_edge(*this, hover_now, _hover_prev);

    invoke_draw_callbacks(gflags);

    if (lclick) {
        const xstring onclick_event = event_name(ONCLICK_EVENT);
        const xstring es_event = !onclick_event.empty() ? onclick_event : ((_func || _sfunc) ? xstring{} : id);
        element_click(es_event, _func, _sfunc, param1, param2, func_params);
    } else if (rclick) {
        element_click(event_name(ONRCLICK_EVENT), _rfunc, _rfunc ? button_onclick_simple_cb{} : _srfunc, param1, param2,
          func_params);
    }
}

void ui::egeneric_button::load(archive arch, element* parent, items& elems) {
    elabel::load(arch, parent, elems);

    xstring mode_str = arch.r_string("mode");
    if (mode_str == "large") {
        mode = 1;
    }
    _tooltip = arch.r_string("tooltip");
    _border = arch.r_int("border", 1);
    _hbody = arch.r_bool("hbody", true);
    _split = arch.r_bool("split", false);
    set_ref(TEXTFN, arch.r_function("textfn"));
    set_event(ONCLICK_EVENT, arch.r_string(ONCLICK_EVENT));
    set_event(ONRCLICK_EVENT, arch.r_string(ONRCLICK_EVENT));
    set_event(ONHOVER_EVENT, arch.r_string(ONHOVER_EVENT));
    set_event(ONUNHOVER_EVENT, arch.r_string(ONUNHOVER_EVENT));
    param1 = arch.r_int("param1");
    param2 = arch.r_int("param2");
}

void ui::echeckbox::draw(UiFlags flags) {
    scr_pos = ui_state().offset() + pos;
    if (!js_ref(CHECKEDFN).empty()) {
        _checked = js_call_function(js_ref(CHECKEDFN), param1, param2).to_bool();
    }

    if (js_ref(TEXTFN).empty()) {
        _text = _checked ? _checked_text : _unchecked_text;
    } else {
        bvariant dyn = js_call_function(js_ref(TEXTFN), 0, 0);
        _text = dyn.to_str();
    }

    egeneric_button::draw(flags);
}

void ui::echeckbox::load(archive arch, element* parent, items& elems) {
    egeneric_button::load(arch, parent, elems);

    xstring type = arch.r_string("type");
    assert(type == "checkbox");

    _checked = arch.r_bool("checked", false);
    _checked_text = arch.r_string("checked_text", "x");
    _unchecked_text = arch.r_string("unchecked_text", "");
    set_ref(CHECKEDFN, arch.r_function("checkedfn"));
}
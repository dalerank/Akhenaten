#include "ui_params.h"

#include "game/game_environment.h"

#include <algorithm>

void ui::element_params::read(archive arch) {
    type = arch.r_string("type");
    debug_tag = arch.r_int("debug_tag");
    pos = arch.r_vec2i("pos");
    size = arch.r_size2i("size");
    enabled = arch.r_bool("enabled", true);
    fill_width = arch.r_bool("fill_width", false);
    fill_height = arch.r_bool("fill_height", false);
    default_font = arch.r_type<e_font>("default_font", FONT_INVALID);
    callbacks.ondraw_event = arch.r_string(element::ONDRAW_EVENT);
    arch.r_section("margin", [this](archive m) {
        margin.bottom = m.r_int("bottom", margini::nomargin);
        margin.left = m.r_int("left", margini::nomargin);
        margin.right = m.r_int("right", margini::nomargin);
        margin.top = m.r_int("top", margini::nomargin);
        margin.centerx = m.r_int("centerx", margini::nomargin);
        margin.centery = m.r_int("centery", margini::nomargin);
    });

    const bool is_image_button = type == "image_button";
    const bool is_background = type == "background";
    const bool is_image = type == "image" || type == "image_queue" || is_background || is_image_button;
    const bool is_input = type == "input";
    const bool is_list = type == "scrollable_list";
    const bool is_arrow = type == "arrow_button";
    const bool is_button = type == "generic_button" || type == "large_button" || type == "checkbox";
    const bool is_label = type == "label" || type == "text" || is_button;

    if (is_image) {
        pack = arch.r_int("pack");
        id = arch.r_int("id");
        offset = arch.r_int("offset");
    }
    if (is_background || is_image_button) {
        path = arch.r_string("path");
        scale = arch.r_float("scale", 1.f);
    }
    if (is_image && !is_image_button) {
        fit = arch.r_bool("fit", is_background);
    }
    if (type == "image") {
        isometric = arch.r_bool("isometric");
        centering = arch.r_vec2i("centering", {nocentering, nocentering});
    }
    if (type == "image_queue") {
        upscale = arch.r_bool("upscale");
        coalesce = arch.r_bool("coalesce", true);
        fade_ms = arch.r_int("fade_ms", 280);
    }
    if (type == "image" || is_image_button || is_label) {
        tooltip = arch.r_string("tooltip");
    }
    if (type == "border") {
        border = arch.r_int("border");
        color_mask = arch.r_int("color");
    }
    if (type == "resource_icon") {
        resource = arch.r_type<e_resource>("resource");
        prop = arch.r_string("prop");
    }
    if (is_input) {
        font = arch.r_type<e_font>("font", FONT_NORMAL_WHITE_ON_DARK);
        multiline = arch.r_bool("multiline", false);
        max_length = arch.r_int("max_length", MAX_PLAYER_NAME - 1);
        allow_punctuation = arch.r_int("allow_punctuation", 1);
        callbacks.oninput = arch.r_function("oninput");
        callbacks.oninput_event = arch.r_string(element::ONINPUT_EVENT);
        callbacks.onaccept_event = arch.r_string(element::ONACCEPT_EVENT);
    }
    if (is_label) {
        text = arch.r_string("text");
        callbacks.textfn = arch.r_function("textfn");
        callbacks.ondraw = arch.r_function("ondraw");
        font = arch.r_type<e_font>("font", FONT_INVALID);
        font_link = arch.r_type<e_font>("font_link", FONT_NORMAL_YELLOW);
        font_hover = arch.r_type<e_font>("font_hover", FONT_INVALID);
        body = arch.r_size2i("body");
        color_mask = arch.r_uint("color");
        wrap = arch.r_int("wrap");
        clip_area = arch.r_bool("clip_area");
        shadow = arch.r_uint("shadow");
        arch.r("text_margin", text_margin);
        align = arch.r_string("align");
        multiline = arch.r_bool("multiline");
        rich = arch.r_bool("rich");
        scroll = arch.r_bool("scroll", true);
    }
    if (is_button) {
        mode = arch.r_string("mode");
        border = arch.r_int("border", 1);
        hbody = arch.r_bool("hbody", true);
        split = arch.r_bool("split", false);
    }
    if (is_image_button) {
        composite = arch.r_bool("composite", false);
        border = arch.r_int("border");
        offset_focused = arch.r_int("offset_focused", 1);
        offset_pressed = arch.r_int("offset_pressed", 2);
        offset_disabled = arch.r_int("offset_disabled", 3);
        icon_texture = arch.r_string("icon_texture");
        dimmed = arch.r_bool("dimmed", false);
    }
    if (is_arrow) {
        tiny = arch.r_bool("tiny");
        down = arch.r_bool("down");
        allow_repeat = arch.r_bool("allow_repeat", true);
    }
    if (is_button || is_image_button || is_arrow) {
        param1 = arch.r_int("param1");
        param2 = arch.r_int("param2");
        callbacks.onhover_event = arch.r_string(element::ONHOVER_EVENT);
        callbacks.onunhover_event = arch.r_string(element::ONUNHOVER_EVENT);
    }
    if (is_button || is_image_button || is_arrow || is_list) {
        callbacks.onclick_event = arch.r_string(element::ONCLICK_EVENT);
    }
    if (is_button || is_image_button || is_list) {
        callbacks.onrclick_event = arch.r_string(element::ONRCLICK_EVENT);
    }
    if (type == "checkbox") {
        checked = arch.r_bool("checked", false);
        checked_text = arch.r_string("checked_text", "x");
        unchecked_text = arch.r_string("unchecked_text", "");
        callbacks.checkedfn = arch.r_function("checkedfn");
    }
    if (is_list) {
        callbacks.onrender_item = arch.r_function("onrender_item");
        callbacks.ondoubleclick_event = arch.r_string(element::ONDOUBLECLICK_EVENT);
        list.files_dir = arch.r_string("dir");
        list.file_ext = arch.r_string("file_ext");
        list.use_file_finder = arch.r_bool("use_file_finder", false);
        list.view_items = arch.r_int("view_items", 10);
        list.buttons_size_x = arch.r_int("buttons_size_x", -1);
        list.buttons_size_y = arch.r_int("buttons_size_y", 16);
        list.buttons_margin_x = arch.r_int("buttons_margin_x", 2);
        list.buttons_margin_y = arch.r_int("buttons_margin_y", 10);
        list.text_padding_x = arch.r_int("text_padding_x", 6);
        list.text_padding_y = arch.r_int("text_padding_y", 0);
        list.text_max_width = arch.r_int("text_max_width", -1);
        list.text_centered = arch.r_bool("text_centered", false);
        list.scrollbar_margin_x = arch.r_int("scrollbar_margin_x", 0);
        list.scrollbar_margin_top = arch.r_int("scrollbar_margin_top", 0);
        list.scrollbar_margin_bottom = arch.r_int("scrollbar_margin_bottom", 0);
        list.scrollbar_dot_padding = arch.r_int("scrollbar_dot_padding", 0);
        list.thin_scrollbar = arch.r_bool("thin_scrollbar", false);
        list.draw_scrollbar_always = arch.r_bool("draw_scrollbar_always", false);
        list.draw_paneling = arch.r_bool("draw_paneling", true);
        list.font_asleep = (e_font)arch.r_int("font_asleep", FONT_NORMAL_BLACK_ON_DARK);
        list.font_focus = (e_font)arch.r_int("font_focus", FONT_NORMAL_YELLOW);
        list.font_selected = (e_font)arch.r_int("font_selected", FONT_NORMAL_WHITE_ON_DARK);
    }
}

void ui::window_params::read(archive arch) {
    pos = arch.r_vec2i("pos");
    default_font = arch.r_type<e_font>("default_font", FONT_NORMAL_BLACK_ON_LIGHT);
    help_id = arch.r_string("help_id");
    allow_rmb_goback = arch.r_bool("allow_rmb_goback");
    draw_underlying = arch.r_bool("draw_underlying", false);
    defer_relayout = arch.r_bool("defer_relayout", false);
    sim_time_runs = arch.r_bool("sim_time_runs");
    stack_root = arch.r_bool("stack_root", false);
    stack_group = arch.r_string("stack_group");
    advisor = arch.r_type<e_advisor>("advisor");
    first_advisor = arch.r_type<e_advisor>("first_advisor");
    second_advisor = arch.r_type<e_advisor>("second_advisor");
    third_advisor = arch.r_type<e_advisor>("third_advisor");
    arch.r("related_buildings", related_buildings);
    arch.r("related_figures", related_figures);
    arch.r("related_terrain", related_terrain);
    arch.r_array_str("open_sounds", open_sounds);
    check_fn = arch.r_function("check_fn");
    read_elements(arch, "ui", {});
}

void ui::window_params::read_elements(archive arch, pcstr section, const xstring& parent) {
    arch.r_objects(section, [this, &parent](pcstr key, archive elem) {
        const xstring type = elem.r_string("type");
        if (!element::is_type(type)) {
            return;
        }
        element_params& e = elements.emplace_back();
        e.name = key;
        e.parent = parent;
        e.read(elem);
        read_elements(elem, "ui", xstring(key));
    });
}

ui::element_params* ui::window_params::find(const xstring& name) {
    const auto it
      = std::find_if(elements.begin(), elements.end(), [&](const element_params& e) { return e.name == name; });
    return it == elements.end() ? nullptr : &*it;
}

void ui::window_params::remove_children(const xstring& parent) {
    for (size_t i = 0; i < elements.size();) {
        if (elements[i].parent != parent) {
            i++;
            continue;
        }
        const xstring child = elements[i].name;
        elements.erase(elements.begin() + i);
        remove_children(child);
        i = 0;
    }
}

ui::element_params& ui::window_params::add(const element_params& added) {
    if (find(added.name)) {
        remove_children(added.name);
        element_params& old = *find(added.name);
        old = added;
        return old;
    }

    size_t at = elements.size();
    if (!added.parent.empty()) {
        const auto is_inside = [&](const element_params& e) {
            for (const element_params* p = &e; p && !p->parent.empty(); p = find(p->parent)) {
                if (p->parent == added.parent) {
                    return true;
                }
            }
            return false;
        };
        for (size_t i = 0; i < elements.size(); i++) {
            if (elements[i].name == added.parent || is_inside(elements[i])) {
                at = i + 1;
            }
        }
    }
    return *elements.insert(elements.begin() + at, added);
}

e_font ui::window_params::inherited_font(const element_params& element) const {
    for (const element_params* e = &element; !e->parent.empty();) {
        const auto it = std::find_if(elements.begin(), elements.end(),
          [&](const element_params& p) { return p.name == e->parent; });
        if (it == elements.end()) {
            break;
        }
        if (it->default_font != FONT_INVALID) {
            return it->default_font;
        }
        e = &*it;
    }
    return default_font;
}

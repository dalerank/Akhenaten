#pragma once

#include "building/building_type.h"
#include "city/constants.h"
#include "city/object_info.h"
#include "figure/figure_type.h"
#include "game/resource.h"
#include "graphics/elements/ui.h"

#include <vector>

namespace ui {

    struct element_callbacks {
        xstring textfn;
        xstring checkedfn;
        xstring ondraw;
        xstring oninput;
        xstring onrender_item;
        xstring onclick_event;
        xstring onrclick_event;
        xstring onhover_event;
        xstring onunhover_event;
        xstring ondoubleclick_event;
        xstring oninput_event;
        xstring onaccept_event;
        xstring ondraw_event;
    };

    struct element_params {
        static constexpr int nocentering = -1001;

        xstring name;
        xstring parent;
        xstring type;
        int debug_tag = 0;
        vec2i pos;
        vec2i size;
        margini margin;
        bool enabled = true;
        bool fill_width = false;
        bool fill_height = false;
        e_font default_font = FONT_INVALID;

        int pack = 0;
        int id = 0;
        int offset = 0;
        xstring path;
        bool isometric = false;
        vec2i centering = {nocentering, nocentering};
        bool fit = false;
        bool upscale = false;
        bool coalesce = true;
        int fade_ms = 280;
        float scale = 1.f;
        int border = 0;
        color color_mask = 0;

        xstring text;
        xstring align;
        xstring tooltip;
        e_font font = FONT_INVALID;
        e_font font_link = FONT_NORMAL_YELLOW;
        e_font font_hover = FONT_INVALID;
        vec2i body;
        int wrap = 0;
        bool clip_area = false;
        color shadow = 0;
        rich_text_t::margin_t text_margin;
        bool multiline = false;
        bool rich = false;
        bool scroll = true;

        int max_length = 0;
        int allow_punctuation = 1;
        e_resource resource = RESOURCE_NONE;
        xstring prop;

        xstring mode;
        bool hbody = true;
        bool split = false;
        bool composite = false;
        bool dimmed = false;
        xstring icon_texture;
        int offset_focused = 1;
        int offset_pressed = 2;
        int offset_disabled = 3;
        int param1 = 0;
        int param2 = 0;
        bool tiny = false;
        bool down = false;
        bool allow_repeat = true;
        bool checked = false;
        xstring checked_text = "x";
        xstring unchecked_text;

        scrollable_list_ui_params list;
        element_callbacks callbacks;

        void read(archive arch);
    };

    struct window_params {
        vec2i pos;
        e_font default_font = FONT_NORMAL_BLACK_ON_LIGHT;
        xstring help_id;
        bool allow_rmb_goback = false;
        bool draw_underlying = false;
        bool defer_relayout = false;
        bool sim_time_runs = false;
        bool stack_root = false;
        xstring stack_group;
        e_advisor advisor = ADVISOR_NONE;
        e_advisor first_advisor = ADVISOR_NONE;
        e_advisor second_advisor = ADVISOR_NONE;
        e_advisor third_advisor = ADVISOR_NONE;
        svector<e_building_type, 20> related_buildings;
        svector<e_figure_type, 16> related_figures;
        svector<terrain_info_type, 8> related_terrain;
        svector<xstring, 8> open_sounds;
        xstring check_fn;
        xstring default_parent;

        std::vector<element_params> elements;

        void read(archive arch);
        void read_elements(archive arch, pcstr section, const xstring& parent);
        element_params& add(const element_params& added);
        void remove_children(const xstring& parent);
        element_params* find(const xstring& name);
        e_font inherited_font(const element_params& element) const;
    };

} // namespace ui

ANK_CONFIG_REFLECT(ui::margini, left, top, right, bottom, centerx, centery)

ANK_CONFIG_REFLECT(ui::element_callbacks, textfn, checkedfn, ondraw, oninput, onrender_item, onclick_event,
  onrclick_event, onhover_event, onunhover_event, ondoubleclick_event, oninput_event, onaccept_event, ondraw_event)

ANK_CONFIG_REFLECT(scrollable_list_ui_params, file_ext, files_dir, buttons_size_x, buttons_size_y, buttons_margin_x,
  buttons_margin_y, text_padding_x, text_padding_y, text_max_width, scrollbar_margin_x, scrollbar_margin_top,
  scrollbar_margin_bottom, scrollbar_dot_padding, use_file_finder, text_centered, thin_scrollbar, draw_scrollbar_always,
  draw_paneling, view_items, font_asleep, font_focus, font_selected)

ANK_CONFIG_REFLECT(ui::element_params, parent, type, debug_tag, pos, size, margin, enabled, fill_width, fill_height,
  default_font, pack, id, offset, path, isometric, centering, fit, upscale, coalesce, fade_ms, scale, border,
  color_mask, text, align, tooltip, font, font_link, font_hover, body, wrap, clip_area, shadow, text_margin, multiline,
  rich, scroll, max_length, allow_punctuation, resource, prop, mode, hbody, split, composite, dimmed, icon_texture,
  offset_focused, offset_pressed, offset_disabled, param1, param2, tiny, down, allow_repeat, checked, checked_text,
  unchecked_text, list, callbacks)

ANK_CONFIG_REFLECT(ui::window_params, pos, default_font, help_id, allow_rmb_goback, draw_underlying, defer_relayout,
  sim_time_runs, stack_root, stack_group, advisor, first_advisor, second_advisor, third_advisor, related_buildings,
  related_figures, related_terrain, open_sounds, check_fn)

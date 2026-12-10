#include "scrollbar.h"

#include "core/calc.h"
#include "graphics/elements/ui.h"
#include "graphics/image.h"
#include "graphics/image_groups.h"

#define SCROLL_BUTTON_HEIGHT 26
#define SCROLL_BUTTON_WIDTH 39
#define SCROLL_DOT_SIZE 25
#define TOTAL_BUTTON_HEIGHT (2 * SCROLL_BUTTON_HEIGHT + SCROLL_DOT_SIZE)

struct scroll_button_images {
    image_desc up;
    image_desc down;
};

static const scroll_button_images& scroll_images(const scrollbar_t* scrollbar) {
    static const scroll_button_images normal{{GROUP_OK_CANCEL_SCROLL_BUTTONS, 8}, {GROUP_OK_CANCEL_SCROLL_BUTTONS, 12}};
    static const scroll_button_images thin{{GROUP_SYSTEM_GRAPHICS, 15}, {GROUP_SYSTEM_GRAPHICS, 17}};
    return scrollbar->thin ? thin : normal;
}

static void draw_scroll_button(const image_desc& image, vec2i pos) {
    const mouse& m = mouse::get();
    const bool hovered
      = pos.x <= m.x && m.x < pos.x + SCROLL_BUTTON_WIDTH && pos.y <= m.y && m.y < pos.y + SCROLL_BUTTON_HEIGHT;
    const int state = hovered ? (m.left.is_down ? 2 : 1) : 0;
    ui::image_abs(image_id_from_group(image.pack, image.id) + state, pos);
}

vec2i scrollbar_button_size() {
    return {SCROLL_BUTTON_WIDTH, SCROLL_BUTTON_HEIGHT};
}

vec2i scrollbar_down_button_pos(const scrollbar_t* scrollbar) {
    return scrollbar->pos + vec2i{0, scrollbar->height - SCROLL_BUTTON_HEIGHT};
}

void scrollbar_t::init(int position, int max_position) {
    if (max_position < 0)
        max_position = 0;

    scroll_position = calc_bound(position, 0, max_position);
    max_scroll_position = max_position;
    is_dragging_scroll = 0;
}

void scrollbar_reset(scrollbar_t* scrollbar, int scroll_position) {
    scrollbar->scroll_position = scroll_position;
    scrollbar->is_dragging_scroll = 0;
}

void scrollbar_update_max(scrollbar_t* scrollbar, int max_scroll_position) {
    if (max_scroll_position < 0)
        max_scroll_position = 0;

    scrollbar->max_scroll_position = max_scroll_position;
    if (scrollbar->scroll_position > max_scroll_position)
        scrollbar->scroll_position = max_scroll_position;
}

void scrollbar_draw(vec2i offset, scrollbar_t* scrollbar) {
    scrollbar->offset = offset;
    if (scrollbar->max_scroll_position > 0 || scrollbar->always_visible) {
        const vec2i base = offset + scrollbar->pos;
        draw_scroll_button(scroll_images(scrollbar).up, base);
        draw_scroll_button(scroll_images(scrollbar).down, offset + scrollbar_down_button_pos(scrollbar));

        int pct;
        if (scrollbar->scroll_position <= 0) { pct = 0; }
        else if (scrollbar->scroll_position >= scrollbar->max_scroll_position) { pct = 100; }
        else { pct = calc_percentage(scrollbar->scroll_position, scrollbar->max_scroll_position); }

        int drag_offset = calc_adjust_with_percentage(scrollbar->height - TOTAL_BUTTON_HEIGHT - 2 * scrollbar->dot_padding, pct);
        if (scrollbar->is_dragging_scroll) {
            drag_offset = scrollbar->scroll_position_drag;
        }

        ui::image_abs(image_id_from_group(GROUP_PANEL_BUTTON) + 39, base + vec2i{ (SCROLL_BUTTON_WIDTH - SCROLL_DOT_SIZE) / 2, drag_offset + SCROLL_BUTTON_HEIGHT + scrollbar->dot_padding });
    }
}

bool scrollbar_drag_dot(scrollbar_t* scrollbar, const mouse* m) {
    if (scrollbar->max_scroll_position <= 0 || !m->left.is_down) {
        return false;
    }

    const vec2i base = scrollbar->pos + scrollbar->offset;
    int track_height = scrollbar->height - TOTAL_BUTTON_HEIGHT - 2 * scrollbar->dot_padding;
    if (m->x < base.x || m->x >= base.x + SCROLL_BUTTON_WIDTH) {
        return false;
    }

    if (m->y < base.y + SCROLL_BUTTON_HEIGHT + scrollbar->dot_padding
        || m->y > base.y + scrollbar->height - SCROLL_BUTTON_HEIGHT - scrollbar->dot_padding) {
        return false;
    }

    int dot_offset = m->y - base.y - SCROLL_DOT_SIZE / 2 - SCROLL_BUTTON_HEIGHT;
    dot_offset = std::clamp(dot_offset, 0, track_height);

    int pct_scrolled = calc_percentage(dot_offset, track_height);
    scrollbar->scroll_position = calc_adjust_with_percentage(scrollbar->max_scroll_position, pct_scrolled);
    scrollbar->is_dragging_scroll = 1;
    scrollbar->scroll_position_drag = dot_offset;
    if (scrollbar->scroll_position_drag < 0) {
        scrollbar->scroll_position_drag = 0;
    }

    if (scrollbar->on_scroll_callback) {
        scrollbar->on_scroll_callback();
    }

    return true;
}

void scrollbar_scroll(scrollbar_t* scrollbar, int lines) {
    scrollbar->scroll_position = std::clamp(scrollbar->scroll_position + lines, 0, scrollbar->max_scroll_position);
    scrollbar->is_dragging_scroll = 0;

    if (scrollbar->on_scroll_callback) {
        scrollbar->on_scroll_callback();
    }

    if (scrollbar->_onscroll) {
        scrollbar->_onscroll();
    }
}

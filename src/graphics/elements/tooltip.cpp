#include "tooltip.h"

#include "city/city.h"
#include "city/ratings.h"
#include "core/bstring.h"
#include "graphics/font.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/ui.h"
#include "graphics/screen.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "window/window_advisors.h"
#include "grid/grid.h"
#include "game/game_config.h"
#include "io/gamefiles/lang.h"
#include "scenario/scenario.h"

#include "graphics/view/view.h"
#include "input/input.h"
#include "city/constants.h"

#include <cstring>

static const time_millis TOOLTIP_DELAY_MILLIS = 150;

static time_millis last_update = 0;

void tooltip_context::reset_timer(void) {
    last_update = time_get_millis();
}

void tooltip_context::reset() {
    _drawtooltip = nullptr;
    text = "";
}

void tooltip_context::draw_box(int x, int y, int width, int height) {
    ui::draw_rect(vec2i{x, y}, vec2i{width, height}, COLOR_TOOLTIP_BORDER);
    ui::fill_rect(vec2i{x + 1, y + 1}, vec2i{width - 2, height - 2}, COLOR_TOOLTIP_FILL);
}

void tooltip_context::draw_tooltip_impl() {
    if (text.empty()) {
        return;
    }

    bstring1024 ptext = text.c_str();
    const bool need_localize = ptext.find('$') >= 0;
    if (need_localize) {
        ui_scope_property holder;
        ui::format(ptext, &holder, text.c_str());
    }

    // Autoconfig tooltips may carry a raw `#key` localization tag.
    if (ptext[0] == '#') {
        ptext = localization().text_from_key(ptext.c_str());
    }

    int width = 200;
    int lines = text_measure_multiline(ptext, width - 5, FONT_SMALL_SHADED);
    if (lines > 2) {
        width = 300;
        lines = text_measure_multiline(ptext, width - 5, FONT_SMALL_SHADED);
    }

    int height = 16 * lines + 10;
    int x, y;
    if (mpos.x < screen_state().dialog_offset.x + width + 100) {
        x = mpos.x + 20;
    } else {
        x = mpos.x - width - 20;
    }

    //switch (window_get_id()) {
    //case "window_trade_prices": // FIXED used to cause ghosting
    //    y = mpos.y - 42;
    //    break;
    //case WINDOW_DONATE_TO_CITY:
    //    y = mpos.y - 52;
    //    break;
    //case WINDOW_LABOR_PRIORITY:
    //    x = mpos.x - width / 2 - 10;
    //    if (mpos.y < screen_dialog_offset_y() + 200)
    //        y = mpos.y + 40;
    //    else
    //        y = mpos.y - 72;
    //    break;
    //default:
    {
        if (mpos.y < screen_state().dialog_offset.y + 200)
            y = mpos.y + 40;
        else
            y = mpos.y - 62;
    }

    //save_window_under_tooltip_to_buffer(x, y, width, height);
    draw_box(x, y, width, height);
    ui::text_multiline(ptext.c_str(), { x + 5, y + 7 }, width - 5, FONT_SMALL_SHADED, COLOR_TOOLTIP_TEXT);
}

void tooltip_context::draw_overlay_tooltip() {
    bstring1024 overlay_string;
    if (has_numeric_prefix) {
        overlay_string.printf("%d%s", numeric_prefix, text.c_str());
        text = overlay_string;
    } else if (num_extra_values > 0) {
        text = overlay_string;
        size_t offset = text.size();
        overlay_string[offset++] = ':';
        overlay_string[offset++] = '\n';
        for (int i = 0; i < num_extra_values; i++) {
            if (i) {
                overlay_string[offset++] = ',';
                overlay_string[offset++] = ' ';
            }
            pcstr extra_value = (pcstr)localization().get_string(extra_value_text_groups[i], extra_value_text_ids[i]);
            overlay_string.append(extra_value);
        }
        text = overlay_string;
    }

    int width = 200;
    int lines = text_measure_multiline(text.c_str(), width - 5, FONT_SMALL_SHADED);
    if (lines > 2) {
        width = 300;
        lines = text_measure_multiline(text.c_str(), width - 5, FONT_SMALL_SHADED);
    }
    int height = 16 * lines + 10;

    int x, y;
    if (mpos.x < width + 20)
        x = mpos.x + 20;
    else {
        x = mpos.x - width - 20;
    }
    if (mpos.y < 200)
        y = mpos.y + 50;
    else if (mpos.y + height - 72 > screen_height())
        y = screen_height() - height;
    else {
        y = mpos.y - 72;
    }

    draw_box(x, y, width, height);
    ui::text_multiline(text.c_str(), { x + 5, y + 7 }, width - 5, FONT_SMALL_SHADED, COLOR_TOOLTIP_TEXT);
}

void tooltip_context::draw_tile_tooltip() {
    screen_tile screen = camera().pixel_to_screentile({mpos.x, mpos.y});
    if (screen.x != -1 && screen.y != -1) {
        tile2i tile = camera().screen_to_tile(screen);
        camera().set_selected_view_tile(screen);

        int x, y;
        int width = 60;
        int height = 40;
        if (mpos.x < width + 20)
            x = mpos.x + 20;
        else {
            x = mpos.x - width - 20;
        }
        if (mpos.y < 40)
            y = mpos.y + 10;
        else if (mpos.y + height - 32 > screen_height())
            y = screen_height() - height;
        else
            y = mpos.y - 32;

        draw_box(x, y, width, height);
        bstring64 sx, sy;
        sx.printf("x: %d", tile.x());
        sy.printf("y: %d", tile.y());
        ui::text_multiline(sx, {x + 2, y + 5}, width, FONT_SMALL_SHADED, COLOR_TOOLTIP_TEXT);
        ui::text_multiline(sy, {x + 2, y + 19}, width, FONT_SMALL_SHADED, COLOR_TOOLTIP_TEXT);
    }
}

void tooltip_context::draw_tooltip() {
    if (_drawtooltip) {
        _drawtooltip();
    } else {
        draw_tooltip_impl();
    }
}

bool tooltip_context::should_draw_tooltip() {
    pcstr t = text.c_str();
    if (!t || !*t || !strcmp(t, "{0.0}") || !strcmp(t, "#0.0")) {
        reset_timer();
        return false;
    }

    if (!high_priority && game_features::gameopt_tooltips_mode.to_int() != e_tooltip_mode_full) {
        reset_timer();
        return false;
    }

    if (time_get_millis() - last_update < TOOLTIP_DELAY_MILLIS) {
        return false;
    }

    return true;
}

void tooltip_handle(xfunction<void(tooltip_context*)> func) {
    static tooltip_context context;
    if (input::is_touch() && !input::down(input::mouse_button::left)) {
        context.reset_timer();
        return;
    }

    context.mpos = input::mouse_pos();
    context.text = "";
    context.high_priority = 0;
    context._drawtooltip = nullptr;
    if (game_features::gameopt_tooltips_mode.to_int() && func) {
        func(&context);
    }

    if (!context.text) {
        context.text = ui::get_tooltip().text;
    }

    if (context.should_draw_tooltip()) {
        context.draw_tooltip();
        context.reset();
    }
}

void tooltip_context::set(int t, textid tx) {
    text = tx.valid() ? localization().get_string(tx) : "";
}

void tooltip_context::set(int t, pcstr tx) {
    text = tx;
}

void tooltip_context::set(int t, const xstring &tx) {
    text = tx;
}

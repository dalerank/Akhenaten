#include "tooltip.h"

#include "core/bstring.h"
#include "graphics/font.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/ui.h"
#include "graphics/screen.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "game/game_config.h"
#include "io/gamefiles/lang.h"

#include "input/input.h"

#include <cstring>

static const time_millis TOOLTIP_DELAY_MILLIS = 150;

static time_millis last_update = 0;

void tooltip_context::reset_timer(void) {
    last_update = time_get_millis();
}

void tooltip_context::reset() {
    text = "";
}

void tooltip_context::draw_box(int x, int y, int width, int height) {
    ui::draw_rect(vec2i{x, y}, vec2i{width, height}, COLOR_TOOLTIP_BORDER);
    ui::fill_rect(vec2i{x + 1, y + 1}, vec2i{width - 2, height - 2}, COLOR_TOOLTIP_FILL);
}

void tooltip_context::draw_tooltip() {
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
    if (mpos.y < screen_state().dialog_offset.y + 200) {
        y = mpos.y + 40;
    } else {
        y = mpos.y - 62;
    }

    draw_box(x, y, width, height);
    ui::text_multiline(ptext.c_str(), { x + 5, y + 7 }, width - 5, FONT_SMALL_SHADED, COLOR_TOOLTIP_TEXT);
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

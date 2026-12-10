#include "arrow_button.h"

#include "graphics/elements/ui.h"
#include "graphics/elements/ui_imgui.h"

#include <algorithm>
#include <cassert>
// Bitmask: 1 = do fire this repeat step (keyboard-style acceleration on hold).
static const int REPEATS[] = {0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1,
                              0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0};

static constexpr time_millis kRepeatStepMs = 30;
static constexpr time_millis kScrollRepeatInitialMs = 300;
static constexpr time_millis kScrollRepeatMs = 50;

// ---------------------------------------------------------------------------
// config / image bundle

struct arrow_button_images_t {
    image_desc arrow_button_tiny_down;
    image_desc arrow_button_tiny_up;
    image_desc arrow_button_down;
    image_desc arrow_button_up;
};

arrow_button_images_t g_arrow_button_images;

ANK_CONFIG_STRUCT(arrow_button_images_t,
                  arrow_button_tiny_down,
                  arrow_button_tiny_up,
                  arrow_button_down,
                  arrow_button_up)

void ANK_REGISTER_CONFIG_ITERATOR(config_load_arrowbutton_options) {
    g_config_arch.r("uioptions", g_arrow_button_images);
    assert(g_arrow_button_images.arrow_button_tiny_down.valid() && "Incorrect image desc loaded");
}

bool arrow_button_fires(const arrow_button& button, const ui::imgui_button_state& state) {
    if (state.left_pressed) {
        return true;
    }
    if (!button.allow_repeat || !state.held || !state.hovered) {
        return false;
    }
    if (button.scroll_repeat) {
        auto steps = [](float ms) {
            return ms < kScrollRepeatInitialMs ? 0 : 1 + (int)((ms - kScrollRepeatInitialMs) / kScrollRepeatMs);
        };
        return steps(state.down_ms) > steps(state.down_prev_ms);
    }
    const int from = std::max(0, (int)(state.down_prev_ms / kRepeatStepMs)) + 1;
    const int to = (int)(state.down_ms / kRepeatStepMs);
    for (int step = from; step <= to; ++step) {
        if (step >= 48 || REPEATS[step]) {
            return true;
        }
    }
    return false;
}

// ---------------------------------------------------------------------------
// public API

void arrow_buttons_draw(arrow_button* buttons, int num_buttons, bool tiny, vec2i base_offset) {
    for (int i = 0; i < num_buttons; i++) {
        int image_id = buttons[i].image_id;
        if (image_id < 0) {
            const bool isdown = (buttons[i].state & 0x10);
            if (tiny) {
                image_id = (isdown ? g_arrow_button_images.arrow_button_tiny_down : g_arrow_button_images.arrow_button_tiny_up).tid();
                image_id += (buttons[i].state & 0xf);
            } else {
                image_id = (isdown ? g_arrow_button_images.arrow_button_down : g_arrow_button_images.arrow_button_up).tid();
                const bool depress_look = (buttons[i].state & 0xf) == 2;
                image_id += depress_look ? -1 : 0;
            }
        } else {
            image_id += (buttons[i].state & 0xf);
        }

        ui::image_abs(image_id, base_offset + vec2i{ buttons[i].x, buttons[i].y });
    }
}

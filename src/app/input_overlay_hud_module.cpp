#include "app/app.h"

#include "core/svector.h"
#include "game/game_config.h"
#include "graphics/color.h"
#include "graphics/elements/ui.h"
#include "graphics/screen.h"
#include "graphics/text.h"
#include "input/keyboard.h"
#include "input/keys.h"
#include "input/input.h"
#include "platform/platform.h"

#include <SDL.h>

struct input_overlay_hud_module_t {
    void draw(hud_end_context_t* ctx);
};

static void collect_input_labels(svector<bstring32, 32>& labels) {
    using input::mouse_button;
    if (input::down(mouse_button::left)) {
        labels.push_back("LMB");
    }
    if (input::down(mouse_button::middle)) {
        labels.push_back("MMB");
    }
    if (input::down(mouse_button::right)) {
        labels.push_back("RMB");
    }

    const SDL_Keymod mod = SDL_GetModState();
    if (mod & KMOD_SHIFT) {
        labels.push_back(key_modifier_display_name(KEY_MOD_SHIFT));
    }
    if (mod & KMOD_CTRL) {
        labels.push_back(key_modifier_display_name(KEY_MOD_CTRL));
    }
    if (mod & KMOD_ALT) {
        labels.push_back(key_modifier_display_name(KEY_MOD_ALT));
    }
    if (mod & KMOD_GUI) {
        labels.push_back(key_modifier_display_name(KEY_MOD_GUI));
    }

    const Uint8* state = SDL_GetKeyboardState(nullptr);
    for (int key = KEY_A; key < KEY_MAX_ITEMS; key++) {
        const uint32_t scancode = platform.scancode_from_key(key);
        if (scancode == SDL_SCANCODE_UNKNOWN || !state[scancode]) {
            continue;
        }
        labels.push_back(platform.key_name(key));
    }
}

void input_overlay_hud_module_t::draw(hud_end_context_t* ctx) {
    (void)ctx;

    if (!game_features::gameui_show_input_near_cursor.to_bool()) {
        return;
    }

    if (!input::mouse_inside()) {
        return;
    }

    svector<bstring32, 32> labels;
    collect_input_labels(labels);
    if (labels.empty()) {
        return;
    }

    constexpr int line_height = 12;
    constexpr int offset_x = 16;
    constexpr int offset_y = 20;

    const vec2i m = input::mouse_pos();
    int x = m.x + offset_x;
    int y = m.y + offset_y;
    const int total_height = (int)labels.size() * line_height;

    if (y + total_height > screen_height()) {
        y = screen_height() - total_height;
    }
    if (y < 0) {
        y = 0;
    }
    if (x + 80 > screen_width()) {
        x = screen_width() - 80;
    }
    if (x < 0) {
        x = 0;
    }

    for (const bstring32& label : labels) {
        ui::text_abs(label.c_str(), {x, y}, FONT_SMALL_OUTLINED, COLOR_WHITE);
        y += line_height;
    }
}

void ANK_REGISTER_APPLICATION_MODULE(register_input_overlay_hud_module) {
    static input_overlay_hud_module_t module;
    g_app.register_hud_end_handler([&](void* ctx) { module.draw((hud_end_context_t*)ctx); });
}

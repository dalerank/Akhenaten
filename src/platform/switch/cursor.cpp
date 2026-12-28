#include "platform/cursor.h"

#include "app/app.h"
#include "core/color.h"
#include "input/cursor_look.h"
#include "platform/arguments.h"
#include "switch.h"

#include "SDL.h"

#define CURSOR_SIZE 32

extern struct {
    SDL_Window* window;
    SDL_Renderer* renderer;
    SDL_Texture* texture;
} SDL;

namespace {
switch_cursor cursors[CURSOR_MAX];

SDL_Texture* init_cursor(const cursor* c) {
    SDL_Texture* tex
      = SDL_CreateTexture(SDL.renderer, SDL_PIXELFORMAT_ARGB8888, SDL_TEXTUREACCESS_STATIC, CURSOR_SIZE, CURSOR_SIZE);

    uint32_t pixels[CURSOR_SIZE * CURSOR_SIZE] = {0};

    for (int y = 0; y < c->height; y++) {
        for (int x = 0; x < c->width; x++) {
            pixels[y * CURSOR_SIZE + x] = input_cursor_color(c->data[y * c->width + x]);
        }
    }

    SDL_UpdateTexture(tex, NULL, pixels, CURSOR_SIZE * 4);
    SDL_SetTextureBlendMode(tex, SDL_BLENDMODE_BLEND);

    return tex;
}
} // namespace

switch_cursor* current_cursor;

cursor_scale platform_cursor_t::scale_for(int /*scale_percentage*/) {
    return CURSOR_SCALE_1;
}

void platform_cursor_t::init(int percentage) {
    scale_percentage = percentage;
}

void platform_cursor_t::build() {
    built_generation = input_cursor_generation();
    for (int i = 0; i < CURSOR_MAX; i++) {
        if (cursors[i].texture) {
            SDL_DestroyTexture(cursors[i].texture);
        }
        const cursor* c = input_cursor_data((cursor_shape)i, CURSOR_SCALE_1);
        cursors[i].texture = init_cursor(c);
        cursors[i].hotspot_x = c->hotspot_x;
        cursors[i].hotspot_y = c->hotspot_y;
    }
}

void platform_cursor_t::set(int cursor_id) {
    current_id = cursor_id;
    if (input_cursor_generation() == 0) {
        return;
    }
    if (built_generation != input_cursor_generation()) {
        build();
    }
    current_cursor = &cursors[cursor_id];
}

void mouse_set_cursor(int cursor_id) {
    xvalue<platform_cursor_t>::ref().set(cursor_id);
}

void mouse_set_cursor_look(e_cursor_look /*look*/, const cursor_look_t& /*row*/, int /*frame*/) {
}

void ANK_REGISTER_APPLICATION_MODULE(register_platform_cursor_module) {
    xvalue<platform_cursor_t>::ref().init(g_args.get_cursor_scale_percentage());
}

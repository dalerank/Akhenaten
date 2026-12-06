#include "platform/cursor.h"

#include "app/app.h"
#include "input/mouse.h"
#include "platform/arguments.h"

#include "SDL.h"

void* platform_cursor_t::generate_cursor_surface(const char* data, int width, int height) {
    SDL_Surface* cursor_surface
      = SDL_CreateRGBSurface(0, width, height, 32, 0x00ff0000, 0x0000ff00, 0x000000ff, 0xff000000);
    color* pixels = (color*)cursor_surface->pixels;
    for (int i = 0; i < width * height; ++i) {
        pixels[i] = input_cursor_color(data[i]);
    }
    return cursor_surface;
}

cursor_scale platform_cursor_t::scale_for(int scale_percentage) {
    if (scale_percentage <= 100)
        return CURSOR_SCALE_1;
    else if (scale_percentage <= 150)
        return CURSOR_SCALE_1_5;
    else {
        return CURSOR_SCALE_2;
    }
}

void platform_cursor_t::init(int percentage) {
    scale_percentage = percentage;
}

void platform_cursor_t::build() {
    built_generation = input_cursor_generation();
    const cursor_scale cur_scale = scale_for(scale_percentage);
    for (int i = 0; i < CURSOR_MAX; i++) {
        SDL_FreeCursor(static_cast<SDL_Cursor*>(cursors[i]));
        SDL_FreeSurface(static_cast<SDL_Surface*>(surfaces[i]));
        const cursor* c = input_cursor_data((cursor_shape)i, cur_scale);
        surfaces[i] = generate_cursor_surface(c->data, c->width, c->height);
        cursors[i] = SDL_CreateColorCursor(static_cast<SDL_Surface*>(surfaces[i]), c->hotspot_x, c->hotspot_y);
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
    SDL_SetCursor(static_cast<SDL_Cursor*>(cursors[cursor_id]));
}

void mouse_set_cursor(int cursor_id) {
    xvalue<platform_cursor_t>::ref().set(cursor_id);
}

void ANK_REGISTER_APPLICATION_MODULE(register_platform_cursor_module) {
    xvalue<platform_cursor_t>::ref().init(g_args.get_cursor_scale_percentage());
}

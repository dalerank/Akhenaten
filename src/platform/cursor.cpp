#include "input/cursor_look.h"

#include "core/bstring.h"
#include "core/log.h"
#include "core/xvalue.h"
#include "game/game_config.h"
#include "platform/arguments.h"
#include "platform/platform.h"
#include "platform/screen.h"
#include "resource/icons.h"

#include "SDL.h"

#include <array>

#ifdef GAME_PLATFORM_WIN
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#endif

struct platform_cursor_looks_t {
    struct picture_t {
        SDL_Cursor* cursor = nullptr;
        bool built = false;
    };

    void show(e_cursor_look look, const cursor_look_t& row, int frame);

private:
    int cell = cursor_look_t::GRID;
    int generation = 0;
    SDL_Surface* sheet = nullptr;
    std::array<std::array<picture_t, cursor_look_t::MAX_FRAMES + 1>, CURSOR_LOOK_MAX> pictures;

    static bool is_remote_session();
    static int screen_percentage();
    static int wanted_percentage();
    void set_scale(int percentage);
    void forget_pictures();
    void load_sheet();
    SDL_Cursor* build(const cursor_look_t& row, int frame);
};

bool platform_cursor_looks_t::is_remote_session() {
#ifdef GAME_PLATFORM_WIN
    return GetSystemMetrics(SM_REMOTESESSION) != 0;
#else
    return false;
#endif
}

int platform_cursor_looks_t::screen_percentage() {
#ifdef GAME_PLATFORM_WIN
    const int display = SDL_GetWindowDisplayIndex((SDL_Window*)platform_screen().sdl_window());
    float dpi = 0.f;
    if (display >= 0 && SDL_GetDisplayDPI(display, nullptr, &dpi, nullptr) == 0) {
        return dpi <= 120.f ? 100 : dpi <= 168.f ? 150 : 200;
    }
#endif
    return 100;
}

int platform_cursor_looks_t::wanted_percentage() {
    if (g_args.has_arg("cursor_scale_percentage")) {
        return g_args.get_cursor_scale_percentage();
    }
    const int chosen = game_features::gameopt_cursor_scale.to_int();
    return chosen > 0 ? chosen : screen_percentage();
}

void platform_cursor_looks_t::set_scale(int percentage) {
    const int wanted = cursor_look_t::GRID * (percentage <= 100 ? 100 : percentage <= 150 ? 150 : 200) / 100;
    if (cell == wanted) {
        return;
    }
    cell = wanted;
    SDL_FreeSurface(sheet);
    sheet = nullptr;
    forget_pictures();
}

void platform_cursor_looks_t::forget_pictures() {
    for (auto& frames : pictures) {
        for (picture_t& picture : frames) {
            SDL_FreeCursor(picture.cursor);
            picture = {};
        }
    }
}

void platform_cursor_looks_t::load_sheet() {
    bstring64 name;
    name.printf("cursors/cursors_%d.png", cell);
    vec2i size;
    sheet = load_icon_surface(name.c_str(), size);
    if (!sheet) {
        logs::error("cursors: no sheet %s", name.c_str());
    }
}

SDL_Cursor* platform_cursor_looks_t::build(const cursor_look_t& row, int frame) {
    if (!sheet) {
        load_sheet();
    }
    SDL_Surface* image = SDL_CreateRGBSurfaceWithFormat(0, cell, cell, 32, SDL_PIXELFORMAT_ARGB8888);
    if (!sheet || !image) {
        SDL_FreeSurface(image);
        return nullptr;
    }
    const SDL_Rect from{frame * cell, row.row * cell, cell, cell};
    SDL_BlitSurface(sheet, &from, image, nullptr);
    const int unit = 2 * cursor_look_t::GRID;
    SDL_Cursor* cursor
      = SDL_CreateColorCursor(image, (2 * row.hotspot.x + 1) * cell / unit, (2 * row.hotspot.y + 1) * cell / unit);
    SDL_FreeSurface(image);
    return cursor;
}

void platform_cursor_looks_t::show(e_cursor_look look, const cursor_look_t& row, int frame) {
    if (is_remote_session()) {
        frame = 0;
    }
    set_scale(wanted_percentage());
    if (generation != cursor_looks().generation()) {
        generation = cursor_looks().generation();
        forget_pictures();
    }
    picture_t& picture = pictures[look][frame];
    if (!picture.built) {
        picture = {build(row, frame), true};
    }
    if (picture.cursor) {
        SDL_SetCursor(picture.cursor);
    }
}

void mouse_set_cursor_look(e_cursor_look look, const cursor_look_t& row, int frame) {
    xvalue<platform_cursor_looks_t>::ref().show(look, row, frame);
}

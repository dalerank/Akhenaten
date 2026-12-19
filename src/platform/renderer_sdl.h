#pragma once

#include "core/texture_handle.h"

struct SDL_Renderer;
struct SDL_Texture;

SDL_Renderer* platform_sdl_renderer();

inline SDL_Texture* sdl_texture(texture_handle texture) {
    return reinterpret_cast<SDL_Texture*>(texture);
}

inline texture_handle gpu_handle(SDL_Texture* texture) {
    return reinterpret_cast<texture_handle>(texture);
}

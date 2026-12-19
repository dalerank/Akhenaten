#pragma once

#include "core/vec2i.h"
#include "core/xstring.h"

#include "graphics/texture_handle.h"
struct SDL_Surface;

texture_handle load_icon_texture(const char* name, vec2i& size);
SDL_Surface* load_icon_surface(const char* name, vec2i& size);
texture_handle icon_texture_by_name(const xstring& name);
void icon_textures_forget();

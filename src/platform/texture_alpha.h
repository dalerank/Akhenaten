#pragma once

#include "core/texture_handle.h"

// Pak, font and generated textures hold alpha that the painter treats as premultiplied.
// Textures decoded straight from PNG keep straight alpha and must blend as SDL_BLENDMODE_BLEND.
namespace texture_alpha {
    void mark_straight(texture_handle texture);
    bool is_straight(texture_handle texture);
} // namespace texture_alpha

#include "platform/texture_alpha.h"
#include "platform/renderer_sdl.h"

#include <SDL.h>

namespace texture_alpha {
    static void* straight_tag() {
        static char tag;
        return &tag;
    }

    void mark_straight(texture_handle texture) {
        if (texture) {
            SDL_SetTextureUserData(sdl_texture(texture), straight_tag());
        }
    }

    bool is_straight(texture_handle texture) {
        return texture && SDL_GetTextureUserData(sdl_texture(texture)) == straight_tag();
    }
} // namespace texture_alpha

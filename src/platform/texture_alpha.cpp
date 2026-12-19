#include "platform/texture_alpha.h"

#include <SDL.h>

namespace texture_alpha {
    static void* straight_tag() {
        static char tag;
        return &tag;
    }

    void mark_straight(texture_handle texture) {
        if (texture) {
            SDL_SetTextureUserData(texture, straight_tag());
        }
    }

    bool is_straight(texture_handle texture) {
        return texture && SDL_GetTextureUserData(texture) == straight_tag();
    }
} // namespace texture_alpha

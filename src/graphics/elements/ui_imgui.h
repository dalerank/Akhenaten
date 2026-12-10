#pragma once

#include "core/vec2i.h"

#include <cstdint>

namespace ui {

    void imgui_frame_begin();
    void imgui_frame_end();
    void imgui_begin_pass();
    void imgui_end_pass();
    void imgui_shutdown();
    uint32_t imgui_item_add(int kind, vec2i pos, vec2i size);
    void imgui_item_hovered(uint32_t id);

} // namespace ui

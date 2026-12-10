#pragma once

#include "core/vec2i.h"

#include <cstddef>
#include <cstdint>

namespace ui {

    void imgui_frame_begin();
    void imgui_frame_end();
    bool imgui_record_begin();
    void imgui_record_end();
    void imgui_end_pass();
    void imgui_discard_pass();
    size_t imgui_command_mark();
    void imgui_move_commands_below(size_t from, size_t below);
    void imgui_shutdown();
    uint32_t imgui_item_add(int kind, vec2i pos, vec2i size);
    void imgui_item_hovered(uint32_t id);

} // namespace ui

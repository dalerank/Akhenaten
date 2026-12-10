#pragma once

#include "core/string.h"
#include "core/vec2i.h"

#include <cstdint>

#include <functional>

namespace ui {

    enum e_ui_backend {
        UI_BACKEND_LEGACY,
        UI_BACKEND_IMGUI,
        UI_BACKEND_COMPARE,
    };

    void set_backend(e_ui_backend backend);
    e_ui_backend backend();
    bool parse_backend(pcstr name, e_ui_backend& out);

    void imgui_frame_begin();
    void imgui_frame_end();
    void imgui_begin_pass();
    void imgui_end_pass();
    void imgui_shutdown();
    uint32_t imgui_item_add(int kind, vec2i pos, vec2i size);
    void imgui_item_hovered(uint32_t id);
    void compare_backends(const std::function<void()>& run);

} // namespace ui

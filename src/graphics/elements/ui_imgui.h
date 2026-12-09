#pragma once

#include "core/string.h"

namespace ui {

    enum e_ui_backend {
        UI_BACKEND_LEGACY,
        UI_BACKEND_IMGUI,
    };

    void set_backend(e_ui_backend backend);
    e_ui_backend backend();
    bool parse_backend(pcstr name, e_ui_backend& out);

    void imgui_begin_pass();
    void imgui_end_pass();
    void imgui_shutdown();

} // namespace ui

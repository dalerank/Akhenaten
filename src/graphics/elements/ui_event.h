#pragma once

#include "core/core.h"
#include "core/profiler.h"
#include "graphics/elements/ui.h"
#include "core/script_struct.h"

namespace ui {
    template <typename T>
    inline void widget::event(const T& ev, const xstring& name) {
        OZZY_PROFILER_SECTION(_, name.c_str());

        bvariant_map::scoped payload;
        script_struct::write(*payload, ev);
        event(name, *payload);
    }
} // namespace ui

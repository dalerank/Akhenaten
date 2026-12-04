#include "core/frame_hooks.h"

frame_events_t& frame_events() {
    static frame_events_t instance;
    return instance;
}

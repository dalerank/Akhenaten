#pragma once

#include "core/core.h"
#include "core/system_time.h"

// Brings the game in step with its scripts at the end of a frame: reloaded das, changed texts, windows laid out anew.
struct script_refresh_t {
    void request_relayout();
    bool sync();
    void load_configs();
    void frame_end();

private:
    bool _relayout_pending = false;
    time_millis _relayout_requested_at = 0;

    bool relayout_ready() const;
};

script_refresh_t& script_refresh();

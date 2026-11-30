#pragma once

#include "io/io_buffer.h"

struct monuments_progress_chunk : grid_chunk<monuments_progress_chunk, e_grid_id::monuments_progress> {
    static constexpr const char* name = "monuments_progress";
};

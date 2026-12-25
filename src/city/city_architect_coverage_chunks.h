#pragma once

#include "io/io_buffer.h"

struct city_architect_coverage_chunk
  : optional_grid_chunk<city_architect_coverage_chunk, e_grid_id::architect_coverage> {
    static constexpr const char* name = "architect_coverage";
};

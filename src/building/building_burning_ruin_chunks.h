#pragma once

#include <cstddef>
#include <cstdint>

#include "core/svector.h"

class io_buffer;

struct burning_ruins_t {
    svector<uint16_t, 2500> ids;
};

struct building_list_burning_chunk {
    static constexpr const char* name = "building_list_burning";
    static void bind_data(io_buffer* iob);
};

struct building_burning_list_info_chunk {
    static constexpr const char* name = "building_burning_list_info";
    static void bind_data(io_buffer* iob);
};

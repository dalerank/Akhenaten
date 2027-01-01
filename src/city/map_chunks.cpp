#include "city/map_chunks.h"

#include "city/map.h"
#include "grid/tiles.h"
#include "io/io_buffer.h"

void city_map_chunk::bind_data(io_buffer* iob) {
    iob->bind(BIND_SIGNATURE_INT32, city_map().entry_point);
    iob->bind(BIND_SIGNATURE_INT32, city_map().exit_point);
    for (int i = 0; i < 10; i++) {
        iob->bind(BIND_SIGNATURE_INT32, &city_map().largest_road_networks[i].id);
        iob->bind(BIND_SIGNATURE_INT32, &city_map().largest_road_networks[i].size);
    }
    verify_no_crash(iob->get_offset() == city_map_chunk::size);
}

void city_map_flags_chunk::bind_data(io_buffer* iob) {
    iob->bind_tile(city_map().entry_flag);
    iob->bind_tile(city_map().exit_flag);
}

void city_map_flags_chunk::load_defaults() {
    map_tiles_find_entry_exit_flags();
}

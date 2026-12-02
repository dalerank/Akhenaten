#include "queue.h"

void routing_queue_t::clear_distances() {
    grids().get(e_grid_id::routing_distance).clear();
}

bool routing_queue_t::valid_offset(int grid_offset) const {
    return map_grid_is_valid_offset(grid_offset) && grids().get(e_grid_id::routing_distance).get(grid_offset) == 0
           && map_grid_inside_map_area(grid_offset, 1);
}

void routing_queue_t::enqueue(int offset, int distance) {
    grids().get(e_grid_id::routing_distance).set(offset, distance);
    items[tail++] = offset;
    if (tail >= max_items)
        tail = 0;
}

int routing_queue_t::get(int i) const {
    if (i < 0 || i >= max_items)
        return -1;
    return items[i];
}

void routing_queue_t::start(int source) {
    clear_distances();
    head = tail = 0;
    enqueue(source, 1);
}

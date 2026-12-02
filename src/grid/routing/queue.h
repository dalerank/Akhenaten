#pragma once

#include "grid/grid.h"
#include "routing_grids.h"

class routing_queue_t {
public:
    static constexpr int max_items = GRID_SIZE_TOTAL;
    static constexpr int guard = 50000;

    void clear_distances();
    bool valid_offset(int grid_offset) const;
    void enqueue(int offset, int distance);
    int get(int i) const;

    template <typename F>
    void route(int source, int dest, F&& callback) {
        start(source);
        while (head != tail) {
            int offset = items[head];
            if (offset == dest)
                break;
            int distance = 1 + grids().get(e_grid_id::routing_distance).get(offset);
            for (int i = 0; i < 4; i++) {
                if (valid_offset(offset + route_offset(i)))
                    callback(*this, offset + route_offset(i), distance);
            }
            advance_head();
        }
    }

    template <typename F>
    void route_until(int source, F&& callback) {
        start(source);
        while (head != tail) {
            int offset = items[head];
            int distance = 1 + grids().get(e_grid_id::routing_distance).get(offset);
            for (int i = 0; i < 4; i++) {
                if (valid_offset(offset + route_offset(i))) {
                    if (!callback(*this, offset + route_offset(i), distance))
                        break;
                }
            }
            advance_head();
        }
    }

    template <typename F>
    bool route_until_found(int source, tile2i& dst, F&& callback) {
        start(source);
        while (head != tail) {
            int offset = items[head];
            int distance = 1 + grids().get(e_grid_id::routing_distance).get(offset);
            for (int i = 0; i < 4; i++) {
                int next_offset = offset + route_offset(i);
                if (valid_offset(next_offset)) {
                    if (callback(*this, next_offset, distance)) {
                        dst = tile2i(next_offset);
                        return true;
                    }
                }
            }
            advance_head();
        }
        dst = tile2i(-1, -1);
        return false;
    }

    template <typename F>
    void route_max(int source, int dest, int max_tiles, F&& callback) {
        start(source);
        int tiles = 0;
        while (head != tail) {
            int offset = items[head];
            if (offset == dest)
                break;
            if (++tiles > max_tiles)
                break;
            int distance = 1 + grids().get(e_grid_id::routing_distance).get(offset);
            for (int i = 0; i < 4; i++) {
                if (valid_offset(offset + route_offset(i)))
                    callback(*this, offset + route_offset(i), distance);
            }
            advance_head();
        }
    }

    template <typename F>
    void route_boat(int source, F&& callback) {
        clear_distances();
        grids().get(e_grid_id::water_drag).clear();
        head = tail = 0;
        enqueue(source, 1);
        int tiles = 0;
        while (head != tail) {
            int offset = items[head];
            if (++tiles > guard)
                break;

            int drag = grids().get(e_grid_id::routing_tiles_water).get(offset) == WATER_N2_MAP_EDGE ? 4 : 0;
            int v = grids().get(e_grid_id::water_drag).get(offset);
            if (drag && v < drag) {
                items[tail++] = offset;
                if (tail >= max_items)
                    tail = 0;
            } else {
                int distance = 1 + grids().get(e_grid_id::routing_distance).get(offset);
                for (int i = 0; i < 4; i++) {
                    if (valid_offset(offset + route_offset(i)))
                        callback(*this, offset + route_offset(i), distance);
                }
            }
            grids().get(e_grid_id::water_drag).set(offset, v + 1);
            advance_head();
        }
    }

    template <typename F>
    void route_dir8(int source, F&& callback) {
        start(source);
        int tiles = 0;
        while (head != tail) {
            if (++tiles > guard)
                break;
            int offset = items[head];
            int distance = 1 + grids().get(e_grid_id::routing_distance).get(offset);
            for (int i = 0; i < 8; i++) {
                if (valid_offset(offset + route_offset(i)))
                    callback(*this, offset + route_offset(i), distance);
            }
            advance_head();
        }
    }

private:
    // static const int ROUTE_OFFSETS[2][8] = {
    //         {-162, 1, 162, -1, -161, 163, 161, -163},
    //         {-228, 1, 228, -1, -227, 229, 227, -229}
    // };
    static int route_offset(int i) {
        switch (i) {
        // perpendiculars
        case 0:
            return -GRID_LENGTH;
        case 1:
            return 1;
        case 2:
            return GRID_LENGTH;
        case 3:
            return -1;
        // diagonals
        case 4:
            return -GRID_LENGTH + 1;
        case 5:
            return +GRID_LENGTH + 1;
        case 6:
            return +GRID_LENGTH - 1;
        case 7:
            return -GRID_LENGTH - 1;
        ///
        default:
            return 0;
        }
    }

    void start(int source);
    void advance_head() {
        if (++head >= max_items)
            head = 0;
    }

    int head = 0;
    int tail = 0;
    int items[max_items] = {};
};

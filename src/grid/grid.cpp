#include "grid.h"

#include "scenario/scenario.h"
#include "graphics/view/view.h"
#include "building/building.h"

#include <string.h>
#include <algorithm>
#include <cassert>
#include <stdlib.h>
#include <mutex>

constexpr size_t gr_sizes[]
  = {0, sizeof(uint8_t), sizeof(int8_t), sizeof(uint16_t), sizeof(int16_t), sizeof(uint32_t), sizeof(int32_t)};

static const int DIRECTION_DELTA_PH[] = {-GRID_OFFSET(0, 1),
                                         GRID_OFFSET(1, -1),
                                         1,
                                         GRID_OFFSET(1, 1),
                                         GRID_OFFSET(0, 1),
                                         GRID_OFFSET(-1, 1),
                                         -1,
                                         -GRID_OFFSET(1, 1)};

void map_grid_init(grid_xx& grid) {
    grid.size_field = gr_sizes[grid.datatype];
    grid.size_total = grid.size_field * GRID_SIZE_TOTAL;
    grid.items_xx = calloc(1, grid.size_total);
    grid.initialized = 1;
}


e_grid_data_type grids_t::data_type(e_grid_id id) {
    static constexpr e_grid_data_type types[] = {
#define AK_GRID_TYPE(name, type) type,
      AK_GRID_LIST(AK_GRID_TYPE)
#undef AK_GRID_TYPE
    };
    static_assert(std::size(types) == (size_t)e_grid_id::count);
    return types[(size_t)id];
}

grid_xx& grids_t::create(e_grid_id id) {
    std::scoped_lock lock(_mutex);
    auto& slot = _grids[(size_t)id];
    if (!slot) {
        slot = std::make_unique<grid_xx>(data_type(id));
        map_grid_init(*slot);
        _ready[(size_t)id].store(slot.get(), std::memory_order_release);
    }
    return *slot;
}

void grids_t::init_all() {
    for (size_t i = 0; i < _grids.size(); ++i) {
        get((e_grid_id)i);
    }
}

void grids_t::clear_all() {
    std::scoped_lock lock(_mutex);
    for (auto& grid : _grids) {
        if (grid) {
            map_grid_clear(*grid);
        }
    }
}

int32_t map_grid_get(grid_xx& grid, uint32_t at) {
    if (at >= GRID_SIZE_TOTAL)
        return 0;

    //    assert(at < GRID_SIZE_TOTAL);
    int64_t res = 0;
    switch (grid.datatype) {
    case FS_UINT8:
        res = ((uint8_t*)grid.items_xx)[at];
        break;
    case FS_INT8:
        res = ((int8_t*)grid.items_xx)[at];
        break;
    case FS_UINT16:
        res = ((uint16_t*)grid.items_xx)[at];
        break;
    case FS_INT16:
        res = ((int16_t*)grid.items_xx)[at];
        break;
    case FS_UINT32:
        res = ((uint32_t*)grid.items_xx)[at];
        break;
    case FS_INT32:
        res = ((int32_t*)grid.items_xx)[at];
        break;

    default:
        assert(false);
    }

    return res;
}

void map_grid_set(grid_xx& grid, uint32_t at, int64_t value) {
    if (at >= GRID_SIZE_TOTAL) {
        return;
    }
    //    assert(at < GRID_SIZE_TOTAL);
    switch (grid.datatype) {
    case FS_UINT8:
        ((uint8_t*)grid.items_xx)[at] = (uint8_t)value;
        break;
    case FS_INT8:
        ((int8_t*)grid.items_xx)[at] = (int8_t)value;
        break;
    case FS_UINT16:
        ((uint16_t*)grid.items_xx)[at] = (uint16_t)value;
        break;
    case FS_INT16:
        ((int16_t*)grid.items_xx)[at] = (int16_t)value;
        break;
    case FS_UINT32:
        ((uint32_t*)grid.items_xx)[at] = (uint32_t)value;
        break;
    case FS_INT32:
        ((int32_t*)grid.items_xx)[at] = (int32_t)value;
        break;

    default:
        assert(false);
    }
}
void map_grid_fill(grid_xx& grid, int64_t value) {
    switch (grid.datatype) {
    case FS_UINT8:
        memset(grid.items_xx, (uint8_t)value, grid.size_total);
        break;
    case FS_INT8:
        memset(grid.items_xx, (int8_t)value, grid.size_total);
        break;
    case FS_UINT16:
        memset(grid.items_xx, (uint16_t)value, grid.size_total);
        break;
    case FS_INT16:
        memset(grid.items_xx, (int16_t)value, grid.size_total);
        break;
    case FS_UINT32:
        memset(grid.items_xx, (uint32_t)value, grid.size_total);
        break;
    case FS_INT32:
        memset(grid.items_xx, (int32_t)value, grid.size_total);
        break;

    default:
        assert(false);
    }
}

void map_grid_clear(grid_xx& grid) {
    memset(grid.items_xx, 0, grid.size_total);
}

void map_grid_copy(grid_xx& src, grid_xx& dst) {
    assert(src.datatype == dst.datatype);
    assert(src.size_total == dst.size_total);

    memcpy(dst.items_xx, src.items_xx, src.size_total);
}

void map_grid_and(grid_xx& grid, uint32_t at, int mask) {
    int v = map_grid_get(grid, at);
    v &= mask;
    map_grid_set(grid, at, v);
}
void map_grid_or(grid_xx& grid, uint32_t at, int mask) {
    int v = map_grid_get(grid, at);
    v |= mask;
    map_grid_set(grid, at, v);
}

void map_grid_and_all(grid_xx& grid, int mask) {
    for (int i = 0; i < GRID_SIZE_TOTAL; i++) {
        switch (grid.datatype) {
        case FS_UINT8:
            ((uint8_t*)grid.items_xx)[i] &= (uint8_t)mask;
            break;
        case FS_INT8:
            ((int8_t*)grid.items_xx)[i] &= (int8_t)mask;
            break;
        case FS_UINT16:
            ((uint16_t*)grid.items_xx)[i] &= (uint16_t)mask;
            break;
        case FS_INT16:
            ((int16_t*)grid.items_xx)[i] &= (int16_t)mask;
            break;
        case FS_UINT32:
            ((uint32_t*)grid.items_xx)[i] &= (uint32_t)mask;
            break;
        case FS_INT32:
            ((int32_t*)grid.items_xx)[i] &= (int32_t)mask;
            break;

        default:
            assert(false);
        }
    }
}

void map_grid_save_buffer(grid_xx& grid, buffer* buf) {
    if (!grid.initialized) {
        map_grid_init(grid);
    }

    switch (grid.datatype) {
    case FS_UINT8:
        buf->write_raw(grid.items_xx, GRID_SIZE_TOTAL);
        break;
    case FS_INT8:
        buf->write_raw(grid.items_xx, GRID_SIZE_TOTAL);
        break;
    case FS_UINT16:
        for (int i = 0; i < GRID_SIZE_TOTAL; i++)
            buf->write_u16(((uint16_t*)grid.items_xx)[i]);
        break;
    case FS_INT16:
        for (int i = 0; i < GRID_SIZE_TOTAL; i++)
            buf->write_i16(((int16_t*)grid.items_xx)[i]);
        break;
    case FS_UINT32:
        for (int i = 0; i < GRID_SIZE_TOTAL; i++)
            buf->write_u32(((uint32_t*)grid.items_xx)[i]);
        break;
    case FS_INT32:
        for (int i = 0; i < GRID_SIZE_TOTAL; i++)
            buf->write_i32(((int32_t*)grid.items_xx)[i]);
        break;
    default:
        assert(false);
    }
}

void map_grid_load_buffer(grid_xx& grid, buffer* buf) {
    switch (grid.datatype) {
    case FS_UINT8:
        buf->read_raw(grid.items_xx, GRID_SIZE_TOTAL);
        break;
    case FS_INT8:
        buf->read_raw(grid.items_xx, GRID_SIZE_TOTAL);
        break;
    case FS_UINT16: {
        uint16_t* dr_data = (uint16_t*)grid.items_xx;
        for (int i = 0; i < GRID_SIZE_TOTAL; i++)
            dr_data[i] = buf->read_u16();
        break;
    }
    case FS_INT16: {
        int16_t* dr_data = (int16_t*)grid.items_xx;
        for (int i = 0; i < GRID_SIZE_TOTAL; i++)
            dr_data[i] = buf->read_i16();
        break;
    }
    case FS_UINT32: {
        uint32_t* dr_data = (uint32_t*)grid.items_xx;
        for (int i = 0; i < GRID_SIZE_TOTAL; i++)
            dr_data[i] = buf->read_u32();
        break;
    }
    case FS_INT32: {
        int32_t* dr_data = (int32_t*)grid.items_xx;
        for (int i = 0; i < GRID_SIZE_TOTAL; i++)
            dr_data[i] = buf->read_i32();
        break;
    }

    default:
        assert(false);
    }
    return;
}

int map_grid_direction_delta(int direction) {
    if (direction >= 0 && direction < 8) {
        return DIRECTION_DELTA_PH[direction];
    }

    return 0;
}

int map_grid_width() {
    return scenario_map_data()->width;
}
int map_grid_height() {
    return scenario_map_data()->height;
}

void map_grid_bound(int* x, int* y) {
    if (*x < 0)
        *x = 0;

    if (*y < 0)
        *y = 0;

    if (*x >= scenario_map_data()->width)
        *x = scenario_map_data()->width - 1;

    if (*y >= scenario_map_data()->height)
        *y = scenario_map_data()->height - 1;
}

void map_grid_bound_area(tile2i &tmin, tile2i &tmax) {
    if (tmin.x() < 0) { tmin.set_x(0); }
    if (tmin.y() < 0) { tmin.set_y(0); }
    if (tmax.x() >= scenario_map_data()->width) { tmax.set_x(scenario_map_data()->width - 1); }
    if (tmax.y() >= scenario_map_data()->height) { tmax.set_y(scenario_map_data()->height - 1); }
    // tmin/tmax can each independently land out of range on the OTHER side too
    // (e.g. an already off-map source tile), which the checks above don't cover.
    if (tmax.x() < 0) { tmax.set_x(0); }
    if (tmax.y() < 0) { tmax.set_y(0); }
    if (tmin.x() >= scenario_map_data()->width) { tmin.set_x(scenario_map_data()->width - 1); }
    if (tmin.y() >= scenario_map_data()->height) { tmin.set_y(scenario_map_data()->height - 1); }
}

std::vector<uint8_t> map_grid_king_distance(const std::function<bool(int grid_offset)>& is_source, int cap) {
    const int w = scenario_map_data()->width;
    const int h = scenario_map_data()->height;
    const uint8_t far = (uint8_t)std::min(cap + 1, 255);
    std::vector<uint8_t> d((size_t)w * h, far);
    auto at = [&](int x, int y) -> uint8_t& { return d[(size_t)y * w + x]; };
    auto relax = [&](uint8_t& v, int x, int y) {
        if (x >= 0 && x < w && y >= 0 && y < h && at(x, y) + 1 < v) {
            v = at(x, y) + 1;
        }
    };

    for (int y = 0; y < h; ++y) {
        for (int x = 0; x < w; ++x) {
            uint8_t& v = at(x, y);
            if (is_source(MAP_OFFSET(x, y))) {
                v = 0;
                continue;
            }
            relax(v, x - 1, y);
            relax(v, x - 1, y - 1);
            relax(v, x, y - 1);
            relax(v, x + 1, y - 1);
        }
    }
    for (int y = h - 1; y >= 0; --y) {
        for (int x = w - 1; x >= 0; --x) {
            uint8_t& v = at(x, y);
            relax(v, x + 1, y);
            relax(v, x + 1, y + 1);
            relax(v, x, y + 1);
            relax(v, x - 1, y + 1);
        }
    }
    return d;
}

void map_grid_king_reach(xspan<int8_t> reach) {
    const int w = scenario_map_data()->width;
    const int h = scenario_map_data()->height;
    auto relax = [&](int8_t& v, int x, int y) {
        if (x < 0 || x >= w || y < 0 || y >= h) {
            return;
        }
        const int8_t n = reach[MAP_OFFSET(x, y)];
        if (n > INT8_MIN && n - 1 > v) {
            v = (int8_t)(n - 1);
        }
    };

    for (int y = 0; y < h; ++y) {
        for (int x = 0; x < w; ++x) {
            int8_t& v = reach[MAP_OFFSET(x, y)];
            relax(v, x - 1, y);
            relax(v, x - 1, y - 1);
            relax(v, x, y - 1);
            relax(v, x + 1, y - 1);
        }
    }
    for (int y = h - 1; y >= 0; --y) {
        for (int x = w - 1; x >= 0; --x) {
            int8_t& v = reach[MAP_OFFSET(x, y)];
            relax(v, x + 1, y);
            relax(v, x + 1, y + 1);
            relax(v, x, y + 1);
            relax(v, x - 1, y + 1);
        }
    }
}

void map_grid_mark_near(grid_xx& grid, const std::function<bool(int grid_offset)>& is_source, int radius, int value) {
    const int w = scenario_map_data()->width;
    const int h = scenario_map_data()->height;
    const std::vector<uint8_t> d = map_grid_king_distance(is_source, radius);
    map_grid_clear(grid);
    for (int y = 0; y < h; ++y) {
        for (int x = 0; x < w; ++x) {
            map_grid_set(grid, MAP_OFFSET(x, y), d[(size_t)y * w + x] <= radius ? value : 0);
        }
    }
}

grid_area map_grid_get_area(tile2i tile, int size, int radius) {
    tile2i tmin(tile.x() - radius, tile.y() - radius);
    tile2i tmax(tile.x() + size + radius - 1, tile.y() + size + radius - 1);
    map_grid_bound_area(tmin, tmax);
    return grid_area(tmin, tmax);
}

template<typename T>
T& map_grid_get_tiles_impl(building *b, int radius, T& arr) {
    building *part = b;
    while (part) {
        grid_area area = map_grid_get_area(part->tile, part->size, radius);
        map_grid_area_foreach(area, [&] (tile2i tile) { arr.push_back(tile); });
        part = part->has_next() ? part->next() : nullptr;
    }

    return arr;
}

grid_tiles map_grid_get_tiles(building *b, int radius) {
    grid_tiles tiles;
    tiles.reserve(std::pow(b->size, 2) * 2);
    return map_grid_get_tiles_impl(b, radius, tiles);
}

grid_tiles_sm map_grid_get_tiles_sm(building *b, int radius) {
    grid_tiles_sm tiles;
    return map_grid_get_tiles_impl(b, radius, tiles);
}

grid_tiles_sm map_grid_get_adjacent_tiles_sm(building *b, int radius) {
    building *part = b->main();
    grid_tiles_sm tiles;

    while (part) {
        grid_area area = map_grid_get_area(part->tile, part->size, radius);
        area.for_each_bound([&] (tile2i t) { tiles.push_back(t); });
        part = part->has_next() ? part->next() : nullptr;
    }

    return tiles;
}

grid_tiles_sm map_grid_get_adjacent_tiles_sm(tile2i center, int size) {
    grid_tiles_sm tiles;

    grid_area area = map_grid_get_area(center, size, 1);
    area.for_each_bound([&] (tile2i t) { tiles.push_back(t); });

    return tiles;
}

grid_tiles map_grid_get_tiles(tile2i start, tile2i end) {
    grid_tiles tiles;
    tiles.reserve(16);
    grid_area area = map_grid_get_area(start, end);
    map_grid_area_foreach(area, [&] (tile2i tile) { tiles.push_back(tile); });

    return tiles;
}

grid_area map_grid_get_area(tile2i start, tile2i end) {
    tile2i tmin(0, 0);
    tile2i tmax(0, 0);
    if (start.x() < end.x()) {
        tmin.set_x(start.x());
        tmax.set_x(end.x());
    } else {
        tmin.set_x(end.x());
        tmax.set_x(start.x());
    }

    if (start.y() < end.y()) {
        tmin.set_y(start.y());
        tmax.set_y(end.y());
    } else {
        tmin.set_y(end.y());
        tmax.set_y(start.y());
    }

    map_grid_bound_area(tmin, tmax);
    return {tmin, tmax};
}

bool map_grid_is_inside(tile2i tile, vec2i size) {
   //if (GAME_ENV == ENGINE_ENV_C3)
   //    return x >= 0 && x + size <= scenario_map_data()->width && y >= 0 && y + size <= scenario_map_data()->height;
   //else if (GAME_ENV == ENGINE_ENV_PHARAOH) {
        // todo? it's not really making anything go haywire at the moment.

        //        int start_x = map_grid_offset_to_x(2 * scenario_map_data()->start_offset);
        //        int start_y = map_grid_offset_to_y(2 * scenario_map_data()->start_offset);
        //
        //        x += start_x; // -1
        //        y += start_y; // -1
        //
        //        int dist_horizontal = abs(x - y);
        //        int dist_vertical = abs(y - (GRID_SIZE_PH - x) + 2);
        //
        //        if (dist_horizontal < scenario_map_data()->width * 0.5 && dist_vertical < scenario_map_data()->height
        //        * 0.5) // -2, -2
        //            return 1;
        //        return 0;

    int min_x = 0;
    int max_x = scenario_map_data()->width;
    int min_y = 0;
    int max_y = scenario_map_data()->height;

    int x = tile.x();
    int y = tile.y();
    return (x >= min_x && x + size.x <= max_x) && (y >= min_y && y + size.y <= max_y);
}

bool map_tile_is_inside_area(tile2i tile, tile2i start, tile2i end, vec2i size) {
    int min_x = start.x();
    int max_x = end.x();
    int min_y = start.y();
    int max_y = end.y();

    int x = tile.x();
    int y = tile.y();
    return (x >= min_x && x + size.x <= max_x) && (y >= min_y && y + size.y <= max_y);
}

bool map_grid_inside_map_area(int grid_offset, int edge_size) {
    int x = GRID_X(grid_offset);
    int y = GRID_Y(grid_offset);
    int dist_horizontal = std::abs(x - y);
    int dist_vertical = std::abs(y - (GRID_LENGTH - x) + 1);

    if (dist_horizontal < scenario_map_data()->width / 2 + 1 - edge_size
        && dist_vertical < scenario_map_data()->height / 2 + 1 - edge_size)
        return true; // inside play space
    //    if (dist_horizontal < scenario_map_data()->width / 2 + 1 && dist_vertical < scenario_map_data()->height / 2 +
    //    1)
    //        return 0; // outside play space, but visible
    return false; // outside viewable area
}
// OG map_building_tiles_shrub_fits: the footprint keeps BUILDING_MAP_EDGE_MARGIN tiles from the
// map rectangle and from the playable diamond, whose quadrant tests follow OG is_inside_size_args.
bool map_grid_is_inside_building_area(tile2i tile) {
    const int width = scenario_map_data()->width;
    const int height = scenario_map_data()->height;
    const int margin = BUILDING_MAP_EDGE_MARGIN;
    if (tile.x() < margin || tile.y() < margin || tile.x() >= width - margin || tile.y() >= height - margin) {
        return false;
    }

    const int x_min = (GRID_LENGTH - width) / 2;
    const int y_min = (GRID_LENGTH - height) / 2;
    const int x_max = x_min - 1 + width;
    const int y_max = y_min - 1 + height;
    const int x_center = (x_max + x_min) / 2;
    const int y_center = (y_max + y_min) / 2;
    const int x = GRID_X(tile.grid_offset());
    const int y = GRID_Y(tile.grid_offset());
    if (x <= x_center) {
        if (y <= y_center) {
            return x + y - margin >= x_min + y_center;
        }
        return x - y - margin >= x_center - y_max;
    }
    if (y <= y_center) {
        return x - y + margin <= x_max - y_center;
    }
    return x + y + margin <= x_max + 1 + y_center;
}

// bool map_grid_inside_map_area(int x, int y, int edge_size) {
//     return map_tile_inside_map_area(x + scenario_map_data()->start_offset % GRID_LENGTH, y +
//     scenario_map_data()->start_offset / GRID_LENGTH, edge_size);
// }

void map_grid_adjacent_offsets_xy(int sizex, int sizey, offsets_array &arr) {
    int array_size = (sizex + 1) * 2 + (sizey + 1) * 2;
    array_size = std::min(150, array_size);
    for (int i = 0; i <= array_size; i++) {
        int x = 0;
        int y = 0;

        if (i < (sizex + 1)) {
            x = i;
            y = -1;
        } else if (i < (sizex + 1 + sizey + 1)) {
            x = sizex;
            y = i % (sizey + 1);
        } else if (i < (sizex + 1 + sizey + 1 + sizex + 1)) {
            x = sizex - (i % (sizex + 1)) - 1;
            y = sizey;
        } else if (i < (sizex + 1 + sizey + 1 + sizex + 1 + sizey + 1)) {
            x = -1;
            y = sizey - (i % (sizey + 1)) - 1;
        }

        arr.push_back(GRID_OFFSET(x, y));
    }
}

void map_grid_adjacent_offsets(int size, offsets_array &arr) {
    return map_grid_adjacent_offsets_xy(size, size, arr);

    //////////////

    //    int array_size = (size + 1) * 4;
    //    for (int i = 0; i <= array_size; i++) {
    //
    //        int x = 0;
    //        int y = 0;
    //        if (i < 1 * (size + 1)) {
    //            x = i;
    //            y = -1;
    //        } else if (i < 2 * (size + 1)) {
    //            x = size;
    //            y = i % (size + 1);
    //        } else if (i < 3 * (size + 1)) {
    //            x = size - (i % (size + 1)) - 1;
    //            y = size;
    //        } else if (i < 4 * (size + 1)) {
    //            x = -1;
    //            y = size - (i % (size + 1)) - 1;
    //        }
    //
    //        switch (GAME_ENV) {
    //            case ENGINE_ENV_PHARAOH:
    //                offsets_array[i] = OFFSET_PH(x, y);
    //                break;
    //        }
    //
    //        if (i == array_size)
    //            offsets_array[i] = 0;
    //    }
    //    return offsets_array;
}

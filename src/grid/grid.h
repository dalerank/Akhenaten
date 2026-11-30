#pragma once

#include "core/buffer.h"
#include "core/vec2i.h"
#include "core/svector.h"
#include "core/custom_span.hpp"
#include "core/hvector.h"
#include "grid_area.h"
#include "point.h"
#include "map_geometry.h"
#include "core/core_utility.h"

#include <array>
#include <atomic>
#include <functional>
#include <memory>
#include <mutex>
#include <utility>
#include <vector>
#include <stdint.h>

class building;

constexpr int GRID_LENGTH = 228;
constexpr int GRID_SIZE_TOTAL = GRID_LENGTH * GRID_LENGTH;
#define GRID_OFFSET(abs_x, abs_y) ((abs_x) + GRID_LENGTH * (abs_y))
#define GRID_X(offset) ((offset) % GRID_LENGTH)
#define GRID_Y(offset) ((offset) / GRID_LENGTH)
#define MAP_X(offset) (GRID_X(offset - scenario_map_data()->start_offset))
#define MAP_Y(offset) (GRID_Y(offset - scenario_map_data()->start_offset))

inline uint32_t MAP_OFFSET(uint32_t map_x, uint32_t map_y) {
    return scenario_map_data()->start_offset + GRID_OFFSET(map_x, map_y);
}

inline uint32_t MAP_OFFSET(tile2i point) {
    return scenario_map_data()->start_offset + GRID_OFFSET(point.x(), point.y());
}

enum e_grid_data_type {
    FS_NONE = 0,
    FS_UINT8 = 1,
    FS_INT8 = 2,
    FS_UINT16 = 3,
    FS_INT16 = 4,
    FS_UINT32 = 5,
    FS_INT32 = 6
};

#define AK_GRID_LIST(X)                    \
    X(terrain, FS_UINT32)                  \
    X(terrain_backup, FS_UINT32)           \
    X(grid03_32bit, FS_INT32)              \
    X(grid04_8bit, FS_INT8)                \
    X(image, FS_UINT32)                    \
    X(image_backup, FS_UINT32)             \
    X(image_alt, FS_UINT32)                \
    X(render, FS_UINT32)                   \
    X(building, FS_UINT16)                 \
    X(building_damage, FS_UINT16)          \
    X(building_height, FS_UINT8)           \
    X(highlight, FS_UINT8)                 \
    X(rubble_type, FS_UINT8)               \
    X(monuments_progress, FS_UINT32)       \
    X(figure, FS_UINT16)                   \
    X(bitfields, FS_UINT8)                 \
    X(bitfields_backup, FS_UINT8)          \
    X(edge, FS_UINT8)                      \
    X(edge_backup, FS_UINT8)               \
    X(sprite, FS_UINT8)                    \
    X(sprite_backup, FS_UINT8)             \
    X(random, FS_UINT8)                    \
    X(elevation, FS_UINT8)                 \
    X(desirability, FS_INT8)               \
    X(fog_of_war, FS_UINT8)                \
    X(aqueduct, FS_UINT8)                  \
    X(aqueduct_backup, FS_UINT8)           \
    X(canals_filled, FS_UINT8)             \
    X(bridge_part, FS_UINT16)              \
    X(bridge_part_backup, FS_UINT16)       \
    X(bridge_type, FS_UINT16)              \
    X(bridge_type_backup, FS_UINT16)       \
    X(wall_material, FS_UINT8)             \
    X(wall_material_backup, FS_UINT8)      \
    X(road_network, FS_UINT8)              \
    X(basin_id, FS_UINT16)                 \
    X(soil_fertility, FS_UINT8)            \
    X(moisture, FS_UINT8)                  \
    X(irrigation_value, FS_INT8)           \
    X(vegetation_growth, FS_UINT8)         \
    X(floodplain_growth, FS_UINT8)         \
    X(floodplain_row, FS_UINT8)            \
    X(floodplain_max_fertile, FS_UINT8)    \
    X(floodplain_flood_shore, FS_UINT8)    \
    X(garden_value, FS_INT8)               \
    X(garden_decay, FS_INT8)               \
    X(clay, FS_UINT16)                     \
    X(copper, FS_UINT16)                   \
    X(gems, FS_UINT16)                     \
    X(golden, FS_UINT16)                   \
    X(granite, FS_UINT16)                  \
    X(limestone, FS_UINT16)                \
    X(sandstone, FS_UINT16)                \
    X(stone, FS_UINT16)                    \
    X(crime, FS_INT8)                      \
    X(malaria_risk, FS_INT8)               \
    X(architect_reach_distance, FS_UINT16) \
    X(enemy_strength, FS_UINT8)            \
    X(soldier_strength, FS_UINT8)          \
    X(hyena_strength, FS_UINT8)            \
    X(routing_distance, FS_INT16)          \
    X(water_drag, FS_UINT8)                \
    X(routing_land_citizen, FS_INT8)       \
    X(routing_land_noncitizen, FS_INT8)    \
    X(routing_land_amphibia, FS_INT8)      \
    X(routing_tiles_water, FS_INT8)        \
    X(routing_tiles_walls, FS_INT8)

enum class e_grid_id : uint8_t {
#define AK_GRID_ENUM(name, type) name,
    AK_GRID_LIST(AK_GRID_ENUM)
#undef AK_GRID_ENUM
      count
};

struct grid_xx {
    int initialized = false;
    e_grid_data_type datatype;
    size_t size_field;
    uint32_t size_total;

    void* items_xx = nullptr;

    explicit grid_xx(e_grid_data_type type) : datatype(type) {}

    inline int32_t get(uint32_t grid_offset);
};

class grids_t {
public:
    static e_grid_data_type data_type(e_grid_id id);

    grid_xx& get(e_grid_id id) {
        grid_xx* grid = _ready[(size_t)id].load(std::memory_order_acquire);
        return grid ? *grid : create(id);
    }
    void init_all();
    void clear_all();

private:
    grid_xx& create(e_grid_id id);

    std::array<std::unique_ptr<grid_xx>, (size_t)e_grid_id::count> _grids;
    std::array<std::atomic<grid_xx*>, (size_t)e_grid_id::count> _ready{};
    std::mutex _mutex;
};

inline grids_t& grids() {
    static grids_t instance;
    return instance;
}

using grid_tiles = std::vector<tile2i>;
using grid_tiles_sm = hvector<tile2i, 64>;

void map_grid_init(grid_xx& grid);
int32_t map_grid_get(grid_xx& grid, uint32_t at);
inline int32_t map_grid_get(grid_xx &grid, tile2i at) { return map_grid_get(grid, at.grid_offset()); }
void map_grid_set(grid_xx& grid, uint32_t at, int64_t value);
inline void map_grid_set(grid_xx& grid, tile2i at, int64_t value) { map_grid_set(grid, at.grid_offset(), value); }
void map_grid_fill(grid_xx& grid, int64_t value);
void map_grid_clear(grid_xx& grid);
void map_grid_copy(grid_xx& src, grid_xx& dst);

template <typename T>
tile2i map_random_choose(T& arr, tile2i avoid, uint32_t rnd) {
    if (arr.empty()) {
        return tile2i::invalid;
    }

    auto idx = rnd % arr.size();
    if (arr[idx] != avoid) {
        return arr[idx];
    }

    return arr[0];
}

inline int32_t grid_xx::get(uint32_t grid_offset) { return map_grid_get(*this, grid_offset); }

void map_grid_and(grid_xx& grid, uint32_t at, int mask);
void map_grid_or(grid_xx& grid, uint32_t at, int mask);
void map_grid_and_all(grid_xx& grid, int mask);

void map_grid_save_buffer(grid_xx& grid, buffer* buf);
void map_grid_load_buffer(grid_xx& grid, buffer* buf);

// void map_grid_data_init(int width, int height, int start_offset, int border_size);

inline bool map_grid_is_valid_offset(int grid_offset) {
    return grid_offset >= 0 && grid_offset < GRID_SIZE_TOTAL;
}
inline bool map_grid_is_valid_offset(tile2i tile) { return map_grid_is_valid_offset(tile.grid_offset()); }
int map_grid_direction_delta(int direction);
// void map_grid_size(int *width, int *height);
int map_grid_width();
int map_grid_height();
void map_grid_bound(int* x, int* y);
void map_grid_bound_area(tile2i &tmin, tile2i &tmax);
grid_area map_grid_get_area(tile2i tile, int size, int radius);
std::vector<uint8_t> map_grid_king_distance(const std::function<bool(int grid_offset)>& is_source, int cap);
void map_grid_king_reach(xspan<int8_t> reach);
void map_grid_mark_near(grid_xx& grid, const std::function<bool(int grid_offset)>& is_source, int radius, int value);
grid_tiles map_grid_get_tiles(building *b, int radius);
grid_tiles_sm map_grid_get_tiles_sm(building *b, int radius);
grid_tiles_sm map_grid_get_adjacent_tiles_sm(building *b, int radius);
grid_tiles_sm map_grid_get_adjacent_tiles_sm(tile2i center, int size);
grid_area map_grid_get_area(tile2i start, tile2i end);
grid_tiles map_grid_get_tiles(tile2i start, tile2i end);
bool map_tile_is_inside_area(tile2i tile, tile2i start, tile2i end, vec2i size = vec2i{0, 0});
bool map_grid_is_inside(tile2i tile, vec2i size);
inline int map_grid_is_inside(tile2i tile, int size) { return map_grid_is_inside(tile, vec2i{size, size}); }
bool map_grid_inside_map_area(int grid_offset, int edge_size = 0);
constexpr int BUILDING_MAP_EDGE_MARGIN = 3;
bool map_grid_is_inside_building_area(tile2i tile);
// bool map_grid_inside_map_area(int x, int y, int edge_size = 0);
using offsets_array = svector<int, 150>;
void map_grid_adjacent_offsets_xy(int sizex, int sizey, offsets_array &arr);
void map_grid_adjacent_offsets(int size, offsets_array &arr);

template<typename T>
inline void map_grid_area_foreach(tile2i tmin, tile2i tmax, T func) {
    for (int yy = tmin.y(), endy = tmax.y(); yy <= endy; yy++) {
        for (int xx = tmin.x(), endx = tmax.x(); xx <= endx; xx++) {
            func(tile2i(xx, yy));
        }
    }
}

template<typename T>
inline void map_grid_area_foreach(tile2i center, int size, T func) {
    map_grid_area_foreach(center.shifted(-size, -size), center.shifted(size, size), func);
}

namespace detail {
    template<bool is_tile2i_type, typename Func>
    inline void map_grid_area_foreach(grid_area area, Func func) {
        for (int yy = area.tmin_y, endy = area.tmax_y; yy <= endy; yy++) {
            for (int xx = area.tmin_x, endx = area.tmax_x; xx <= endx; xx++) {
                if constexpr (is_tile2i_type) {
                    func(tile2i(xx, yy));
                } else {
                    func(MAP_OFFSET(xx, yy));
                }
            }
        }
    }
}

template<typename Func>
inline void map_grid_area_foreach(grid_area area, Func func) {
    using ArgType = typename type_traits::first_func_argument<decltype(&Func::operator())>::type;
    constexpr bool is_tile2i_type = std::is_same_v<ArgType, tile2i>;
    detail::map_grid_area_foreach<is_tile2i_type>(area, func);
}

template<typename T>
inline void map_grid_area_foreach(grid_area area, void (*callback)(T)) {
    constexpr bool is_tile2i_type = std::is_same_v<T, tile2i>;
    detail::map_grid_area_foreach<is_tile2i_type>(area, callback);
}

template<typename T>
inline void map_grid_area_foreach(grid_tiles &tiles, T func) {
    for (auto &tile: tiles) {
        func(tile);
    }
}

template<typename T>
inline tile2i map_grid_area_first(tile2i tmin, tile2i tmax, T func) {
    for (int yy = tmin.y(), endy = tmax.y(); yy <= endy; yy++) {
        for (int xx = tmin.x(), endx = tmax.x(); xx <= endx; xx++) {
            if (func(tile2i(xx, yy))) {
                return tile2i(xx, yy);
            }
        }
    }

    return tile2i::invalid;
}

template<typename T>
inline tile2i map_grid_area_first(grid_area area, T func) {
    return map_grid_area_first(area.tmin(), area.tmax(), func);
}

template<typename T>
inline tile2i map_grid_area_first(grid_tiles &tiles, T func) {
    for (auto &tile: tiles) {
        if (func(tile)) {
           return tile;
        }
    }

    return tile2i(-1, -1);
}
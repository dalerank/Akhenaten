#ifndef EDITOR_TOOL_H
#define EDITOR_TOOL_H

#include "grid/point.h"

enum {
    TOOL_GRASS = 0,
    TOOL_TREES = 1,
    TOOL_WATER = 2,
    TOOL_EARTHQUAKE_POINT = 3,
    TOOL_SHRUB = 4,
    TOOL_ROCKS = 5,
    TOOL_MEADOW = 6,
    TOOL_FLOODPLAIN = 7,
    TOOL_REEDS = 8,
    TOOL_ACCESS_RAMP = 9,
    TOOL_ROAD = 10,
    TOOL_RAISE_LAND = 11,
    TOOL_LOWER_LAND = 12,
    TOOL_INVASION_POINT = 13,
    TOOL_ENTRY_POINT = 15,
    TOOL_EXIT_POINT = 16,
    TOOL_RIVER_ENTRY_POINT = 18,
    TOOL_RIVER_EXIT_POINT = 19,
    TOOL_NATIVE_HUT = 21,
    TOOL_NATIVE_CENTER = 22,
    TOOL_NATIVE_FIELD = 23,
    TOOL_FISHING_POINT = 24,
    TOOL_HERD_POINT = 25,
    TOOL_DUNES = 26,
    TOOL_ORE = 27
};

class editor_tool_t {
public:
    int type() const { return _type; }
    bool is_active() const { return _active; }
    void deactivate();
    void set_type(int tool) { set_with_id(tool, 0); }
    void set_with_id(int tool, int id);

    bool is_brush() const;
    int brush_size() const { return _brush_size; }
    void set_brush_size(int size) { _brush_size = size; }

    template <typename F>
    void foreach_brush_tile(F callback) const {
        if (_type == TOOL_RAISE_LAND || _type == TOOL_LOWER_LAND) {
            for (int dy = -1; dy <= 1; dy++) {
                for (int dx = -1; dx <= 1; dx++) {
                    callback(dx, dy);
                }
            }
            return;
        }

        for (int dy = -_brush_size + 1; dy < _brush_size; dy++) {
            for (int dx = -_brush_size + 1; dx < _brush_size; dx++) {
                int steps = (dx < 0 ? -dx : dx) + (dy < 0 ? -dy : dy);
                if (steps < _brush_size) {
                    callback(dx, dy);
                }
            }
        }
    }

    bool is_updatable() const { return _type == TOOL_ROAD; }
    bool is_in_use() const { return _build_in_progress; }

    void start_use(tile2i tile);
    void update_use(tile2i tile);
    void end_use(tile2i tile);

private:
    int raise_land_tile(int grid_offset, int terrain) const;
    int lower_land_tile(int grid_offset, int terrain) const;
    void add_terrain(tile2i tile, int dx, int dy);
    void place_earthquake_flag(tile2i tile) const;
    void place_flag(tile2i tile, void (*update)(int x, int y)) const;
    void place_flag_with_id(tile2i tile, void (*update)(int id, int x, int y)) const;
    void place_building(tile2i tile) const;

    bool _active = false;
    int _type = TOOL_GRASS;
    int _id = 0;
    int _brush_size = 3;
    bool _build_in_progress = false;
    int _start_elevation = 0;
    tile2i _start_tile = {0, 0};
    // Set per stroke by add_terrain when a TOOL_GRASS brush clears a TERRAIN_WATER
    // or TERRAIN_DEEPWATER bit. update_use reads it to decide whether
    // to widen the moisture / empty-land refresh by the band radius. Removing
    // water grows distance-to-water for adjacent land, so the surrounding band
    // needs to settle; but on a paint-over-land stroke nobody's distance
    // changed, and widening would just overwrite authored moisture with the
    // smoothed profile.
    bool _brush_cleared_water = false;
};

editor_tool_t& editor_tool();
#endif // EDITOR_TOOL_H

#pragma once

#include "building/building_type.h"
#include "core/point.h"
#include "core/system_time.h"
#include "core/vec2i.h"
#include "core/xstring.h"
#include "input/cursor.h"

#include <array>
#include <cstdint>

struct city_mode_t;

enum e_cursor_look : uint8_t {
    CURSOR_LOOK_ARROW = 0,
    CURSOR_LOOK_HAND,
    CURSOR_LOOK_TEXT,
    CURSOR_LOOK_WAIT,
    CURSOR_LOOK_OVERLAY,
    CURSOR_LOOK_PAN,
    CURSOR_LOOK_SCROLL_N,
    CURSOR_LOOK_SCROLL_NE,
    CURSOR_LOOK_SCROLL_E,
    CURSOR_LOOK_SCROLL_SE,
    CURSOR_LOOK_SCROLL_S,
    CURSOR_LOOK_SCROLL_SW,
    CURSOR_LOOK_SCROLL_W,
    CURSOR_LOOK_SCROLL_NW,
    CURSOR_LOOK_CLEAR,
    CURSOR_LOOK_BUILD,
    CURSOR_LOOK_HOUSE,
    CURSOR_LOOK_ROAD,
    CURSOR_LOOK_GARDEN,
    CURSOR_LOOK_FARM,
    CURSOR_LOOK_CANAL,
    CURSOR_LOOK_CROSSING,
    CURSOR_LOOK_WALL,
    CURSOR_LOOK_MONUMENT,
    CURSOR_LOOK_BLOCKED,
    CURSOR_LOOK_NO_MONEY,
    CURSOR_LOOK_TROOPS,
    CURSOR_LOOK_MARCH,
    CURSOR_LOOK_ATTACK,
    CURSOR_LOOK_SAIL,
    CURSOR_LOOK_MOOR,
    CURSOR_LOOK_EMBARK,
    CURSOR_LOOK_LAND,
    CURSOR_LOOK_TRADE,

    CURSOR_LOOK_MAX
};

struct cursor_look_t {
    static constexpr int GRID = 32;
    static constexpr int MAX_FRAMES = 8;

    int row = 0;
    vec2i hotspot;
    int frames = 0;
    int frame_ms = 0;
    int rest_ms = 0;

    int pressed_frame() const { return frames; }
    int frame_at(time_millis shown_ms) const;
};

struct cursor_looks_t {
    void clear();
    void add(e_cursor_look look, const xstring& hint, const cursor_look_t& row);
    void add_tool(e_cursor_look look, e_building_type building);
    e_cursor_look pick(bool in_city) const;
    void show(e_cursor_look look);
    int generation() const { return changes; }

private:
    e_cursor_look pick_tool() const;
    e_cursor_look pick_order(const city_mode_t& mode, tile2i tile) const;

    std::array<cursor_look_t, CURSOR_LOOK_MAX> rows;
    std::array<e_cursor_look, BUILDING_MAX> tools;
    e_cursor_look shown = CURSOR_LOOK_ARROW;
    time_millis shown_since = 0;
    int changes = 0;
};

cursor_looks_t& cursor_looks();

void mouse_set_cursor_look(e_cursor_look look, const cursor_look_t& row, int frame);

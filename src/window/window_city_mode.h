#pragma once

#include "core/tokenum.h"
#include "core/xstring.h"
#include "core/point.h"

enum e_transport_pick_mode {
    TRANSPORT_PICK_MOVE = 0,
    TRANSPORT_PICK_FORMATION = 1,
    TRANSPORT_PICK_LANDING = 2,

    TRANSPORT_PICK_MAX
};
using e_transport_pick_mode_tokens_t = token_holder<e_transport_pick_mode, TRANSPORT_PICK_MOVE, TRANSPORT_PICK_MAX>;

enum e_city_mode {
    CITY_MODE_NORMAL = 0,
    CITY_MODE_LEGION,
    CITY_MODE_WARSHIP,
    CITY_MODE_TRANSPORT,
};

enum e_city_order {
    CITY_ORDER_NONE = 0,
    CITY_ORDER_MARCH,
    CITY_ORDER_RETURN,
    CITY_ORDER_ATTACK,
    CITY_ORDER_SAIL,
    CITY_ORDER_MOOR,
    CITY_ORDER_EMBARK,
    CITY_ORDER_LAND,
};

struct city_order_t {
    e_city_order kind = CITY_ORDER_NONE;
    int target_id = 0;
    tile2i tile = tile2i::invalid;
    tile2i shore = tile2i::invalid;
};

struct city_mode_t {
    e_city_mode mode = CITY_MODE_NORMAL;
    int target_id = 0;
    e_transport_pick_mode pick = TRANSPORT_PICK_MOVE;
};

void window_city_mode_show(const city_mode_t& mode);
const city_mode_t& city_mode_selected();
city_mode_t city_mode_active();
city_mode_t city_mode_at(tile2i tile);
bool city_mode_select_at(tile2i tile);
city_order_t city_mode_order_at(tile2i tile);
xstring city_mode_window_id(e_city_mode mode);

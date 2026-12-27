#pragma once

#include "building/building_type.h"
#include "game/resource.h"
#include "core/point.h"

class building;

enum class e_delivery_dest_kind : uint8_t {
    none = 0,
    storage_yard,
    granary,
    workshop,
    palace,
    recruiter,
};

struct cartpusher_deliveryman_prediction {
    building_id destination = 0;
    tile2i access_tile;
    e_delivery_dest_kind kind = e_delivery_dest_kind::none;
    int understaffed = 0;
};

// Same priority chain as figure_cartpusher::determine_deliveryman_destination (no figure mutation).
// road_network_id < 0 → use map_road_network_get(from_tile) only (cart parity).
cartpusher_deliveryman_prediction cartpusher_predict_deliveryman_destination(tile2i from_tile,
                                                                             e_resource resource,
                                                                             building &home,
                                                                             int road_network_id = -1);

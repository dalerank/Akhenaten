#pragma once

#include "game/resource.h"
#include "core/image_desc.h"
#include "core/vec2i.h"

struct direction_offsets_t {
    vec2i top_right;
    vec2i right;
    vec2i bottom_right;
    vec2i bottom;
    vec2i bottom_left;
    vec2i left;
    vec2i top_left;
    vec2i top;

    const vec2i& at(int direction) const;
};

struct cart_offsets_t {
    direction_offsets_t cartpusher_cart;
    direction_offsets_t cartpusher_sled;
    direction_offsets_t immigrant_cart;
    direction_offsets_t docker_cart;
    direction_offsets_t enemy_chariot_cart;
};

extern cart_offsets_t cart_offsets;

image_desc resource2cart(e_resource resource_id);
image_desc resource2sled(e_resource resource_id);
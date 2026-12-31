#pragma once

#include "building/building.h"

class building_fort : public building_impl {
public:
    using inherited = building_impl;

    building_fort(building &b) : building_impl(b) {}
    virtual building_fort *dcast_fort() override { return this; }

    virtual bool draw_ornaments_and_animations_height(painter& ctx, vec2i point, tile2i tile,
      color color_mask) override;
};

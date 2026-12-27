#pragma once

#include "building/building.h"

class building_industry_office : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_INDUSTRY_OFFICE, building_industry_office, building_impl)
    virtual building_industry_office *dcast_industry_office() override { return this; }

    virtual bool force_draw_flat_tile(painter &ctx, tile2i tile, vec2i pixel, color mask) override;
    virtual bool draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color color_mask) override;
    virtual void draw_postrender_effects(painter& ctx, vec2i point, tile2i tile, color color_mask) override;

private:
    void draw_placeholder(painter &ctx, color color_mask) const;
};

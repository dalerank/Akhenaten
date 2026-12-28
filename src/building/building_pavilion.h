#pragma once

#include "building/building_entertainment.h"

struct pavilion_preview_offset {
    vec2i stand, stand_b, stand_e, booth;
    int stand_b_img = 0, stand_e_img = 0;
};
ANK_CONFIG_STRUCT(pavilion_preview_offset, stand, stand_b, stand_e, booth, stand_b_img, stand_e_img);

class building_pavilion : public building_entertainment {
public:
    BUILDING_METAINFO(BUILDING_PAVILLION, building_pavilion, building_entertainment)

    struct preview : building_planer_renderer {
        virtual void ghost_preview(build_planner &p, painter &ctx, tile2i tile, tile2i end, vec2i pixel) const override;
        virtual void collect_site(build_planner& p, tile2i end) const override;
    };

    struct static_params : public building_static_params {
        svector<pavilion_preview_offset, 8> preview_dir;
    } BUILDING_STATIC_DATA_T;

    virtual building_pavilion* dcast_pavilion() override { return this; }
    virtual bool draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color color_mask) override;
    virtual void update_sprite_anims() override;
    virtual bool get_route_citizen_land_type(int grid_offset, int &land_result) const override;
    virtual bool target_route_tile_blocked(int grid_offset) const override;
};
ANK_CONFIG_STRUCT(building_pavilion::static_params, preview_dir);
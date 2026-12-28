#pragma once

#include "building/building.h"

class building_wharf : public building_impl {
public:
    using inherited = building_impl;

    building_wharf(building &b) : building_impl(b) {}

    struct runtime_data_t {
        int reserved;
        uint8_t docker_anim_frame;
        uint8_t fish_caught;
        uint8_t no_fishing_points_warning_shown;
        uint8_t boat_spawn_delay;
    } BUILDING_RUNTIME_DATA_T;

    virtual building_wharf *dcast_wharf() override { return this; }

    static building_wharf* of_type(building* b, e_building_type type);

    virtual void on_tick(bool refresh_only) override;
    virtual bool draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color color_mask) override;
};

ANK_CONFIG_PROPERTY(building_wharf::runtime_data_t, reserved, fish_caught, no_fishing_points_warning_shown)

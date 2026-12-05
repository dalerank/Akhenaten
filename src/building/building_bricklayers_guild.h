#pragma once

#include "building/building_guild.h"

class building_bricklayers_guild : public building_guild {
public:
    BUILDING_METAINFO(BUILDING_BRICKLAYERS_GUILD, building_bricklayers_guild, building_guild)

    struct static_params : public building_static_params {
        svector<guild_staff_tier, 4> staff_tiers;
    } BUILDING_STATIC_DATA_T;

    virtual void spawn_figure() override;

    int max_active_bricklayers() const;
    int bricklayers_out() const;
    bool can_spawn_bricklayer() const;

    static building *find_statue_task();
};
ANK_CONFIG_STRUCT(building_bricklayers_guild::static_params, staff_tiers)

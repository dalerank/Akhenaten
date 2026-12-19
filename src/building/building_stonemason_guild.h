#pragma once

#include "building/building_guild.h"

class building_stonemason_guild : public building_guild {
public:
    BUILDING_METAINFO(BUILDING_STONEMASONS_GUILD, building_stonemason_guild, building_guild)

    struct static_params : public building_static_params {
        svector<guild_staff_tier, 4> staff_tiers;
    } BUILDING_STATIC_DATA_T;

    virtual void spawn_figure() override;
    int max_active_stonemasons() const;
    bool can_spawn_stonemason_man();
};
ANK_CONFIG_STRUCT(building_stonemason_guild::static_params, staff_tiers)

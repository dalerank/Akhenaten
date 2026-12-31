#pragma once

#include "building/building_guild.h"

class building_artisans_guild : public building_guild {
public:
    BUILDING_METAINFO(BUILDING_ARTISANS_GUILD, building_artisans_guild, building_guild)

    virtual void spawn_figure() override;
    virtual void update_animation() override;

    int max_active_artisans() const;
    int artisans_out() const;
    bool can_spawn_tomb_artisan() const;

    static building* find_monument_task(e_resource material);
};

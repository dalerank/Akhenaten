#include "building_bricklayers_guild.h"

#include "building/building_statue.h"
#include "city/city.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "figuretype/figure_bricklayer.h"
#include "core/config_registry.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_bricklayers_guild);


building *building_bricklayers_guild::find_statue_task() {
    int min_service_value = 9999;
    building *best = nullptr;
    buildings_valid_do([&](building &b) {
        auto *statue = b.dcast_statue();
        if (!statue) {
            return;
        }
        if (statue->get_figure_id(BUILDING_SLOT_SERVICE) != 0) {
            return;
        }
        const int value = statue->service();
        if (value < min_service_value) {
            min_service_value = value;
            best = &b;
        }
    });
    return best;
}

int building_bricklayers_guild::max_active_bricklayers() const {
    const int pct = worker_percentage();
    for (const auto& tier : current_params().staff_tiers) {
        if (pct >= tier.percent) {
            return tier.figures;
        }
    }
    return 0;
}

int building_bricklayers_guild::bricklayers_out() const {
    int count = 0;
    for (int i = 0; i < MAX_FIGURES; i++) {
        figure* f = figure_get(i);
        const bool counted = f->state == FIGURE_STATE_ALIVE || f->state == FIGURE_STATE_DYING;
        if (counted && f->type == FIGURE_BRICKLAYER && f->has_home(&base)) {
            count++;
        }
    }
    return count;
}

bool building_bricklayers_guild::can_spawn_bricklayer() const {
    return bricklayers_out() < max_active_bricklayers();
}

void building_bricklayers_guild::spawn_figure() {
    check_labor_problem();
    if (!base.has_road_access) {
        return;
    }

    common_spawn_labor_seeker(current_params().min_houses_coverage);

    if (!can_spawn_bricklayer()) {
        return;
    }
    base.figure_spawn_delay = 0;

    figure *f = create_roaming_figure(FIGURE_BRICKLAYER, (e_figure_action)ACTION_0_BRICKLAYER_ROAM, BUILDING_SLOT_SERVICE);
    if (!f || !f->id) {
        return;
    }

    f->roam_length = 0;
    f->wait_ticks = 0;
    base.progress = 0;
}

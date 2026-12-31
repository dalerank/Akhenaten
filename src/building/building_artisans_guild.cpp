#include "building_artisans_guild.h"
#include "city/city_buildings.h"

#include "building/monument_royal_tomb.h"
#include "building/monuments.h"
#include "city/city.h"
#include "city/city_figures.h"
#include "figure/figure.h"
#include "game/resource.h"
#include "core/config_registry.h"
#include "das/das_vm.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_artisans_guild);

building* building_artisans_guild::find_monument_task(e_resource material) {
    // OG find_tomb_artisan_task: clay (the guild's second_input_stock, OG "paint task") is chamber
    // stage 2, paint (loads_stored, OG "lamp task") is stage 3.
    const int stage = (material == RESOURCE_CLAY) ? 2 : (material == RESOURCE_PAINT) ? 3 : -1;
    if (stage < 0) {
        return nullptr;
    }
    if (building_royal_tomb* part = building_royal_tomb::find_artisan_work(stage)) {
        return &part->base;
    }
    // Not OG: the Enhanced sphinx painting stage also takes artisans.
    return buildings_valid_first([&](building& b) {
        if (!b.is_main() || !b.is_monument()) {
            return false;
        }
        auto *m = b.dcast_monument();
        return m && m->is_unfinished() && m->need_artisan_with(material);
    });
}

int building_artisans_guild::max_active_artisans() const {
    const int pct = worker_percentage();
    if (pct >= 100) {
        return 4;
    }
    if (pct >= 75) {
        return 3;
    }
    if (pct >= 50) {
        return 2;
    }
    if (pct >= 25) {
        return 1;
    }
    return 0;
}

int building_artisans_guild::artisans_out() const {
    int count = 0;
    for (int i = 0; i < MAX_FIGURES; i++) {
        figure* f = figure_get(i);
        const bool counted = f->state == FIGURE_STATE_ALIVE || f->state == FIGURE_STATE_DYING;
        if (counted && f->type == FIGURE_TOMB_ARTISAN && f->has_home(&base)) {
            count++;
        }
    }
    return count;
}

bool building_artisans_guild::can_spawn_tomb_artisan() const {
    return artisans_out() < max_active_artisans();
}

void building_artisans_guild::update_animation() {
    building_guild::update_animation();
    // OG animation_offset: a workshop-like guild animates only with paint (its first input) in stock.
    base.play_animation = base.play_animation && stored_amount(RESOURCE_PAINT) > 0;
}

void building_artisans_guild::spawn_figure() {
    check_labor_problem();
    if (!base.has_road_access) {
        return;
    }

    common_spawn_labor_seeker(current_params().min_houses_coverage);

    if (!can_spawn_tomb_artisan()) {
        return;
    }
    base.figure_spawn_delay = 0;

    figure* f
      = create_roaming_figure(FIGURE_TOMB_ARTISAN, (e_figure_action)ACTION_12_TOMB_ARTISAN_ROAM, BUILDING_SLOT_SERVICE);
    if (!f->id) {
        return;
    }

    f->roam_length = 0;
    f->wait_ticks = 0;
    base.progress = 0;
    das_vm().script_call("send_tomb_artisan", {bvariant((int32_t)f->id)});
}

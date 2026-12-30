#include "figure_bedouin.h"

#include "core/profiler.h"
#include "figure/formation.h"
#include "core/config_registry.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_bedouin)

void figure_bedouin::figure_action() {
    OZZY_PROFILER_FUNCTION();

    const formation* m = formations().get(base.formation_id);
    if (m && m->is_herd) {
        poof();
        return;
    }

    figure_enemy_fast_sword::figure_action();
}

int figure_bedouin::enemy_walk_ticks() {
    auto& d = runtime_data();
    const auto& cycle = current_params().move_cycle;
    if (cycle.empty()) {
        return 0;
    }
    if (d.move_counter >= cycle.size()) {
        d.move_counter = 0;
    }
    return cycle[d.move_counter++];
}

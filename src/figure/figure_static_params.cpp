#include "figure/figure_static_params.h"

#include "das/das_vm.h"

static std::array<const figure_static_params *, FIGURE_MAX> figure_impl_params;

void figure_static_params::set(e_figure_type e, const figure_static_params &p) {
    figure_impl_params[e] = &p;
}

const figure_static_params &figure_static_params::get(e_figure_type e) {
    const auto* cfg = figure_impl_params[e];
    return (!cfg ? figure_static_params::dummy : *cfg);
}

figure_static_params &figure_static_params::ref(e_figure_type e) {
    auto *cfg = figure_impl_params[e];
    assert(cfg);
    return *const_cast<figure_static_params*>(cfg);
}

figure_config_model& figure_static_params::config_model(e_figure_type e) {
    static std::array<figure_config_model, FIGURE_MAX> models;
    return models[e];
}

bool figure_static_params::has_das_config(e_figure_type e) {
    return das_vm().has_figure_config(e);
}

void figure_static_params::load_das_config(e_figure_type e, figure_static_params& params) {
    das_vm().figure_config(e, params);
}

figure_static_params figure_static_params::dummy;
void figure_static_params::script_loaded() {
    for (auto& [key, anim] : animations.data) {
        anim.loaded();
    }
    animations.initialize();
}

void figure_static_params::initialize() {
    assert(animations.data.size() > 0);

    if (speed_mult == 0) speed_mult = 1;
    if (max_damage == 0) max_damage = 100;
    if (corpse_time_delay == 0)
        corpse_time_delay = FIGURE_CORPSE_TICKS;
}

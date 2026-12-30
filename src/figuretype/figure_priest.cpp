#include "figure_priest.h"

#include "building/building.h"
#include "core/config_registry.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_priest);

figure_priest::god_params& figure_priest::static_params::add_god(const xstring& config) {
    god_params& p = gods.emplace_back();
    (figure_static_params&)p = (const figure_static_params&)*this;
    p.animations.data.clear();
    p.config = config;
    p.name = p.config.c_str();
    return p;
}

void figure_priest::static_params::archive_init() {
    for (god_params& p : gods) {
        p.script_loaded();
        p.initialize();
    }
}

const figure_priest::god_params* figure_priest::god_of(const building* temple) {
    if (!temple) {
        return nullptr;
    }
    for (const god_params& p : current_params().gods) {
        if (std::find(p.temples.begin(), p.temples.end(), temple->type) != p.temples.end()) {
            return &p;
        }
    }
    return nullptr;
}

const figure_priest::god_params* figure_priest::god() const {
    return god_of(home());
}

const figure_impl::static_params& figure_priest::params() const {
    const god_params* p = god();
    if (p) {
        return *p;
    }
    return current_params();
}

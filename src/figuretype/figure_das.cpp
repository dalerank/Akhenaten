#include "figure_das.h"

#include "core/log.h"
#include "core/config_registry.h"

#include <map>

static_assert(sizeof(figure_das) == sizeof(figure_impl), "figure_das contains extra data");
static_assert(sizeof(figure_das_animal) == sizeof(figure_impl), "figure_das_animal contains extra data");

static figures::FigureCtorIterator figure_das_ctor(&figure_das::create);

ANK_DECLARE_CONFIG_ITERATOR(config_load_figure_das);
void config_load_figure_das() {
    figure_das::load_params();
}

bool figure_das::is_type(e_figure_type type) {
    return das_vm().has_figure_config(type) && !figure_static_params::config_model(type).has_class;
}

figure_impl* figure_das::create(e_figure_type type, figure& f) {
    if (!is_type(type)) {
        return nullptr;
    }
    if (das_vm().figure_derives(type, "Animal")) {
        return f.acquire_impl<figure_das_animal>();
    }
    return f.acquire_impl<figure_das>();
}

void figure_das::load_params() {
    struct das_params_t {
        bstring128 name;
        figure_static_params params;
    };
    static std::map<e_figure_type, das_params_t> all;

    for (int i = FIGURE_NONE + 1; i < FIGURE_MAX; i++) {
        const e_figure_type type = (e_figure_type)i;
        if (!is_type(type)) {
            continue;
        }

        das_params_t& das = all[type];
        das.name = e_figure_type_tokens.name(type);
        das.name.tolower();
        das.params = figure_static_params{};
        das.params.name = das.name.c_str();
        das.params.ftype = type;
        das_vm().figure_config(type, das.params);
        das.params.script_loaded();
        das.params.initialize();
        figure_static_params::set(type, das.params);
    }
}

void figure_das_animal::herd_moved() {
    if (!das_vm().figure_call(DAS_FIGURE_HERD_MOVED, base)) {
        figure_animal::herd_moved();
    }
}

void figure_das_animal::herd_rest() {
    if (!das_vm().figure_call(DAS_FIGURE_HERD_REST, base)) {
        figure_animal::herd_rest();
    }
}

void figure_das_animal::herd_scare() {
    if (!das_vm().figure_call(DAS_FIGURE_HERD_SCARE, base)) {
        figure_animal::herd_scare();
    }
}

void figure_das_animal::moveto(tile2i tile) {
    base.destination_tile = tile;
    if (!das_vm().figure_call(DAS_FIGURE_MOVE_TO, base)) {
        figure_animal::moveto(tile);
    }
}

void figure_das_animal::start_raid(int days) {
    das_vm().figure_call(DAS_FIGURE_START_RAID, base, days);
}

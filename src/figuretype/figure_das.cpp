#include "figure_das.h"

#include "core/log.h"
#include "core/profiler.h"
#include "das/das_vm.h"
#include "js/js_register.h"

#include <map>

static_assert(sizeof(figure_das) == sizeof(figure_impl), "figure_das contains extra data");

static figures::FigureCtorIterator figure_das_ctor(&figure_das::create);

ANK_DECLARE_CONFIG_ITERATOR(config_load_figure_das);
void config_load_figure_das() {
    figure_das::load_params();
}

figure_impl* figure_das::create(e_figure_type type, figure& f) {
    return das_vm().has_figure(type) ? f.acquire_impl<figure_das>() : nullptr;
}

void figure_das::load_params() {
    struct das_params_t {
        bstring128 name;
        figure_static_params params;
    };
    static std::map<e_figure_type, das_params_t> all;

    for (int i = FIGURE_NONE + 1; i < FIGURE_MAX; i++) {
        const e_figure_type type = (e_figure_type)i;
        if (!das_vm().has_figure(type)) {
            continue;
        }

        das_params_t& das = all[type];
        das.name = e_figure_type_tokens.name(type);
        das.name.tolower();
        das.params = figure_static_params{};
        das.params.name = das.name.c_str();
        das.params.ftype = type;
        if (das_vm().figure_config(type, das.params)) {
            das.params.script_loaded();
            das.params.initialize();
        } else {
            logs::error("[das] no config for %s", das.name.c_str());
        }
        figure_static_params::set(type, das.params);
    }
}

void figure_das::on_create() {
    figure_animal::on_create();
    das_vm().figure_call(DAS_FIGURE_CREATE, base);
}

void figure_das::on_post_load() {
    if (!das_vm().figure_call(DAS_FIGURE_POST_LOAD, base)) {
        figure_animal::on_post_load();
    }
}

void figure_das::before_poof() {
    figure_animal::before_poof();
    das_vm().figure_call(DAS_FIGURE_BEFORE_POOF, base);
}

void figure_das::update_day() {
    figure_animal::update_day();
    das_vm().figure_call(DAS_FIGURE_UPDATE_DAY, base);
}

void figure_das::figure_action() {
    OZZY_PROFILER_FUNCTION();
    das_vm().figure_call(DAS_FIGURE_ACTION, base);
}

void figure_das::update_animation() {
    if (!das_vm().figure_call(DAS_FIGURE_ANIMATION, base)) {
        figure_animal::update_animation();
    }
}

void figure_das::main_image_update() {
    if (!das_vm().figure_call(DAS_FIGURE_IMAGE, base)) {
        figure_animal::main_image_update();
    }
}

void figure_das::acquire_attack() {
    if (!das_vm().figure_call(DAS_FIGURE_ACQUIRE_ATTACK, base)) {
        figure_animal::acquire_attack();
    }
}

void figure_das::herd_moved() {
    if (!das_vm().figure_call(DAS_FIGURE_HERD_MOVED, base)) {
        figure_animal::herd_moved();
    }
}

void figure_das::herd_rest() {
    if (!das_vm().figure_call(DAS_FIGURE_HERD_REST, base)) {
        figure_animal::herd_rest();
    }
}

void figure_das::moveto(tile2i tile) {
    base.destination_tile = tile;
    if (!das_vm().figure_call(DAS_FIGURE_MOVE_TO, base)) {
        figure_animal::moveto(tile);
    }
}

void figure_das::start_raid(int days) {
    das_vm().figure_call(DAS_FIGURE_START_RAID, base, days);
}

void figure_das::apply_damage(int hit_dmg, figure_id attacker_id) {
    figure_animal::apply_damage(hit_dmg, attacker_id);
    das_vm().figure_call(DAS_FIGURE_DAMAGED, base, hit_dmg);
}

void figure_das::herd_scare() {
    if (!das_vm().figure_call(DAS_FIGURE_HERD_SCARE, base)) {
        figure_animal::herd_scare();
    }
}

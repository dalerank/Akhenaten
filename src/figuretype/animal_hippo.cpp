#include "animal_hippo.h"

#include "core/profiler.h"
#include "das/das_vm.h"
#include "js/js_register.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_hippo);

void figure_hippo::static_params::archive_init() {
    verify_no_crash(rest_base_ticks > 0);
    verify_no_crash(rest_random_ticks > 0);
    verify_no_crash(no_tile_wait_ticks > 0);
    verify_no_crash(dying_ticks > 0);
    verify_no_crash(hunt_delay > 0);
    verify_no_crash(hunt_radius > 0);
    verify_no_crash(chase_ticks_per_ring > 0);
    verify_no_crash(animate_ticks > 0);
    verify_no_crash(after_hunt_ticks > 0);
    verify_no_crash(choice_idle.size() == 4);
    verify_no_crash(choice_in_water.size() == 4);
    verify_no_crash(choice_animating.size() == 4);
    verify_no_crash(choice_other.size() == 4);
}

void figure_hippo::on_create() {
    figure_animal::on_create();
    das_vm().figure_call(DAS_FIGURE_CREATE, base);
}

void figure_hippo::on_post_load() {
    das_vm().figure_call(DAS_FIGURE_POST_LOAD, base);
}

void figure_hippo::figure_action() {
    OZZY_PROFILER_FUNCTION();
    das_vm().figure_call(DAS_FIGURE_ACTION, base);
}

void figure_hippo::update_animation() {
    das_vm().figure_call(DAS_FIGURE_ANIMATION, base);
}

void figure_hippo::main_image_update() {
    das_vm().figure_call(DAS_FIGURE_IMAGE, base);
}

void figure_hippo::acquire_attack() {
    base.set_flag(e_figure_flag_inattack);
}

void figure_hippo::herd_moved() {
    das_vm().figure_call(DAS_FIGURE_HERD_MOVED, base);
}

void figure_hippo::herd_rest() {
    das_vm().figure_call(DAS_FIGURE_HERD_REST, base);
}

void figure_hippo::moveto(tile2i tile) {
    base.destination_tile = tile;
    das_vm().figure_call(DAS_FIGURE_MOVE_TO, base);
}

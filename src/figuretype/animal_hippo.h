#pragma once

#include "core/svector.h"
#include "figure_animal.h"

class figure_hippo : public figure_animal {
public:
    FIGURE_METAINFO(FIGURE_HIPPO, figure_hippo)
    figure_hippo(figure *f) : figure_animal(f) {}
    virtual figure_hippo *dcast_hippo() override { return this; }

    struct static_params : public figure_static_params {
        uint16_t rest_base_ticks;
        uint16_t rest_random_ticks;
        uint16_t no_tile_wait_ticks;
        uint16_t dying_ticks;
        uint16_t hunt_delay;
        uint16_t hunt_radius;
        uint16_t chase_ticks_per_ring;
        uint16_t animate_ticks;
        uint16_t after_hunt_ticks;
        svector<uint8_t, 4> choice_idle;
        svector<uint8_t, 4> choice_in_water;
        svector<uint8_t, 4> choice_animating;
        svector<uint8_t, 4> choice_other;
        svector<e_figure_type, 16> forbidden_prey;

        void archive_init();
    } FIGURE_STATIC_DATA_T;

    struct runtime_data_t {
        uint8_t hunt_ticks;
        uint8_t anim_tick;
        uint8_t frame_count;
        uint8_t frame_advanced;
    } FIGURE_RUNTIME_DATA_T;

    virtual void on_create() override;
    virtual void on_post_load() override;
    virtual void figure_action() override;
    virtual void update_animation() override;
    virtual void main_image_update() override;
    virtual void acquire_attack() override;

    virtual void herd_moved() override;
    virtual void herd_rest() override;
    virtual void moveto(tile2i tile) override;

    virtual e_minimap_figure_color minimap_color() const override { return FIGURE_COLOR_ANIMAL; }
};

ANK_CONFIG_STRUCT(figure_hippo::static_params,
    rest_base_ticks, rest_random_ticks, no_tile_wait_ticks, dying_ticks,
    hunt_delay, hunt_radius, chase_ticks_per_ring, animate_ticks, after_hunt_ticks,
    choice_idle, choice_in_water, choice_animating, choice_other,
    forbidden_prey)

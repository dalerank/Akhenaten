#pragma once

#include "figure_animal.h"

class figure_das : public figure_animal {
public:
    figure_das(figure* f) : figure_animal(f) {}

    virtual void on_create() override;
    virtual void on_post_load() override;
    virtual void before_poof() override;
    virtual void update_day() override;
    virtual void figure_action() override;
    virtual void update_animation() override;
    virtual void main_image_update() override;
    virtual void acquire_attack() override;
    virtual void apply_damage(int hit_dmg, figure_id attacker_id) override;

    virtual void herd_moved() override;
    virtual void herd_rest() override;
    virtual void herd_scare() override;
    virtual void moveto(tile2i tile) override;
    virtual void start_raid(int days) override;

    virtual e_minimap_figure_color minimap_color() const override { return FIGURE_COLOR_ANIMAL; }

    static figure_impl* create(e_figure_type type, figure& f);
    static void load_params();
};

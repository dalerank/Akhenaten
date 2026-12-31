#pragma once

#include "core/profiler.h"
#include "das/das_vm.h"
#include "figure_animal.h"

template <typename Base>
class figure_das_hooks : public Base {
public:
    figure_das_hooks(figure* f) : Base(f) {}

    virtual void on_create() override {
        Base::on_create();
        das_vm().figure_call(DAS_FIGURE_CREATE, this->base);
    }

    virtual void on_destroy() override {
        Base::on_destroy();
        das_vm().figure_call(DAS_FIGURE_DESTROY, this->base);
    }

    virtual void kill() override {
        if (!das_vm().figure_call(DAS_FIGURE_KILL, this->base)) {
            Base::kill();
        }
    }

    virtual void on_post_load() override {
        if (!das_vm().figure_call(DAS_FIGURE_POST_LOAD, this->base)) {
            Base::on_post_load();
        }
    }

    virtual void before_poof() override {
        Base::before_poof();
        das_vm().figure_call(DAS_FIGURE_BEFORE_POOF, this->base);
    }

    virtual void update_day() override {
        Base::update_day();
        das_vm().figure_call(DAS_FIGURE_UPDATE_DAY, this->base);
    }

    virtual void figure_before_action() override { das_vm().figure_call(DAS_FIGURE_BEFORE_ACTION, this->base); }

    virtual void figure_roaming_action() override {
        if (!das_vm().figure_call(DAS_FIGURE_ROAMING, this->base)) {
            Base::figure_roaming_action();
        }
    }

    virtual void figure_dying_action() override {
        if (!das_vm().figure_call(DAS_FIGURE_DYING, this->base)) {
            Base::figure_dying_action();
        }
    }

    virtual void figure_action() override {
        const auto& p = this->params();
        if (p.flight_ticks > 0) {
            const e_flight_step step = this->base.fly_cross_country(p.flight_speed, p.flight_ticks);
            if (step != FLIGHT_STEP_FLYING) {
                das_vm().figure_call(DAS_FIGURE_FLIGHT, this->base, step);
            }
            return;
        }

        OZZY_PROFILER_FUNCTION();
        das_vm().figure_call(DAS_FIGURE_ACTION, this->base);
    }

    virtual int provide_service() override {
        int32_t houses = 0;
        das_vm().figure_call_int(DAS_FIGURE_PROVIDE_SERVICE, this->base, houses);
        return houses;
    }

    virtual void update_animation() override {
        if (!das_vm().figure_call(DAS_FIGURE_ANIMATION, this->base)) {
            Base::update_animation();
        }
    }

    virtual void start_animation() override {
        if (!das_vm().figure_call(DAS_FIGURE_START_ANIMATION, this->base)) {
            Base::start_animation();
        }
    }

    virtual void main_image_update() override {
        if (!das_vm().figure_call(DAS_FIGURE_IMAGE, this->base)) {
            Base::main_image_update();
        }
    }

    virtual void acquire_attack() override {
        if (!das_vm().figure_call(DAS_FIGURE_ACQUIRE_ATTACK, this->base)) {
            Base::acquire_attack();
        }
    }

    virtual void apply_damage(int hit_dmg, figure_id attacker_id) override {
        Base::apply_damage(hit_dmg, attacker_id);
        das_vm().figure_call(DAS_FIGURE_DAMAGED, this->base, hit_dmg);
    }
};

class figure_das : public figure_das_hooks<figure_impl> {
public:
    figure_das(figure* f) : figure_das_hooks(f) {}

    static bool is_type(e_figure_type type);
    static figure_impl* create(e_figure_type type, figure& f);
    static void load_params();
};

class figure_das_animal : public figure_das_hooks<figure_animal> {
public:
    figure_das_animal(figure* f) : figure_das_hooks(f) {}

    virtual void herd_moved() override;
    virtual void herd_rest() override;
    virtual void herd_scare() override;
    virtual void moveto(tile2i tile) override;
    virtual void start_raid(int days) override;

    virtual e_minimap_figure_color minimap_color() const override { return FIGURE_COLOR_ANIMAL; }
};

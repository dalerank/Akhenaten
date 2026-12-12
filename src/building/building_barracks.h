#pragma once

#include "building/building.h"
#include "figure/formation.h"
#include "window/window_building_info.h"

class buffer;

enum e_barracks_priority {
    PRIORITY_TOWER = 0,
    PRIORITY_FORT = 1,
};

class building_recruiter : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_RECRUITER, building_recruiter, building_impl)
    virtual building_recruiter *dcast_recruiter() override { return this; }

    struct static_params : public building_static_params {
        virtual bool is_unique_building() const override;
    } BUILDING_STATIC_DATA_T;

    struct runtime_data_t {
        uint8_t priority;
    } BUILDING_RUNTIME_DATA_T;

    virtual void on_create(int orientation) override;
    virtual void on_post_load() override;
    virtual void spawn_figure() override;
    virtual void update_count() const override;
    virtual void bind_dynamic(io_buffer* iob) override;

    int get_priority();
    void set_priority(int v);
    bool create_tower_sentry();
    bool create_soldier();
    formation_id get_closest_batalion_needing_soldiers();

private:
    static int city_military_training_bonus(int academy_id);
    static bool building_is_military_academy(e_building_type type);
    static int get_closest_military_academy(building* fort);
    static int formation_soldier_count(const formation* m);
    static void formation_apply_recruit_experience(formation* recruiting, int academy_id);
};
ANK_CONFIG_STRUCT(building_recruiter::static_params, meta)
ANK_CONFIG_PROPERTY(building_recruiter::runtime_data_t, priority)

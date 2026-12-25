#pragma once

#include "building/building.h"

class building_industry : public building_impl {
public:
    using inherited = building_impl;

    building_industry(building &b) : building_impl(b) {}
    virtual building_industry *dcast_industry() override { return this; }

    struct runtime_data_t : public no_copy_assignment {
        bool spawned_worker_this_month;
        uint8_t max_gatheres;
        uint8_t water_stored;
        uint8_t unk_b[9];
        uint8_t unk_c[13];
        uint8_t produce_multiplier;
        //bool has_raw_materials;
        uint8_t unk_6[5];
        short reserved_id_13;
        uint8_t unk_40[40];
        uint8_t unk_12[10];
        e_figure_type processed_figure;
    } BUILDING_RUNTIME_DATA_T;

    virtual void produce_uptick_per_day();
    virtual void base_produce_uptick_per_day();

    virtual void update_preproduction();
    virtual void update_production();
    virtual void base_update_production();
    virtual void production_started() { /*do nothing*/ }

    short cycle_progress_max() const;
    short input_load(e_resource r) const;
    bool has_inputs() const;
    void start_new_production();
    virtual short input_consumed(e_resource r) const;
    short base_input_consumed(e_resource r) const;

    virtual void bind_dynamic(io_buffer* iob) override;
    virtual void on_create(int orientation) override;
    virtual void base_on_create(int orientation) override;
    virtual int stored_amount(e_resource) const override;
    virtual void spawn_figure() override;
    virtual void base_spawn_figure() override;
    virtual void update_count() const override;
    virtual void base_update_count() const override;
    virtual void update_day() override;
    virtual void base_update_day() override;
    virtual void update_animation() override;
    virtual void base_update_animation() override;
};
ANK_CONFIG_PROPERTY(building_industry::runtime_data_t, spawned_worker_this_month, max_gatheres, water_stored, produce_multiplier, processed_figure)

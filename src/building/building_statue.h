#pragma once

#include "building/building.h"

class building_statue : public building_impl {
public:
    using inherited = building_impl;

    building_statue(building &b) : building_impl(b) {}
    virtual building_statue *dcast_statue() override { return this; }

    struct runtime_data_t {
        uint8_t variant;
        uint8_t statue_offset;
        uint8_t temple_complex_upgrades;
        uint8_t resources_pct[RESOURCES_MAX];
        uint8_t service;
        uint8_t upgrades;
    } BUILDING_RUNTIME_DATA_T;

    virtual void bind_dynamic(io_buffer* iob) override;
    virtual void add_workers(figure_id fid) override;

    uint8_t service() const { return runtime_data().service; }
    void set_service(uint8_t v) { runtime_data().service = v; }
    static bool guild_service_enabled();
};
ANK_CONFIG_PROPERTY(building_statue::runtime_data_t, variant)

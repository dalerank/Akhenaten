#pragma once

#include "building/building.h"

class building_recruiter : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_RECRUITER, building_recruiter, building_impl)
    virtual building_recruiter *dcast_recruiter() override { return this; }

    struct runtime_data_t {
        uint8_t priority;
    } BUILDING_RUNTIME_DATA_T;

    virtual void bind_dynamic(io_buffer* iob) override;

    int get_priority();
    void set_priority(int v);
};
ANK_CONFIG_PROPERTY(building_recruiter::runtime_data_t, priority)

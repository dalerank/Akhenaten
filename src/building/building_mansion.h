#pragma once

#include "building/building.h"

class building_mansion : public building_impl {
public:
    using inherited = building_impl;

    building_mansion(building &b) : building_impl(b) {}

    struct runtime_data_t {
        int32_t personal_savings_storage;
    } BUILDING_RUNTIME_DATA_T;

    virtual void bind_dynamic(io_buffer* iob) override;
};
ANK_CONFIG_PROPERTY(building_mansion::runtime_data_t, personal_savings_storage)

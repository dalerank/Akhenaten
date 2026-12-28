#pragma once

#include "building/building_wharf.h"

class building_fishing_wharf : public building_wharf {
public:
    BUILDING_METAINFO(BUILDING_FISHING_WHARF, building_fishing_wharf, building_wharf)

    virtual building_fishing_wharf *dcast_fishing_wharf() override { return this; }

    struct static_params : public building_static_params {
        uint16_t max_storage;
        uint8_t wait_time_multiplier;
        uint8_t wait_time_base;
    } BUILDING_STATIC_DATA_T;

    virtual void bind_dynamic(io_buffer* iob) override;
    virtual water_access_tiles get_water_access_tiles() const override;
};

ANK_CONFIG_STRUCT(building_fishing_wharf::static_params, max_storage, wait_time_multiplier, wait_time_base)

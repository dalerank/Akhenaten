#pragma once

#include "building/building_wharf.h"

class building_fishing_wharf : public building_wharf {
public:
    BUILDING_METAINFO(BUILDING_FISHING_WHARF, building_fishing_wharf, building_wharf)

    virtual building_fishing_wharf *dcast_fishing_wharf() override { return this; }

    virtual void bind_dynamic(io_buffer* iob) override;
    virtual water_access_tiles get_water_access_tiles() const override;
};

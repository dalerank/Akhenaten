#pragma once

#include "building/building.h"

class building_mortuary : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_MORTUARY, building_mortuary, building_impl)

    using static_params = building_impl::static_params;
    BUILDING_STATIC_DATA_T

    struct runtime_data_t : public no_copy_assignment {
        int residents_served_this_month;
        int residents_served_this_year;
        int total_residents_served;
        int months_active;
    } BUILDING_RUNTIME_DATA_T;

    virtual building_mortuary *dcast_mortuary() override { return this; }

    virtual void update_month() override;
    virtual void update_year() override;
    virtual e_overlay get_overlay() const override { return OVERLAY_MORTUARY; }
    virtual int animation_speed(int speed) const override { return 3; }
    virtual void update_count() const override;
};
ANK_CONFIG_PROPERTY(building_mortuary::runtime_data_t, residents_served_this_month, residents_served_this_year, total_residents_served, months_active)


#pragma once

#include "building/building_entertainment.h"

class building_juggler_school : public building_entertainment {
public:
    BUILDING_METAINFO(BUILDING_JUGGLER_SCHOOL, building_juggler_school, building_entertainment)

    virtual building_juggler_school* dcast_juggler_school() override { return this; }
};

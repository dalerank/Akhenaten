#include "building_house.h"
#include "building/building.h"
#include "building/building_house_model.h"
#include "city/city.h"
#include "game/resource.h"
#include "grid/building.h"
#include "grid/grid.h"
#include "core/script_native.h"
#include "core/profiler.h"
#include "core/bstring.h"

#include <cstdio>

static building_house* house_from_bid(int bid) {
    building* b = building_get(bid);
    return b ? b->dcast_house() : nullptr;
}

std::optional<bvariant> __house_model_property(int level, pcstr property) {
    return archive_helper::get(building_house::get_model(level), xstring(property), true);
}
ANK_FUNCTION(__house_model_property)

#include "building_mortuary.h"
#include "city/city_health.h"
BUILDING_RUNTIME_DATA_IMPL(building_mortuary)


#include "building/building_house.h"
#include "city/object_info.h"
#include "game/resource.h"
#include "io/gamefiles/lang.h"
#include "game/game_config.h"
#include "city/city.h"
#include "city/city_resource.h"
#include "js/js_register.h"
#include <iostream>

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_mortuary);

void building_mortuary::update_count() const {
    building_impl::update_count();
    city_health().add_mortuary_workers(num_workers());
}

void building_mortuary::update_month() {
    building_impl::update_month();

    auto &data = runtime_data();

    // Update statistics
    if (data.residents_served_this_month > 0) {
        data.months_active++;
    }
    data.total_residents_served += data.residents_served_this_month;
    data.residents_served_this_year += data.residents_served_this_month;

    // Reset monthly counter
    data.residents_served_this_month = 0;
}

void building_mortuary::update_year() {
    building_impl::update_year();
    runtime_data().residents_served_this_year = 0;
}
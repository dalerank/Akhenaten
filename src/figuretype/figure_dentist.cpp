#include "figuretype/figure_dentist.h"

#include "figure/service.h"
#include "building/building_house.h"
#include "city/city.h"
#include "city/city_buildings.h"
#include "game/game_config.h"
#include "js/js_register.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_dentist);

struct dentist_data_t {
    int residents_served_this_month;
};

static dentist_data_t* dentist_data_of(building* b) {
    return b->type == BUILDING_DENTIST ? (dentist_data_t*)b->runtime_data : nullptr;
}

void figure_dentist::figure_action() {
    if (!game_features::gameplay_change_dentist_toothache.to_bool()) {
        return;
    }

    switch (action_state()) {
    case ACTION_125_DENTIST_ROAMING:
        {
            building_id noble_house_id = find_noble_house_with_bad_teeth();
            if (noble_house_id > 0) {
                set_destination(noble_house_id);
                advance_action(ACTION_64_DENTIST_GOING_TO_NOBLE_HOUSE);
            }
        }
        break;

    case ACTION_64_DENTIST_GOING_TO_NOBLE_HOUSE:
        {
            building *dest = destination();
            if (!dest || !dest->is_valid()) {
                advance_action(ACTION_125_ROAMER_ROAMING);
                break;
            }

            auto house = dest->dcast_house();
            if (!house || !house->is_nobles() || house->runtime_data().nobles_with_bad_teeth == 0) {
                advance_action(ACTION_125_ROAMER_ROAMING);
                break;
            }

            if (do_gotobuilding(dest, true, TERRAIN_USAGE_ROADS, ACTION_65_DENTIST_TREATING_NOBLES)) {
                // threating
            }
        }
        break;

    case ACTION_65_DENTIST_TREATING_NOBLES:
        {
            building *dest = destination();
            if (!dest || !dest->is_valid()) {
                advance_action(ACTION_125_ROAMER_ROAMING);
                break;
            }

            auto house = dest->dcast_house();
            if (house && house->is_nobles()) {
                treat_nobles_in_house(house);
            }

            advance_action(ACTION_125_ROAMER_ROAMING);
        }
        break;
    }
}

void figure_dentist::figure_before_action() {
    auto b = home();
    if (b->state != BUILDING_STATE_VALID || !b->has_figure(0, id())) {
        poof();
    }
}

building_id figure_dentist::find_noble_house_with_bad_teeth() {
    building *home_building = home();
    if (!home_building || !home_building->is_valid()) {
        return 0;
    }

    return city_buildings().closest_route(
      *home_building,
      [](building& b) {
          auto house = b.dcast_house();
          if (!house || !house->is_nobles() || house->house_population() <= 0) {
              return false;
          }
          return house->runtime_data().nobles_with_bad_teeth > 0;
      },
      [](building& b) {
          auto house = b.dcast_house();
          if (!house) {
              return 0;
          }
          return 100 - (house->runtime_data().nobles_with_bad_teeth * 10);
      });
}

void figure_dentist::treat_nobles_in_house(building_house *house) {
    if (!house || !house->is_nobles() || house->house_population() <= 0) {
        return;
    }

    building *dentist_building = home();
    if (!dentist_building) {
        return;
    }

    dentist_data_t* dentist = dentist_data_of(dentist_building);
    if (!dentist) {
        return;
    }

    dentist_data_t& dentist_data = *dentist;
    const auto& params = dentist_building->params();

    const bool capped = game_features::gameplay_change_dentist_service_cap.to_bool();
    if (capped && dentist_data.residents_served_this_month >= params.max_serve_clients) {
        return;
    }

    int house_population = house->house_population();

    auto &housed = house->runtime_data();
    housed.dentist = MAX_COVERAGE;
    dentist_data.residents_served_this_month += house_population;

    if (housed.nobles_with_bad_teeth > 0) {
        housed.nobles_with_bad_teeth--;
    }
}

int figure_dentist::provide_service() {
    if (!game_features::gameplay_change_dentist_service_cap.to_bool()) {
        int houses = 0;
        map_grid_area_foreach(map_grid_get_area(tile(), 1, 2), [&] (tile2i t) {
            const int bid = map_building_at(t.grid_offset());
            auto house = bid ? building_get(bid)->dcast_house() : nullptr;
            if (house && house->house_population() > 0) {
                house->runtime_data().dentist = MAX_COVERAGE;
                houses++;
            }
        });
        return houses;
    }

    building *dentist_building = home();
    if (!dentist_building) {
        return 0;
    }

    dentist_data_t* dentist = dentist_data_of(dentist_building);
    if (!dentist) {
        return 0;
    }

    dentist_data_t& dentist_data = *dentist;
    const auto& params = dentist_building->params();

    // Check if already served max_serve_clients residents this month
    if (dentist_data.residents_served_this_month >= params.max_serve_clients) {
        return 0;
    }

    int houses_serviced = figure_provide_culture(tile(), &base, [&] (building* b, figure *f) {
        auto house = b->dcast_house();
        if (!house || house->house_population() <= 0) {
            return;
        }

        auto &housed = house->runtime_data();

        if (housed.dentist < MAX_COVERAGE / 2) {
            int house_population = house->house_population();
            dentist_data.residents_served_this_month += house_population;
            housed.dentist = MAX_COVERAGE;
        }
    });
    return houses_serviced;
}

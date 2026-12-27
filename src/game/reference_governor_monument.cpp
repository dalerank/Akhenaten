#include "game/reference_governor.h"

#include "building/building.h"
#include "building/building_static_params.h"
#include "building/monuments.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "city/city_population.h"
#include "city/ratings.h"
#include "empire/empire.h"
#include "game/governor_journal.h"
#include "game/reference_playthrough.h"
#include "scenario/scenario.h"

building* reference_governor_t::unfinished_monument() {
    building* site = nullptr;
    buildings_valid_do([&](building& b) {
        building_monument* monument = b.dcast_monument();
        if (!site && monument && b.main() == &b && monument->is_unfinished()) {
            site = &b;
        }
    });
    return site;
}

bool reference_governor_t::start_monument(reference_playthrough_t& ref) {
    const auto& goal = scenario().win_criteria.monuments;
    if (!goal.target() || city_ratings().monument >= goal.goal) {
        return false;
    }
    for (const e_building_type type : _rules.town.monument.types) {
        if (!scenario().building_allowed(type) || city_building_stats().count_total(type)) {
            continue;
        }
        if (!affordable(type, _rules.town.monument.funds)) {
            return false;
        }
        const vec2i size = ref.site_size(type);
        placement_t wish{
          type, city_center(), _rules.town.monument.radius, _rules.town.monument.link, _rules.town.monument.link_cost};
        governor_ground_t& ground = ground_near(wish.center);
        wish.civic = true;
        wish.door = ref.site_door(type);
        wish.fits = [&ground, size](tile2i tile) {
            for (int i = 0; i < size.x * size.y; ++i) {
                if (!ground.buildable(tile2i(tile.x() + i % size.x, tile.y() + i / size.x))) {
                    return false;
                }
            }
            return true;
        };
        const int bid = place_linked(ref, wish);
        if (!bid) {
            refuse(ref, "monument", type);
            _next_monument_day = _day + _rules.town.monument.retry_days;
            return false;
        }
        const tile2i placed = building_get(bid)->tile;
        report(ref, "monument", "placed %s at %d,%d pop=%d funds=%d", e_building_type_tokens.name(type), placed.x(),
          placed.y(), city_population().current, city_finance().treasury());
        return true;
    }
    return false;
}

bool reference_governor_t::open_material_seller(reference_playthrough_t& ref, building& site) {
    building_monument* monument = site.dcast_monument();
    const governor_trade_t trade(_rules.works);
    for (int r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
        const e_resource resource = (e_resource)r;
        if (governor_trade_t::producers(resource) || sold_to_us(resource)) {
            continue;
        }
        bool needed = false;
        for (int phase = 0; phase < monument->phases() && !needed; ++phase) {
            needed = monument->needs_resource(resource, phase) > 0;
        }
        const int id = needed ? trade.seller(resource) : 0;
        if (id && city_finance().treasury() >= empire().city(id)->cost_to_open + _rules.town.monument.open_funds) {
            return open_partner(ref, id);
        }
    }
    return false;
}

void reference_governor_t::check_monument(reference_playthrough_t& ref) {
    const governor_monument_rules_t& rules = _rules.town.monument;
    if (rules.types.empty() || _day < _next_monument_day || city_population().current < rules.people) {
        return;
    }
    _next_monument_day = _day + rules.days;
    building* site = unfinished_monument();
    if (!site) {
        start_monument(ref);
        return;
    }
    if (open_material_seller(ref, *site)) {
        return;
    }
    for (const governor_monument_crew_t& crew : rules.crew) {
        int standing = 0;
        buildings_valid_do(
          [&](building& b) {
              standing += b.is_main() && calc_maximum_distance(b.tile, site->tile) <= rules.crew_radius;
          },
          crew.building);
        if (standing >= crew.count || city_population().current < crew.people
            || !scenario().building_allowed(crew.building) || !affordable(crew.building, rules.funds)) {
            continue;
        }
        governor_journal().why({{"standing", standing}, {"wanted", crew.count}});
        const placement_t wish{crew.building, site->tile, rules.crew_radius, rules.link, rules.link_cost};
        if (!place_linked(ref, wish)) {
            refuse(ref, "monument", crew.building);
            _next_monument_day = _day + rules.retry_days;
        }
        return;
    }
}

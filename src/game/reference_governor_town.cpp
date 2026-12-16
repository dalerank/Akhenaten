#include "game/reference_governor.h"

#include "building/building_static_params.h"
#include "city/city_finance.h"
#include "game/reference_playthrough.h"
#include "scenario/scenario.h"

#include <algorithm>

bool reference_governor_t::build_road(reference_playthrough_t& ref, const governor_site_t::road_t& road, pcstr reason) {
    if (!road.to.valid() || !ref.enter_build_mode(BUILDING_ROAD)) {
        return false;
    }
    reference_row_t row = {};
    row.x = road.from.x();
    row.y = road.from.y();
    row.x2 = road.to.x();
    row.y2 = road.to.y();
    const xstring err = ref.place_road(row);
    ref.exit_build_mode();
    ref._built_today |= err.empty();
    report(ref, "road", "%s for %s from %d,%d to %d,%d", err.empty() ? "placed" : err.c_str(), reason, row.x, row.y,
      row.x2, row.y2);
    return err.empty();
}

void reference_governor_t::check_street(reference_playthrough_t& ref) {
    if (!_rules.site.street_length || _day < _next_street_day || !_center.valid()) {
        return;
    }
    _next_street_day = _day + _rules.site.retry_days;
    build_road(ref, governor_site_t(_rules.site).side_street(_center), "street");
}

void reference_governor_t::check_income(reference_playthrough_t& ref) {
    const governor_income_t income(_rules.income);
    const tile2i homes = governor_care_t::housing_center();
    if (!homes.valid() || _day < _next_income_day || !income.wanted()) {
        return;
    }
    for (const e_building_type type : _rules.income.sources) {
        if (!scenario().building_allowed(type)) {
            continue;
        }
        const e_building_type palace = governor_income_t::missing_palace(type);
        if (palace != BUILDING_NONE) {
            build_site(ref, palace, homes, _rules.site.housing_radius, _next_income_day, 1);
            return;
        }
        const tile2i source = income.site(type, homes);
        if (source.valid()) {
            build_site(ref, type, source, _rules.place_radius, _next_income_day, _rules.income.days);
            return;
        }
    }
}

void reference_governor_t::check_beauty(reference_playthrough_t& ref) {
    if (!_rules.beauty.radius || _day < _next_beauty_day || city_finance().treasury() < _rules.beauty.funds) {
        return;
    }
    const governor_beauty_t beauty(_rules.beauty);
    if (!beauty.wanted()) {
        return;
    }
    const auto reserved = [&](tile2i tile) { return ref.planned_at(tile); };
    const tile2i homes = governor_care_t::housing_center();
    for (const e_building_type type : _rules.beauty.types) {
        const tile2i tile
          = homes.valid() && scenario().building_allowed(type) ? beauty.site(type, homes, reserved) : tile2i::invalid;
        if (tile.valid()) {
            build_site(ref, type, tile, 0, _next_beauty_day, std::max(1, _rules.beauty.days));
            return;
        }
    }
}

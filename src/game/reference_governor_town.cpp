#include "game/reference_governor.h"

#include "building/building_static_params.h"
#include "city/city_finance.h"
#include "city/city_population.h"
#include "game/governor_journal.h"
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
    governor_journal().placed(BUILDING_ROAD, road.from, err.empty());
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
            const tile2i source
              = _rules.income.palace_radius && _districts.planned() ? income.site(type, homes) : tile2i::invalid;
            if (source.valid()) {
                const placement_t wish{
                  palace, source, _rules.income.palace_radius, _rules.works.source_radius, _rules.town.link_cost};
                const int bid = place_linked(ref, wish);
                _next_income_day = _day + (bid ? 1 : _rules.site.retry_days);
                report(ref, "income", "%s %s near %d,%d", bid ? "placed" : "no_site",
                  e_building_type_tokens.name(palace), source.x(), source.y());
                return;
            }
            build_site(ref, palace, homes, _rules.site.housing_radius, _next_income_day, 1);
            return;
        }
        const tile2i source = income.site(type, homes);
        if (source.valid() && _districts.planned()) {
            const int bid = place_works(ref, type, source);
            _next_income_day = _day + (bid ? _rules.income.days : _rules.site.retry_days);
            report(ref, "income", "%s %s near %d,%d", bid ? "placed" : "no_site", e_building_type_tokens.name(type),
              source.x(), source.y());
            return;
        }
        if (source.valid()) {
            build_site(ref, type, source, _rules.place_radius, _next_income_day, _rules.income.days);
            return;
        }
    }
}

bool reference_governor_t::lay_decor(reference_playthrough_t& ref, e_building_type type,
  const std::vector<tile2i>& strip) {
    if (strip.empty() || !ref.enter_build_mode(type)) {
        return false;
    }
    reference_row_t row = {};
    row.building = type;
    row.x = strip.front().x();
    row.y = strip.front().y();
    row.w = strip.back().x() - strip.front().x() + 1;
    row.h = strip.back().y() - strip.front().y() + 1;
    const xstring err = ref.place_decor(row);
    ref.exit_build_mode();
    governor_journal().placed(type, strip.front(), err.empty());
    ref._built_today |= err.empty();
    report(ref, "decor", "%s %s at %d,%d %dx%d funds=%d", err.empty() ? "placed" : err.c_str(),
      e_building_type_tokens.name(type), row.x, row.y, row.w, row.h, city_finance().treasury());
    return err.empty();
}

void reference_governor_t::check_beauty(reference_playthrough_t& ref) {
    if (!_rules.beauty.radius || _day < _next_beauty_day || city_population().current < _rules.beauty.people
        || city_finance().treasury() < _rules.beauty.funds + _reserve) {
        return;
    }
    const governor_beauty_t beauty(_rules.beauty);
    if (!beauty.wanted()) {
        return;
    }
    const auto reserved = [&](tile2i tile) {
        return ref.planned_at(tile) || _districts.reserved(tile) || _districts.source(tile) || _districts.works(tile);
    };
    const tile2i homes = city_center();
    for (const e_building_type type : _rules.beauty.decor) {
        if (homes.valid() && scenario().building_allowed(type)
            && lay_decor(ref, type, beauty.strip(type, homes, reserved))) {
            _next_beauty_day = _day + std::max(1, _rules.beauty.days);
            return;
        }
    }
    const governor_shrines_t shrines(_rules.site.shrines);
    for (const e_building_type type : _rules.beauty.types) {
        if (!homes.valid() || !scenario().building_allowed(type)) {
            continue;
        }
        if (shrines.enabled() && building_static_params::get(type).flags.is_shrine) {
            governor_journal_t::scope_t scope(e_journal_rule_shrines, type);
            const tile2i tile = shrines.site(homes, _rules.beauty.radius,
              [&](tile2i at) { return !reserved(at) && !keeps_free(type, at); });
            if (tile.valid()) {
                build_site(ref, type, tile, 0, _next_beauty_day, std::max(1, _rules.beauty.days));
                return;
            }
            governor_journal().outcome(e_journal_outcome_no_site);
            continue;
        }
        const tile2i tile = beauty.site(type, homes, reserved);
        if (tile.valid()) {
            build_site(ref, type, tile, 0, _next_beauty_day, std::max(1, _rules.beauty.days));
            return;
        }
    }
    _next_beauty_day = _day + std::max(1, _rules.beauty.days);
}

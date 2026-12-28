#include "game/reference_governor.h"

#include "building/building.h"
#include "building/building_static_params.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "city/city_resource.h"
#include "city/city_resource_handle.h"
#include "city/map.h"
#include "core/calc.h"
#include "das/das_vm.h"
#include "figure/figure.h"
#include "figure/formation.h"
#include "game/game_environment.h"
#include "game/governor_journal.h"
#include "game/reference_playthrough.h"
#include "game/simulation_time.h"
#include "grid/building.h"
#include "grid/grid.h"
#include "scenario/scenario.h"

#include <algorithm>

static int army_month() {
    return simtime().year * 12 + simtime().month;
}

void reference_governor_t::on_invasion_warning(int invasion_id, int amount, int months_left, int route) {
    if (!_active || !_rules.army.lead_months) {
        return;
    }
    const governor_threat_t threat{invasion_id, army_month() + months_left, amount, route};
    report(reference_playthrough(), "army", "warning raid=%d amount=%d months_left=%d route=%d", invasion_id, amount,
      months_left, route);
    governor_journal().act(e_journal_rule_army, "warning",
      {{"raid", invasion_id}, {"amount", amount}, {"months_left", months_left}, {"route", route}});
    for (governor_threat_t& known : _threats) {
        if (known.invasion_id == invasion_id) {
            known = threat;
            return;
        }
    }
    _threats.push_back(threat);
}

bool reference_governor_t::defends() const {
    return _rules.defend_city || _armed;
}

const governor_threat_t* reference_governor_t::next_threat() const {
    const governor_threat_t* next = nullptr;
    for (const governor_threat_t& threat : _threats) {
        if (!next || threat.due < next->due) {
            next = &threat;
        }
    }
    return next;
}

int reference_governor_t::own_soldiers() {
    int soldiers = 0;
    formations().foreach ([&](formation* m) {
        if (!m->own_batalion || m->in_distant_battle) {
            return;
        }
        for (figure* f : m->valid_figures()) {
            soldiers += f->type != FIGURE_STANDARD_BEARER;
        }
    });
    return soldiers;
}

int reference_governor_t::fort_count() {
    auto& stats = city_building_stats();
    return stats.count_total(BUILDING_FORT_ARCHERS) + stats.count_total(BUILDING_FORT_INFANTRY)
           + stats.count_total(BUILDING_FORT_CHARIOTEERS);
}

e_building_type reference_governor_t::army_fort() const {
    for (const e_building_type type : _rules.army.forts) {
        if (scenario().building_allowed(type)) {
            return type;
        }
    }
    return BUILDING_NONE;
}

tile2i reference_governor_t::invasion_point(int route) const {
    const auto& lands = scenario().invasion_points_land;
    const auto& seas = scenario().invasion_points_sea;
    const int sea = route - MAX_INVASION_POINTS_LAND - 1;
    if (sea >= 0 && sea < (int)seas.size() && seas[sea].valid()) {
        return seas[sea];
    }
    for (int i = 0; route > 0 && i < MAX_INVASION_POINTS_LAND; ++i) {
        const int index = (route - 1 + i) % MAX_INVASION_POINTS_LAND;
        if (index < (int)lands.size() && lands[index].valid()) {
            return lands[index];
        }
    }
    int x = 0;
    int y = 0;
    int count = 0;
    for (const tile2i& point : lands) {
        if (point.valid()) {
            x += point.x();
            y += point.y();
            ++count;
        }
    }
    return count ? tile2i(x / count, y / count) : tile2i::invalid;
}

tile2i reference_governor_t::defence_site(const governor_threat_t& threat) const {
    const tile2i center = city_center();
    const tile2i point = invasion_point(threat.route);
    if (!center.valid() || !point.valid()) {
        return center;
    }
    const int distance = std::max(1, calc_maximum_distance(center, point));
    for (int step = std::min(_rules.army.reach, distance); step > 0; --step) {
        const tile2i tile(center.x() + (point.x() - center.x()) * step / distance,
          center.y() + (point.y() - center.y()) * step / distance);
        if (_ground.reachable(tile)) {
            return tile;
        }
    }
    return center;
}

void reference_governor_t::defence_area(e_building_type type, vec2i yard_offset, tile2i tile, tile2i& from,
  tile2i& to) {
    const int size = building_static_params::get(type).building_size;
    from = tile;
    to = tile2i(tile.x() + size - 1, tile.y() + size - 1);
    if (!building_type_any_of(type, {BUILDING_FORT_ARCHERS, BUILDING_FORT_INFANTRY, BUILDING_FORT_CHARIOTEERS})) {
        return;
    }
    const int yard = building_static_params::get(BUILDING_FORT_GROUND).building_size;
    const tile2i ground = tile.shifted(yard_offset);
    from = tile2i(std::min(from.x(), ground.x()), std::min(from.y(), ground.y()));
    to = tile2i(std::max(to.x(), ground.x() + yard - 1), std::max(to.y(), ground.y() + yard - 1));
}

bool reference_governor_t::crowded(tile2i from, tile2i to) const {
    const int clearance = _rules.army.clearance;
    for (int y = from.y() - clearance; y <= to.y() + clearance; ++y) {
        for (int x = from.x() - clearance; x <= to.x() + clearance; ++x) {
            const tile2i at(x, y);
            const building* b = map_grid_is_inside(at, vec2i{1, 1}) ? building_get(map_building_at(at)) : nullptr;
            if (b && b->is_valid() && b->is_house()) {
                return true;
            }
        }
    }
    return false;
}

int reference_governor_t::place_defence(reference_playthrough_t& ref, e_building_type type, tile2i site) {
    placement_t wish{type, site, _rules.army.radius, _rules.army.link, _rules.army.link_cost};
    wish.civic = true;
    governor_ground_t& ground = ground_near(site);
    const vec2i yard_offset = das_vm().script_call("fort_ground_offset").vec2i_or_def({});
    wish.fits = [this, &ref, &ground, type, yard_offset](tile2i tile) {
        tile2i from;
        tile2i to;
        defence_area(type, yard_offset, tile, from, to);
        for (int y = from.y(); y <= to.y(); ++y) {
            for (int x = from.x(); x <= to.x(); ++x) {
                const tile2i at(x, y);
                if (!governor_ground_t::inside(at) || _districts.reserved(at) || ref.planned_at(at)
                    || !ground.buildable(at)) {
                    return false;
                }
            }
        }
        return !crowded(from, to);
    };
    return place_linked(ref, wish);
}

void reference_governor_t::arm_infantry(reference_playthrough_t& ref, tile2i site) {
    bool stocked = city_resource().yards_stored(RESOURCE_WEAPONS) > 0;
    buildings_valid_do([&](building& b) { stocked |= b.stored_amount(RESOURCE_WEAPONS) > 0; }, BUILDING_RECRUITER);
    if (stocked) {
        return;
    }
    auto& stats = city_building_stats();
    const bool copper
      = stats.count_total(BUILDING_COPPER_MINE) > 0 || city_resource().yards_stored(RESOURCE_COPPER) > 0;
    if (scenario().building_allowed(BUILDING_WEAPONSMITH) && copper) {
        if (stats.count_total(BUILDING_WEAPONSMITH) || !affordable(BUILDING_WEAPONSMITH, _rules.army.funds)) {
            return;
        }
        const int bid = place_defence(ref, BUILDING_WEAPONSMITH, site);
        if (bid) {
            const tile2i placed = building_get(bid)->tile;
            report(ref, "army", "placed %s at %d,%d", e_building_type_tokens.name(BUILDING_WEAPONSMITH), placed.x(),
              placed.y());
        } else {
            refuse(ref, "army", BUILDING_WEAPONSMITH);
        }
        return;
    }
    city_resource_handle weapons{RESOURCE_WEAPONS};
    if (import_route(RESOURCE_WEAPONS) < 0 || weapons.trade_status() == TRADE_STATUS_IMPORT) {
        return;
    }
    if (trade_in(ref, "import", RESOURCE_WEAPONS, _rules.army.weapons)) {
        report(ref, "army", "import weapons %d", _rules.army.weapons);
        governor_journal().act(e_journal_rule_army, "import_weapons", {{"amount", _rules.army.weapons}});
    }
}

void reference_governor_t::check_army(reference_playthrough_t& ref) {
    const governor_army_rules_t& rules = _rules.army;
    if (!rules.lead_months || _day < _next_army_day) {
        return;
    }
    _next_army_day = _day + std::max(1, rules.days);
    const int now = army_month();
    _threats.erase(std::remove_if(_threats.begin(), _threats.end(),
                     [now](const governor_threat_t& threat) { return threat.due < now; }),
      _threats.end());
    const governor_threat_t* threat = next_threat();
    if (!threat || threat->due - now > rules.lead_months) {
        return;
    }
    const int wanted = calc_adjust_with_percentage(threat->amount, rules.strength);
    const int soldiers = own_soldiers();
    const e_building_type fort = army_fort();
    if (soldiers >= wanted || fort == BUILDING_NONE || !scenario().building_allowed(BUILDING_RECRUITER)) {
        return;
    }
    if (!_ground.surveyed()) {
        _ground.survey(city_map().entry_point);
    }
    const tile2i site = defence_site(*threat);
    if (!site.valid()) {
        return;
    }
    auto& stats = city_building_stats();
    e_building_type type = BUILDING_NONE;
    if (!stats.count_total(BUILDING_RECRUITER)) {
        type = BUILDING_RECRUITER;
    } else if (fort_count() * formation::max_figures_count < wanted) {
        type = fort;
    }
    governor_journal().why({{"raid", threat->invasion_id}, {"amount", threat->amount}, {"soldiers", soldiers},
      {"wanted", wanted}, {"months_left", threat->due - now}});
    if (type != BUILDING_NONE && affordable(type, rules.funds)) {
        const int bid = place_defence(ref, type, site);
        if (!bid) {
            refuse(ref, "army", type);
            _next_army_day = _day + std::max(rules.days, rules.retry_days);
            return;
        }
        _armed |= type == fort;
        const tile2i placed = building_get(bid)->tile;
        report(ref, "army",
          "placed %s at %d,%d site=%d,%d raid=%d amount=%d soldiers=%d wanted=%d months_left=%d funds=%d",
          e_building_type_tokens.name(type), placed.x(), placed.y(), site.x(), site.y(), threat->invasion_id,
          threat->amount, soldiers, wanted, threat->due - now, city_finance().treasury());
        return;
    }
    if (stats.count_total(BUILDING_FORT_INFANTRY)) {
        arm_infantry(ref, site);
    }
}

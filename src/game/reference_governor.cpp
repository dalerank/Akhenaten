#include "game/reference_governor.h"

#include "building/building.h"
#include "building/monuments.h"
#include "building/building_house.h"
#include "building/building_house_demands.h"
#include "city/buildings.h"
#include "city/city_kingdome_relations.h"
#include "city/city_population.h"
#include "city/city_religion.h"
#include "city/ratings.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "city/city_houses.h"
#include "city/city_labor.h"
#include "city/city_maintenance.h"
#include "city/city_resource.h"
#include "city/city_resource_handle.h"
#include "city/city_sentiment.h"
#include "city/city_taxes.h"
#include "core/calc.h"
#include "empire/empire.h"
#include "figure/figure.h"
#include "figure/formation.h"
#include "game/game_events.h"
#include "game/governor_journal.h"
#include "game/reference_playthrough.h"
#include "grid/routing/routing.h"
#include "scenario/invasion_auto_resolve.h"
#include "scenario/scenario_invasion.h"
#include "scenario/scenario.h"

#include <algorithm>
#include <vector>

static void reference_governor_subscribe_events() {
    events::subscribe([](event_fire_damage ev) { reference_playthrough().governor().on_damage(ev.bid, true); });
    events::subscribe([](event_collase_damage ev) { reference_playthrough().governor().on_damage(ev.bid, false); });
    events::subscribe([](event_invasion_warning ev) {
        reference_playthrough().governor().on_invasion_warning(ev.invasion_id, ev.amount, ev.months_left, ev.route);
    });
}
static events::session_subscriber g_reference_governor_session(&reference_governor_subscribe_events);

void reference_governor_t::write_report(reference_playthrough_t& ref, pcstr rule, pcstr what) const {
    bstring512 line;
    line.printf("gov %s %s %s", rule, what, ref.date().c_str());
    ref.log_text(line.c_str());
}

void reference_governor_t::start(const reference_governor_rules_t& rules) {
    _rules = rules;
    _active = true;
    _imports_paused = false;
    _defending = false;
    _labor_focused = false;
    _monument_supplied = false;
    _shortage_days = 0;
    _idle_days = 0;
    _day = 0;
    _damage.clear();
    _resting.clear();
    _trade_month = -1;
    _trade_focus = RESOURCE_NONE;
    _trade_candidate = RESOURCE_NONE;
    _trade_candidate_months = 0;
    _trade_held.clear();
    _placed.clear();
    _camps = 0;
    _next_square_day = 0;
    _next_temple_day = 0;
    _next_health_day = 0;
    _next_crime_day = 0;
    _crowded_since = 0;
    _next_shed_day = 0;
    _fresh_healers.clear();
    _next_request_day = 0;
    _requests.reset();
    _center = tile2i::invalid;
    _next_housing_day = 0;
    _next_granary_day = 0;
    _next_food_day = 0;
    _next_street_day = 0;
    _next_income_day = 0;
    _next_beauty_day = 0;
    _districts.reset();
    _opened_districts = 0;
    _hamlets.clear();
    _shrines.clear();
    _architects.clear();
    _architect_targets.clear();
    _unstaffed.clear();
    _unreachable.clear();
    _failed_links.clear();
    _mood_low_days = 0;
    _mood_high_days = 0;
    _jobs_relaxed_until = 0;
    _tax_dir = 0;
    _tax_day = 0;
    _reserve = 0;
    _next_farm_day = 0;
    _next_town_day = 0;
    _docks.clear();
    _wanted_docks = 1;
    _savings = 0;
    _assets.clear();
    _next_repair_day = 0;
    _next_roads_day = 0;
    _next_ruins_day = 0;
    _queue_days = 0;
    _ground = {};
    _outskirts = {};
    _landing = tile2i::invalid;
    _shores.clear();
    _surveyed = false;
    _works = {};
    _works_site = tile2i::invalid;
    _works_barred.clear();
    _next_works_day = 0;
    _exports.reset();
    _export_good = RESOURCE_NONE;
    _export_narrow = e_export_narrow_count;
    _next_keep_day = 0;
    _next_guard_day = 0;
    _next_supply_day = 0;
    _supplies.clear();
    _yard_short_days = {};
    _granary_short_days = 0;
    _goal = 0;
    _hold = 0;
    _threats.clear();
    _next_army_day = 0;
    _next_monument_day = 0;
    _armed = false;
}

void reference_governor_t::stop() {
    _active = false;
    _damage.clear();
}

void reference_governor_t::on_damage(int bid, bool fire) {
    const int radius = fire ? _rules.fire_cover_radius : _rules.collapse_cover_radius;
    building* b = building_get(bid);
    if (!_active || !radius || !b || _damage.size() >= _damage.capacity()) {
        return;
    }
    const tile2i tile = b->main()->tile;
    for (const damage_t& damage : _damage) {
        if (damage.tile == tile) {
            return;
        }
    }
    _damage.push_back(damage_t{tile, fire});
}

bool reference_governor_t::covered(tile2i tile, e_building_type type, int radius) const {
    bool found = false;
    buildings_valid_do(
      [&](building& b) {
          if (calc_maximum_distance(b.tile, tile) <= radius) {
              found = true;
          }
      },
      type);
    return found;
}

void reference_governor_t::cover_damage(reference_playthrough_t& ref, const damage_t& damage) {
    const e_building_type type = damage.fire ? BUILDING_FIREHOUSE : BUILDING_ARCHITECT_POST;
    const int radius = damage.fire ? _rules.fire_cover_radius : _rules.collapse_cover_radius;
    pcstr rule = damage.fire ? "fire" : "collapse";
    if (covered(damage.tile, type, radius)) {
        return;
    }
    governor_journal_t::scope_t scope(e_journal_rule_damage, type,
      {{"fire", damage.fire}, {"x", damage.tile.x()}, {"y", damage.tile.y()}});
    const int bid
      = place_close(ref, type, damage.tile, _rules.place_radius, std::min(_rules.care.service_gap, radius + 1));
    if (bid) {
        const tile2i placed = building_get(bid)->tile;
        report(ref, rule, "placed %s at %d,%d for %d,%d", e_building_type_tokens.name(type), placed.x(), placed.y(),
          damage.tile.x(), damage.tile.y());
    } else {
        report(ref, rule, "no_site for %d,%d", damage.tile.x(), damage.tile.y());
    }
}

bool reference_governor_t::keeps_free(e_building_type type, tile2i tile) const {
    return _active
           && (crowds(type, tile) || _districts.service(tile) || _districts.street(tile) || lost_site(tile)
               || governor_site_t(_rules.site).keeps_free(type, tile));
}

bool reference_governor_t::refuses_hire(e_building_type type) const {
    if (!_active || !_rules.hire_reserve || type == BUILDING_HOUSE_VACANT_LOT || type == BUILDING_STORAGE_YARD
        || _day < _jobs_relaxed_until) {
        return false;
    }
    const auto& params = building_static_params::get(type);
    if (!params.laborers.get() || city_labor().unemployment_percentage >= _rules.hire_reserve) {
        return false;
    }
    if (_works.exports && _works.producer == type) {
        return false;
    }
    const auto& goals = _rules.works.goals;
    if (_goal < (int)goals.size()) {
        const e_resource goal = goals[_goal].resource;
        const e_building_type maker = governor_trade_t::producer_of(goal);
        const e_resource raw
          = maker == BUILDING_NONE ? RESOURCE_NONE : building_static_params::get(maker).input.resource;
        if (params.output.resource != RESOURCE_NONE
            && (params.output.resource == goal || params.output.resource == raw)) {
            return false;
        }
    }
    const bool food = params.flags.is_farm || type == BUILDING_WORK_CAMP || type == BUILDING_GRANARY;
    return !food || city_resource().food_supply_months >= _rules.hire_food_months;
}

bool reference_governor_t::holds_import(e_resource resource) const {
    return _active && _imports_paused && !_requests.wants(resource)
           && !(_rules.keep_food_imports && resource_is_food(resource));
}

void reference_governor_t::check_funds(reference_playthrough_t& ref) {
    if (!_rules.import_pause_below) {
        return;
    }
    const int funds = city_finance().treasury();
    if (!_imports_paused && funds < _rules.import_pause_below) {
        _imports_paused = true;
        ref.pause_imports(true);
        report(ref, "funds", "paused imports funds=%d", funds);
        governor_journal().act(e_journal_rule_funds, "pause_imports", {{"funds", funds}});
    } else if (_imports_paused && funds >= _rules.import_resume_above) {
        _imports_paused = false;
        ref.pause_imports(false);
        report(ref, "funds", "resumed imports funds=%d", funds);
        governor_journal().act(e_journal_rule_funds, "resume_imports", {{"funds", funds}});
    }
}

void reference_governor_t::check_labour(reference_playthrough_t& ref) {
    if (!_rules.shortage_days) {
        return;
    }
    const auto& labor = city_labor();
    auto& stats = city_building_stats();
    const int lots = stats.count_total(BUILDING_HOUSE_VACANT_LOT) - stats.count_active(BUILDING_HOUSE_VACANT_LOT);
    const bool settled = !_rules.shortage_max_lots || lots <= _rules.shortage_max_lots;
    const bool shortage
      = settled && labor.workers_needed > 0 && labor.unemployment_percentage <= _rules.shortage_unemployment;
    _shortage_days = shortage ? _shortage_days + 1 : 0;
    if (_shortage_days < _rules.shortage_days) {
        return;
    }
    _shortage_days = 0;
    const xstring row = ref.release_reserve("housing");
    if (!row.empty()) {
        report(ref, "shortage", "released %s unfilled=%d", row.c_str(), labor.workers_needed);
        governor_journal().act(e_journal_rule_labour, "release_housing",
          {{"row", row.c_str()}, {"unfilled", labor.workers_needed}});
    }
}

void reference_governor_t::check_jobs(reference_playthrough_t& ref) {
    if (!_rules.jobs_days) {
        return;
    }
    const int unemployment = city_labor().unemployment_percentage;
    const bool idle = unemployment >= _rules.jobs_unemployment && city_finance().treasury() >= _rules.jobs_funds;
    _idle_days = idle ? _idle_days + 1 : 0;
    if (_idle_days < _rules.jobs_days) {
        return;
    }
    _idle_days = 0;
    const xstring row = ref.release_reserve("jobs");
    if (!row.empty()) {
        report(ref, "jobs", "released %s unemployment=%d funds=%d", row.c_str(), unemployment,
          (int)city_finance().treasury());
        governor_journal().act(e_journal_rule_jobs, "release_jobs",
          {{"row", row.c_str()}, {"unemployment", unemployment}, {"funds", city_finance().treasury()}});
    }
}

void reference_governor_t::check_labor_focus(reference_playthrough_t& ref) {
    if (_rules.labor_focus.empty() || city_population().current < _rules.labor_focus_people) {
        return;
    }
    int needed = 0;
    int allocated = 0;
    for (const labor_category& category : city_labor().categories) {
        needed += category.workers_needed;
        allocated += category.workers_allocated;
    }
    const int missing = calc_percentage(needed - allocated, needed);
    const bool focus
      = _labor_focused ? missing <= _rules.labor_focus_drop : missing > 0 && missing <= _rules.labor_focus_below;
    if (focus == _labor_focused) {
        return;
    }
    _labor_focused = focus;
    int rank = 0;
    for (const int category : _rules.labor_focus) {
        ++rank;
        events::emit(event_player_set_labor_priority{category, focus ? rank : 0});
    }
    report(ref, "labour", "%s missing=%d%%", focus ? "focus" : "no focus", missing);
    governor_journal().act(e_journal_rule_labour, focus ? "focus" : "no_focus", {{"missing", missing}});
}

void reference_governor_t::check_defense(reference_playthrough_t& ref) {
    if (!defends()) {
        return;
    }
    std::vector<formation*> enemies;
    std::vector<formation*> companies;
    formations().foreach ([&](formation* m) {
        if (m->num_figures <= 0 || m->is_herd) {
            return;
        }
        if (!m->own_batalion) {
            if (!invasion_auto_resolve().is_formation_frozen(m) && !m->valid_figures().empty()) {
                enemies.push_back(m);
            }
        } else if (!m->in_distant_battle && m->request_event_id < 0 && !m->cursed_by_seth) {
            companies.push_back(m);
        }
    });

    if (enemies.empty()) {
        if (!_defending) {
            return;
        }
        _defending = false;
        for (formation* m : companies) {
            if (!m->is_at_fort) {
                events::emit(event_player_formation_return_home{m->id});
                report(ref, "defend", "company %d back to fort", m->batalion_id);
                governor_journal().act(e_journal_rule_defend, "recall", {{"company", m->batalion_id}});
            }
        }
        return;
    }

    const bool engaged = _defending;
    _defending = true;
    for (formation* m : companies) {
        const auto resting = std::find(_resting.begin(), _resting.end(), m->id);
        if (m->has_low_morale() || m->morale < _rules.defend_min_morale) {
            if (resting == _resting.end() && _resting.size() < _resting.capacity()) {
                _resting.push_back(m->id);
                if (!m->is_at_fort) {
                    events::emit(event_player_formation_return_home{m->id});
                    report(ref, "defend", "company %d back to fort, morale %d", m->batalion_id, m->morale);
                    governor_journal().act(e_journal_rule_defend, "rest",
                      {{"company", m->batalion_id}, {"morale", m->morale}});
                }
            }
            continue;
        }
        if (resting != _resting.end()) {
            _resting.erase(resting);
        }
        routing().calculate_distances(m->home);
        bool found = false;
        tile2i target;
        int best = 0;
        for (formation* enemy : enemies) {
            for (figure* f : enemy->valid_figures()) {
                const tile2i tile = f->tile;
                if (routing().distance(tile) <= 0 || invasion_auto_resolve_target_blocked(tile)) {
                    continue;
                }
                const int distance = calc_maximum_distance(m->tile, tile);
                if (!found || distance < best) {
                    found = true;
                    target = tile;
                    best = distance;
                }
            }
        }
        if (!found) {
            continue;
        }
        if (engaged && !m->is_at_fort && calc_maximum_distance(m->standard_tile, target) <= _rules.retarget_distance) {
            continue;
        }
        events::emit(event_player_formation_move_to{m->id, target});
        report(ref, "defend", "company %d sent at %d,%d", m->batalion_id, target.x(), target.y());
        governor_journal().act(e_journal_rule_defend, "send",
          {{"company", m->batalion_id}, {"x", target.x()}, {"y", target.y()}, {"distance", best}});
    }
}

int reference_governor_t::import_route(e_resource resource) const {
    for (const empire_city& city : empire().get_cities()) {
        if (city.in_use && city.is_open && city.sells_resource[resource]) {
            return city.route_id;
        }
    }
    return -1;
}

int reference_governor_t::monument_missing(e_resource resource) const {
    int total = 0;
    buildings_valid_do([&](building& b) {
        building_monument* monument = b.dcast_monument();
        if (!monument || b.main() != &b || !monument->is_unfinished()) {
            return;
        }
        const int needed = monument->needs_resource(resource);
        total += needed - needed * monument->resource_pct(resource) / 100;
    });
    return total;
}

bool reference_governor_t::contested(e_resource resource) const {
    return resource_is_food(resource) || monument_missing(resource) > 0;
}

bool reference_governor_t::starving() const {
    if (!_rules.starving_houses || city_houses().missing.food < _rules.starving_houses) {
        return false;
    }
    int stock = 0;
    for (int r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
        const e_resource resource = (e_resource)r;
        if (resource_is_food(resource)) {
            stock += city_resource().granary_stored(resource) + city_resource().yards_stored(resource);
        }
    }
    return stock < city_resource().food_needed_per_month;
}

e_resource reference_governor_t::trade_focus(const svector<const reference_row_t*, 16>& imports) const {
    const bool hungry = starving();
    e_resource material = RESOURCE_NONE;
    for (const reference_row_t* row : imports) {
        if (!contested(row->resource)) {
            continue;
        }
        const int route = import_route(row->resource);
        bool shared = false;
        for (const reference_row_t* other : imports) {
            shared
              |= other != row && route >= 0 && contested(other->resource) && import_route(other->resource) == route;
        }
        if (!shared) {
            continue;
        }
        if (hungry && resource_is_food(row->resource)) {
            return row->resource;
        }
        if (
          material == RESOURCE_NONE && monument_missing(row->resource) > city_resource().yards_stored(row->resource)) {
            material = row->resource;
        }
    }
    return material;
}

void reference_governor_t::hold_imports(reference_playthrough_t& ref,
  const svector<const reference_row_t*, 16>& imports) {
    const int route = _trade_focus != RESOURCE_NONE ? import_route(_trade_focus) : -1;
    svector<e_resource, 16> held;
    for (const reference_row_t* row : imports) {
        city_resource_handle resource{row->resource};
        const bool was_held = std::find(_trade_held.begin(), _trade_held.end(), row->resource) != _trade_held.end();
        if (route < 0 || row->resource == _trade_focus || !contested(row->resource)
            || import_route(row->resource) != route) {
            if (was_held) {
                ref.set_trade(*row);
            }
            continue;
        }
        for (int click = 0; click < 3 && resource.trade_status() != TRADE_STATUS_NONE; ++click) {
            resource.cycle_trade_import();
        }
        held.push_back(row->resource);
    }
    _trade_held = held;
}

void reference_governor_t::check_trade(reference_playthrough_t& ref) {
    if (!_rules.trade_priority || _imports_paused) {
        return;
    }
    svector<const reference_row_t*, 16> imports;
    for (size_t i = 0; i < ref._data.plan.size(); ++i) {
        const reference_row_t& row = ref._data.plan[i];
        if (row.action != "import" || !ref._rows[i].done) {
            continue;
        }
        const auto same = std::find_if(imports.begin(), imports.end(),
          [&](const reference_row_t* other) { return other->resource == row.resource; });
        if (same != imports.end()) {
            imports.erase(same);
        }
        if (row.amount > 0 && imports.size() < imports.capacity()) {
            imports.push_back(&row);
        }
    }
    if (ref._month != _trade_month) {
        _trade_month = ref._month;
        const e_resource focus = trade_focus(imports);
        if (focus == _trade_focus) {
            _trade_candidate_months = 0;
        } else {
            _trade_candidate_months = focus == _trade_candidate ? _trade_candidate_months + 1 : 1;
            _trade_candidate = focus;
            if (_trade_candidate_months >= std::max(1, _rules.trade_hold_months)) {
                report(ref, "trade", "priority %s -> %s starving_houses=%d", resource_name(_trade_focus).c_str(),
                  resource_name(focus).c_str(), city_houses().missing.food);
                governor_journal().act(e_journal_rule_trade, "priority",
                  {{"from", resource_name(_trade_focus).c_str()}, {"to", resource_name(focus).c_str()},
                    {"starving_houses", city_houses().missing.food}});
                _trade_focus = focus;
                _trade_candidate_months = 0;
            }
        }
    }
    hold_imports(ref, imports);
}

int reference_governor_t::zone_of(xstring kind, tile2i tile, int size) const {
    if (_rules.zones.empty()) {
        return 0;
    }
    for (size_t i = 0; i < _rules.zones.size(); ++i) {
        const reference_zone_t& zone = _rules.zones[i];
        if (zone.kind != kind) {
            continue;
        }
        if (tile.x() >= zone.x && tile.y() >= zone.y && tile.x() + size <= zone.x + zone.w
            && tile.y() + size <= zone.y + zone.h) {
            return (int)i;
        }
    }
    return -1;
}

bool reference_governor_t::in_zone(xstring kind, tile2i tile, int size) const {
    return zone_of(kind, tile, size) >= 0;
}

bool reference_governor_t::cooling_down(e_building_type type) const {
    for (const placed_t& placed : _placed) {
        if (placed.type == type && _day - placed.day < _rules.services_cooldown) {
            return true;
        }
    }
    return false;
}

bool reference_governor_t::overdue(e_building_type type) const {
    for (const placed_t& placed : _placed) {
        if (placed.type == type) {
            return _rules.services_patience > 0 && _day - placed.day >= _rules.services_patience;
        }
    }
    return false;
}

e_building_type reference_governor_t::house_need(building_house& house) const {
    house_demands demands = {};
    house.has_required_goods_and_services(1, &demands);
    const auto& missing = demands.missing;
    auto& stats = city_building_stats();
    if (missing.fountain || missing.well) {
        return BUILDING_WATER_SUPPLY;
    }
    if (missing.entertainment) {
        return stats.count_total(BUILDING_JUGGLER_SCHOOL) ? BUILDING_BOOTH : BUILDING_JUGGLER_SCHOOL;
    }
    if (missing.more_entertainment && !scenario().building_allowed(BUILDING_CONSERVATORY)) {
        return house.runtime_data().booth_juggler ? BUILDING_NONE : BUILDING_BOOTH;
    }
    if (missing.more_entertainment) {
        return stats.count_total(BUILDING_CONSERVATORY) ? BUILDING_BANDSTAND : BUILDING_CONSERVATORY;
    }
    if (missing.religion) {
        return _rules.temple;
    }
    if (missing.dentist) {
        return BUILDING_DENTIST;
    }
    if (missing.health) {
        return BUILDING_PHYSICIAN;
    }
    if (missing.food && !house.runtime_data().bazaar_access && city_resource().granary_total_stored > 0) {
        return BUILDING_BAZAAR;
    }
    return BUILDING_NONE;
}

void reference_governor_t::add_need(svector<need_t, 32>& needs, e_building_type type, int zone, tile2i tile) const {
    if (type == BUILDING_NONE || cooling_down(type) || !scenario().building_allowed(type)
        || (_rules.zones.empty() && !overdue(type) && covered(tile, type, _rules.services_radius / 2))) {
        return;
    }
    for (need_t& need : needs) {
        if (need.type == type && need.zone == zone) {
            need.houses++;
            need.sum_x += tile.x();
            need.sum_y += tile.y();
            return;
        }
    }
    if (needs.size() < needs.capacity()) {
        needs.push_back(need_t{type, zone, 1, tile.x(), tile.y()});
    }
}

tile2i reference_governor_t::need_center(const need_t& need) const {
    return tile2i(need.sum_x / need.houses, need.sum_y / need.houses);
}

const reference_governor_t::need_t* reference_governor_t::pick_need(const svector<need_t, 32>& needs,
  int min_houses) const {
    const need_t* best = nullptr;
    for (const need_t& need : needs) {
        const bool served = !_rules.zones.empty() && covered(need_center(need), need.type, _rules.services_radius / 2);
        if (need.houses < min_houses || served) {
            continue;
        }
        if (!best || need.houses > best->houses) {
            best = &need;
        }
    }
    return best;
}

void reference_governor_t::place_service(reference_playthrough_t& ref, const need_t& need) {
    const e_building_type type = need.type;
    const tile2i center = need_center(need);
    const int radius = _rules.zones.empty() ? _rules.services_radius / 2 : _rules.services_radius;
    governor_journal().why({{"houses", need.houses}, {"zone", need.zone}});
    const int bid = ref.place_near(type, center, radius, "services", true);
    bool known = false;
    for (placed_t& placed : _placed) {
        if (placed.type == type) {
            placed.day = _day;
            known = true;
        }
    }
    if (!known && _placed.size() < _placed.capacity()) {
        _placed.push_back(placed_t{type, _day});
    }
    if (bid) {
        const tile2i placed = building_get(bid)->tile;
        report(ref, "services", "placed %s at %d,%d for %d houses", e_building_type_tokens.name(type), placed.x(),
          placed.y(), need.houses);
    } else {
        report(ref, "services", "no_site %s near %d,%d", e_building_type_tokens.name(type), center.x(), center.y());
    }
}

void reference_governor_t::check_services(reference_playthrough_t& ref) {
    if (!_rules.services_every || _day % _rules.services_every) {
        return;
    }
    svector<need_t, 32> needs;
    svector<need_t, 32> taxes;
    buildings_house_do([&](building_house* house) {
        const tile2i tile = house->tile();
        const int zone = zone_of("residential", tile, house->base.size);
        if (!house->hsize() || !house->house_population() || zone < 0) {
            return;
        }
        add_need(needs, house_need(*house), zone, tile);
        if (_rules.tax_min_houses && !house->runtime_data().tax_coverage) {
            add_need(taxes, BUILDING_TAX_COLLECTOR, zone, tile);
        }
    });
    const need_t* tax = _rules.tax_min_houses ? pick_need(taxes, _rules.tax_min_houses) : nullptr;
    if (tax && city_finance().treasury() > 0) {
        place_service(ref, *tax);
        return;
    }
    const need_t* best = pick_need(needs, 1);
    if (best && city_finance().treasury() < _rules.services_min_funds) {
        governor_journal().want(best->type);
        governor_journal().why({{"funds", city_finance().treasury()}, {"min_funds", _rules.services_min_funds}});
        governor_journal().outcome(e_journal_outcome_no_funds);
        return;
    }
    if (best) {
        place_service(ref, *best);
    }
}

void reference_governor_t::check_camps(reference_playthrough_t& ref) {
    if (!_rules.camps_every || _day % _rules.camps_every || _camps >= _rules.camps_max) {
        return;
    }
    if (city_finance().treasury() < _rules.camps_min_funds
        || city_labor().unemployment_percentage < _rules.camps_min_unemployment) {
        return;
    }
    const building* site = unfinished_monument();
    if (!site) {
        return;
    }
    governor_journal().why(
      {{"unemployment", city_labor().unemployment_percentage}, {"camps", _camps}, {"max", _rules.camps_max}});
    const int bid = ref.place_near(BUILDING_WORK_CAMP, site->tile, _rules.camps_radius, "", true);
    if (!bid) {
        report(ref, "camps", "no_site near %d,%d", site->tile.x(), site->tile.y());
        return;
    }
    ++_camps;
    const tile2i placed = building_get(bid)->tile;
    report(ref, "camps", "placed work camp %d/%d at %d,%d for %s unemployment=%d", _camps, _rules.camps_max, placed.x(),
      placed.y(), e_building_type_tokens.name(site->type), (int)city_labor().unemployment_percentage);
}

void reference_governor_t::check_mood(reference_playthrough_t& ref) {
    const governor_mood_rules_t& rules = _rules.mood;
    if (!rules.days) {
        return;
    }
    const auto& sentiment = city_sentiment();
    _mood_low_days = sentiment.value < rules.low ? _mood_low_days + 1 : 0;
    _mood_high_days = sentiment.value > rules.high ? _mood_high_days + 1 : 0;
    const int rate = city_taxes().tax_percentage;
    const auto& finance = city_finance();
    if (_mood_high_days >= rules.days) {
        _mood_high_days = 0;
        if (finance.treasury() < rules.short_funds && rate < rules.tax_ceiling
            && !(_tax_dir < 0 && _day - _tax_day < rules.tax_dwell)) {
            const int step = std::min(rules.tax_step, rules.tax_ceiling - rate);
            events::emit(event_finance_change_tax{step});
            _tax_dir = 1;
            _tax_day = _day;
            report(ref, "mood", "high mood=%d funds=%d tax %d -> %d", sentiment.value, finance.treasury(), rate,
              rate + step);
            governor_journal().act(e_journal_rule_mood, "raise_tax",
              {{"mood", sentiment.value}, {"funds", finance.treasury()}, {"from", rate}, {"to", rate + step}});
        }
        return;
    }
    if (_mood_low_days < rules.days) {
        return;
    }
    _mood_low_days = 0;
    switch (sentiment.low_mood_cause) {
    case LOW_MOOD_HIGH_TAXES:
        if (rate > rules.tax_floor && !(_tax_dir > 0 && _day - _tax_day < rules.tax_dwell)) {
            const int step = std::min(rules.tax_step, rate - rules.tax_floor);
            events::emit(event_finance_change_tax{-step});
            _tax_dir = -1;
            _tax_day = _day;
            report(ref, "mood", "taxes mood=%d tax %d -> %d", sentiment.value, rate, rate - step);
            governor_journal().act(e_journal_rule_mood, "lower_tax",
              {{"mood", sentiment.value}, {"from", rate}, {"to", rate - step}});
            return;
        }
        break;
    case LOW_MOOD_LOW_WAGES:
        if (finance.wages < finance.wages_kingdome + rules.wages_over) {
            const int raise = finance.wages_kingdome + rules.wages_over - finance.wages;
            events::emit(event_finance_change_wages{raise});
            report(ref, "mood", "wages mood=%d wages %d -> %d kingdom=%d", sentiment.value, (int)finance.wages,
              (int)finance.wages + raise, (int)finance.wages_kingdome);
            governor_journal().act(e_journal_rule_mood, "raise_wages",
              {{"mood", sentiment.value}, {"from", (int)finance.wages}, {"to", (int)finance.wages + raise},
                {"kingdom", (int)finance.wages_kingdome}});
            return;
        }
        break;
    case LOW_MOOD_NO_JOBS:
        _jobs_relaxed_until = _day + rules.jobs_days;
        report(ref, "mood", "jobs mood=%d unemployment=%d relax until day %d", sentiment.value,
          (int)city_labor().unemployment_percentage, _jobs_relaxed_until);
        governor_journal().act(e_journal_rule_mood, "relax_jobs",
          {{"mood", sentiment.value}, {"unemployment", city_labor().unemployment_percentage},
            {"until", _jobs_relaxed_until}});
        return;
    default:
        break;
    }
    report(ref, "mood", "cause=%d mood=%d no action", (int)sentiment.low_mood_cause, sentiment.value);
    governor_journal().act(e_journal_rule_mood, "no_action",
      {{"cause", (int)sentiment.low_mood_cause}, {"mood", sentiment.value}});
}

void reference_governor_t::start_tax(reference_playthrough_t& ref) {
    const int rate = city_taxes().tax_percentage;
    if (!_rules.tax_start || rate >= _rules.tax_min) {
        return;
    }
    events::emit(event_finance_change_tax{_rules.tax_min - rate});
    report(ref, "tax", "rate %d -> %d at start", rate, _rules.tax_min);
    governor_journal().act(e_journal_rule_tax, "start_tax", {{"from", rate}, {"to", _rules.tax_min}});
}

void reference_governor_t::check_tax(reference_playthrough_t& ref) {
    if (!_rules.tax_max) {
        return;
    }
    const int funds = city_finance().treasury();
    const int rate = city_taxes().tax_percentage;
    int delta = 0;
    if (funds < _rules.tax_raise_below && rate < _rules.tax_max && governor_care_t(_rules.care).can_press()) {
        delta = 1;
    } else if (funds > _rules.tax_lower_above && rate > _rules.tax_min) {
        delta = -1;
    }
    if (delta) {
        events::emit(event_finance_change_tax{delta});
        report(ref, "tax", "rate %d -> %d funds=%d", rate, rate + delta, funds);
        governor_journal().act(e_journal_rule_tax, "set_tax", {{"from", rate}, {"to", rate + delta}, {"funds", funds}});
    }
}

bool reference_governor_t::relieve_people(reference_playthrough_t& ref) {
    const governor_care_t care(_rules.care);
    const int tax = care.tax_relief();
    const int wages = tax ? 0 : care.wage_relief() - care.wage_saving();
    if (!tax && !wages) {
        return false;
    }
    if (tax) {
        events::emit(event_finance_change_tax{-tax});
    } else {
        events::emit(event_finance_change_wages{wages});
    }
    report(ref, "people", "mood=%d unfilled=%d empty_houses=%d tax %d -> %d wages %d -> %d", city_sentiment().value,
      city_labor().workers_needed, governor_care_t::empty_houses(), (int)city_taxes().tax_percentage,
      (int)city_taxes().tax_percentage - tax, (int)city_finance().wages, (int)city_finance().wages + wages);
    governor_journal().act(tax ? e_journal_rule_tax : e_journal_rule_wages, tax ? "relieve_tax" : "relieve_wages",
      {{"mood", city_sentiment().value}, {"unfilled", city_labor().workers_needed},
        {"empty_houses", governor_care_t::empty_houses()}, {"tax", (int)city_taxes().tax_percentage},
        {"tax_change", -tax}, {"wages", (int)city_finance().wages}, {"wages_change", wages}});
    return true;
}

void reference_governor_t::check_salary(reference_playthrough_t& ref) {
    const int rank = governor_care_t(_rules.care).salary_rank();
    if (rank < 0 || rank == city_kingdome().salary_rank) {
        return;
    }
    report(ref, "salary", "rank %d -> %d kingdom=%d savings=%d funds=%d", (int)city_kingdome().salary_rank, rank,
      (int)city_kingdome().rating, (int)city_kingdome().personal_savings, city_finance().treasury());
    governor_journal().act(e_journal_rule_salary, "set_salary",
      {{"from", (int)city_kingdome().salary_rank}, {"to", rank}, {"kingdom", (int)city_kingdome().rating},
        {"savings", (int)city_kingdome().personal_savings}, {"funds", city_finance().treasury()}});
    events::emit(event_player_set_salary{rank});
}

void reference_governor_t::check_square(reference_playthrough_t& ref) {
    const governor_care_t care(_rules.care);
    if (_day < _next_square_day || !care.wants_square()) {
        return;
    }
    _next_square_day = _day + _rules.care.retry_days;
    tile2i corner;
    const auto kept = [&](tile2i tile) {
        return ref.planned_at(tile) || _districts.reserved(tile) || _districts.source(tile) || _districts.works(tile);
    };
    if (!care.find_square(kept, corner)) {
        report(ref, "square", "no_site");
        governor_journal().want(BUILDING_FESTIVAL_SQUARE);
        governor_journal().outcome(e_journal_outcome_no_site);
        return;
    }
    const bool built = care.build_square(corner);
    ref.exit_build_mode();
    ref._built_today |= built;
    governor_journal().placed(BUILDING_FESTIVAL_SQUARE, corner, built);
    report(ref, "square", "%s at %d,%d", built ? "placed" : "refused", corner.x(), corner.y());
}

void reference_governor_t::check_gods(reference_playthrough_t& ref) {
    const governor_care_t care(_rules.care);
    const e_god festival = care.festival_god();
    if (festival != GOD_UNKNOWN) {
        care.hold_festival(festival);
        report(ref, "festival", "for %s god_mood=%d mood=%d", e_god_tokens.name(festival),
          (int)city_gods().gods[festival].mood, city_sentiment().value);
        governor_journal().act(e_journal_rule_festival, "festival",
          {{"god", e_god_tokens.name(festival), "GOD_"}, {"god_mood", (int)city_gods().gods[festival].mood},
            {"mood", city_sentiment().value}});
    }
    const e_god neglected = _day >= _next_temple_day ? care.neglected_god() : GOD_UNKNOWN;
    if (neglected == GOD_UNKNOWN) {
        return;
    }
    _next_temple_day = _day + _rules.care.retry_days;
    const e_building_type temple = city_gods().gods[neglected].static_params().temple_type;
    governor_journal().why({{"god", e_god_tokens.name(neglected), "GOD_"},
      {"god_mood", (int)city_gods().gods[neglected].mood}, {"coverage", city_gods().coverage_avg(neglected)}});
    const int gap = _rules.care.service_gap;
    const tile2i bare = gap ? care.unblessed_houses(neglected) : tile2i::invalid;
    const int bid = place_close(ref, temple, bare.valid() ? bare : city_center(), _rules.care.square_radius, gap);
    report(ref, "gods", "%s %s god_mood=%d coverage=%d", bid ? "placed" : "no_site",
      e_building_type_tokens.name(temple), (int)city_gods().gods[neglected].mood, city_gods().coverage_avg(neglected));
}

void reference_governor_t::check_health(reference_playthrough_t& ref) {
    if (_day < _next_health_day || city_finance().treasury() + _rules.care.health_credit <= 0) {
        return;
    }
    const governor_care_t care(_rules.care);
    care.forget_started(_fresh_healers, _day);
    const governor_care_t::sick_house_t bare = care.uncovered_houses();
    if (bare.healer != BUILDING_NONE) {
        governor_journal().why({{"houses", bare.risk}});
        const int bid = place_close(ref, bare.healer, bare.tile, _rules.care.cover_radius, _rules.care.service_gap);
        _next_health_day = _day + (bid ? _rules.care.health_days : _rules.care.retry_days);
        report(ref, "health", "%s %s for %d houses near %d,%d", bid ? "placed" : "no_site",
          e_building_type_tokens.name(bare.healer), bare.risk, bare.tile.x(), bare.tile.y());
        return;
    }
    const governor_care_t::sick_house_t danger = care.malaria_danger(_fresh_healers, _day);
    if (danger.healer != BUILDING_NONE) {
        governor_journal().why({{"people", danger.risk}});
        const int bid = place_healer(ref, danger);
        _next_health_day = _day + (bid ? _rules.care.health_days : _rules.care.retry_days);
        report(ref, "health", "%s %s for %d people in malaria danger near %d,%d", bid ? "placed" : "no_site",
          e_building_type_tokens.name(danger.healer), danger.risk, danger.tile.x(), danger.tile.y());
        if (bid) {
            _fresh_healers.push_back({danger.tile, _day});
            return;
        }
    }
    const governor_care_t::sick_house_t sick = care.sick_house(_fresh_healers);
    if (sick.healer == BUILDING_NONE) {
        return;
    }
    governor_journal().why({{"risk", sick.risk}});
    const int bid = place_close(ref, sick.healer, sick.tile, _rules.care.health_radius, _rules.care.service_gap);
    if (bid && _rules.care.service_gap) {
        _fresh_healers.push_back({building_get(bid)->tile, _day, sick.healer});
    }
    _next_health_day = _day + (bid ? _rules.care.health_days : _rules.care.retry_days);
    report(ref, "health", "%s %s for house at %d,%d risk=%d", bid ? "placed" : "no_site",
      e_building_type_tokens.name(sick.healer), sick.tile.x(), sick.tile.y(), sick.risk);
}

void reference_governor_t::check_crime(reference_playthrough_t& ref) {
    if (_day < _next_crime_day || city_finance().treasury() + _rules.care.crime_credit <= 0) {
        return;
    }
    const governor_care_t::sick_house_t lawless = governor_care_t(_rules.care).lawless_houses();
    if (lawless.healer == BUILDING_NONE) {
        return;
    }
    governor_journal().why({{"people", lawless.risk}, {"x", lawless.tile.x()}, {"y", lawless.tile.y()}});
    const int bid
      = place_close(ref, lawless.healer, lawless.tile, _rules.care.crime_radius / 2, _rules.care.service_gap);
    _next_crime_day = _day + (bid ? _rules.care.crime_days : _rules.care.retry_days);
    report(ref, "crime", "%s %s for %d people near %d,%d", bid ? "placed" : "no_site",
      e_building_type_tokens.name(lawless.healer), lawless.risk, lawless.tile.x(), lawless.tile.y());
}

void reference_governor_t::check_monument_export(reference_playthrough_t& ref) {
    if (!_rules.monument_funds_high) {
        return;
    }
    const int funds = city_finance().treasury();
    const bool supplied = funds >= (_monument_supplied ? _rules.monument_funds_low : _rules.monument_funds_high);
    if (supplied != _monument_supplied) {
        _monument_supplied = supplied;
        report(ref, "monument", "%s funds=%d", supplied ? "supply" : "export", funds);
        governor_journal().act(e_journal_rule_monument, supplied ? "supply" : "export", {{"funds", funds}});
    }
    const svector<e_resource, 8>& asked = _requests.wanted();
    for (size_t i = 0; i < ref._data.plan.size(); ++i) {
        const reference_row_t& row = ref._data.plan[i];
        if (row.action != "export" || !ref._rows[i].done
            || std::find(asked.begin(), asked.end(), row.resource) != asked.end()) {
            continue;
        }
        const bool keep = supplied && monument_missing(row.resource) > 0;
        city_resource_handle handle{row.resource};
        handle.change_trading_amount((keep ? _rules.monument_export_keep : row.amount) - handle.trading_amount());
    }
}

void reference_governor_t::check_requests(reference_playthrough_t& ref) {
    const governor_care_t care(_rules.care);
    if (care.wants_gift()) {
        care.send_gift();
        report(ref, "gift", "kingdom=%d savings=%d", (int)city_kingdome().rating,
          (int)city_kingdome().personal_savings);
        governor_journal().act(e_journal_rule_gifts, "gift",
          {{"kingdom", (int)city_kingdome().rating}, {"savings", (int)city_kingdome().personal_savings}});
    }
    const svector<e_resource, 8> before = _requests.wanted();
    const e_resource sent = _requests.answer(_rules.care);
    const svector<e_resource, 8>& after = _requests.wanted();
    if (_imports_paused && !std::equal(before.begin(), before.end(), after.begin(), after.end())) {
        ref.pause_imports(false);
        ref.pause_imports(true);
    }
    if (sent != RESOURCE_NONE) {
        report(ref, "request", "sent %s kingdom=%d", resource_name(sent).c_str(), (int)city_kingdome().rating);
        governor_journal().act(e_journal_rule_requests, "send",
          {{"resource", resource_name(sent).c_str()}, {"kingdom", (int)city_kingdome().rating}});
    }
    const governor_producer_site_t site
      = _day >= _next_request_day ? _requests.missing_producer(_rules.care) : governor_producer_site_t{};
    if (site.producer == BUILDING_NONE || (_rules.supply.days && sold_to_us(site.resource))) {
        return;
    }
    _next_request_day = _day + _rules.care.retry_days;
    governor_journal().why({{"resource", resource_name(site.resource).c_str()}});
    const int bid = _districts.planned()
                      ? place_works(ref, site.producer, site.center)
                      : ref.place_near(site.producer, site.center, _rules.care.request_radius, "", true);
    report(ref, "request", "%s %s for %s", bid ? "placed" : "no_site", e_building_type_tokens.name(site.producer),
      resource_name(site.resource).c_str());
}

void reference_governor_t::check_damage(reference_playthrough_t& ref) {
    size_t handled = 0;
    while (handled < _damage.size() && !(one_building_per_day() && ref.built_today())) {
        cover_damage(ref, _damage[handled++]);
    }
    _damage.erase(_damage.begin(), _damage.begin() + handled);
}

void reference_governor_t::build_site(reference_playthrough_t& ref, e_building_type type, tile2i center, int radius,
  int& next_day, int days) {
    governor_journal().why(
      {{"pop", city_population().current}, {"target", governor_site_t(_rules.site).population_target()},
        {"room", city_population().room_in_houses}, {"food_months", city_resource().food_supply_months}});
    const int bid = ref.place_near(type, center, radius, "", true);
    if (!bid && _rules.site.road_reach && type != BUILDING_HOUSE_VACANT_LOT) {
        const int size = building_static_params::get(type).building_size;
        if (build_road(ref, governor_site_t(_rules.site).road_to(center, size), e_building_type_tokens.name(type))) {
            return;
        }
    }
    next_day = _day + (bid ? days : _rules.site.retry_days);
    const tile2i tile = bid ? building_get(bid)->tile : center;
    report(ref, "site", "%s %s at %d,%d pop=%d/%d room=%d food_months=%d", bid ? "placed" : "no_site",
      e_building_type_tokens.name(type), tile.x(), tile.y(), city_population().current,
      governor_site_t(_rules.site).population_target(), city_population().room_in_houses,
      (int)city_resource().food_supply_months);
}

void reference_governor_t::check_housing(reference_playthrough_t& ref) {
    if (_rules.district.inner) {
        check_lots(ref);
        return;
    }
    const governor_site_t site(_rules.site);
    if (_day < _next_housing_day || !site.wants_housing()) {
        return;
    }
    if (!_center.valid()) {
        _center = site.find_center(governor_income_t(_rules.income));
        report(ref, "site", "center %d,%d", _center.x(), _center.y());
    }
    if (!_center.valid()) {
        _next_housing_day = _day + _rules.site.retry_days;
        return;
    }
    build_site(ref, BUILDING_HOUSE_VACANT_LOT, _center, _rules.site.housing_radius, _next_housing_day, 1);
}

void reference_governor_t::check_food(reference_playthrough_t& ref) {
    const governor_site_t site(_rules.site);
    const tile2i homes = governor_care_t::housing_center();
    if (!homes.valid()) {
        return;
    }
    if (_day >= _next_granary_day && site.wants_granary()) {
        build_site(ref, BUILDING_GRANARY, site.granary_site(homes), _rules.place_radius, _next_granary_day, 1);
        return;
    }
    if (_day < _next_food_day) {
        return;
    }
    const governor_site_t::prey_t prey = site.count_prey();
    const bool lodge = site.wants_lodge(prey);
    const bool food = site.wants_food();
    for (const e_building_type type : _rules.site.food_sources) {
        const bool hunt = type == BUILDING_HUNTING_LODGE;
        const tile2i tile = hunt ? (lodge ? site.lodge_site(prey, homes) : tile2i::invalid)
                                 : (food ? site.food_site(type, homes) : tile2i::invalid);
        if (!tile.valid()) {
            continue;
        }
        if (hunt) {
            report(ref, "lodge", "lodges=%d wanted=%d animals=%d herds=%d", prey.lodges, site.lodges_wanted(prey),
              prey.animals, (int)prey.herds.size());
        }
        build_site(ref, type, tile, _rules.place_radius, _next_food_day, _rules.site.food_days);
        if (ref.built_today()) {
            return;
        }
    }
}

void reference_governor_t::monthly(reference_playthrough_t& ref) {
    if (!_active) {
        return;
    }
    _exports.note_month();
    if (!_rules.mood.days && !relieve_people(ref)) {
        check_tax(ref);
    }
    check_salary(ref);
    check_labor_focus(ref);
    check_monument_export(ref);
    if (!_rules.services_every) {
        return;
    }
    const auto& win = scenario().win_criteria;
    report(ref, "goals", "pop=%d/%d culture=%d/%d prosperity=%d/%d monument=%d/%d kingdom=%d/%d",
      city_population().current, win.population.goal, city_ratings().culture, win.culture.goal,
      city_ratings().prosperity, win.prosperity.goal, city_ratings().monument, win.monuments.goal,
      (int)city_kingdome().rating, win.kingdom.goal);
}

void reference_governor_t::daily(reference_playthrough_t& ref) {
    if (!_active) {
        return;
    }
    ++_day;
    if (_day == 1) {
        start_tax(ref);
    }
    check_mood(ref);
    update_reserve();
    _exports.note_day();
    watch_storage();
    const auto& goals = _rules.works.goals;
    while (_goal < (int)goals.size() && city_resource().yards_stored(goals[_goal].resource) >= goals[_goal].amount) {
        report(ref, "goal", "reached %s %d", resource_name(goals[_goal].resource).c_str(), goals[_goal].amount);
        governor_journal().act(e_journal_rule_goal, "reached",
          {{"resource", resource_name(goals[_goal].resource).c_str()}, {"amount", goals[_goal].amount}});
        ++_goal;
    }
    using job = void (reference_governor_t::*)(reference_playthrough_t&);
    struct job_t {
        job run;
        e_journal_rule rule;
    };
    static constexpr job_t jobs[] = {{&reference_governor_t::check_services, e_journal_rule_services},
      {&reference_governor_t::check_camps, e_journal_rule_camps},
      {&reference_governor_t::check_square, e_journal_rule_square},
      {&reference_governor_t::check_gods, e_journal_rule_gods},
      {&reference_governor_t::check_health, e_journal_rule_health},
      {&reference_governor_t::check_crime, e_journal_rule_crime},
      {&reference_governor_t::check_requests, e_journal_rule_requests},
      {&reference_governor_t::check_damage, e_journal_rule_damage},
      {&reference_governor_t::check_losses, e_journal_rule_repair},
      {&reference_governor_t::check_supply, e_journal_rule_supply},
      {&reference_governor_t::check_monument, e_journal_rule_monument},
      {&reference_governor_t::check_districts, e_journal_rule_districts},
      {&reference_governor_t::check_farming, e_journal_rule_farming},
      {&reference_governor_t::check_town, e_journal_rule_town},
      {&reference_governor_t::check_hamlets, e_journal_rule_hamlets},
      {&reference_governor_t::check_workforce, e_journal_rule_workforce},
      {&reference_governor_t::keep_works, e_journal_rule_keep_works},
      {&reference_governor_t::check_works, e_journal_rule_works},
      {&reference_governor_t::guard_works, e_journal_rule_guard_works},
      {&reference_governor_t::check_roads, e_journal_rule_roads},
      {&reference_governor_t::check_street, e_journal_rule_street},
      {&reference_governor_t::check_food, e_journal_rule_food},
      {&reference_governor_t::check_income, e_journal_rule_income},
      {&reference_governor_t::check_housing, e_journal_rule_housing},
      {&reference_governor_t::check_crowd, e_journal_rule_housing},
      {&reference_governor_t::check_beauty, e_journal_rule_beauty}};
    {
        governor_journal_t::scope_t scope(e_journal_rule_army);
        check_army(ref);
    }
    for (const job_t& entry : jobs) {
        if (one_building_per_day() && ref.built_today()) {
            break;
        }
        governor_journal_t::scope_t scope(entry.rule);
        (this->*entry.run)(ref);
    }
    {
        governor_journal_t::scope_t scope(e_journal_rule_ruins);
        check_ruins(ref);
    }
    check_funds(ref);
    check_labour(ref);
    check_jobs(ref);
    check_defense(ref);
    check_trade(ref);
}

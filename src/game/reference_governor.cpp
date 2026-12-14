#include "game/reference_governor.h"

#include "building/building.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "city/city_labor.h"
#include "city/city_maintenance.h"
#include "core/calc.h"
#include "figure/figure.h"
#include "figure/formation.h"
#include "game/game_events.h"
#include "game/reference_playthrough.h"
#include "grid/routing/routing.h"
#include "scenario/invasion_auto_resolve.h"

#include <algorithm>
#include <vector>

static void reference_governor_subscribe_events() {
    events::subscribe([](event_fire_damage ev) { reference_playthrough().governor().on_damage(ev.bid, true); });
    events::subscribe([](event_collase_damage ev) { reference_playthrough().governor().on_damage(ev.bid, false); });
}
static events::session_subscriber g_reference_governor_session(&reference_governor_subscribe_events);

template <typename... Args>
void reference_governor_t::report(reference_playthrough_t& ref, pcstr rule, pcstr fmt, const Args&... args) const {
    bstring256 what;
    what.printf(fmt, args...);
    bstring512 line;
    line.printf("gov %s %s %s", rule, what.c_str(), ref.date().c_str());
    ref.log_text(line.c_str());
}

void reference_governor_t::start(const reference_governor_rules_t& rules) {
    _rules = rules;
    _active = true;
    _imports_paused = false;
    _defending = false;
    _shortage_days = 0;
    _damage.clear();
    _resting.clear();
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
    const int bid = ref.place_near(type, damage.tile, _rules.place_radius);
    if (bid) {
        const tile2i placed = building_get(bid)->tile;
        report(ref, rule, "placed %s at %d,%d for %d,%d", e_building_type_tokens.name(type), placed.x(), placed.y(),
          damage.tile.x(), damage.tile.y());
    } else {
        report(ref, rule, "no_site for %d,%d", damage.tile.x(), damage.tile.y());
    }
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
    } else if (_imports_paused && funds >= _rules.import_resume_above) {
        _imports_paused = false;
        ref.pause_imports(false);
        report(ref, "funds", "resumed imports funds=%d", funds);
    }
}

void reference_governor_t::check_labour(reference_playthrough_t& ref) {
    if (!_rules.shortage_days) {
        return;
    }
    const auto& labor = city_labor();
    const bool shortage = labor.workers_needed > 0 && labor.unemployment_percentage <= _rules.shortage_unemployment;
    _shortage_days = shortage ? _shortage_days + 1 : 0;
    if (_shortage_days < _rules.shortage_days) {
        return;
    }
    _shortage_days = 0;
    const xstring row = ref.release_reserve("housing");
    if (!row.empty()) {
        report(ref, "shortage", "released %s unfilled=%d", row.c_str(), labor.workers_needed);
    }
}

void reference_governor_t::check_defense(reference_playthrough_t& ref) {
    if (!_rules.defend_city) {
        return;
    }
    std::vector<formation*> enemies;
    std::vector<formation*> companies;
    formations().foreach ([&](formation* m) {
        if (m->num_figures <= 0 || m->is_herd) {
            return;
        }
        if (!m->own_batalion) {
            if (!invasion_auto_resolve().is_formation_frozen(m)) {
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
            if (!m->is_at_fort && m->standard_tile != m->home) {
                events::emit(event_player_formation_return_home{m->id});
                report(ref, "defend", "company %d back to fort", m->batalion_id);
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
                if (!m->is_at_fort && m->standard_tile != m->home) {
                    events::emit(event_player_formation_return_home{m->id});
                    report(ref, "defend", "company %d back to fort, morale %d", m->batalion_id, m->morale);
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
    }
}

void reference_governor_t::daily(reference_playthrough_t& ref) {
    if (!_active) {
        return;
    }
    for (const damage_t& damage : _damage) {
        cover_damage(ref, damage);
    }
    _damage.clear();
    check_funds(ref);
    check_labour(ref);
    check_defense(ref);
}

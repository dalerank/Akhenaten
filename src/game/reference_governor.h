#pragma once

#include "building/building_type.h"
#include "core/archive.h"
#include "core/bstring.h"
#include "core/svector.h"
#include "core/point.h"
#include "game/resource.h"

struct reference_governor_rules_t {
    int fire_cover_radius;
    int collapse_cover_radius;
    int place_radius;
    int reclear_ruins;
    int shortage_unemployment;
    int shortage_days;
    int import_pause_below;
    int import_resume_above;
    int defend_city;
    int defend_min_morale;
    int retarget_distance;
    int trade_priority;
    int starving_houses;
    int trade_hold_months;
    int keep_food_imports;
};
ANK_CONFIG_STRUCT(reference_governor_rules_t, fire_cover_radius, collapse_cover_radius, place_radius, reclear_ruins,
  shortage_unemployment, shortage_days, import_pause_below, import_resume_above, defend_city, defend_min_morale,
  retarget_distance, trade_priority, starving_houses, trade_hold_months, keep_food_imports)

class reference_playthrough_t;
struct reference_row_t;

class reference_governor_t {
public:
    void start(const reference_governor_rules_t& rules);
    void stop();
    void on_damage(int bid, bool fire);
    void daily(reference_playthrough_t& ref);

    bool reclears_ruins() const { return _active && _rules.reclear_ruins; }
    bool holds_import(e_resource resource) const;

private:
    struct damage_t {
        tile2i tile;
        bool fire;
    };

    bool covered(tile2i tile, e_building_type type, int radius) const;
    void cover_damage(reference_playthrough_t& ref, const damage_t& damage);
    void check_funds(reference_playthrough_t& ref);
    void check_labour(reference_playthrough_t& ref);
    void check_defense(reference_playthrough_t& ref);
    void check_trade(reference_playthrough_t& ref);
    int import_route(e_resource resource) const;
    int monument_missing(e_resource resource) const;
    bool contested(e_resource resource) const;
    bool starving() const;
    e_resource trade_focus(const svector<const reference_row_t*, 16>& imports) const;
    void hold_imports(reference_playthrough_t& ref, const svector<const reference_row_t*, 16>& imports);

    template <typename... Args>
    void report(reference_playthrough_t& ref, pcstr rule, pcstr fmt, const Args&... args) const;

    reference_governor_rules_t _rules = {};
    bool _active = false;
    bool _imports_paused = false;
    bool _defending = false;
    int _shortage_days = 0;
    svector<damage_t, 32> _damage;
    svector<int, 8> _resting;
    int _trade_month = -1;
    e_resource _trade_focus = RESOURCE_NONE;
    e_resource _trade_candidate = RESOURCE_NONE;
    int _trade_candidate_months = 0;
    svector<e_resource, 16> _trade_held;
};

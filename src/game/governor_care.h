#pragma once

#include "building/building_type.h"
#include "core/archive.h"
#include "core/point.h"
#include "core/svector.h"
#include "game/gods.h"
#include "game/resource.h"

#include <functional>

struct god_state;

struct governor_care_rules_t {
    int mood_low;
    int mood_high;
    int tax_floor;
    int tax_step;
    int wages_over;
    int square_radius;
    int square_funds;
    int festival_funds;
    int god_low;
    int god_festival_months;
    int god_coverage;
    int temple_funds;
    int health_risk;
    int health_radius;
    int health_days;
    int request_funds;
    int retry_days;
};
ANK_CONFIG_STRUCT(governor_care_rules_t, mood_low, mood_high, tax_floor, tax_step, wages_over, square_radius,
  square_funds, festival_funds, god_low, god_festival_months, god_coverage, temple_funds, health_risk, health_radius,
  health_days, request_funds, retry_days)

class governor_care_t {
public:
    explicit governor_care_t(const governor_care_rules_t& rules) : _rules(rules) {}

    static bool short_of_people();
    static int empty_houses();

    bool unhappy() const;
    bool can_press() const;
    int tax_relief() const;
    int wage_relief() const;

    bool wants_square() const;
    bool find_square(const std::function<bool(tile2i)>& reserved, tile2i& corner) const;
    bool build_square(tile2i corner) const;
    e_god festival_god() const;
    void hold_festival(e_god god) const;

    e_god neglected_god() const;
    static tile2i housing_center();

    struct sick_house_t {
        e_building_type healer;
        tile2i tile;
        int risk;
    };
    sick_house_t sick_house() const;

private:
    const god_state* worst_god() const;
    static bool square_road(int dx, int dy);
    static void place(tile2i tile);
    static bool build_mode(e_building_type type);

    const governor_care_rules_t& _rules;
};

class governor_requests_t {
public:
    void reset() { _held.clear(); }
    e_resource answer(const governor_care_rules_t& rules);

private:
    struct held_export_t {
        e_resource resource;
        int keep;
    };

    void hold_export(e_resource resource, int amount);
    void release_exports(const svector<e_resource, 8>& asked);

    svector<held_export_t, 8> _held;
};

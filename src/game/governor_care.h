#pragma once

#include "building/building_type.h"
#include "core/config_reflect.h"
#include "core/point.h"
#include "core/svector.h"
#include "game/gods.h"
#include "game/resource.h"

#include <functional>
#include <vector>

struct god_state;
struct scenario_request;
class io_buffer;

struct governor_care_rules_t {
    int mood_low;
    int mood_high;
    int mood_spare;
    int tax_floor;
    int tax_step;
    int wages_over;
    int square_radius;
    int square_funds;
    int festival_funds;
    int god_low;
    int god_festival_months;
    int god_coverage;
    int god_wrath;
    int temple_funds;
    int health_risk;
    int health_radius;
    int health_days;
    int health_people;
    int health_credit;
    int malaria_months;
    int malaria_months_near;
    int malaria_people;
    int malaria_reach;
    int malaria_grace_days;
    int malaria_healers;
    int cover_houses;
    int cover_radius;
    int request_funds;
    int request_margin;
    int request_radius;
    int request_shortage;
    int gift_margin;
    int gift_savings;
    int gift_size;
    int gift_salary;
    int gift_salary_funds;
    int retry_days;
    int crime_risk;
    int crime_people;
    int crime_radius;
    int crime_days;
    int crime_credit;
    int service_gap;
};
ANK_CONFIG_STRUCT(governor_care_rules_t, mood_low, mood_high, mood_spare, tax_floor, tax_step, wages_over,
  square_radius, square_funds, festival_funds, god_low, god_festival_months, god_coverage, god_wrath, temple_funds,
  health_risk, health_radius, health_days, health_people, health_credit, malaria_months, malaria_months_near,
  malaria_people, malaria_reach, malaria_grace_days, malaria_healers, cover_houses, cover_radius, request_funds,
  request_margin, request_radius, request_shortage, gift_margin, gift_savings, gift_size, gift_salary,
  gift_salary_funds, retry_days, crime_risk, crime_people, crime_radius, crime_days, crime_credit, service_gap)

class governor_care_t {
public:
    explicit governor_care_t(const governor_care_rules_t& rules) : _rules(rules) {}

    static bool short_of_people();
    static int empty_houses();

    bool unhappy() const;
    bool can_press() const;
    int tax_relief() const;
    int wage_relief() const;
    int wage_saving() const;

    bool wants_square() const;
    bool find_square(const std::function<bool(tile2i)>& reserved, tile2i& corner) const;
    bool build_square(tile2i corner) const;
    e_god festival_god() const;
    void hold_festival(e_god god) const;

    bool wants_gift() const;
    void send_gift() const;
    int salary_rank() const;

    e_god neglected_god() const;
    static tile2i housing_center();

    struct sick_house_t {
        e_building_type healer;
        tile2i tile;
        int risk;
    };
    struct healer_site_t {
        tile2i tile;
        int day;
        e_building_type type = BUILDING_APOTHECARY;
    };
    using healer_sites_t = std::vector<healer_site_t>;
    sick_house_t sick_house(const healer_sites_t& fresh) const;
    sick_house_t uncovered_houses() const;
    sick_house_t lawless_houses() const;
    tile2i unblessed_houses(e_god god) const;
    void forget_started(healer_sites_t& fresh, int day) const;
    sick_house_t malaria_danger(healer_sites_t& fresh, int day) const;

private:
    struct home_t {
        tile2i tile;
        int people;
        bool urgent;
    };

    sick_house_t unreached_sick(const healer_sites_t& fresh) const;
    static sick_house_t densest(e_building_type type, const std::vector<home_t>& homes, int radius);
    const god_state* worst_god() const;
    bool wrathful(const god_state& god) const;
    static bool square_road(int dx, int dy);
    static void place(tile2i tile);
    static bool build_mode(e_building_type type);

    const governor_care_rules_t& _rules;
};

struct governor_producer_site_t {
    e_building_type producer = BUILDING_NONE;
    e_resource resource = RESOURCE_NONE;
    tile2i center = tile2i::invalid;
};

class governor_requests_t {
public:
    void reset() {
        _held.clear();
        _stockpiled.clear();
    }
    e_resource answer(const governor_care_rules_t& rules);
    void release();
    bool wants(e_resource resource) const;
    const svector<e_resource, 8>& wanted() const { return _stockpiled; }
    governor_producer_site_t missing_producer(const governor_care_rules_t& rules) const;

    void bind(io_buffer* iob);

    static constexpr int bind_size = 8 * (sizeof(uint8_t) + sizeof(int32_t)) + 8 * sizeof(uint8_t);

private:
    struct held_export_t {
        e_resource resource;
        int keep;
    };

    static e_building_type producer_of(e_resource resource);
    static int monthly_output(e_resource resource, bool staffed, tile2i& last_site);
    static bool runs_late(const scenario_request& request, const governor_care_rules_t& rules);
    static tile2i farmland_near(tile2i center);
    static bool has_supply(e_resource raw, int output, int missing);
    void stockpile(const svector<e_resource, 8>& wanted);
    void hold_export(e_resource resource, int amount);
    void release_exports(const svector<e_resource, 8>& asked);

    svector<held_export_t, 8> _held;
    svector<e_resource, 8> _stockpiled;
};

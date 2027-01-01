#pragma once

#include "building/building_type.h"
#include "core/config_reflect.h"
#include "core/property_access.h"
#include "core/svector.h"
#include "core/xstring.h"
#include "game/governor_care.h"
#include "game/governor_ground.h"
#include "game/resource.h"
#include "core/point.h"

#include <array>
#include <vector>

class building_house;
struct house_demands_missing;

struct ai_governor_need_t {
    xstring need;
    xstring job;
    bool urgent;
    bool any_serves;
    int radius;
    e_building_type supplier;
    svector<e_building_type, 8> buildings;
};
ANK_CONFIG_STRUCT(ai_governor_need_t, need, job, urgent, any_serves, radius, supplier, buildings)

struct ai_governor_settings_t {
    bool clear_ruins;
    bool cover_fire;
    bool cover_collapse;
    bool build_housing;
    bool serve_water;
    bool serve_food;
    bool serve_religion;
    bool serve_health;
    bool serve_entertainment;
    bool collect_taxes;
    bool defend_city;
    bool hold_funds;
    bool manage_trade;
    bool open_routes;
    bool mine_gold;
    bool catch_fish;
    int target_population;
    int min_funds;
    int fire_risk;
    int collapse_risk;
    int cover_radius;
    int place_radius;
    int housing_room;
    int lots_per_day;
    int ruins_per_day;
    int sites_per_day;
    int needs_per_day;
    int tax_radius;
    int food_months;
    int farm_radius;
    int farm_days;
    int max_unemployment;
    int labor_shortage;
    int retry_days;
    int retarget_distance;
    int target_funds;
    int funds_margin;
    int max_tax_rate;
    int wage_cut;
    int finance_days;
    int trade_days;
    int trade_changes;
    int export_keep;
    int route_margin;
    int route_days;
    int mine_funds;
    int mine_people;
    int mine_days;
    int palace_radius;
    int fish_months;
    int fish_days;
    int wharf_catch;
    int wharves_per_point;
    int boat_range;
    int spare_workers;
    int outpost_road;
    int outpost_lots;
    int outpost_radius;
    governor_care_rules_t care;
    svector<ai_governor_need_t, 16> needs;
    svector<e_building_type, 8> food_farms;
    svector<e_building_type, 8> mines;
};
ANK_CONFIG_STRUCT(ai_governor_settings_t, clear_ruins, cover_fire, cover_collapse, build_housing, serve_water,
  serve_food, serve_religion, serve_health, serve_entertainment, collect_taxes, defend_city, hold_funds, manage_trade,
  open_routes, mine_gold, catch_fish, target_population, min_funds, fire_risk, collapse_risk, cover_radius,
  place_radius, housing_room, lots_per_day, ruins_per_day, sites_per_day, needs_per_day, tax_radius, food_months,
  farm_radius, farm_days, max_unemployment, labor_shortage, retry_days, retarget_distance, target_funds, funds_margin,
  max_tax_rate, wage_cut, finance_days, trade_days, trade_changes, export_keep, route_margin, route_days, mine_funds,
  mine_people, mine_days, palace_radius, fish_months, fish_days, wharf_catch, wharves_per_point, boat_range,
  spare_workers, outpost_road, outpost_lots, outpost_radius, care, needs, food_farms, mines)
ANK_CONFIG_PROPERTY(ai_governor_settings_t, clear_ruins, cover_fire, cover_collapse, build_housing, serve_water,
  serve_food, serve_religion, serve_health, serve_entertainment, collect_taxes, defend_city, hold_funds, manage_trade,
  open_routes, mine_gold, catch_fish, target_population, min_funds, fire_risk, collapse_risk, cover_radius,
  place_radius, housing_room, lots_per_day, ruins_per_day, sites_per_day, needs_per_day, tax_radius, food_months,
  farm_radius, farm_days, max_unemployment, labor_shortage, retry_days, retarget_distance, target_funds, funds_margin,
  max_tax_rate, wage_cut, finance_days, trade_days, trade_changes, export_keep, route_margin, route_days, mine_funds,
  mine_people, mine_days, palace_radius, fish_months, fish_days, wharf_catch, wharves_per_point, boat_range,
  spare_workers, outpost_road, outpost_lots, outpost_radius)

class ai_governor_t {
    friend struct ai_governor_chunk;

public:
    void reset();
    void loaded(bool active, bool has_jobs, bool has_outposts);
    void after_tick();

    ai_governor_settings_t& settings();
    bool active() const { return _active; }
    void set_active(bool active);

private:
    using resource_flags = std::array<bool, RESOURCES_MAX>;

    struct need_site_t {
        e_building_type type;
        tile2i tile;
        bool urgent;
        int order;
        int radius;
    };

    struct failed_site_t {
        e_building_type type;
        tile2i tile;
        int until_day;
    };

    void load_settings();
    bool saving_funds() const;
    bool can_spend(bool urgent) const;
    bool enter_build_mode(e_building_type type);
    static tile2i cursor_for(tile2i corner, int size);
    bool place_at(e_building_type type, tile2i tile);
    tile2i place_near(e_building_type type, tile2i center, int radius, int gap = 0);
    bool covered(tile2i tile, e_building_type type) const;
    bool covered(tile2i tile, e_building_type type, int radius) const;
    void use_tool(tile2i tile);
    void clear_ruins();
    void cover_risks(bool fire);
    void build_housing();
    bool job_enabled(const xstring& job) const;
    bool house_lacks(const house_demands_missing& missing, const xstring& need) const;
    e_building_type pick_service(const ai_governor_need_t& need, tile2i tile) const;
    void add_need_site(std::vector<need_site_t>& sites, const need_site_t& site) const;
    void note_house_needs(building_house& house, std::vector<need_site_t>& sites) const;
    void note_tax_need(building_house& house, std::vector<need_site_t>& sites) const;
    bool failed_near(e_building_type type, tile2i tile, int radius) const;
    void serve_needs();
    void grow_food();
    bool find_workers(e_building_type type, int days);
    bool can_afford(e_building_type type, int road, int reserve = 0) const;
    static void chart(governor_ground_t& ground, tile2i hub, tile2i corner = tile2i::invalid, int size = 0);
    int outpost_road(const governor_ground_t& ground, e_building_type type, tile2i tile);
    bool build_outpost(e_building_type type, tile2i tile, tile2i hub);
    bool settle_outposts(const svector<e_building_type, 8>& types);
    bool house_gold(tile2i homes);
    void mine_gold();
    void catch_fish();
    void defend();
    void hold_treasury();
    bool relieve_people();
    void hold_festivals();
    void please_gods();
    void heal_houses();
    void answer_requests();
    void note_trade_needs(resource_flags& needed) const;
    void set_import(e_resource resource, bool on);
    void set_export(e_resource resource, int keep);
    void manage_trade();
    void open_trade_route(const resource_flags& needed, const resource_flags& surplus);

    template <typename... Args>
    void report(pcstr fmt, const Args&... args) const;

    ai_governor_settings_t _settings = {};
    bool _settings_pending = true;
    bool _active = false;
    int _last_day = -1;
    int _next_house = 0;
    int _next_farm_day = 0;
    int _next_mine_day = 0;
    int _next_wharf_day = 0;
    int _hire_until_day = 0;
    std::vector<failed_site_t> _failed_sites;
    bool _defending = false;
    bool _reported_no_army = false;
    int _next_finance_day = 0;
    int _next_trade_day = 0;
    int _next_route_day = 0;
    int _next_square_day = 0;
    int _next_temple_day = 0;
    int _next_health_day = 0;
    governor_care_t::healer_sites_t _fresh_healers;
    int _next_request_day = 0;
    governor_requests_t _requests;
};

ai_governor_t& ai_governor();

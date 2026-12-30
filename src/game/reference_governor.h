#pragma once

#include "building/building_type.h"
#include "city/labor_category.h"
#include "core/config_reflect.h"
#include "core/bstring.h"
#include "core/svector.h"
#include "core/point.h"
#include "core/xstring.h"
#include "game/governor_army.h"
#include "game/governor_beauty.h"
#include "game/governor_care.h"
#include "game/governor_income.h"
#include "game/governor_crossing.h"
#include "game/governor_district.h"
#include "game/governor_export.h"
#include "game/governor_ground.h"
#include "game/governor_site.h"
#include "game/governor_repair.h"
#include "game/governor_roads.h"
#include "game/governor_ruins.h"
#include "game/governor_supply.h"
#include "game/governor_town.h"
#include "game/governor_trade.h"
#include "game/resource.h"

#include <array>
#include <functional>

struct reference_zone_t {
    xstring kind;
    int x;
    int y;
    int w;
    int h;
};
ANK_CONFIG_STRUCT(reference_zone_t, kind, x, y, w, h)

struct reference_governor_rules_t {
    int fire_cover_radius;
    int collapse_cover_radius;
    int place_radius;
    int reclear_ruins;
    int shortage_unemployment;
    int shortage_days;
    int shortage_max_lots;
    int jobs_unemployment;
    int jobs_days;
    int jobs_funds;
    svector<e_labor_category, 8> labor_focus;
    int labor_focus_people;
    int labor_focus_below;
    int labor_focus_drop;
    int monument_funds_low;
    int monument_funds_high;
    int monument_export_keep;
    int import_pause_below;
    int import_resume_above;
    int defend_city;
    int defend_min_morale;
    int retarget_distance;
    int trade_priority;
    int starving_houses;
    int trade_hold_months;
    int keep_food_imports;
    int services_every;
    int services_min_funds;
    int services_cooldown;
    int services_radius;
    int services_patience;
    int tax_min_houses;
    int tax_min;
    int tax_max;
    int tax_raise_below;
    int tax_lower_above;
    int camps_every;
    int camps_max;
    int camps_min_funds;
    int camps_min_unemployment;
    int camps_radius;
    int hire_reserve;
    int hire_food_months;
    int tax_start;
    governor_care_rules_t care;
    governor_site_rules_t site;
    governor_income_rules_t income;
    governor_beauty_rules_t beauty;
    governor_crossing_rules_t crossing;
    governor_district_rules_t district;
    governor_town_rules_t town;
    governor_farming_rules_t farming;
    governor_workforce_rules_t workforce;
    governor_mood_rules_t mood;
    governor_trade_rules_t works;
    governor_supply_rules_t supply;
    governor_storage_rules_t storage;
    governor_repair_rules_t repair;
    governor_roads_rules_t roads;
    governor_army_rules_t army;
    governor_ruins_rules_t ruins;
    e_building_type temple;
    svector<reference_zone_t, 16> zones;
};
ANK_CONFIG_STRUCT(reference_governor_rules_t, fire_cover_radius, collapse_cover_radius, place_radius, reclear_ruins,
  shortage_unemployment, shortage_days, shortage_max_lots, jobs_unemployment, jobs_days, jobs_funds, labor_focus,
  labor_focus_people, labor_focus_below, labor_focus_drop, monument_funds_low, monument_funds_high,
  monument_export_keep, import_pause_below, import_resume_above, defend_city, defend_min_morale, retarget_distance,
  trade_priority, starving_houses, trade_hold_months, keep_food_imports, services_every, services_min_funds,
  services_cooldown, services_radius, services_patience, tax_min_houses, tax_min, tax_max, tax_raise_below,
  tax_lower_above, camps_every, camps_max, camps_min_funds, camps_min_unemployment, camps_radius, hire_reserve,
  hire_food_months, tax_start, care, site, income, beauty, crossing, district, town, farming, workforce, mood, works,
  supply, storage, repair, roads, army, ruins, temple, zones)

class reference_playthrough_t;
struct reference_row_t;
class building;
class building_house;

class reference_governor_t {
public:
    void start(const reference_governor_rules_t& rules);
    void stop();
    void on_damage(int bid, bool fire);
    void on_invasion_warning(int invasion_id, int amount, int months_left, int route);
    void daily(reference_playthrough_t& ref);
    void monthly(reference_playthrough_t& ref);

    bool reclears_ruins() const { return _active && _rules.reclear_ruins; }
    bool one_building_per_day() const { return _active && _rules.site.housing_room; }
    bool keeps_free(e_building_type type, tile2i tile) const;
    bool cuts_off(tile2i tile, int size);
    bool holds_import(e_resource resource) const;
    bool in_zone(xstring kind, tile2i tile, int size) const;
    bool refuses_hire(e_building_type type) const;
    bool goals_met() const { return _goal >= (int)_rules.works.goals.size(); }

private:
    struct damage_t {
        tile2i tile;
        bool fire;
    };

    struct need_t {
        e_building_type type;
        int zone;
        int houses;
        int sum_x;
        int sum_y;
    };

    struct placed_t {
        e_building_type type;
        int day;
    };

    struct placement_t {
        e_building_type type;
        tile2i center;
        int radius;
        int link;
        int link_cost;
        std::function<bool(tile2i)> fits = {};
        std::function<int(tile2i)> worth = {};
        bool civic = false;
        vec2i door = {0, 0};
    };

    bool covered(tile2i tile, e_building_type type, int radius) const;
    void cover_damage(reference_playthrough_t& ref, const damage_t& damage);
    void check_funds(reference_playthrough_t& ref);
    void check_labour(reference_playthrough_t& ref);
    void check_jobs(reference_playthrough_t& ref);
    void check_labor_focus(reference_playthrough_t& ref);
    void check_monument_export(reference_playthrough_t& ref);
    void check_defense(reference_playthrough_t& ref);
    bool defends() const;
    void check_army(reference_playthrough_t& ref);
    const governor_threat_t* next_threat() const;
    static int own_soldiers();
    static int fort_count();
    e_building_type army_fort() const;
    tile2i invasion_point(int route) const;
    tile2i defence_site(const governor_threat_t& threat) const;
    static void defence_area(e_building_type type, vec2i yard_offset, tile2i tile, tile2i& from, tile2i& to);
    bool crowded(tile2i from, tile2i to) const;
    int place_defence(reference_playthrough_t& ref, e_building_type type, tile2i site);
    void arm_infantry(reference_playthrough_t& ref, tile2i site);
    void check_trade(reference_playthrough_t& ref);
    int import_route(e_resource resource) const;
    int monument_missing(e_resource resource) const;
    bool contested(e_resource resource) const;
    bool starving() const;
    e_resource trade_focus(const svector<const reference_row_t*, 16>& imports) const;
    void hold_imports(reference_playthrough_t& ref, const svector<const reference_row_t*, 16>& imports);
    void check_services(reference_playthrough_t& ref);
    void check_tax(reference_playthrough_t& ref);
    void start_tax(reference_playthrough_t& ref);
    void check_camps(reference_playthrough_t& ref);
    bool relieve_people(reference_playthrough_t& ref);
    void check_salary(reference_playthrough_t& ref);
    void check_square(reference_playthrough_t& ref);
    void check_gods(reference_playthrough_t& ref);
    void check_health(reference_playthrough_t& ref);
    void check_crime(reference_playthrough_t& ref);
    void check_requests(reference_playthrough_t& ref);
    void check_damage(reference_playthrough_t& ref);
    void check_housing(reference_playthrough_t& ref);
    void check_food(reference_playthrough_t& ref);
    void check_street(reference_playthrough_t& ref);
    void check_income(reference_playthrough_t& ref);
    void check_beauty(reference_playthrough_t& ref);
    bool lay_decor(reference_playthrough_t& ref, e_building_type type, const std::vector<tile2i>& strip);
    bool build_road(reference_playthrough_t& ref, const governor_site_t::road_t& road, pcstr reason);
    void check_districts(reference_playthrough_t& ref);
    void check_lots(reference_playthrough_t& ref);
    void check_crowd(reference_playthrough_t& ref);
    building_house* spare_home() const;
    void check_farming(reference_playthrough_t& ref);
    void check_town(reference_playthrough_t& ref);
    void check_hamlets(reference_playthrough_t& ref);
    void check_workforce(reference_playthrough_t& ref);
    void check_mood(reference_playthrough_t& ref);
    void update_reserve();
    bool housed_road(tile2i tile) const;
    std::vector<tile2i> access_roads(const building& b) const;
    std::vector<tile2i> road_route(const std::vector<tile2i>& starts, int depth, std::vector<int16_t>& distance) const;
    bool lay_connector(reference_playthrough_t& ref, const std::vector<tile2i>& starts,
      const std::vector<int16_t>& on_roads);
    bool route_lot(reference_playthrough_t& ref, const std::vector<tile2i>& route, tile2i& placed);
    void housed_field(std::vector<int16_t>& distance) const;
    int hamlet_homes(tile2i work) const;
    void plan_districts(reference_playthrough_t& ref);
    std::vector<tile2i> find_docks(reference_playthrough_t& ref);
    tile2i main_dock() const { return _docks.empty() ? tile2i::invalid : _docks.front(); }
    void cross_water(reference_playthrough_t& ref);
    bool place_ferry(reference_playthrough_t& ref, const governor_crossing_t::site_t& site, governor_ground_t& ground);
    bool cross_to_source(reference_playthrough_t& ref, e_building_type type, const std::function<bool(tile2i)>& fits);
    bool known_land(tile2i tile) const;
    tile2i city_center() const;
    governor_ground_t& ground_near(tile2i tile);
    bool wants_lots() const;
    int expected_unemployment() const;
    static bool only_people_missing();
    int lot_reserve() const;
    void build_streets(reference_playthrough_t& ref, const governor_district_t& district);
    void build_services(reference_playthrough_t& ref, const governor_district_t& district);
    void clear_ruin(reference_playthrough_t& ref, tile2i tile, int size);
    enum e_road_care { e_road_clear_of_services, e_road_clear_of_districts, e_road_through_lots };
    int place_linked(reference_playthrough_t& ref, const placement_t& wish);
    int place_close(reference_playthrough_t& ref, e_building_type type, tile2i center, int radius, int gap = 0);
    bool crowds(e_building_type type, tile2i tile) const;
    int place_healer(reference_playthrough_t& ref, const governor_care_t::sick_house_t& danger);
    int place_linked(reference_playthrough_t& ref, const placement_t& wish, e_road_care care, bool lanes);
    void keep_ferries(reference_playthrough_t& ref);
    void keep_ferry(reference_playthrough_t& ref, const std::array<tile2i, 2>& ferry);
    tile2i nearest_source(tile2i middle) const;
    void check_works(reference_playthrough_t& ref);
    void keep_works(reference_playthrough_t& ref);
    bool keep_docks(reference_playthrough_t& ref);
    void watch_ships();
    static bool by_sea(int city);
    static bool sea_trade(e_resource resource);
    void guard_works(reference_playthrough_t& ref);
    void choose_works(reference_playthrough_t& ref);
    bool sell_surplus(reference_playthrough_t& ref);
    bool build_exports(reference_playthrough_t& ref);
    bool widen_exports(reference_playthrough_t& ref);
    bool can_invest(int cost, int income) const;
    int goods_income(e_resource resource, int city) const;
    bool chase_goal(reference_playthrough_t& ref);
    bool build_chain(reference_playthrough_t& ref, e_resource resource, bool feeds = false);
    void bar_works(reference_playthrough_t& ref, pcstr why);
    bool open_partner(reference_playthrough_t& ref, int id);
    bool trade_in(reference_playthrough_t& ref, pcstr action, e_resource resource, int amount);
    bool build_yard(reference_playthrough_t& ref, e_resource resource, tile2i center);
    void watch_storage();
    void check_storage(reference_playthrough_t& ref);
    static bool flows_in(e_resource resource);
    static int yard_room(e_resource resource, int& yards);
    static int granary_room(int& granaries);
    static int nearest_yard(e_resource resource, tile2i tile);
    tile2i storage_center(e_resource resource);
    tile2i far_market() const;
    void check_supply(reference_playthrough_t& ref);
    void balance_home_goods(reference_playthrough_t& ref);
    bool repairs(building& b) const;
    bool lane(tile2i tile) const;
    static bool stands(const governor_asset_t& asset);
    static e_resource only_good(building& b);
    bool lost_site(tile2i tile) const;
    void check_losses(reference_playthrough_t& ref);
    void check_roads(reference_playthrough_t& ref);
    void check_ruins(reference_playthrough_t& ref);
    static bool ruin(tile2i tile);
    int ruin_worth(reference_playthrough_t& ref, tile2i tile) const;
    std::vector<tile2i> ruin_patch(tile2i seed, int limit) const;
    bool lacks_good(const governor_home_good_t& good) const;
    bool supply(reference_playthrough_t& ref, e_resource resource, int stock);
    bool open_seller(reference_playthrough_t& ref);
    void supply_monument(reference_playthrough_t& ref);
    int monument_order(e_resource resource) const;
    static building* unfinished_monument();
    void check_monument(reference_playthrough_t& ref);
    bool start_monument(reference_playthrough_t& ref);
    bool open_material_seller(reference_playthrough_t& ref, building& site);
    static bool sold_to_us(e_resource resource);
    static void stop_import(e_resource resource);
    static int request_stock(e_resource resource);
    int place_works(reference_playthrough_t& ref, e_building_type type, tile2i center);
    int yards_for(e_resource resource, tile2i center);
    tile2i works_center(const governor_chain_t& chain) const;
    static int source_rim(tile2i tile, int size);
    static bool touches_terrain(tile2i tile, int size, int terrain);
    void refuse(reference_playthrough_t& ref, pcstr rule, e_building_type type) const;
    bool affordable(e_building_type type, int reserve) const;
    bool stands(const governor_district_t::slot_t& slot) const;
    tile2i slot_tile(const governor_district_t::slot_t& slot) const;
    bool place_shrine(reference_playthrough_t& ref, e_building_type type, const governor_district_t& district,
      const governor_district_t::slot_t& slot);
    int place_architect(reference_playthrough_t& ref, const std::function<bool(building&)>& wanted, int people,
      const std::function<int(const governor_architects_t::target_t&)>& place = {});
    bool place_district_architect(reference_playthrough_t& ref, const governor_district_t& district);
    bool architect_waits(building& post) const;
    void placed_architect(int bid);
    e_building_type divine_building(e_building_type type) const;
    void build_site(reference_playthrough_t& ref, e_building_type type, tile2i center, int radius, int& next_day,
      int days);
    void place_service(reference_playthrough_t& ref, const need_t& need);
    void add_need(svector<need_t, 32>& needs, e_building_type type, int zone, tile2i tile) const;
    tile2i need_center(const need_t& need) const;
    const need_t* pick_need(const svector<need_t, 32>& needs, int min_houses) const;
    int zone_of(xstring kind, tile2i tile, int size) const;
    e_building_type house_need(building_house& house) const;
    bool cooling_down(e_building_type type) const;
    bool overdue(e_building_type type) const;

    template <typename... Args>
    void report(reference_playthrough_t& ref, pcstr rule, pcstr fmt, const Args&... args) const {
        bstring256 what;
        what.printf(fmt, args...);
        write_report(ref, rule, what.c_str());
    }
    void write_report(reference_playthrough_t& ref, pcstr rule, pcstr what) const;

    reference_governor_rules_t _rules = {};
    bool _active = false;
    bool _imports_paused = false;
    bool _defending = false;
    bool _labor_focused = false;
    bool _monument_supplied = false;
    int _shortage_days = 0;
    int _idle_days = 0;
    int _day = 0;
    svector<damage_t, 32> _damage;
    svector<int, 8> _resting;
    int _trade_month = -1;
    e_resource _trade_focus = RESOURCE_NONE;
    e_resource _trade_candidate = RESOURCE_NONE;
    int _trade_candidate_months = 0;
    svector<e_resource, 16> _trade_held;
    svector<placed_t, 32> _placed;
    int _camps = 0;
    int _next_square_day = 0;
    int _next_temple_day = 0;
    int _next_health_day = 0;
    int _next_crime_day = 0;
    int _crowded_since = 0;
    int _next_shed_day = 0;
    int _apart = 0;
    std::vector<governor_care_t::healer_site_t> _fresh_healers;
    int _next_request_day = 0;
    governor_requests_t _requests;
    tile2i _center = tile2i::invalid;
    int _next_housing_day = 0;
    int _next_granary_day = 0;
    int _next_food_day = 0;
    int _next_street_day = 0;
    int _next_income_day = 0;
    int _next_beauty_day = 0;
    governor_ground_t _ground;
    governor_ground_t _outskirts;
    tile2i _landing = tile2i::invalid;
    std::array<tile2i, 2> _ferry;
    struct shore_t {
        std::array<tile2i, 2> ferry;
        tile2i landing;
        governor_ground_t ground;
    };
    std::vector<shore_t> _shores;
    struct hamlet_t {
        tile2i work;
        tile2i home;
        int day;
    };
    std::vector<hamlet_t> _hamlets;
    struct shrine_t {
        tile2i slot;
        tile2i tile;
    };
    std::vector<shrine_t> _shrines;
    struct architect_t {
        int bid;
        int day;
    };
    std::vector<architect_t> _architects;
    std::vector<architect_t> _architect_targets;
    struct unstaffed_t {
        int bid;
        int since;
        int lots;
        bool reported;
        std::vector<tile2i> homes;
    };
    std::vector<unstaffed_t> _unstaffed;
    std::vector<tile2i> _unreachable;
    std::vector<tile2i> _failed_links;
    int _mood_low_days = 0;
    int _mood_high_days = 0;
    int _jobs_relaxed_until = 0;
    int _reserve = 0;
    int _tax_dir = 0;
    int _tax_day = 0;
    bool _surveyed = false;
    governor_districts_t _districts;
    int _opened_districts = 0;
    int _next_farm_day = 0;
    int _next_town_day = 0;
    int _sites = 0;
    std::vector<tile2i> _docks;
    int _wanted_docks = 1;
    int _savings = 0;
    std::vector<governor_asset_t> _assets;
    int _next_repair_day = 0;
    int _next_roads_day = 0;
    int _next_ruins_day = 0;
    int _queue_days = 0;
    governor_chain_t _works;
    tile2i _works_site = tile2i::invalid;
    svector<e_building_type, 16> _works_barred;
    governor_exports_t _exports;
    e_resource _export_good = RESOURCE_NONE;
    e_export_narrow _export_narrow = e_export_narrow_count;
    int _next_works_day = 0;
    int _next_keep_day = 0;
    int _next_guard_day = 0;
    int _next_supply_day = 0;
    int _goal = 0;
    int _hold = 0;
    svector<e_resource, 16> _supplies;
    std::vector<governor_threat_t> _threats;
    int _next_army_day = 0;
    int _next_monument_day = 0;
    bool _armed = false;
    std::array<int, RESOURCES_MAX> _yard_short_days = {};
    int _granary_short_days = 0;
};

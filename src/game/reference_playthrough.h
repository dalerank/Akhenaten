#pragma once

#include "building/building_type.h"
#include "core/bstring.h"
#include "core/svector.h"
#include "core/xstring.h"
#include "core/point.h"
#include "game/reference_governor.h"
#include "game/resource.h"

#include <vector>

struct reference_row_t {
    int month;
    xstring name;
    xstring action;
    e_building_type building;
    int x;
    int y;
    int x2;
    int y2;
    int w;
    int h;
    int pop;
    int unemployment;
    e_building_type after;
    int value;
    int min_funds;
    int city;
    e_resource resource;
    int amount;
    xstring yard;
    xstring reserve;
    int size;
};

using reference_rows_t = svector<reference_row_t, 512>;

struct reference_mission_t {
    int seed;
    int month_cap;
    int blocked_days;
    int ticks_per_day;
    svector<e_resource, 8> city_stored;
    svector<e_resource, 8> yards_stored;
    reference_rows_t plan;
    reference_governor_rules_t governor;
};

class reference_playthrough_t {
public:
    static void add_plan(int mission, const xstring& file);
    static void add_row(reference_rows_t& plan, const reference_row_t& row);
    static bool find(int mission, reference_mission_t& out);

    bool load_and_start(int mission);
    void stop();

    bool active() const { return _active; }
    bool finished() const { return _finished; }
    int won_month() const { return _won_month; }
    reference_governor_t& governor() { return _governor; }
    bool built_today() const { return _built_today; }

private:
    friend class reference_governor_t;

    struct row_state {
        bool done;
        bool lost;
        bool check_access;
        int bid;
        int blocked_days;
        bool released;
        bool wait_logged;
    };

    void start(int mission);
    void after_tick();

    template <typename... Args>
    void log(pcstr fmt, const Args&... args) const;
    void log_text(pcstr text) const;
    bstring64 date() const;

    bool enter_build_mode(e_building_type type);
    void exit_build_mode();
    bool route_tiles(tile2i start, tile2i end, svector<tile2i, 400>& tiles) const;
    xstring place_road(const reference_row_t& row);
    xstring placement_error(int can);
    xstring place_lots(const reference_row_t& row);
    int decor_tiles(const reference_row_t& row) const;
    xstring place_decor(const reference_row_t& row);
    xstring place_building(const reference_row_t& row, row_state& state);
    xstring place_partner_landing(const reference_row_t& row, int first);
    xstring open_trade(const reference_row_t& row);
    xstring set_trade(const reference_row_t& row);
    xstring set_wages(const reference_row_t& row);
    xstring set_salary(const reference_row_t& row);
    xstring storage_accept(const reference_row_t& row);
    static bool sets_storage(const reference_row_t& row);
    int request_index(e_resource resource) const;
    xstring dispatch(const reference_row_t& row);
    xstring gift(const reference_row_t& row);
    void check_gift();
    int offered_gift() const;
    xstring accept_gift();
    int place_at(e_building_type type, tile2i tile);
    int place_building_at(e_building_type type, tile2i tile);
    bool lay_road(const std::vector<tile2i>& tiles);
    void clear_tile(tile2i tile, int size);
    bool accept_only(int bid, e_resource resource);
    int place_near(e_building_type type, tile2i center, int radius, xstring zone = "", bool spare_plan = false);
    bool planned_at(tile2i tile) const;
    bool reaches_road(e_building_type type, tile2i tile, int size) const;
    void pause_imports(bool pause);
    xstring release_reserve(xstring kind);
    int row_index(xstring name) const;
    bool row_builds(const reference_row_t& row) const;
    void site_area(const reference_row_t& row, tile2i& from, tile2i& to) const;
    vec2i site_size(e_building_type type) const;
    vec2i site_door(e_building_type type) const;
    template <typename Test>
    bool site_any(const reference_row_t& row, Test test) const;
    bool site_flooded(const reference_row_t& row) const;
    bool site_ruined(const reference_row_t& row) const;
    bool triggered(const reference_row_t& row) const;
    void clear_site(const reference_row_t& row);
    void restore_roads(const reference_row_t& lost);
    xstring run_row(const reference_row_t& row, row_state& state);
    bool ready(const reference_row_t& row, const row_state& state) const;
    bool play_rows();
    bool check_rows();
    void log_month_line();
    void fail(xstring reason);
    void finish();

    reference_mission_t _data;
    int _mission = 0;
    bool _active = false;
    bool _subscribed = false;
    svector<row_state, 512> _rows;
    int _month = 0;
    int _calendar_month = 0;
    int _ticks = 0;
    int _won_month = -1;
    bool _finished = false;
    bool _built_today = false;
    xstring _failed;
    int _gift_row = -1;
    int _gift_savings = 0;
    reference_governor_t _governor;
};

reference_playthrough_t& reference_playthrough();

#pragma once

#include "building/building_type.h"
#include "core/config_reflect.h"
#include "core/point.h"
#include "core/svector.h"
#include "core/xstring.h"
#include "game/governor_ground.h"

#include <vector>

struct governor_district_service_t {
    e_building_type building;
    int god;
    int people;
    int lots;
    int funds;
    int after_goals;
    int on_danger;
    svector<xstring, 5> streets;
};
ANK_CONFIG_STRUCT(governor_district_service_t, building, god, people, lots, funds, after_goals, on_danger, streets)

struct governor_district_rules_t {
    int inner;
    int depth;
    int min_length;
    int max_length;
    int max_exits;
    int min_lots;
    int extra_lots;
    int max_extra;
    int max_districts;
    int starts;
    int lot_people;
    int source_gap;
    int farm_gap;
    int works_gap;
    int gate;
    int link;
    int water_slot;
    svector<e_building_type, 8> sources;
    svector<governor_district_service_t, 32> services;
};
ANK_CONFIG_STRUCT(governor_district_rules_t, inner, depth, min_length, max_length, max_exits, min_lots, extra_lots,
  max_extra, max_districts, starts, lot_people, source_gap, farm_gap, works_gap, gate, link, water_slot, sources,
  services)

struct governor_district_t {
    struct slot_t {
        governor_district_service_t service;
        tile2i tile;
        int size;
    };

    tile2i corner;
    vec2i size;
    int depth;
    int room;
    std::vector<tile2i> streets;
    std::vector<slot_t> slots;
    std::vector<e_building_type> missing;
    std::vector<tile2i> lots;

    bool covers(tile2i tile) const;
    bool on_loop(tile2i tile) const;
    bool holds_lot(tile2i tile) const;
    tile2i center() const;
    int population() const;
};

class governor_districts_t {
public:
    void reset() { _districts.clear(); }
    void plan(const governor_district_rules_t& rules, governor_ground_t& ground, int people, tile2i entry,
      const std::vector<tile2i>& docks);
    bool reserved(tile2i tile) const;
    bool source(tile2i tile) const;
    bool service(tile2i tile) const;
    bool beside_service(tile2i tile) const;
    bool street(tile2i tile) const;
    bool works(tile2i tile) const;
    bool planned() const { return !_districts.empty(); }
    const std::vector<governor_district_t>& all() const { return _districts; }

private:
    struct planner_t;
    std::vector<governor_district_t> _districts;
    std::vector<uint8_t> _reserved;
    std::vector<uint8_t> _sources;
    std::vector<uint8_t> _services;
    std::vector<uint8_t> _beside;
    std::vector<uint8_t> _streets;
    std::vector<uint8_t> _works;
};

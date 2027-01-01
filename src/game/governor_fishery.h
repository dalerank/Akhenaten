#pragma once

#include "building/building_type.h"
#include "core/point.h"

#include <functional>

struct governor_fishery_rules_t {
    int months;
    int wharf_catch;
    int wharves_per_point;
    int boat_range;
};

class governor_fishery_t {
public:
    static constexpr int NO_ROAD = -1;

    struct site_t {
        e_building_type type = BUILDING_NONE;
        tile2i tile = tile2i::invalid;
    };
    using road_length_t = std::function<int(e_building_type, tile2i)>;

    explicit governor_fishery_t(const governor_fishery_rules_t& rules) : _rules(rules) {}

    int wharves_wanted() const;
    bool wanted() const;
    site_t next_site(tile2i granary, const road_length_t& road_length) const;

private:
    static bool lacks_shipwright();
    static bool short_of_food(int months);
    bool room_for_wharf() const;
    static bool wharf_without_boat();
    tile2i site(e_building_type type, tile2i granary, const road_length_t& road_length) const;
    static bool shore(tile2i tile, int size);
    static tile2i nearest_point(tile2i tile);
    static int wharves_at(tile2i point);

    governor_fishery_rules_t _rules;
};

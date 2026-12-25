#pragma once

#include "building/building_type.h"
#include "core/point.h"
#include "game/resource.h"

#include <cstdint>
#include <functional>
#include <vector>

class governor_ground_t {
public:
    static const vec2i SIDES[4];

    void survey(tile2i entry);
    bool surveyed() const { return !_land.empty(); }
    bool reachable(tile2i tile) const;
    bool buildable(tile2i tile) const;
    tile2i middle() const;

    void spread(const std::function<bool(tile2i)>& barred, const std::vector<tile2i>& planned = {});
    void walk(tile2i start, const std::function<bool(tile2i)>& barred = {});
    int distance(tile2i tile) const;
    int linked() const;
    int link(tile2i site, int size, tile2i& from) const;
    int link(tile2i site, vec2i size, tile2i& from) const;
    std::vector<tile2i> path(tile2i from) const;
    std::vector<int16_t> harvest_walks(e_resource resource) const;

    static bool clear(tile2i tile);
    static bool road(tile2i tile);
    static int deposit(e_resource resource, tile2i tile);
    static bool harvest(e_resource resource, tile2i tile);
    static bool inside(tile2i tile);

private:
    static bool shoulder(tile2i tile);
    static bool straight(tile2i tile, vec2i side);
    static bool paves(tile2i tile, vec2i side);

    std::vector<uint8_t> _land;
    std::vector<int16_t> _distance;
};

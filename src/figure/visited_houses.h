#pragma once

#include "core/flat_map.h"
#include "figure/figure.h"

#include <unordered_map>

class visited_houses_t {
public:
    bool visit(figure_id walker, building_id house);
    void forget(figure_id walker);
    void clear();

private:
    using houses_t = flat_map<building_id, bool, 64>;

    std::unordered_map<figure_id, houses_t> walkers;
};

visited_houses_t& visited_houses();

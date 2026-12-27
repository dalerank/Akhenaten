#include "figure/visited_houses.h"

visited_houses_t& visited_houses() {
    static visited_houses_t instance;
    return instance;
}

bool visited_houses_t::visit(figure_id walker, building_id house) {
    houses_t& houses = walkers[walker];
    if (houses.find(house) != houses.end()) {
        return false;
    }
    houses.insert({house, true});
    return true;
}

void visited_houses_t::forget(figure_id walker) {
    walkers.erase(walker);
}

void visited_houses_t::clear() {
    walkers.clear();
}

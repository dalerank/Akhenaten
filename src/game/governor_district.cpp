#include "game/governor_district.h"

#include "building/building_house.h"
#include "building/building_static_params.h"
#include "city/city_buildings.h"
#include "core/calc.h"
#include "grid/grid.h"
#include "grid/terrain.h"
#include "scenario/scenario.h"

#include <algorithm>

static constexpr int CELL = 2;
static constexpr int CELL_TILES = CELL * CELL;

bool governor_district_t::covers(tile2i tile) const {
    return tile.x() >= corner.x() - depth && tile.y() >= corner.y() - depth && tile.x() < corner.x() + size.x + depth
           && tile.y() < corner.y() + size.y + depth;
}

bool governor_district_t::on_loop(tile2i tile) const {
    const int x = tile.x() - corner.x();
    const int y = tile.y() - corner.y();
    return x >= 0 && y >= 0 && x < size.x && y < size.y && (!x || !y || x == size.x - 1 || y == size.y - 1);
}

bool governor_district_t::holds_lot(tile2i tile) const {
    return std::find(lots.begin(), lots.end(), tile) != lots.end();
}

tile2i governor_district_t::center() const {
    return tile2i(corner.x() + size.x / 2, corner.y() + size.y / 2);
}

int governor_district_t::population() const {
    int people = 0;
    buildings_house_do([&](building_house* house) {
        if (covers(house->base.tile)) {
            people += house->house_population();
        }
    });
    return people;
}

struct governor_districts_t::planner_t {
    const governor_district_rules_t& rules;
    governor_ground_t& ground;
    std::vector<governor_district_t>& districts;
    std::vector<uint8_t> sources;
    std::vector<uint8_t> taken;
    std::vector<uint8_t> kept;
    std::vector<uint8_t> works;

    bool usable(tile2i tile) const { return ground.buildable(tile) && !taken[tile.grid_offset()]; }

    void take(tile2i tile, int size) {
        for (int i = 0; i < size * size; ++i) {
            const tile2i at(tile.x() + i % size, tile.y() + i / size);
            if (governor_ground_t::inside(at)) {
                taken[at.grid_offset()] = 1;
            }
        }
    }

    int free_tiles(tile2i tile, int size) const {
        int count = 0;
        for (int i = 0; i < size * size; ++i) {
            count += usable(tile2i(tile.x() + i % size, tile.y() + i / size));
        }
        return count;
    }

    static void mark(std::vector<uint8_t>& marks, tile2i center, int size, int gap) {
        for (int dy = -gap; dy < size + gap; ++dy) {
            for (int dx = -gap; dx < size + gap; ++dx) {
                const tile2i tile(center.x() + dx, center.y() + dy);
                if (governor_ground_t::inside(tile)) {
                    marks[tile.grid_offset()] = 1;
                }
            }
        }
    }

    bool mined() const {
        return std::any_of(rules.sources.begin(), rules.sources.end(),
          [](e_building_type type) { return scenario().building_allowed(type); });
    }

    void mark_kept(const std::vector<tile2i>& docks) {
        kept.assign(GRID_SIZE_TOTAL, 0);
        if (!docks.empty() && rules.works_gap) {
            mark(kept, docks.front(), building_static_params::get(BUILDING_DOCK).building_size, rules.works_gap);
        }
        works = kept;
        const bool rock = rules.works_gap && mined();
        for (int y = 0; y < map_grid_height(); ++y) {
            for (int x = 0; x < map_grid_width(); ++x) {
                if (rules.farm_gap && map_terrain_is(tile2i(x, y), TERRAIN_FLOODPLAIN)) {
                    mark(kept, tile2i(x, y), 1, rules.farm_gap);
                } else if (rock && map_terrain_is(tile2i(x, y), TERRAIN_ROCK)) {
                    mark(kept, tile2i(x, y), 1, rules.works_gap);
                }
            }
        }
    }

    void mark_sources(const std::vector<tile2i>& docks) {
        sources.assign(GRID_SIZE_TOTAL, 0);
        for (const tile2i& dock : docks) {
            mark(sources, dock, building_static_params::get(BUILDING_DOCK).building_size, 1);
        }
        const bool rock = mined();
        for (int y = 0; y < map_grid_height() && rock; ++y) {
            for (int x = 0; x < map_grid_width(); ++x) {
                if (map_terrain_is(tile2i(x, y), TERRAIN_ROCK)) {
                    mark(sources, tile2i(x, y), 1, rules.source_gap);
                }
            }
        }
    }

    template <typename Visit>
    void each_cell(const governor_district_t& d, Visit visit) const {
        for (int x = -d.depth; x < d.size.x + d.depth; x += CELL) {
            for (int y = -d.depth; y < 0; y += CELL) {
                visit(tile2i(d.corner.x() + x, d.corner.y() + y));
                visit(tile2i(d.corner.x() + x, d.corner.y() + d.size.y + y + d.depth));
            }
        }
        for (int y = 0; y < d.size.y; y += CELL) {
            for (int x = -d.depth; x < 0; x += CELL) {
                visit(tile2i(d.corner.x() + x, d.corner.y() + y));
                visit(tile2i(d.corner.x() + d.size.x + x + d.depth, d.corner.y() + y));
            }
        }
        for (int y = 1; y < d.size.y - 1; y += CELL) {
            for (int x = 1; x < d.size.x - 1; x += CELL) {
                visit(tile2i(d.corner.x() + x, d.corner.y() + y));
            }
        }
    }

    template <typename Visit>
    void each_tile(const governor_district_t& d, Visit visit) const {
        for (int y = -d.depth; y < d.size.y + d.depth; ++y) {
            for (int x = -d.depth; x < d.size.x + d.depth; ++x) {
                visit(tile2i(d.corner.x() + x, d.corner.y() + y));
            }
        }
    }

    std::vector<tile2i> exits(const governor_district_t& d) const {
        std::vector<tile2i> found;
        each_tile(d, [&](tile2i tile) {
            if (!d.on_loop(tile)) {
                return;
            }
            for (const vec2i side : governor_ground_t::SIDES) {
                const tile2i next(tile.x() + side.x, tile.y() + side.y);
                if (!d.on_loop(next) && governor_ground_t::inside(next) && governor_ground_t::road(next)) {
                    found.push_back(next);
                }
            }
        });
        return found;
    }

    bool fits(const governor_district_t& d) const {
        bool good = true;
        bool water = false;
        each_tile(d, [&](tile2i tile) {
            if (!good) {
                return;
            }
            const bool loop = d.on_loop(tile);
            const bool within = tile.x() > d.corner.x() && tile.y() > d.corner.y()
                                && tile.x() < d.corner.x() + d.size.x - 1 && tile.y() < d.corner.y() + d.size.y - 1;
            const bool land = ground.reachable(tile);
            const bool road = land && governor_ground_t::road(tile);
            good = kept[tile.grid_offset()] ? false
                   : loop   ? land && (road || governor_ground_t::clear(tile)) && !sources[tile.grid_offset()]
                   : within ? !road
                            : !land || !sources[tile.grid_offset()] || !governor_ground_t::clear(tile);
            water |= land && map_terrain_is(tile, TERRAIN_GROUNDWATER);
        });
        return good && water && (!rules.water_slot || water_slot(d)) && (int)exits(d).size() <= rules.max_exits;
    }

    bool water_slot(const governor_district_t& d) const {
        const int size = building_static_params::get(BUILDING_WATER_SUPPLY).building_size;
        for (int y = -size; y <= d.size.y; ++y) {
            for (int x = -size; x <= d.size.x; ++x) {
                const tile2i at(d.corner.x() + x, d.corner.y() + y);
                if (!governor_ground_t::inside(at) || !map_terrain_is(at, TERRAIN_GROUNDWATER)
                    || free_tiles(at, size) != size * size || !touches_loop(d, at, size)) {
                    continue;
                }
                bool crosses = false;
                for (int i = 0; i < size * size; ++i) {
                    crosses |= d.on_loop(tile2i(at.x() + i % size, at.y() + i / size));
                }
                if (!crosses) {
                    return true;
                }
            }
        }
        return false;
    }

    int room(const governor_district_t& d) const {
        int tiles = 0;
        each_tile(d, [&](tile2i tile) { tiles += !d.on_loop(tile) && usable(tile); });
        return tiles;
    }

    bool clashes(const governor_district_t& d, const std::vector<uint8_t>& loops) const {
        bool clash = false;
        each_tile(d, [&](tile2i tile) {
            if (clash || !governor_ground_t::inside(tile)) {
                return;
            }
            const bool ring = tile.x() < d.corner.x() || tile.y() < d.corner.y() || tile.x() >= d.corner.x() + d.size.x
                              || tile.y() >= d.corner.y() + d.size.y;
            clash = loops[tile.grid_offset()] || (!ring && taken[tile.grid_offset()]);
        });
        return clash;
    }

    std::vector<governor_district_t> candidates(int least) const {
        std::vector<governor_district_t> found;
        for (int length = rules.min_length; length <= rules.max_length; length += CELL) {
            for (int turn = 0; turn < (length == rules.inner ? 1 : 2); ++turn) {
                governor_district_t d;
                d.depth = rules.depth;
                d.size = turn ? vec2i{rules.inner + 2, length + 2} : vec2i{length + 2, rules.inner + 2};
                for (int y = 0; y < map_grid_height(); ++y) {
                    for (int x = 0; x < map_grid_width(); ++x) {
                        d.corner = tile2i(x, y);
                        if (!ground.reachable(d.corner) || !fits(d)) {
                            continue;
                        }
                        d.room = room(d);
                        if (d.room >= least) {
                            found.push_back(d);
                        }
                    }
                }
            }
        }
        std::stable_sort(found.begin(), found.end(), [](const governor_district_t& a, const governor_district_t& b) {
            return a.room - a.size.x - a.size.y > b.room - b.size.x - b.size.y;
        });
        return found;
    }

    int pack(const std::vector<governor_district_t>& all, size_t first, int wanted) {
        districts.clear();
        taken.assign(GRID_SIZE_TOTAL, 0);
        std::vector<uint8_t> loops(GRID_SIZE_TOTAL, 0);
        int total = 0;
        governor_district_t next = all[first];
        while (next.room > 0) {
            districts.push_back(next);
            total += next.room;
            each_tile(next, [&](tile2i tile) {
                take(tile, 1);
                if (next.on_loop(tile)) {
                    loops[tile.grid_offset()] = 1;
                }
            });
            next.room = 0;
            if (total >= wanted || (int)districts.size() >= rules.max_districts) {
                break;
            }
            int best = 0;
            for (const governor_district_t& d : all) {
                const int streets = d.size.x + d.size.y;
                if (d.room - streets <= best) {
                    break;
                }
                if (clashes(d, loops)) {
                    continue;
                }
                const int tiles = room(d);
                if (tiles >= rules.min_lots && tiles - streets > best) {
                    best = tiles - streets;
                    next = d;
                    next.room = tiles;
                }
            }
        }
        return total;
    }

    void pack_best(int wanted) {
        const std::vector<governor_district_t> all = candidates(rules.min_lots);
        const size_t step = std::max<size_t>(1, all.size() / std::max(1, rules.starts));
        int best = 0;
        size_t best_first = 0;
        for (size_t first = 0; first < all.size(); first += step) {
            const int total = std::min(pack(all, first, wanted), wanted);
            if (total > best) {
                best = total;
                best_first = first;
            }
        }
        if (best > 0) {
            pack(all, best_first, wanted);
        }
        taken.assign(GRID_SIZE_TOTAL, 0);
    }

    void pack_extra(int wanted) {
        std::vector<uint8_t> loops(GRID_SIZE_TOTAL, 0);
        int total = 0;
        const auto settle = [&](const governor_district_t& d) {
            each_tile(d, [&](tile2i tile) {
                take(tile, 1);
                if (governor_ground_t::inside(tile) && d.on_loop(tile)) {
                    loops[tile.grid_offset()] = 1;
                }
            });
            total += d.room;
        };
        for (const governor_district_t& d : districts) {
            settle(d);
        }
        const std::vector<governor_district_t> all = candidates(rules.extra_lots);
        for (int i = 0; i < rules.max_extra && total < wanted; ++i) {
            governor_district_t best;
            best.room = 0;
            for (governor_district_t d : all) {
                d.room = clashes(d, loops) ? 0 : room(d);
                if (
                  d.room >= rules.extra_lots && d.room - d.size.x - d.size.y > best.room - best.size.x - best.size.y) {
                    best = d;
                }
            }
            if (!best.room) {
                break;
            }
            districts.push_back(best);
            settle(best);
        }
        taken.assign(GRID_SIZE_TOTAL, 0);
    }

    int farmland_distance(const governor_district_t& d) const {
        int best = GRID_LENGTH;
        for (int y = 0; y < map_grid_height(); ++y) {
            for (int x = 0; x < map_grid_width(); ++x) {
                const tile2i tile(x, y);
                if (ground.reachable(tile) && map_terrain_is(tile, TERRAIN_FLOODPLAIN | TERRAIN_MEADOW)) {
                    best = std::min(best, calc_maximum_distance(tile, d.center()));
                }
            }
        }
        return best;
    }

    int source_distance(const governor_district_t& d) const {
        int best = GRID_LENGTH;
        for (int y = 0; y < map_grid_height(); ++y) {
            for (int x = 0; x < map_grid_width(); ++x) {
                const tile2i tile(x, y);
                if (ground.reachable(tile) && sources[tile.grid_offset()]) {
                    best = std::min(best, calc_maximum_distance(tile, d.center()));
                }
            }
        }
        return best;
    }

    int remoteness(const governor_district_t& d, tile2i entry) const {
        return farmland_distance(d) + source_distance(d) + calc_maximum_distance(entry, d.center());
    }

    void lay_streets(governor_district_t& d, std::vector<tile2i>& network) {
        each_tile(d, [&](tile2i tile) {
            if (d.on_loop(tile)) {
                d.streets.push_back(tile);
                take(tile, 1);
            }
        });
        std::vector<tile2i> gates = exits(d);
        if (gates.empty()) {
            ground.spread(
              [&](tile2i tile) {
                  return taken[tile.grid_offset()] || sources[tile.grid_offset()]
                         || std::any_of(districts.begin(), districts.end(),
                           [&](const governor_district_t& other) { return &other != &d && other.on_loop(tile); });
              },
              network);
            tile2i from = tile2i::invalid;
            int shortest = -1;
            for (const tile2i& tile : d.streets) {
                tile2i next = tile2i::invalid;
                const int length = ground.link(tile, 1, next);
                if (length > 0 && (shortest < 0 || length < shortest)) {
                    shortest = length;
                    from = next;
                }
            }
            if (!from.valid()) {
                return;
            }
            const std::vector<tile2i> link = ground.path(from);
            for (const tile2i& tile : link) {
                d.streets.push_back(tile);
                take(tile, 1);
            }
            gates.push_back(link[std::min<int>(rules.gate, (int)link.size() - 1)]);
            if ((int)link.size() > rules.gate * 2 && !governor_ground_t::road(link.back())) {
                gates.push_back(link.back());
            }
        }
        network.insert(network.end(), d.streets.begin(), d.streets.end());
        for (const governor_district_service_t& service : rules.services) {
            for (size_t i = 0; i < gates.size() && service.building == BUILDING_ROADBLOCK; ++i) {
                d.slots.push_back({service, gates[i], 1});
            }
        }
    }

    bool touches_loop(const governor_district_t& d, tile2i site, int size) const {
        for (int i = 0; i < size; ++i) {
            if (d.on_loop(tile2i(site.x() + i, site.y() - 1)) || d.on_loop(tile2i(site.x() + i, site.y() + size))
                || d.on_loop(tile2i(site.x() - 1, site.y() + i)) || d.on_loop(tile2i(site.x() + size, site.y() + i))) {
                return true;
            }
        }
        return false;
    }

    int damage(const governor_district_t& d, tile2i site, int size) const {
        int lost = 0;
        each_cell(d, [&](tile2i cell) {
            const bool hit = cell.x() < site.x() + size && site.x() < cell.x() + CELL && cell.y() < site.y() + size
                             && site.y() < cell.y() + CELL;
            lost += hit && free_tiles(cell, CELL) == CELL_TILES ? CELL_TILES : 0;
        });
        int outside = 0;
        for (int i = 0; i < size * size; ++i) {
            outside += !d.covers(tile2i(site.x() + i % size, site.y() + i / size));
        }
        return lost * 2 + outside;
    }

    int crowding(const governor_district_t& d, e_building_type type, tile2i site) const {
        int nearest = d.size.x + d.size.y;
        for (const governor_district_t::slot_t& slot : d.slots) {
            if (slot.service.building == type) {
                nearest = std::min(nearest, calc_maximum_distance(slot.tile, site));
            }
        }
        return (d.size.x + d.size.y - nearest) / CELL_TILES;
    }

    bool venue_slot(const governor_district_t& d, tile2i& site) const {
        const int right = d.corner.x() + d.size.x - CELL;
        const int bottom = d.corner.y() + d.size.y - CELL;
        for (const tile2i& at : {tile2i(d.corner.x(), d.corner.y()), tile2i(right, d.corner.y()),
               tile2i(d.corner.x(), bottom), tile2i(right, bottom)}) {
            if (free_tiles(at, CELL) == 1) {
                site = at;
                return true;
            }
        }
        return false;
    }

    bool crossroad(const governor_district_t& d, const governor_district_service_t& service, tile2i site,
      std::vector<tile2i>& roads) const {
        const int size = (int)service.streets.size();
        int joined = 0;
        roads.clear();
        for (int i = 0; i < size * size; ++i) {
            const tile2i at(site.x() + i % size, site.y() + i / size);
            const bool paved = service.streets[i / size].c_str()[i % size] == '#';
            if (paved && d.on_loop(at)) {
                ++joined;
            } else if (!usable(at)) {
                return false;
            } else if (paved) {
                roads.push_back(at);
            }
        }
        return joined >= size;
    }

    bool crossroad_slot(governor_district_t& d, const governor_district_service_t& service, tile2i& site) {
        const int size = (int)service.streets.size();
        std::vector<tile2i> roads;
        int best = -1;
        for (int y = -d.depth - size; y < d.size.y + d.depth + size; ++y) {
            for (int x = -d.depth - size; x < d.size.x + d.depth + size; ++x) {
                const tile2i at(d.corner.x() + x, d.corner.y() + y);
                if (!crossroad(d, service, at, roads)) {
                    continue;
                }
                const int cost = damage(d, at, size) + crowding(d, service.building, at);
                if (best < 0 || cost < best) {
                    best = cost;
                    site = at;
                }
            }
        }
        if (best < 0 || !crossroad(d, service, site, roads)) {
            return false;
        }
        d.streets.insert(d.streets.end(), roads.begin(), roads.end());
        return true;
    }

    bool service_slot(const governor_district_t& d, const governor_district_service_t& service, int size,
      tile2i& site) const {
        const bool groundwater = building_static_params::get(service.building).needs.groundwater;
        int best = -1;
        for (int y = -d.depth - size; y < d.size.y + d.depth + size; ++y) {
            for (int x = -d.depth - size; x < d.size.x + d.depth + size; ++x) {
                const tile2i at(d.corner.x() + x, d.corner.y() + y);
                if (
                  free_tiles(at, size) != size * size || !touches_loop(d, at, size)
                  || std::any_of(districts.begin(), districts.end(),
                    [&](const governor_district_t& other) { return &other != &d && other.covers(at) && !d.covers(at); })
                  || (groundwater && !map_terrain_is(at, TERRAIN_GROUNDWATER))) {
                    continue;
                }
                const int cost = damage(d, at, size) + crowding(d, service.building, at);
                if (best < 0 || cost < best) {
                    best = cost;
                    site = at;
                }
            }
        }
        return best >= 0;
    }

    void place_services(governor_district_t& d) {
        int room = 0;
        each_cell(d, [&](tile2i cell) { room += free_tiles(cell, CELL); });
        for (const governor_district_service_t& service : rules.services) {
            if (service.building == BUILDING_ROADBLOCK || room < service.lots
                || (!service.god && !scenario().building_allowed(service.building))) {
                continue;
            }
            const int size = building_static_params::get(service.building).building_size;
            tile2i site = tile2i::invalid;
            const bool found = !service.streets.empty()             ? crossroad_slot(d, service, site)
                               : service.building == BUILDING_BOOTH ? venue_slot(d, site)
                                                                    : service_slot(d, service, size, site);
            if (found) {
                d.slots.push_back({service, site, size});
                take(site, size);
            } else {
                d.missing.push_back(service.building);
            }
        }
    }

    void place_lots(governor_district_t& d) {
        tile2i start = d.center();
        for (const governor_district_t::slot_t& slot : d.slots) {
            if (slot.service.building == BUILDING_WATER_SUPPLY) {
                start = slot.tile;
                break;
            }
        }
        std::vector<tile2i> cells;
        each_cell(d, [&](tile2i cell) { cells.push_back(cell); });
        std::stable_sort(cells.begin(), cells.end(), [&](const tile2i& a, const tile2i& b) {
            return calc_maximum_distance(a, start) < calc_maximum_distance(b, start);
        });
        for (const tile2i& cell : cells) {
            for (int i = 0; i < CELL_TILES; ++i) {
                const tile2i tile(cell.x() + i % CELL, cell.y() + i / CELL);
                if (usable(tile)) {
                    d.lots.push_back(tile);
                    take(tile, 1);
                }
            }
        }
    }
};

void governor_districts_t::plan(const governor_district_rules_t& rules, governor_ground_t& ground, int people,
  tile2i entry, const std::vector<tile2i>& docks) {
    _districts.clear();
    planner_t planner{rules, ground, _districts, {}, std::vector<uint8_t>(GRID_SIZE_TOTAL, 0)};
    planner.mark_sources(docks);
    planner.mark_kept(docks);
    planner.pack_best(people / std::max(1, rules.lot_people));
    std::stable_sort(_districts.begin(), _districts.end(),
      [&](const governor_district_t& a, const governor_district_t& b) {
          return planner.remoteness(a, entry) < planner.remoteness(b, entry);
      });
    if (rules.extra_lots) {
        planner.pack_extra(people / std::max(1, rules.lot_people));
    }
    std::vector<tile2i> network;
    for (governor_district_t& district : _districts) {
        planner.lay_streets(district, network);
    }
    for (governor_district_t& district : _districts) {
        planner.place_services(district);
        planner.place_lots(district);
    }
    for (const governor_district_t& district : _districts) {
        planner.each_tile(district, [&](tile2i tile) { planner.take(tile, 1); });
    }
    _reserved = planner.taken;
    planner.taken.assign(GRID_SIZE_TOTAL, 0);
    for (const governor_district_t& district : _districts) {
        for (const governor_district_t::slot_t& slot : district.slots) {
            if (slot.service.building != BUILDING_ROADBLOCK) {
                planner.take(slot.tile, slot.size);
            }
        }
    }
    _services = planner.taken;
    _beside.assign(GRID_SIZE_TOTAL, 0);
    for (const governor_district_t& district : _districts) {
        for (const governor_district_t::slot_t& slot : district.slots) {
            if (slot.service.building != BUILDING_ROADBLOCK) {
                planner_t::mark(_beside, slot.tile, slot.size, 1);
            }
        }
    }
    _streets.assign(GRID_SIZE_TOTAL, 0);
    for (const governor_district_t& district : _districts) {
        for (const tile2i& tile : district.streets) {
            _beside[tile.grid_offset()] = 0;
            _streets[tile.grid_offset()] = 1;
        }
    }
    _sources = planner.sources;
    _works = planner.works;
}

bool governor_districts_t::reserved(tile2i tile) const {
    return planned() && _reserved[tile.grid_offset()];
}

bool governor_districts_t::source(tile2i tile) const {
    return planned() && _sources[tile.grid_offset()];
}

bool governor_districts_t::service(tile2i tile) const {
    return planned() && _services[tile.grid_offset()];
}

bool governor_districts_t::beside_service(tile2i tile) const {
    return planned() && _beside[tile.grid_offset()];
}

bool governor_districts_t::street(tile2i tile) const {
    return planned() && _streets[tile.grid_offset()];
}

bool governor_districts_t::works(tile2i tile) const {
    return planned() && _works[tile.grid_offset()];
}

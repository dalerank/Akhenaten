#include "game/reference_governor.h"

#include "building/building.h"
#include "building/building_static_params.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "game/reference_playthrough.h"

#include <algorithm>

static constexpr int NO_ROAD_LENGTH = 200;

void reference_governor_t::check_roads(reference_playthrough_t& ref) {
    if (!_rules.roads.days || _day < _next_roads_day || !_districts.planned()) {
        return;
    }
    _next_roads_day = _day + _rules.roads.days;
    struct yard_t {
        tile2i tile;
        int length;
    };
    const int size = building_static_params::get(BUILDING_STORAGE_YARD).building_size;
    const auto barred
      = [&](tile2i tile) { return _districts.beside_service(tile) || _districts.reserved(tile) || lost_site(tile); };
    std::vector<tile2i> docks;
    std::vector<yard_t> yards;
    buildings_valid_do([&](building& b) {
        if (b.is_main() && b.type == BUILDING_DOCK && b.has_road_access) {
            docks.push_back(b.road_access);
        } else if (b.is_main() && b.type == BUILDING_STORAGE_YARD) {
            yards.push_back({b.tile, 0});
        }
    });
    for (const tile2i& dock : docks) {
        governor_ground_t& ground = ground_near(dock);
        tile2i from = tile2i::invalid;
        ground.walk(dock);
        for (yard_t& yard : yards) {
            const int length = ground.link(yard.tile, size, from);
            yard.length = length < 0 ? NO_ROAD_LENGTH : length;
        }
        ground.walk(dock, barred);
        int best = _rules.roads.gain - 1;
        tile2i end = tile2i::invalid;
        for (const yard_t& yard : yards) {
            const int length = ground.link(yard.tile, size, from);
            if (length >= 0 && yard.length - length > best) {
                best = yard.length - length;
                end = from;
            }
        }
        if (!end.valid()) {
            continue;
        }
        std::vector<tile2i> road = ground.path(end);
        road.erase(std::remove_if(road.begin(), road.end(), [](tile2i tile) { return governor_ground_t::road(tile); }),
          road.end());
        const int price = building_static_params::get(BUILDING_ROAD).get_cost() * (int)road.size();
        if (city_finance().treasury() < price + _rules.roads.funds) {
            continue;
        }
        const bool laid = ref.lay_road(road);
        report(ref, "roads", "%s %d tiles from %d,%d to %d,%d shorter by %d", laid ? "laid" : "laid in part",
          (int)road.size(), dock.x(), dock.y(), end.x(), end.y(), best);
        return;
    }
}

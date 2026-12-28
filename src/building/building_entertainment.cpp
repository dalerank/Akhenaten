#include "building_entertainment.h"
#include "grid/orientation.h"

#include "city/city_buildings.h"
#include "core/calc.h"
#include "io/io_buffer.h"
#include "grid/road_network.h"
#include "grid/terrain.h"
#include "grid/tiles.h"
#include "grid/image.h"
#include "grid/gardens.h"
#include "grid/building_tiles.h"

BUILDING_RUNTIME_DATA_IMPL(building_entertainment)

// Offsets inside the dynamic part, which starts at record 0x52; OG data.entertainment starts at 0x54.
// OG keeps juggler/musician/dancer figure ids at 76..81 and num_shows + show_days_left at 84..87 (0xA6..0xA9);
// 2..75 and 88..101 are unused there, so the remake-only fields live in them.
void building_entertainment::bind_dynamic(io_buffer* iob) {
    auto &d = runtime_data();

    iob->bind____skip(2);
    iob->bind(BIND_SIGNATURE_UINT32, &d.latched_venue_main_grid_offset); // 2
    iob->bind(BIND_SIGNATURE_UINT32, &d.latched_venue_add_grid_offset);  // 6
    iob->bind(BIND_SIGNATURE_UINT32, &d.booth_corner_grid_offset);       // 10
    iob->bind(BIND_SIGNATURE_UINT8, &d.conservatory_help);               // 14
    iob->bind(BIND_SIGNATURE_UINT8, &d.consume_material_id);             // 15
    iob->bind(BIND_SIGNATURE_UINT8, &d.spawned_entertainer_days);        // 16
    iob->bind____skip(67);
    iob->bind(BIND_SIGNATURE_UINT8, &d.num_shows);        // 84
    iob->bind(BIND_SIGNATURE_UINT8, &d.juggler_visited);  // 85
    iob->bind(BIND_SIGNATURE_UINT8, &d.musician_visited); // 86
    iob->bind(BIND_SIGNATURE_UINT8, &d.dancer_visited);   // 87
    iob->bind(BIND_SIGNATURE_INT8, &d.play_index);        // 88
    iob->bind____skip(15);
}

int building_entertainment::find_venue(tile2i tile, e_figure_type ftype, const svector<e_building_type, 4>& btypes) {
    int road_network = map_road_network_get(tile);

    svector<building*, 128> venues;
    buildings_valid_do([&](building& b) {
        const bool found = (std::find(btypes.begin(), btypes.end(), b.type) != btypes.end());
        if (!found) {
            return;
        }

        if (b.distance_from_entry && b.road_network_id == road_network) {
            if (!b.is_main()) { // only send directly to the main building
                return;
            }
            venues.push_back(&b);
        }
    });

    if (venues.empty()) {
        return 0;
    }

    int min_building_id = 0;
    int min_distance = 10000;
    for (building* v : venues) {
        building_entertainment* ent = v->main()->dcast_entertainment();
        if (!ent->num_workers()) {
            continue;
        }

        int days_left = 0;
        auto& d = ent->runtime_data();
        switch (ftype) {
        case FIGURE_JUGGLER:
            days_left = d.juggler_visited;
            break;
        case FIGURE_MUSICIAN:
            days_left = d.musician_visited;
            break;
        case FIGURE_DANCER:
            days_left = d.dancer_visited;
            break;
        default:
            assert(false);
        }

        int dist = days_left + tile.dist(ent->tile());

        if (dist < min_distance) {
            min_distance = dist;
            min_building_id = v->id;
        }
    }

    return min_building_id;
}

int building_entertainment::find_closest_venue(tile2i tile, const svector<e_building_type, 4>& btypes) {
    int road_network = map_road_network_get(tile);

    svector<building*, 128> venues;
    buildings_valid_do([&](building& b) {
        const bool found = (std::find(btypes.begin(), btypes.end(), b.type) != btypes.end());
        if (!found) {
            return;
        }

        if (b.distance_from_entry && b.road_network_id == road_network) {
            if (!b.is_main()) { // only send directly to the main building
                return;
            }
            venues.push_back(&b);
        }
    });

    if (venues.empty()) {
        return 0;
    }

    int min_distance = 10000;
    int min_building_id = 0;
    for (building* v : venues) {
        building* b = v->main();

        int dist = calc_maximum_distance(tile, b->tile);

        if (dist < min_distance) {
            min_distance = dist;
            min_building_id = v->id;
        }
    }

    return min_building_id;
}

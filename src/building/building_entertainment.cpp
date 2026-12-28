#include "building_entertainment.h"

#include "io/io_buffer.h"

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

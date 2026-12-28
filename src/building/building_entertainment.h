#pragma once

#include "building/building.h"

class building_entertainment : public building_impl {
public:
    using inherited = building_impl;

    building_entertainment(building &b) : building_impl(b) {}
    virtual building_entertainment *dcast_entertainment() override { return this; }

    struct runtime_data_t {
        uint8_t spawned_entertainer_days;
        uint8_t num_shows;
        uint8_t juggler_visited;
        uint8_t musician_visited;
        uint8_t dancer_visited;
        uint8_t play_index;
        uint32_t booth_corner_grid_offset;
        uint32_t latched_venue_main_grid_offset;
        uint32_t latched_venue_add_grid_offset;
        uint8_t conservatory_help;
        bool spawned_special_figure;
        uint8_t months_until_square_send;
        e_resource consume_material_id;
        uint16_t visitors_today;
        uint16_t visitors_month;
        uint16_t visitors_annual;
    } BUILDING_RUNTIME_DATA_T;

    virtual void bind_dynamic(io_buffer* iob) override;

    static int find_venue(tile2i tile, e_figure_type ftype, const svector<e_building_type, 4>& btypes);
    static int find_closest_venue(tile2i tile, const svector<e_building_type, 4>& btypes);
};

ANK_CONFIG_PROPERTY(building_entertainment::runtime_data_t, spawned_entertainer_days, num_shows, juggler_visited,
  musician_visited, dancer_visited, play_index, booth_corner_grid_offset, latched_venue_main_grid_offset,
  latched_venue_add_grid_offset, conservatory_help, consume_material_id)
#pragma once

#include "core/tokenum.h"
#include "queue.h"
#include "routing_fwd.h"

#include <cstdint>

struct routing_stats_t {
    uint32_t enemy_routes_calculated;
    uint32_t noncitizen_routes_calculated;
    uint32_t amphibia_routes_calculated;
    uint32_t total_routes_calculated;
};

class building;

enum e_routed_mode {
    ROUTED_BUILDING_ROAD = 0,
    ROUTED_BUILDING_WALL = 1,
    ROUTED_BUILDING_CANALS = 2,
    ROUTED_BUILDING_DIKE = 3,
    ROUTED_BUILDING_CANALS_WITHOUT_GRAPHIC = 4,
    ROUTED_BUILDING_MAX
};

using e_routed_mode_tokens_t = token_holder<e_routed_mode, ROUTED_BUILDING_ROAD, ROUTED_BUILDING_MAX>;

enum {
    ROUTING_TYPE_CITIZEN,
    ROUTING_TYPE_NONCITIZEN,
    ROUTING_TYPE_AMPHIBIA,
    ROUTING_TYPE_WATER,
    ROUTING_TYPE_WALLS,
};

enum { DESTROYABLE_BUILDING, DESTROYABLE_CANALS_GARDEN, DESTROYABLE_WALL, DESTROYABLE_GATEHOUSE, DESTROYABLE_NONE };

class routing_t {
public:
    routing_stats_t stats = {};

    void clear_stats();

    void calculate_distances(tile2i tile);
    void calculate_distances_water_boat(tile2i tile);
    void calculate_distances_deepwater(tile2i tile);
    bool calculate_distances_for_building(e_routed_mode type, tile2i start);

    bool can_place_initial_road_or_canal(int grid_offset, int is_canal) const;
    void delete_first_wall_or_aqueduct(int x, int y);

    int distance(int grid_offset) const;
    int distance(tile2i tile) const { return distance(tile.grid_offset()); }

    bool citizen_found_terrain(tile2i src, tile2i* dst, int terrain_type);
    resource_tile citizen_found_reeds(tile2i src);
    resource_tile citizen_found_timber(tile2i src);
    // OG map_routing_citizen_find_first_of_any: 1-based index of the first offset a citizen reaches, 0 if none.
    int citizen_find_first_of_any(tile2i src, const int* offsets, int count);
    int citizen_find_first_of_road(tile2i src, const int* offsets, int count, bool allow_ferry);
    int citizen_find_first_of_land(tile2i src, const int* offsets, int count, bool allow_ferry);
    static bool citizen_land_enterable(int grid_offset, bool allow_ferry);

    bool citizen_can_travel_over_land(tile2i src, tile2i dst, bool allow_ferry = false);
    bool citizen_can_travel_over_road(tile2i src, tile2i dst, bool allow_ferry = false);
    bool citizen_can_travel_over_road_garden(int src_x, int src_y, int dst_x, int dst_y);
    bool can_travel_over_walls(int src_x, int src_y, int dst_x, int dst_y);

    bool animal_can_travel(tile2i src, tile2i dst);
    bool can_travel_anywhere(tile2i src, tile2i dst);
    bool noncitizen_can_travel_over_land(tile2i src, tile2i dst, int only_through_building_id, int max_tiles);
    bool noncitizen_can_travel_through_everything(tile2i src, tile2i dst);
    bool amphibia_can_travel_over_land_water(tile2i src, tile2i dst, int only_through_building_id, int max_tiles);
    bool enemy_can_travel_over_land(tile2i src, tile2i dst, int only_through_building_id, int max_tiles);
    bool enemy_can_travel_through_everything(tile2i src, tile2i dst);

    void update_all();
    void update_land();
    void update_land_citizen();
    void update_water();
    void update_walls();

    int tile_check(int routing_type, int grid_offset);
    bool animal_passable(int grid_offset) const;
    bool passable_by_usage(int terrain_usage, int grid_offset) const;

    int citizen_is_passable(int grid_offset) const;
    int citizen_is_road(int grid_offset) const;
    int citizen_is_road(tile2i tile) const { return citizen_is_road(tile.grid_offset()); }

    int is_destroyable(int grid_offset) const;
    int get_destroyable(int grid_offset) const;

    int is_wall_passable(int grid_offset) const;
    int wall_tile_in_radius(int x, int y, int radius, int* x_wall, int* y_wall) const;

private:
    template <typename F>
    int find_first_of(tile2i src, const int* offsets, int count, F&& can_enter);
    void update_amphibia();
    void update_land_noncitizen();
    int land_penalty_amphibia(int grid_offset) const;
    static int get_land_type_citizen_building(int grid_offset);
    static int get_land_type_citizen_canal(int grid_offset);
    static int get_land_type_noncitizen(int grid_offset);
    static bool is_water_tile(int grid_offset);
    static int is_surrounded_by_water(int grid_offset);
    static bool has_land_corner(int grid_offset);
    static int is_wall_tile(int grid_offset);
    static int count_adjacent_wall_tiles(int grid_offset);
    static bool fix_incorrect_buildings(int grid_offset);
    bool wall_tile_at_radius(int x, int y, int radius, int* x_wall, int* y_wall) const;

    routing_queue_t queue;
};

routing_t& routing();

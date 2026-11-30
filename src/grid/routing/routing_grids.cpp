#include "routing_grids.h"

grid_xx& routing_distance = grids().get(e_grid_id::routing_distance);
grid_xx& water_drag = grids().get(e_grid_id::water_drag);

grid_xx& routing_land_citizen = grids().get(e_grid_id::routing_land_citizen);
grid_xx& routing_land_noncitizen = grids().get(e_grid_id::routing_land_noncitizen);
grid_xx& routing_land_amphibia = grids().get(e_grid_id::routing_land_amphibia);
grid_xx& routing_tiles_water = grids().get(e_grid_id::routing_tiles_water);
grid_xx& routing_tiles_walls = grids().get(e_grid_id::routing_tiles_walls);

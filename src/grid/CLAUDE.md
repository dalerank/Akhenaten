# Grid Subsystem

Owns all tile map data and pathfinding. The game world is a fixed 228×228 tile grid.

## Key Files

| File | Purpose |
|------|---------|
| `grid.h` | Core grid type system (`grid_xx`), map layout, iteration templates |
| `point.h` | `tile2i` coordinate type — relative (map) and absolute (grid) coords |
| `tiles.h` | Tile visual updates: roads, water, vegetation, rocks, meadows |
| `building.h` | Building occupancy map, damage, rubble, highlights |
| `property.h` | Bitfield properties: multi-tile marking, native land, construction state |
| `terrain.h` | Terrain type data |
| `elevation.h` | Height data |
| `vegetation.h` | Plant growth data |
| `water.h / canals.h / floodplain.h` | Water systems and flood mechanics |
| `routing/routing.h` | Pathfinding: distance grids, terrain traversal, connectivity checks |
| `*_strength.h` | Strength grids for soldier/enemy/animal units |

## Coordinate System

- **Map-relative**: `(x, y)` within the map area
- **Grid-absolute**: offset `0..51983` into the flat 228×228 array
- Conversion: `MAP_OFFSET(x, y) = start_offset + GRID_OFFSET(x, y)`
  where `start_offset = scenario_map_data()`
- **`tile2i`** class caches computed offset lazily — prefer it over manual math
- Always check `map_grid_is_valid_offset(offset)` before accessing a tile

## Grid Data System

`grid_xx` stores typed data per tile (uint8/int8/uint16/int16/uint32/int32).
Every grid has an id in `AK_GRID_LIST` (`grid.h`: name + data type → `e_grid_id`). `grids().get(e_grid_id::crime)`
returns it and creates (allocates) it on the first call; `grids().init_all()` / `clear_all()` run at session start.
A new grid = one line in `AK_GRID_LIST`. Save chunks bind by id: `grid_chunk<my_chunk, e_grid_id::my_grid>`.
Code reaches a grid only through `grids().get(id)`. Operations:
```cpp
grid.get(offset)
grid.set(offset, value)
grid.fill(value)
grid.save / grid.load   // serialization
```

## Tile Iteration

```cpp
map_grid_area_foreach(tile, radius, [](tile2i t) { /* ... */ });
// Automatically dispatches tile2i vs offset; prefer over manual loops
```

Batch updates faster than individual sets — use `map_tiles_update_all_*()` for full map,
`map_tiles_update_region_*()` for local changes.

## Routing / Pathfinding

BFS distance grids from a source tile. Multiple traversal modes:
- `ROADS` — citizen/worker movement
- `ENEMY` — enemy units
- `WALLS` — wall patrollers
- `ANIMAL` — animal herds
- `WATER` (BOAT / DEEP_WATER) — ships and ferries
- `AMPHIBIA` — amphibious units

`routing()` returns the one `routing_t` (`routing/routing.h`): the BFS queue, the route counters saved in
`junk8` (`routing().stats`), the terrain grid updates and the passability checks.
```cpp
routing().calculate_distances(tile);             // fills the routing_distance grid from tile over roads
routing().distance(tile);                        // 0 = not reached
routing().citizen_can_travel_over_road(src, dst);
routing().update_land();                         // rebuild citizen/noncitizen/amphibia grids after terrain changes
```
The routing grids themselves are read with `grids().get(e_grid_id::routing_land_citizen)` etc.; their values are
the `CITIZEN_* / NONCITIZEN_* / AMPHIBIA_* / WATER_* / WALL_*` enums in `routing/routing_grids.h`.
Path building from a filled distance grid (`map_routing_get_path`, ...) lives in `figure/route.h`.

## Cross-Subsystem Connections

- **`building/`** — writes occupancy map on place/destroy
- **`city/`** — reads desirability, crime, malaria risk, water, natives
- **`figure/`** — figures hold `tile2i` and `routing_path_id`; pathfinding results stored in grid
- **`scenario/`** — map entry/exit points, invasion zones, herd spawn points
- **`io/`** — all grids serialized via `grid_xx::save/load`

## Invariants

- Map size is always 228×228 (GRID_LENGTH = 228)
- `tile2i` is the canonical coordinate type — avoid raw offsets in new code
- Always validate offsets before grid access
- Floodplain tiles update annually — don't assume static terrain

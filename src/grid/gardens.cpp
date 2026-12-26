#include "grid/gardens.h"

#include "grid/tiles.h"
#include "grid/terrain.h"
#include "grid/image.h"
#include "grid/property.h"
#include "grid/building_tiles.h"
#include "grid/tile_cache.h"
#include "core/console_command.h"
#include "das/das_vm.h"
#include "js/js_register.h"

garden_looks_t DAS_CONFIG_TABLE(garden_looks);

namespace {
    // OG Pharaoh terrain masks (TERRAIN_NOT_EMPTY / TERRAIN_NOT_CLEAR in the original). Wider than our
    // TERRAIN_NOT_CLEAR: they also block shore, ferry route and the unknown 0x200000-0x800000 / 0x6000000 bits.
    // Bit 0x10000000 is left out in both: here it is TERRAIN_PLANER_FUTURE, set on tiles while dragging.
    constexpr uint32_t og_terrain_not_empty = 0xEEFFD77F;
    constexpr uint32_t og_terrain_not_clear = 0xEEFED77F;

    bool area_is_bare_garden(tile2i tile, int size) {
        if (!map_grid_is_inside(tile, size)) {
            return false;
        }

        for (int dy = 0; dy < size; dy++) {
            for (int dx = 0; dx < size; dx++) {
                const int grid_offset = tile.shifted(dx, dy).grid_offset();
                if (((uint32_t)map_terrain_get(grid_offset) & og_terrain_not_clear) != TERRAIN_GARDEN) {
                    return false;
                }
                if (map_image_at(grid_offset) != 0) {
                    return false;
                }
            }
        }
        return true;
    }

    void set_garden_image(int grid_offset) {
        if (!map_terrain_is(grid_offset, TERRAIN_GARDEN)
            || map_terrain_is(grid_offset, TERRAIN_ELEVATION | TERRAIN_ACCESS_RAMP)) {
            return;
        }

        if (map_image_at(grid_offset)) {
            return;
        }

        tile2i tile(grid_offset);
        if (area_is_bare_garden(tile, 3)) {
            map_building_tiles_add(0, tile, 3, garden_looks.variants3.at(grid_offset).first_img(), TERRAIN_GARDEN);
        } else if (area_is_bare_garden(tile, 2)) {
            map_building_tiles_add(0, tile, 2, garden_looks.variants2.at(grid_offset).first_img(), TERRAIN_GARDEN);
        } else {
            map_image_set(grid_offset, garden_looks.variants1.at(grid_offset).first_img());
        }
    }

    void determine_garden_tile(int grid_offset) {
        // Without Pharaoh art every variant is IMAGE_ID_MISSING, so a missing tile image would match one.
        const int image_id = map_image_at(grid_offset);
        if (image_id <= 0 || map_terrain_is(grid_offset, TERRAIN_BUILDING)) {
            return;
        }

        auto is_variant = [image_id](const animations_t& variants) {
            for (const auto& it : variants.data) {
                if (it.second.first_img() == image_id) {
                    return true;
                }
            }
            return false;
        };

        if (is_variant(garden_looks.variants1) || is_variant(garden_looks.variants2)
            || is_variant(garden_looks.variants3)) {
            map_terrain_add(grid_offset, TERRAIN_GARDEN);
            map_property_clear_constructing(grid_offset);
        }
    }
} // namespace

bool map_garden_fits(tile2i tile) {
    return ((uint32_t)map_terrain_get(tile) & og_terrain_not_empty) == 0;
}

declare_console_command_p(gardendecay) {
    int v = args.next_int(0);

    map_tiles_foreach_map_tile([v] (tile2i tile) {
        const bool is_garden = map_terrain_is(tile, TERRAIN_GARDEN);
        if (is_garden) {
            map_tiles_garden_decay_update(tile, v);
        }
    });
};

declare_console_command_p(gardenclear) {
    map_tiles_gardens_clear_all();
}

void map_tiles_gardens_garden_value(int grid_offset) {
    const bool is_garden = map_terrain_is(grid_offset, TERRAIN_GARDEN);
    if (is_garden) {
        tile2i tcenter(grid_offset);
        tile2i tmin = tcenter.shifted(-1, -1);
        tile2i tmax = tcenter.shifted(1, 1);

        map_grid_bound_area(tmin, tmax);

        int garden_value = 0;
        map_grid_area_foreach(tmin, tmax, [&] (tile2i t) {
            const bool is_garden = map_terrain_is(t, TERRAIN_GARDEN);
            garden_value += (is_garden ? 1 : 0);
        });

        map_tiles_garden_set(tcenter, garden_value);
    }
}

void map_tiles_gardens_clear_garden_image(int grid_offset) {
    const bool is_garden = map_terrain_is(grid_offset, TERRAIN_GARDEN);
    const bool is_elevation = map_terrain_is(grid_offset, TERRAIN_ELEVATION | TERRAIN_ACCESS_RAMP);
    if (is_garden && !is_elevation) {
        map_image_set(grid_offset, 0);
        map_property_set_multi_tile_size(grid_offset, 1);
        map_property_mark_draw_tile(grid_offset);
    }
}

void map_tiles_garden_set(tile2i tile, int value) {
    grids().get(e_grid_id::garden_value).set(tile, value);
}

int map_tiles_garden_get(tile2i tile, bool with_decay) {
    const int value = grids().get(e_grid_id::garden_value).get(tile);
    const int decay = with_decay ? grids().get(e_grid_id::garden_decay).get(tile) : 0;
    const int max_value = std::max(value - decay, 1);
    return max_value;
}

int map_tiles_garden_decay_get(tile2i tile) {
    const int decay = grids().get(e_grid_id::garden_decay).get(tile);
    return decay;
}

int map_tiles_garden_decay_update(tile2i tile, int delta) {
    const int decay = grids().get(e_grid_id::garden_decay).get(tile);
    grids().get(e_grid_id::garden_decay).set(tile, decay + delta);
    return decay;
}

int map_garden_at(int grid_offset) {
    const bool is_garden = map_terrain_is(grid_offset, TERRAIN_GARDEN);
    return is_garden;
}

void map_tiles_gardens_clear_all() {
    grids().get(e_grid_id::garden_value).clear();
    grids().get(e_grid_id::garden_decay).clear();
}

void map_tiles_gardens_update_all() {
    map_tiles_foreach_map_tile(map_tiles_gardens_clear_garden_image);
    map_tiles_foreach_map_tile(set_garden_image);
    map_tiles_foreach_map_tile(map_tiles_gardens_garden_value);
}

void map_tiles_gardens_determine() {
    map_tiles_foreach_map_tile(determine_garden_tile);
}
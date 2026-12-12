#include "building_gatehouse.h"

#include "core/calc.h"
#include "grid/grid.h"
#include "grid/property.h"
#include "core/direction.h"
#include "grid/terrain.h"
#include "grid/building.h"
#include "grid/building_tiles.h"
#include "window/building/common.h"
#include "graphics/elements/ui.h"
#include "io/gamefiles/lang.h"
#include "widget/city/ornaments.h"
#include "construction/build_planner.h"
#include "grid/image.h"
#include "city/city.h"
#include "city/city_buildings.h"
#include "grid/road_access.h"
#include "grid/orientation.h"
#include "grid/routing/routing.h"
#include "building/building_wall.h"

#include "js/js_register.h"

#include <algorithm>

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_brick_gatehouse);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_strong_gatehouse);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_mud_gatehouse);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_decorative_gatehouse);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_tower_gatehouse);

namespace archive_helper {
template<>
inline void reader<building_decorative_gatehouse::static_params>(archive arch, building_decorative_gatehouse::static_params &params) {
    building_static_params &bparams = (building_static_params &)params;
    archive_helper::reader(arch, bparams);
}
} // namespace archive_helper

building_gatehouse::back_tile_orientation building_gatehouse::second_part_tile(tile2i end, int city_orientation) {
    struct candidate_t {
        tile2i tile;
        int orientation = -1;
        bool ok = false;
        bool road = false;
    };

    const uint32_t restricted_terrain = TERRAIN_ALL - TERRAIN_ROAD;
    auto make_candidate = [&] (tile2i tile, int orientation) {
        candidate_t c;
        c.tile = tile;
        c.orientation = orientation;
        blocked_tile_vec tmp_tiles;
        c.ok = !build_planner::is_blocked_for_building(tile, 1, tmp_tiles, restricted_terrain);
        c.road = c.ok && map_terrain_is(tile, TERRAIN_ROAD);
        return c;
    };

    candidate_t first, second;
    switch (city_orientation) {
    case 0:
        first = make_candidate(end.shifted(0, -1), 0);
        second = make_candidate(end.shifted(1, 0), 1);
        break;
    case 1:
        first = make_candidate(end.shifted(0, -1), 1);
        second = make_candidate(end.shifted(1, 0), 2);
        break;
    case 2:
        first = make_candidate(end.shifted(0, 1), 2);
        second = make_candidate(end.shifted(1, 0), 3);
        break;
    case 3:
        first = make_candidate(end.shifted(0, 1), 3);
        second = make_candidate(end.shifted(-1, 0), 0);
        break;
    default:
        return { tile2i(), -1 };
    }

    const candidate_t *picked = nullptr;
    if (first.road != second.road) {
        picked = first.road ? &first : &second;
    } else if (first.road && second.road) {
        picked = (city_planner().road_orientation == 2) ? &second : &first;
    } else if (second.ok) {
        picked = &second;
    } else if (first.ok) {
        picked = &first;
    }

    if (!picked) {
        return { tile2i(), -1 };
    }
    return { picked->tile, picked->orientation };
}

void building_gatehouse::on_create(int orientation) {
    base.orientation = orientation;
}

static bool is_gatehouse_building_type(e_building_type type) {
    switch (type) {
    case BUILDING_MUD_GATEHOUSE:
    case BUILDING_MUD_GATEHOUSE_UP:
    case BUILDING_GATEHOUSE:
    case BUILDING_BRICK_GATEHOUSE:
    case BUILDING_BRICK_GATEHOUSE_UP:
    case BUILDING_DECORATIVE_GATEHOUSE:
    case BUILDING_TOWER_GATEHOUSE:
        return true;
    default:
        return false;
    }
}

// OG mud/brick gatehouse is a size-2 footprint. The road pair is two opposite tiles;
// the other two tiles of the 2x2 are the flanking side parts (cover sprites).
tile2i building_gatehouse::gatehouse_footprint_origin(tile2i road_a, tile2i road_b) {
    const int x0 = std::min(road_a.x(), road_b.x());
    const int y0 = std::min(road_a.y(), road_b.y());
    const bool horizontal = road_a.y() == road_b.y();

    tile2i candidates[2];
    if (horizontal) {
        candidates[0] = tile2i(x0, y0 - 1);
        candidates[1] = tile2i(x0, y0);
    } else {
        candidates[0] = tile2i(x0 - 1, y0);
        candidates[1] = tile2i(x0, y0);
    }

    auto score = [&](tile2i origin) {
        if (!map_grid_is_inside(origin, 2)) {
            return -1;
        }
        int s = 0;
        if (map_orientation_for_gatehouse(origin.x(), origin.y()) > 0) {
            s += 10;
        }
        for (int dy = 0; dy < 2; dy++) {
            for (int dx = 0; dx < 2; dx++) {
                const tile2i t = origin.shifted(dx, dy);
                if (t == road_a || t == road_b) {
                    continue;
                }
                if (map_terrain_is(t, TERRAIN_WALL) || map_terrain_is(t, TERRAIN_GATEHOUSE)) {
                    s += 2;
                }
            }
        }
        return s;
    };

    int best = -1;
    tile2i origin = candidates[1];
    for (tile2i c : candidates) {
        const int s = score(c);
        if (s > best) {
            best = s;
            origin = c;
        }
    }
    return origin;
}

void building_gatehouse::apply_gatehouse_footprint_images(tile2i main_tile, tile2i back_tile, int main_image,
  int back_image, int cover_main, int cover_back) {
    map_image_set(main_tile, main_image);
    map_image_set(back_tile, back_image);

    tile2i origin = gatehouse_footprint_origin(main_tile, back_tile);
    const bool horizontal_pair = main_tile.y() == back_tile.y();

    for (int dy = 0; dy < 2; dy++) {
        for (int dx = 0; dx < 2; dx++) {
            const tile2i tile = origin.shifted(dx, dy);
            if (tile == main_tile || tile == back_tile) {
                continue;
            }
            if (!map_terrain_is(tile, TERRAIN_GATEHOUSE)) {
                continue;
            }

            const int cover = horizontal_pair
                ? (tile.x() == main_tile.x() ? cover_main : cover_back)
                : (tile.y() == main_tile.y() ? cover_main : cover_back);
            map_image_set(tile, cover ? cover : (horizontal_pair
                ? (tile.x() == main_tile.x() ? main_image : back_image)
                : (tile.y() == main_tile.y() ? main_image : back_image)));
        }
    }
}

void building_gatehouse::apply_gatehouse_tile_images(tile2i main_tile, tile2i back_tile,
  const building_static_params& bparams) {
    const int city_orientation = map_view_orientation() / 2;
    const int building_rotation = calc_general_direction(main_tile, back_tile) / 2;

    static const xstring txs[6] = {
        "base_n", "base_w", "base_second_n", "base_second_w", "base_cover_n", "base_cover_w"
    };
    int ids[6] = {};
    for (int i = 0; i < 6; ++i) {
        ids[i] = bparams.first_img(txs[i]);
    }

    int main_image = 0;
    int back_image = 0;
    int cover_main = 0;
    int cover_back = 0;
    if (building_rotation == 0 || building_rotation == 2) {
        switch (city_orientation) {
        case 0:
            main_image = ids[0];
            back_image = ids[2];
            cover_main = ids[4];
            cover_back = ids[4];
            break;
        case 1:
            main_image = ids[1];
            back_image = ids[3];
            cover_main = ids[5];
            cover_back = ids[5];
            break;
        case 2:
            main_image = ids[2];
            back_image = ids[0];
            cover_main = ids[4];
            cover_back = ids[4];
            break;
        case 3:
            main_image = ids[3];
            back_image = ids[1];
            cover_main = ids[5];
            cover_back = ids[5];
            break;
        }
    } else if (building_rotation == 1 || building_rotation == 3) {
        switch (city_orientation) {
        case 0:
            main_image = ids[1];
            back_image = ids[3];
            cover_main = ids[5];
            cover_back = ids[5];
            break;
        case 1:
            main_image = ids[2];
            back_image = ids[0];
            cover_main = ids[4];
            cover_back = ids[4];
            break;
        case 2:
            main_image = ids[3];
            back_image = ids[1];
            cover_main = ids[5];
            cover_back = ids[5];
            break;
        case 3:
            main_image = ids[0];
            back_image = ids[2];
            cover_main = ids[4];
            cover_back = ids[4];
            break;
        }
    } else {
        return;
    }

    apply_gatehouse_footprint_images(main_tile, back_tile, main_image, back_image, cover_main, cover_back);
}

tile2i building_gatehouse::infer_gatehouse_back_tile(const building& maingate) {
    const tile2i main_tile = maingate.tile;
    const tile2i neighbors[4] = {
        tile2i(main_tile.x() + 1, main_tile.y()),
        tile2i(main_tile.x() - 1, main_tile.y()),
        tile2i(main_tile.x(), main_tile.y() + 1),
        tile2i(main_tile.x(), main_tile.y() - 1),
    };

    for (const tile2i &neighbor : neighbors) {
        if (!map_terrain_is(neighbor, TERRAIN_GATEHOUSE)) {
            continue;
        }

        const int x0 = std::min(main_tile.x(), neighbor.x());
        const int y0 = std::min(main_tile.y(), neighbor.y());
        if (map_orientation_for_gatehouse(x0, y0) > 0) {
            return neighbor;
        }
    }

    return tile2i::invalid;
}

void building_gatehouse::update_image_set(building& maingate, tile2i back_tile) {
    if (!back_tile.valid()) {
        return;
    }

    apply_gatehouse_tile_images(maingate.tile, back_tile, maingate.params());
}

void building_gatehouse::update_image_set(building& maingate) {
    tile2i back_tile;
    if (maingate.next_part_building_id > 0) {
        back_tile = maingate.next()->tile;
    } else {
        back_tile = infer_gatehouse_back_tile(maingate);
    }

    update_image_set(maingate, back_tile);
}

void building_gatehouse::update_map_orientation(int orientation) {
    if (!is_main()) {
        return;
    }

    update_image_set(base);

    // if (orientation_index == 0 || orientation_index == 3) {
    //     // draw fort first, then ground
    //     int image_id = this->anim["base_n"].first_img();
    //     int image_sec_id = this->anim["base_second_n"].first_img();
    //     ghost_draw::draw_building_ghost(ctx, image_sec_id, ground_pixel);
    //     ghost_draw::draw_building_ghost(ctx, image_id, main_pixel);
    // } else {
    //     // draw ground first, then fort
    //     int image_id = this->anim["base_w"].first_img();
    //     int image_sec_id = this->anim["base_second_w"].first_img();
    //     ghost_draw::draw_building_ghost(ctx, image_sec_id, main_pixel);
    //     ghost_draw::draw_building_ghost(ctx, image_id, ground_pixel);
    // }
}

void building_gatehouse::on_place_update_tiles(int orientation, int variant) {
    building_impl::on_place_update_tiles(orientation, variant);
}

void building_gatehouse::on_place(int orientation, int variant) {
    building_impl::on_place(orientation, variant);

    const int city_orientation = map_view_orientation() / 2;
    back_tile_orientation back_tile = building_gatehouse::second_part_tile(tile(), city_orientation);

    building *backside, *mainside;
    bool bactile_is_main = false;
    if (tilex() == back_tile.tile.x()) {
        bactile_is_main = (tiley() < back_tile.tile.y());
    } else if (tiley() == back_tile.tile.y()) {
        bactile_is_main = (tilex() < back_tile.tile.x());
    }

    if (!bactile_is_main) {
        backside = city_buildings().create(type(), back_tile.tile, 0);
        backside->prev_part_building_id = id();
        base.next_part_building_id = backside->id;
        backside->next_part_building_id = 0;
        mainside = &base;
    } else {
        backside = city_buildings().create(type(), back_tile.tile, 0);
        base.prev_part_building_id = backside->id;
        base.next_part_building_id = 0;
        backside->next_part_building_id = base.id;
        backside->prev_part_building_id = 0;
        mainside = backside;
    }
    verify_no_crash(backside && mainside);

    base.orientation = back_tile.orientation;
    claim_2x2_footprint(base, *backside);

    routing().update_land();
    routing().update_walls();
}

tile2i building_gatehouse::claim_2x2_footprint(building &part_a, building &part_b) {
    building *mainside = part_a.is_main() ? &part_a : &part_b;

    const tile2i road_a = part_a.tile;
    const tile2i road_b = part_b.tile;
    tile2i origin = gatehouse_footprint_origin(road_a, road_b);

    for (int dy = 0; dy < 2; dy++) {
        for (int dx = 0; dx < 2; dx++) {
            const tile2i tile = origin.shifted(dx, dy);
            const bool is_road_part = (tile == road_a || tile == road_b);
            const int existing = map_building_at(tile);
            if (!is_road_part && existing && existing != part_a.id && existing != part_b.id) {
                continue;
            }

            const int bid = (tile == road_b) ? part_b.id : mainside->id;
            int terrain = TERRAIN_GATEHOUSE | TERRAIN_BUILDING;
            if (is_road_part || map_terrain_is(tile, TERRAIN_ROAD)) {
                terrain |= TERRAIN_ROAD;
            }
            map_building_tiles_add(bid, tile, 1, 0, terrain);
        }
    }

    update_image_set(*mainside);
    building_mud_wall::update_area_walls(origin, 2);
    return origin;
}

void building_gatehouse::spawn_figure() {
    // OG: mud/brick gatehouses do not request tower sentries — only towers do.
    building *main_building = base.main();
    if (!main_building->is_valid()) {
        return;
    }

    building_impl *main_impl = main_building->dcast();
    main_impl->check_labor_problem();
    tile2i road = map_get_road_access_tile(main_building->tile, main_building->size);
    if (!road.valid()) {
        return;
    }

    main_impl->common_spawn_labor_seeker(main_building->params().min_houses_coverage);
}

bool building_mud_gatehouse::draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color color_mask) {
    // OG city_without_overlay skips special overlays for mud/brick gatehouses;
    // flanking cover lives on the side tiles of the 2x2 footprint (base_cover_*).
    return true;
}

namespace {

enum class composite_part { wall_left, gate, wall_right };

struct composite_tile_desc {
    composite_part part;
    uint8_t ix;
    uint8_t iy;
};

constexpr composite_tile_desc COMPOSITE_TILES[] = {
    { composite_part::wall_left, 0, 0 },
    { composite_part::wall_left, 1, 0 },
    { composite_part::gate, 0, 0 },
    { composite_part::wall_right, 0, 0 },
    { composite_part::wall_right, 1, 0 },
    { composite_part::wall_left, 0, 1 },
    { composite_part::wall_left, 1, 1 },
    { composite_part::gate, 0, 1 },
    { composite_part::wall_right, 0, 1 },
    { composite_part::wall_right, 1, 1 },
};

static const xstring COMPOSITE_ANIM_KEYS[] = {
    "wall_left_0_0",
    "wall_left_1_0",
    "gate_0_0",
    "wall_right_0_0",
    "wall_right_1_0",
    "wall_left_0_1",
    "wall_left_1_1",
    "gate_0_1",
    "wall_right_0_1",
    "wall_right_1_1",
};

static tile2i composite_world_tile(tile2i anchor, int layout_orientation, const composite_tile_desc &desc) {
    if (layout_orientation == 0) {
        switch (desc.part) {
        case composite_part::wall_left:
            return tile2i(anchor.x() + desc.ix, anchor.y() + desc.iy);
        case composite_part::gate:
            return tile2i(anchor.x() + 2, anchor.y() + desc.iy);
        case composite_part::wall_right:
            return tile2i(anchor.x() + 3 + desc.ix, anchor.y() + desc.iy);
        }
    }

    switch (desc.part) {
    case composite_part::wall_left:
        return tile2i(anchor.x() + desc.ix, anchor.y() + desc.iy);
    case composite_part::gate:
        return tile2i(anchor.x() + desc.iy, anchor.y() + 2);
    case composite_part::wall_right:
        return tile2i(anchor.x() + desc.ix, anchor.y() + 3 + desc.iy);
    }

    return tile2i::invalid;
}

static uint32_t composite_tile_terrain(const composite_tile_desc &desc) {
    if (desc.part == composite_part::gate) {
        return TERRAIN_GATEHOUSE | TERRAIN_BUILDING | TERRAIN_ROAD;
    }
    return TERRAIN_GATEHOUSE | TERRAIN_BUILDING;
}

} // namespace

void building_decorative_gatehouse::collect_building_tiles(int building_id, svector<tile2i, 16>& out) {
    out.clear();
    if (building_id <= 0) {
        return;
    }

    for (int grid_offset = 0; grid_offset < GRID_SIZE_TOTAL; grid_offset++) {
        if (map_building_at(grid_offset) != building_id) {
            continue;
        }

        tile2i tile(grid_offset);
        if (!map_grid_is_inside(tile, 1)) {
            continue;
        }

        out.push_back(tile);
    }
}

bool building_decorative_gatehouse::cluster_footprint(const svector<tile2i, 16>& tiles, tile2i& anchor,
  int& layout_orientation) {
    if (tiles.size() != 10) {
        return false;
    }

    int min_x = tiles[0].x();
    int min_y = tiles[0].y();
    int max_x = min_x;
    int max_y = min_y;
    for (const tile2i &tile : tiles) {
        min_x = std::min(min_x, tile.x());
        min_y = std::min(min_y, tile.y());
        max_x = std::max(max_x, tile.x());
        max_y = std::max(max_y, tile.y());
    }

    const int width = max_x - min_x + 1;
    const int height = max_y - min_y + 1;
    if (width == 5 && height == 2) {
        anchor = tile2i(min_x, min_y);
        layout_orientation = 0;
        return true;
    }

    if (width == 2 && height == 5) {
        anchor = tile2i(min_x, min_y);
        layout_orientation = 1;
        return true;
    }

    return false;
}

void building_decorative_gatehouse::apply_composite_footprint(building& b, tile2i anchor, int layout_orientation) {
    const auto &params = building_static_params::get(BUILDING_DECORATIVE_GATEHOUSE);

    for (int i = 0; i < (int)(sizeof(COMPOSITE_TILES) / sizeof(COMPOSITE_TILES[0])); i++) {
        const composite_tile_desc &desc = COMPOSITE_TILES[i];
        const tile2i world_tile = composite_world_tile(anchor, layout_orientation, desc);
        if (!world_tile.valid()) {
            continue;
        }

        const int image_id = params.first_img(COMPOSITE_ANIM_KEYS[i]);
        const uint32_t terrain = composite_tile_terrain(desc);
        const int grid_offset = world_tile.grid_offset();

        map_terrain_remove(grid_offset, TERRAIN_CLEARABLE);
        map_terrain_add(grid_offset, terrain);
        map_building_set(grid_offset, b.id);
        map_image_set(grid_offset, image_id);
        map_property_clear_constructing(grid_offset);
        map_property_set_multi_tile_size(grid_offset, 1);
        map_property_set_multi_tile_xy(grid_offset, 0, 0, false);
        map_property_mark_draw_tile(grid_offset);
    }

    b.orientation = layout_orientation;
    b.tile = anchor;
}

tile2i building_decorative_gatehouse::footprint_anchor(tile2i end, int layout_orientation) {
    const int width = layout_orientation == 0 ? 5 : 2;
    const int height = layout_orientation == 0 ? 2 : 5;
    tile2i anchor = end;

    switch (map_view_orientation()) {
    case DIR_2_BOTTOM_RIGHT:
        anchor.set_x(anchor.x() - width + 1);
        break;
    case DIR_4_BOTTOM_LEFT:
        anchor.set_x(anchor.x() - width + 1);
        // fall-through
    case DIR_6_TOP_LEFT:
        anchor.set_y(anchor.y() - height + 1);
        break;
    }

    return anchor;
}

void building_decorative_gatehouse::update_footprint(building &b) {
    if (b.type != BUILDING_DECORATIVE_GATEHOUSE || b.state == BUILDING_STATE_UNUSED) {
        return;
    }

    svector<tile2i, 16> tiles;
    collect_building_tiles(b.id, tiles);
    if (tiles.empty()) {
        return;
    }

    svector<tile2i, 16> cluster;
    svector<tile2i, 16> queue;
    svector<uint8_t, 16> visited(tiles.size(), 0);

    for (size_t start = 0; start < tiles.size(); start++) {
        if (visited[start]) {
            continue;
        }

        cluster.clear();
        queue.clear();
        queue.push_back(tiles[start]);
        visited[start] = 1;

        while (!queue.empty()) {
            const tile2i tile = queue.back();
            queue.pop_back();
            cluster.push_back(tile);

            for (size_t i = 0; i < tiles.size(); i++) {
                if (visited[i]) {
                    continue;
                }

                const tile2i &other = tiles[i];
                const int dx = std::abs(other.x() - tile.x());
                const int dy = std::abs(other.y() - tile.y());
                if (dx + dy != 1) {
                    continue;
                }

                visited[i] = 1;
                queue.push_back(other);
            }
        }

        tile2i anchor;
        int layout_orientation = 0;
        if (!cluster_footprint(cluster, anchor, layout_orientation)) {
            continue;
        }

        apply_composite_footprint(b, anchor, layout_orientation);
    }
}

void building_decorative_gatehouse::on_create(int orientation) {
    building_impl::on_create(orientation);

    const int gate_orientation = map_orientation_for_gatehouse(tile().x(), tile().y());
    base.orientation = gate_orientation == 1 ? 1 : 0;
}

void building_decorative_gatehouse::on_place_update_tiles(int orientation, int variant) {
    const tile2i anchor = footprint_anchor(tile(), base.orientation);
    base.tile = anchor;
    base.size = 1;
    apply_composite_footprint(base, anchor, base.orientation);
    building_mud_wall::update_all_walls();
    routing().update_land();
    routing().update_walls();
}

void building_decorative_gatehouse::update_map_orientation(int orientation) {
    if (!base.is_main()) {
        return;
    }

    update_footprint(base);
    building_mud_wall::update_all_walls();
}

void building_decorative_gatehouse::spawn_figure() {
    if (!base.is_valid()) {
        return;
    }

    check_labor_problem();
    tile2i road = map_get_road_access_tile(base.tile, 5);
    if (!road.valid()) {
        return;
    }

    common_spawn_labor_seeker(base.params().min_houses_coverage);
}

void building_tower_gatehouse::update_map_orientation(int map_orientation) {
    building_impl::update_map_orientation(map_orientation);

    int offset = ((map_orientation / 2) + base.orientation) % 2;
    int image_id = base_img() + offset;
    map_building_tiles_add(id(), tile(), base.size, image_id, TERRAIN_BUILDING);
}

void building_tower_gatehouse::on_place_update_tiles(int map_orientation, int variant) {
    inherited::on_place_update_tiles(map_orientation, variant);

    update_map_orientation(map_orientation);
}

void building_tower_gatehouse::on_create(int map_orientation) {
    inherited::on_create(map_orientation);

    auto match = map_adjust_building_determine_orientation(base.tile, base.size, true, true, BUILDING_MUD_GATEHOUSE);
    base.orientation = (match.orientation == 0 || match.orientation == 2) ? 1 : 0;
}
#include "building_gatehouse.h"

#include "core/calc.h"
#include "grid/grid.h"
#include "grid/property.h"
#include "core/direction.h"
#include "grid/terrain.h"
#include "grid/building.h"
#include "grid/building_tiles.h"
#include "io/gamefiles/lang.h"
#include "widget/city/ornaments.h"
#include "construction/build_planner.h"
#include "grid/image.h"
#include "city/city.h"
#include "city/city_buildings.h"
#include "city/city_religion.h"
#include "core/log.h"
#include "game/undo.h"
#include "grid/figure.h"
#include "grid/tiles.h"
#include "grid/road_access.h"
#include "grid/orientation.h"
#include "grid/routing/routing.h"
#include "building/building_wall.h"

#include "js/js_register.h"

#include <algorithm>

const e_gatehouse_orientation_tokens_t ANK_CONFIG_ENUM(e_gatehouse_orientation_tokens);

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_brick_gatehouse);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_strong_gatehouse);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_mud_gatehouse);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_decorative_gatehouse);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_tower_gatehouse);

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

namespace parts {
    xstring gate_back("gate_back");
    xstring gate_front("gate_front");
    xstring arch("arch");
} // namespace parts

const gatehouse_part* building_decorative_gatehouse::static_params::part(int index) const {
    const auto it = std::find_if(parts.begin(), parts.end(), [index](const auto& p) { return p.part == index; });
    return it != parts.end() ? &*it : nullptr;
}

const gatehouse_view* building_decorative_gatehouse::static_params::view(int orientation) const {
    const int facing = (map_view_orientation() + orientation) % DIR_8_NONE;
    const auto it = std::find_if(views.begin(), views.end(), [facing](const auto& v) { return v.facing == facing; });
    return it != views.end() ? &*it : nullptr;
}

tile2i building_decorative_gatehouse::placed_part::draw_tile() const {
    tile2i origin = tile;
    const int shift = size - 1;
    switch (map_view_orientation()) {
    case DIR_0_TOP_RIGHT:
        return origin.shifted(0, shift);
    case DIR_4_BOTTOM_LEFT:
        return origin.shifted(shift, 0);
    case DIR_6_TOP_LEFT:
        return origin.shifted(shift, shift);
    default:
        return origin;
    }
}

int building_decorative_gatehouse::static_params::tower_image() const {
    const e_god god = city_gods().patron_or_local_god();
    const auto it = std::find_if(towers.begin(), towers.end(), [god](const auto& t) { return t.god == god; });
    return it != towers.end() ? first_img(it->anim) : 0;
}

building_decorative_gatehouse::placed_parts building_decorative_gatehouse::static_params::place(tile2i origin,
  int orientation) const {
    placed_parts result;
    const gatehouse_view* facing = view(orientation);
    if (!facing) {
        logs::error("%s has no view for orientation %d", name, orientation);
        return result;
    }

    const int images[SLOT_COUNT]
      = {tower_image(), first_img(::parts::gate_back), first_img(::parts::gate_front), tower_image()};
    for (int slot = SLOT_BACK_TOWER; slot < (int)facing->order.size(); ++slot) {
        const gatehouse_part* p = part(facing->order[slot]);
        if (!p) {
            logs::error("%s has no part %d", name, (int)facing->order[slot]);
            return {};
        }
        const tile2i tile
          = (orientation == GATEHOUSE_ALONG_X) ? origin.shifted(p->y, p->x) : origin.shifted(p->x, p->y);
        result.push_back({tile, p->size, p->road, images[slot] + facing->image_offset});
    }
    return result;
}

int building_decorative_gatehouse::preview::update_relative_orientation(build_planner& planer, tile2i /*tile*/,
  int /*global_orientation*/) const {
    return (planer.global_rotation % GATEHOUSE_ORIENTATION_COUNT) == 0 ? GATEHOUSE_ALONG_X : GATEHOUSE_ALONG_Y;
}

void building_decorative_gatehouse::preview::setup_preview_graphics(build_planner& planer) const {
    const int view = map_view_orientation();
    const bool along_map_x = planer.relative_orientation == GATEHOUSE_ALONG_X;
    const bool turned = view == DIR_2_BOTTOM_RIGHT || view == DIR_6_TOP_LEFT;
    const vec2i size
      = (along_map_x != turned) ? vec2i{LAYOUT_LENGTH, LAYOUT_WIDTH} : vec2i{LAYOUT_WIDTH, LAYOUT_LENGTH};

    planer.init_tiles(size.x, size.y);
    planer.pivot.x = (view == DIR_4_BOTTOM_LEFT || view == DIR_6_TOP_LEFT) ? size.x - 1 : 0;
    planer.pivot.y = (view == DIR_2_BOTTOM_RIGHT || view == DIR_4_BOTTOM_LEFT) ? size.y - 1 : 0;
}

void building_decorative_gatehouse::preview::ghost_preview(build_planner& planer, painter& ctx, tile2i /*start*/,
  tile2i end, vec2i /*pixel*/) const {
    for (const auto& part : current_params().place(end, planer.relative_orientation)) {
        ghost_draw::draw_building_ghost(ctx, part.image_id, ghost_draw::tile_pixel(ctx, part.draw_tile()));
    }
}

bool building_decorative_gatehouse::preview::ghost_allow_tile(build_planner& planer, tile2i tile) const {
    const auto parts = current_params().place(planer.end, planer.relative_orientation);
    const bool gate
      = std::any_of(parts.begin(), parts.end(), [tile](const auto& p) { return p.road && p.tile == tile; });

    if (gate && map_terrain_is(tile, TERRAIN_ROAD | TERRAIN_FLOODPLAIN)) {
        return true;
    }
    return !map_terrain_is(tile, TERRAIN_NOT_CLEAR) && (gate || !map_has_figure_at(tile));
}

uint32_t building_decorative_gatehouse::preview::ghost_ignore_terrain(build_planner& /*planer*/,
  tile2i /*tile*/) const {
    return TERRAIN_NOT_CLEAR;
}

int building_decorative_gatehouse::preview::construction_place(build_planner& planer, tile2i /*start*/, tile2i end,
  int /*orientation*/, int variant) const {
    planer.last_created_building = nullptr;
    building* b = city_buildings().create(planer.build_type, end, planer.relative_orientation);
    if (b->id <= 0) {
        return 0;
    }

    game_undo_add_building(b);
    add_building(b, planer.relative_orientation, variant);
    planer.last_created_building = b;
    return 1;
}

void building_decorative_gatehouse::update_tiles() {
    for (const auto& part : current_params().place(tile(), base.orientation)) {
        const int terrain = TERRAIN_GATEHOUSE | TERRAIN_BUILDING | (part.road ? TERRAIN_ROAD : 0);
        map_building_tiles_add(id(), part.tile, part.size, part.image_id, terrain);
    }
    building_mud_wall::update_area_walls(tile(), LAYOUT_LENGTH);
}

void building_decorative_gatehouse::on_create(int orientation) {
    building_impl::on_create(orientation);
    base.orientation = orientation;
}

void building_decorative_gatehouse::on_place_update_tiles(int /*orientation*/, int /*variant*/) {
    update_tiles();
    map_tiles_update_area_roads(tilex(), tiley(), LAYOUT_LENGTH + 2);
}

void building_decorative_gatehouse::on_undo() {
    update_tiles();
}

void building_decorative_gatehouse::on_post_load() {
    const bool along_x = map_building_at(tile().shifted(LAYOUT_LENGTH - 1, 0)) == id();
    base.orientation = along_x ? GATEHOUSE_ALONG_X : GATEHOUSE_ALONG_Y;
    base.size = current_params().building_size;
    base.fire_proof = current_params().fire_proof;
    update_tiles();
    building_impl::on_post_load();
}

void building_decorative_gatehouse::update_map_orientation(int /*orientation*/) {
    update_tiles();
}

building_footprint building_decorative_gatehouse::footprint() const {
    building_footprint result;
    for (const auto& part : current_params().place(tile(), base.orientation)) {
        result.push_back({part.tile, part.size, part.size, part.road});
    }
    return result;
}

bool building_decorative_gatehouse::draw_ornaments_and_animations_height(painter& ctx, vec2i point, tile2i tile,
  color mask) {
    const auto& params = current_params();
    const gatehouse_view* view = params.view(base.orientation);
    const auto parts = params.place(this->tile(), base.orientation);
    if (!view || parts.size() != SLOT_COUNT) {
        return false;
    }

    const placed_part& tower = parts[SLOT_FRONT_TOWER];
    if (tile != tower.draw_tile()) {
        return false;
    }

    auto& arch = render_queue().push_sub(ctx, render_command_t::ert_generic);
    arch.image_id = params.first_img(::parts::arch) + view->image_offset;
    arch.pixel = ghost_draw::tile_pixel(ctx, parts[SLOT_FRONT_GATE].tile) + view->arch;
    arch.mask = mask;
    arch.set_location(SOURCE_LOCATION);

    auto& front = render_queue().push_sub(ctx, render_command_t::ert_drawtile_full);
    front.image_id = tower.image_id;
    front.pixel = point;
    front.mask = mask;
    front.set_location(SOURCE_LOCATION);
    return true;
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
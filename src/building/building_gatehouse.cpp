#include "building_gatehouse.h"

#include "grid/grid.h"
#include "grid/property.h"
#include "core/direction.h"
#include "grid/terrain.h"
#include "grid/building.h"
#include "grid/building_tiles.h"
#include "widget/city/ornaments.h"
#include "construction/build_planner.h"
#include "grid/image.h"
#include "city/city_buildings.h"
#include "city/city_religion.h"
#include "core/log.h"
#include "game/undo.h"
#include "grid/figure.h"
#include "grid/tiles.h"
#include "grid/orientation.h"
#include "building/building_wall.h"

#include "core/config_registry.h"

#include <algorithm>

const e_gatehouse_orientation_tokens_t ANK_CONFIG_ENUM(e_gatehouse_orientation_tokens);

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_mud_gatehouse);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_decorative_gatehouse);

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

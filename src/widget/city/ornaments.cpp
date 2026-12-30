#include "ornaments.h"

#include "building/building.h"
#include "building/building_dock.h"
#include "building/building_granary.h"
#include "building/building_farm.h"
#include "building/monuments.h"
#include "building/monument_mastaba.h"
#include "city/buildings.h"
#include "city/city_floods.h"
#include "city/ratings.h"
#include "city/city_buildings.h"
#include "core/direction.h"
#include "graphics/render_queue.h"
#include "core/image_desc.h"
#include "graphics/image.h"
#include "graphics/view/lookup.h"
#include "widget/city/fog_tile.h"
#include "grid/floodplain.h"
#include "grid/image.h"
#include "grid/property.h"
#include "grid/random.h"
#include "grid/terrain.h"
#include "core/hvector.h"
#include "core/profiler.h"
#include "das/das_vm.h"
#include <algorithm>
#include <cmath>

void building_draw_normal_anim(painter &ctx, vec2i pixel, building *b, tile2i tile, const animation_t &anim, int color_mask) {
    if (anim.pack > 0 && anim.id > 0) {
        const int anim_id = anim.first_img();
        building_draw_normal_anim(ctx, pixel + anim.pos, b, tile, anim_id, color_mask);
    }
}

// Only reads: the frame is the one the building's tick stepped (building_impl::tick_sprite_anims).
void building_draw_normal_anim(painter& ctx, vec2i pos, building* b, tile2i tile, int sprite_id, int color_mask,
  int base_id) {
    if (!sprite_id || !b->play_animation) {
        return;
    }

    const animation_context* sprite_anim = b->sprite_anim(sprite_id);
    if (!sprite_anim) {
        return;
    }

    if (!base_id) {
        base_id = map_image_at(tile.grid_offset());
    }

    const int frame = std::min<int>(sprite_anim->current_frame(), sprite_anim->max_frames - 1);
    const int animation_offset = sprite_anim->offset + frame;

    if (base_id == sprite_id) {
        auto& command = render_queue().push_sub(ctx, render_command_t::ert_ornament);
        command.image_id = sprite_id + animation_offset;
        command.base_id = base_id;
        command.pixel = pos;
        command.mask = color_mask;
    } else {
        auto& command = render_queue().push_sub(ctx, render_command_t::ert_sprite);
        command.image_id = sprite_id + animation_offset;
        command.pixel = pos;
        command.mask = color_mask;
    }
}

das_ornaments_t& das_ornaments() {
    static das_ornaments_t inst;
    return inst;
}

void das_ornaments_t::prepare() {
    OZZY_PROFILER_FUNCTION();
    ornaments.clear();
    buildings.clear();
    hvector<e_building_type, 32> types;
    for (int i = BUILDING_NONE + 1; i < BUILDING_MAX; i++) {
        if (das_vm().has_building_hook((e_building_type)i, DAS_BUILDING_DRAW_ORNAMENTS)) {
            types.push_back((e_building_type)i);
        }
    }
    buildings_of_types_do(types, [this](building& b) {
        const uint32_t first = (uint32_t)ornaments.size();
        das_vm().building_call(DAS_BUILDING_DRAW_ORNAMENTS, b);
        buildings.push_back({b.id, first, (uint32_t)ornaments.size()});
    });
}

void das_ornaments_t::add_tile(int image, vec2i offset) {
    ornaments.push_back({image, offset, false});
}

void das_ornaments_t::add_sprite(int image, vec2i offset) {
    ornaments.push_back({image, offset, true});
}

bool das_ornaments_t::draw(painter& ctx, const building& b, vec2i point, color mask) const {
    const auto own = std::lower_bound(buildings.begin(), buildings.end(), b.id,
      [](const building_ornaments& row, building_id bid) { return row.bid < bid; });
    if (own == buildings.end() || own->bid != b.id) {
        return false;
    }
    for (uint32_t i = own->first; i < own->last; i++) {
        const ornament& o = ornaments[i];
        auto& command
          = render_queue().push_sub(ctx, o.sprite ? render_command_t::ert_sprite : render_command_t::ert_drawtile);
        command.image_id = o.image;
        command.pixel = point + o.offset;
        command.mask = mask;
    }
    return own->first != own->last;
}

/////// ORNAMENTS


void draw_ornaments_flat(vec2i point, tile2i tile, painter &ctx) {
    OZZY_PROFILER_FUNCTION();
    int grid_offset = tile.grid_offset();
    fog_tile_scope fog(ctx, tile);
    if (fog.unexplored()) {
        return;
    }
    // tile must contain image draw data
    if (!map_property_is_draw_tile(grid_offset)) {
        return;
    }

    building* b = city_buildings().at(grid_offset);

    if (b->type == 0 || b->state == BUILDING_STATE_UNUSED) {
        return;
    }

    // Do not use should_skip_tall_ornaments here: mastaba/pyramid construction
    // progress (bricks, grounded) lives in flat ornaments. Tall finished volume
    // is skipped in the height ornaments pass instead.

    // draw in red if necessary
    int color_mask = 0;
    if (drawing_building_as_deleted(b) || map_property_is_deleted(grid_offset)) {
        color_mask = COLOR_MASK_RED;
    }

    b->dcast()->draw_ornaments_and_animations_flat(ctx, point, tile, color_mask);
}
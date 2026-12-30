#include "building_pyramid_entry_tile.h"

#include "building/monument_mastaba.h"
#include "building/monument_mastaba_engine.h"
#include "building/monument_pyramid.h"
#include "building/monument_pyramid_engine.h"
#include "building/monuments.h"
#include "city/city_buildings.h"
#include "core/log.h"
#include "game/undo.h"
#include "grid/building.h"
#include "grid/building_tiles.h"
#include "grid/grid.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "core/config_registry.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_pyramid_entry_tile);

pyramid_entry_tiles_t g_pyramid_entry_tiles;

pyramid_entry_tiles_t& pyramid_entry_tiles() {
    return g_pyramid_entry_tiles;
}

void building_pyramid_entry_tile::on_place_update_tiles(int orientation, int variant) {
    map_building_tiles_add(id(), tile(), base.size, base_img(), TERRAIN_BUILDING | TERRAIN_ROAD);
}

void building_pyramid_entry_tile::on_destroy() {
    if (!map_building_at(tile())) {
        map_terrain_remove(tile(), TERRAIN_ROAD);
    }
    building_impl::on_destroy();
}

building* pyramid_entry_tiles_t::head(building* monument) const {
    if (!monument || !monument->id) {
        return nullptr;
    }
    if (monument->dcast_mastaba()) {
        return mastaba_chain_head(monument);
    }
    if (monument->dcast_pyramid()) {
        return pyramid_engine().chain_head(monument);
    }
    return nullptr;
}

bool pyramid_entry_tiles_t::has_entry_tile(building* monument) const {
    return head(monument) != nullptr;
}

tile2i pyramid_entry_tiles_t::entry_tile(building* monument) const {
    building* h = head(monument);
    if (!h) {
        return tile2i::invalid;
    }
    return h->dcast_mastaba() ? mastaba_engine_entry_tile(h) : pyramid_engine_entry_tile(h);
}

building* pyramid_entry_tiles_t::entry_building(building* monument) const {
    const tile2i at = entry_tile(monument);
    if (!at.valid() || !map_grid_is_inside(at, 1)) {
        return nullptr;
    }
    building* entry = building_get(map_building_at(at));
    if (!entry || !entry->id || !entry->dcast_pyramid_entry_tile()) {
        return nullptr;
    }
    building* owner = monument_of(*entry);
    return (owner && owner == head(monument)) ? entry : nullptr;
}

building* pyramid_entry_tiles_t::monument_of(building& entry) const {
    building* part = building_get(map_building_at(entry.tile.shifted(0, -1)));
    if (!part || !part->id || !has_entry_tile(part)) {
        return nullptr;
    }
    return entry_tile(part) == entry.tile ? head(part) : nullptr;
}

building_id pyramid_entry_tiles_t::monument_at(building_id bid) const {
    building* b = bid ? building_get(bid) : nullptr;
    if (!b || !b->dcast_pyramid_entry_tile()) {
        return bid;
    }
    building* monument = monument_of(*b);
    return monument ? monument->id : bid;
}

building_id pyramid_entry_tiles_t::part_at(tile2i tile) const {
    const building_id bid = map_building_at(tile);
    building* b = bid ? building_get(bid) : nullptr;
    return (b && b->dcast_pyramid_entry_tile()) ? 0 : bid;
}

bool pyramid_entry_tiles_t::blocks_laid(building* monument) const {
    building* h = head(monument);
    const pyramid_main_state* ms = h ? pyramid_main_state_get(h->id) : nullptr;
    return ms && ms->style != PYRAMID_STYLE_NONE && ms->remaining_blocks == 0;
}

void pyramid_entry_tiles_t::create(building* monument) {
    building* h = head(monument);
    const tile2i at = entry_tile(h);
    if (!h || !at.valid() || !map_grid_is_inside(at, 1)) {
        return;
    }

    if (const int other = map_building_at(at)) {
        const building* b = building_get(other);
        logs::warn("[pyramid-entry] entry tile %d,%d of monument %d is taken by building %d (type %d), workers cannot "
                   "reach it until it is cleared",
          at.x(), at.y(), h->id, other, b ? (int)b->type : 0);
        return;
    }

    building* entry = city_buildings().create(BUILDING_PYRAMID_ENTRY_TILE, at, 0);
    if (!entry || entry->id <= 0) {
        return;
    }
    game_undo_add_building(entry);
    entry->dcast()->on_place(0, 0);
    routing().update_land();
}

void pyramid_entry_tiles_t::remove(building* monument, bool deleted) {
    building* entry = entry_building(monument);
    if (!entry || !entry->is_valid()) {
        return;
    }
    entry->state = deleted ? BUILDING_STATE_DELETED_BY_PLAYER : BUILDING_STATE_UNDO;
}

void pyramid_entry_tiles_t::restore_after_load() {
    svector<building*, 64> monuments;
    buildings_valid_do([&](building& b) {
        if (monuments.size() >= monuments.capacity() || head(&b) != &b) {
            return;
        }
        auto* mon = b.dcast_monument();
        if (!mon || mon->is_finished() || blocks_laid(&b) || entry_building(&b)) {
            return;
        }
        monuments.push_back(&b);
    });

    for (building* b : monuments) {
        create(b);
    }
}

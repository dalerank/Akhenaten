#pragma once

#include "building/building.h"

class building_pyramid_entry_tile : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_PYRAMID_ENTRY_TILE, building_pyramid_entry_tile, building_impl)
    virtual building_pyramid_entry_tile* dcast_pyramid_entry_tile() override { return this; }

    virtual void on_place_update_tiles(int orientation, int variant) override;
    virtual void on_destroy() override;
    virtual bool target_route_tile_blocked(int grid_offset) const override { return false; }
};

struct pyramid_entry_tiles_t {
    bool has_entry_tile(building* monument) const;
    building* head(building* monument) const;
    tile2i entry_tile(building* monument) const;
    building* entry_building(building* monument) const;
    building* monument_of(building& entry) const;
    building_id monument_at(building_id bid) const;
    building_id part_at(tile2i tile) const;
    bool blocks_laid(building* monument) const;

    void create(building* monument);
    void remove(building* monument, bool deleted);
    void restore_after_load();
};

pyramid_entry_tiles_t& pyramid_entry_tiles();

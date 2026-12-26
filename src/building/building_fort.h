#pragma once

#include "building/building.h"
#include "figure/formation.h"

class building_fort : public building_impl {
public:
    using inherited = building_impl;

    building_fort(building &b) : building_impl(b) {}
    virtual building_fort *dcast_fort() override { return this; }

    struct runtime_data_t {
        building_id ground;
        formation_id fid;
        e_figure_type figure_type;
    } BUILDING_RUNTIME_DATA_T;

    virtual void on_place_update_tiles(int orientation, int variant) override;
    virtual void on_destroy() override;
    virtual void on_map_start(const scenario_map_building_t& row) override;
    virtual void spawn_figure() override;
    virtual bool draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color color_mask) override;
    virtual void draw_postrender_effects(painter &ctx, vec2i point, tile2i tile, color color_mask) override;
    virtual void bind_dynamic(io_buffer* iob) override;
    virtual void highlight_waypoints() override;

    building_fort_ground* ground() const { return building_get(runtime_data().ground)->dcast_fort_ground(); }
    formation_id create_batalion();
    static int placement_rotation();
    static tile2i ground_offset(int rotation);
    void remove_batalion();
};
ANK_CONFIG_PROPERTY(building_fort::runtime_data_t, fid)

class building_fort_ground : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_FORT_GROUND, building_fort_ground, building_impl)
    virtual building_fort_ground *dcast_fort_ground() override { return this; }

    virtual bool target_route_tile_blocked(int grid_offset) const override;
};

class building_fort_charioteers : public building_fort {
public:
    BUILDING_METAINFO(BUILDING_FORT_CHARIOTEERS, building_fort_charioteers, building_fort)
};

class building_fort_archers : public building_fort {
public:
    BUILDING_METAINFO(BUILDING_FORT_ARCHERS, building_fort_archers, building_fort)
};

class building_fort_infantry : public building_fort {
public:
    BUILDING_METAINFO(BUILDING_FORT_INFANTRY, building_fort_infantry, building_fort)
};

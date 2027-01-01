#pragma once

#include "building/building.h"
#include "game/simulation_time.h"

enum e_farm_worker_state {
    e_farm_worker_tiling,
    e_farm_worker_seeding,
    e_farm_worker_harvesting,

    e_farm_worker_count
};

struct farm_fields_t {
    using tiles_t = svector<vec2i, 16>;

    tiles_t floodplain;
    tiles_t meadow;
};
ANK_CONFIG_STRUCT(farm_fields_t, floodplain, meadow)

class building_farm : public building_impl {
public:
    using inherited = building_impl;

    building_farm(building &b) : building_impl(b) {}
    virtual building_farm *dcast_farm() override { return this; }

    struct runtime_data_t : public no_copy_assignment {
        bool is_floodplain;
        uint16_t ready_production;
        figure_id worker_id;
        uint8_t labor_days_left;
        e_labor_state labor_state;
        building_id work_camp_id;
    } BUILDING_RUNTIME_DATA_T;

    virtual void on_place_update_tiles(int orientration, int variant) override;
    virtual void on_post_load() override;
    virtual bool force_draw_flat_tile(painter &ctx, tile2i tile, vec2i pixel, color mask) override;
    virtual bool draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color mask) override;
    virtual void draw_normal_anim(painter& ctx, vec2i point, tile2i tile, color mask) override;
    virtual color tint() const override;
    virtual void on_undo() override;
    virtual void on_tick(bool refresh) override;
    virtual bool allow_demolish() const override;
    virtual xstring demolish_blocked_message() const override;
    virtual void bind_dynamic(io_buffer* iob) override;
    virtual bool target_route_tile_blocked(int grid_offset) const override;
    figure_id expected_worker_id() const { return runtime_data().worker_id; }
    bool requested_workers() const;

    void map_building_tiles_add_farm(e_building_type type, int building_id, tile2i tile, int progress);
    void add_tiles();
    static int get_crops_image(e_building_type type, int growth);
    static int get_farm_image(e_building_type type, tile2i tile);
    static void draw_crops(painter &ctx, e_building_type type, int progress, tile2i tile, vec2i point, color color_mask);

    void deplete_soil();
    void update_tiles_image();
    bool is_currently_flooded() const;
    bool is_cursed_by_osiris() const;
    void restore_tiles_if_emerged();
    int expected_produce() const;
    inline bool is_floodplain_farm() const { return base.is_floodplain_farm(); }

    virtual void add_workers(figure_id fid) override;
    virtual void remove_worker(figure_id fid) override;

    void draw_farm_worker(painter &ctx, int direction, int action, vec2i coords, color color_mask = COLOR_MASK_NONE);
    void draw_workers(painter &ctx, building *b, tile2i tile, vec2i pos);
    struct worker_pose {
        e_farm_worker_state action;
        int slot;
        int direction;
    };
    worker_pose floodplain_worker_pose() const;
    worker_pose meadow_worker_pose() const;
    static const farm_fields_t::tiles_t& field_tiles(tile2i tile);
};
ANK_CONFIG_PROPERTY(building_farm::runtime_data_t, is_floodplain)

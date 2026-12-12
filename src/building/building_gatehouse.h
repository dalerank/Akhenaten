#pragma once

#include "building/building.h"

struct building_gatehouse_ghost {
    svector<vec2i, 8> main_view_offset;
    svector<vec2i, 8> part_view_offset;
};
ANK_CONFIG_STRUCT(building_gatehouse_ghost, main_view_offset, part_view_offset)

class building_gatehouse : public building_impl {
public:
    building_gatehouse(building &b) : building_impl(b) {}
    virtual building_gatehouse *dcast_gatehouse() override { return this; }

    struct gatehouse_params_t {
        building_gatehouse_ghost ghost;
    };

    virtual void on_create(int orientation) override;
    virtual void on_place_update_tiles(int orientation, int variant) override;
    virtual void on_place(int orientation, int variant) override;
    virtual void update_map_orientation(int orientation) override;

    struct back_tile_orientation {
        tile2i tile;
        int orientation;
    };
    static back_tile_orientation second_part_tile(tile2i end, int city_orientation);
    static void update_image_set(building &maingate);
    static void update_image_set(building &maingate, tile2i back_tile);
    static tile2i claim_2x2_footprint(building &part_a, building &part_b);

    virtual void spawn_figure() override;

private:
    static tile2i gatehouse_footprint_origin(tile2i road_a, tile2i road_b);
    static void apply_gatehouse_footprint_images(tile2i main_tile, tile2i back_tile, int main_image, int back_image,
      int cover_main, int cover_back);
    static void apply_gatehouse_tile_images(tile2i main_tile, tile2i back_tile, const building_static_params& bparams);
    static tile2i infer_gatehouse_back_tile(const building& maingate);
};

class building_brick_gatehouse : public building_gatehouse {
public:
    BUILDING_METAINFO(BUILDING_BRICK_GATEHOUSE, building_brick_gatehouse, building_gatehouse)

    struct static_params : public gatehouse_params_t, public building_static_params {
    } BUILDING_STATIC_DATA_T;
};
ANK_CONFIG_STRUCT(building_brick_gatehouse::static_params, ghost)

class building_strong_gatehouse : public building_gatehouse {
public:
    BUILDING_METAINFO(BUILDING_GATEHOUSE, building_strong_gatehouse, building_gatehouse)

    struct static_params : public gatehouse_params_t, public building_static_params {
    } BUILDING_STATIC_DATA_T;
};
ANK_CONFIG_STRUCT(building_strong_gatehouse::static_params, ghost)

class building_mud_gatehouse : public building_gatehouse {
public:
    BUILDING_METAINFO(BUILDING_MUD_GATEHOUSE, building_mud_gatehouse, building_gatehouse)

    virtual bool draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color color_mask) override;

    struct static_params : public gatehouse_params_t, public building_static_params {
    } BUILDING_STATIC_DATA_T;
};
ANK_CONFIG_STRUCT(building_mud_gatehouse::static_params, ghost)

class building_decorative_gatehouse : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_DECORATIVE_GATEHOUSE, building_decorative_gatehouse, building_impl)

    static void update_footprint(building &b);
    static tile2i footprint_anchor(tile2i end, int layout_orientation);

    virtual void on_create(int orientation) override;
    virtual void on_place_update_tiles(int orientation, int variant) override;
    virtual void update_map_orientation(int orientation) override;
    virtual void spawn_figure() override;

    struct static_params : public building_static_params {
    } BUILDING_STATIC_DATA_T;

private:
    static void collect_building_tiles(int building_id, svector<tile2i, 16>& out);
    static bool cluster_footprint(const svector<tile2i, 16>& tiles, tile2i& anchor, int& layout_orientation);
    static void apply_composite_footprint(building& b, tile2i anchor, int layout_orientation);
};

class building_tower_gatehouse : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_TOWER_GATEHOUSE, building_tower_gatehouse, building_impl)

    virtual void update_map_orientation(int orientation) override;
    virtual void on_place_update_tiles(int orientation, int variant) override;
    virtual void on_create(int orientation) override;
};

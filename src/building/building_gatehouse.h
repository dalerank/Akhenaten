#pragma once

#include "building/building.h"
#include "core/svector.h"
#include "core/vec2i.h"
#include "game/gods.h"

class building_mud_gatehouse : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_MUD_GATEHOUSE, building_mud_gatehouse, building_impl)

    virtual bool draw_ornaments_and_animations_height(painter& ctx, vec2i point, tile2i tile,
      color color_mask) override;
};

struct gatehouse_part {
    int8_t part = 0;
    xstring hint;
    int8_t x = 0;
    int8_t y = 0;
    int8_t size = 1;
    bool road = false;
};
ANK_CONFIG_STRUCT(gatehouse_part, part, hint, x, y, size, road)

struct gatehouse_view {
    int8_t facing = 0;
    xstring hint;
    svector<int8_t, 4> order;
    int8_t image_offset = 0;
    vec2i arch;
};
ANK_CONFIG_STRUCT(gatehouse_view, facing, hint, order, image_offset, arch)

struct gatehouse_tower {
    e_god god = GOD_OSIRIS;
    xstring anim;
};
ANK_CONFIG_STRUCT(gatehouse_tower, god, anim)

enum e_gatehouse_orientation : int32_t {
    GATEHOUSE_ALONG_Y = 0,
    GATEHOUSE_ALONG_X = 1,
    GATEHOUSE_ORIENTATION_COUNT = 2,
};
using e_gatehouse_orientation_tokens_t
  = token_holder<e_gatehouse_orientation, GATEHOUSE_ALONG_Y, GATEHOUSE_ORIENTATION_COUNT>;

class building_decorative_gatehouse : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_DECORATIVE_GATEHOUSE, building_decorative_gatehouse, building_impl)

    enum e_layout {
        LAYOUT_LENGTH = 5,
        LAYOUT_WIDTH = 2,
    };

    enum e_slot {
        SLOT_BACK_TOWER = 0,
        SLOT_BACK_GATE = 1,
        SLOT_FRONT_GATE = 2,
        SLOT_FRONT_TOWER = 3,
        SLOT_COUNT = 4,
    };

    struct placed_part {
        tile2i tile;
        int size = 0;
        bool road = false;
        int image_id = 0;

        tile2i draw_tile() const;
    };
    using placed_parts = svector<placed_part, SLOT_COUNT>;

    struct static_params : public building_static_params {
        svector<gatehouse_part, SLOT_COUNT> parts;
        svector<gatehouse_view, 8> views;
        svector<gatehouse_tower, MAX_GODS> towers;

        const gatehouse_part* part(int index) const;
        const gatehouse_view* view(int orientation) const;
        placed_parts place(tile2i origin, int orientation) const;
        int tower_image() const;
    } BUILDING_STATIC_DATA_T;

    struct preview : public building_planer_renderer {
        virtual int update_relative_orientation(build_planner& planer, tile2i tile,
          int global_orientation) const override;
        virtual void setup_preview_graphics(build_planner& planer) const override;
        virtual void ghost_preview(build_planner& planer, painter& ctx, tile2i start, tile2i end,
          vec2i pixel) const override;
        virtual bool ghost_allow_tile(build_planner& planer, tile2i tile) const override;
        virtual uint32_t ghost_ignore_terrain(build_planner& planer, tile2i tile) const override;
        virtual int construction_place(build_planner& planer, tile2i start, tile2i end, int orientation,
          int variant) const override;
    };

    virtual void on_create(int orientation) override;
    virtual void on_place_update_tiles(int orientation, int variant) override;
    virtual void on_undo() override;
    virtual void on_post_load() override;
    virtual void update_map_orientation(int orientation) override;
    virtual bool draw_ornaments_and_animations_height(painter& ctx, vec2i point, tile2i tile, color mask) override;
    virtual building_footprint footprint() const override;

private:
    void update_tiles();
};
ANK_CONFIG_STRUCT(building_decorative_gatehouse::static_params, parts, views, towers)

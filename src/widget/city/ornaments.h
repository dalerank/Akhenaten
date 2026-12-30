#pragma once

#include "core/color.h"
#include "graphics/view/view.h"
#include "building/building_type.h"
#include "core/animation.h"

#include <cstdint>
#include <vector>

class building;

class das_ornaments_t {
public:
    void prepare();
    void add_tile(int image, vec2i offset);
    void add_sprite(int image, vec2i offset);
    bool draw(painter& ctx, const building& b, vec2i point, color mask) const;

private:
    struct ornament {
        int image;
        vec2i offset;
        bool sprite;
    };
    struct building_ornaments {
        building_id bid;
        uint32_t first;
        uint32_t last;
    };

    std::vector<ornament> ornaments;
    std::vector<building_ornaments> buildings;
};

das_ornaments_t& das_ornaments();

bool drawing_building_as_deleted(building *b);
bool drawing_building_as_deleted(building_id bid);

void draw_ornaments_flat(vec2i pixel, tile2i point, painter &ctx);
void draw_ornaments_and_animations_height(vec2i pixel, tile2i point, painter &ctx);
void building_draw_normal_anim(painter &ctx, vec2i pixel, building *b, tile2i tile, const animation_t &anim, int color_mask);
void building_draw_normal_anim(painter& ctx, vec2i pixel, building* b, tile2i tile, int sprite_id, int color_mask,
  int base_id = 0);
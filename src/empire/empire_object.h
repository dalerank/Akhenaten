#pragma once

#include "empire/type.h"
#include "core/vec2i.h"
#include "core/xstring.h"
#include "core/property_access.h"
#include "game/resource.h"

#include <functional>

enum e_empire_label_align {
    EMPIRE_LABEL_LEFT = 0,
    EMPIRE_LABEL_ABOVE = 1,
    EMPIRE_LABEL_RIGHT = 2,
};

enum e_empire_label_layout {
    EMPIRE_LABEL_GAP_ABOVE = 10,
    EMPIRE_LABEL_GAP_BELOW = 5,
    EMPIRE_REGION_LABEL_WIDTH = 90,
};

struct empire_object {
    int id;
    int type;
    int animation_index;
    vec2i pos;
    int width;
    int height;
    int image_id;
    int text_align;
    vec2i expanded_pos;
    int expanded_image_id;
    int distant_battle_travel_months;
    uint8_t trade_route_id;
    int invasion_path_id;
    int invasion_years;

    vec2i label_pos(vec2i draw_pos, vec2i image_size, int text_width) const;
    vec2i region_label_pos(vec2i draw_pos, float scale, int text_width) const;
};
ANK_CONFIG_PROPERTY(empire_object, id, type, pos, image_id, expanded_pos, expanded_image_id, distant_battle_travel_months)

constexpr int EMPIRE_OBJ_MAX_SOLD_RESOURCES = 14;
constexpr int EMPIRE_OBJ_MAX_BOUGHT_RESOURCES = 8;

struct full_empire_object {
    int in_use; // this can be 2, so it's an int!
    e_empire_city city_type;
    int city_name_id;
    int trade_route_open;
    int trade_route_cost;
    e_resource city_sells_resource[EMPIRE_OBJ_MAX_SOLD_RESOURCES];
    e_resource city_buys_resource[EMPIRE_OBJ_MAX_BOUGHT_RESOURCES];
    int trade_demand[RESOURCES_MAX];
    int trade40;
    int trade25;
    int trade15;
    empire_object obj;
    xstring text_key;

    void add_sell_resource(e_resource);
};

struct map_route_object {
    int unk_header[2]; // 05 00 00 00 00 00 00 00
    struct point {
        vec2i p;
        bool is_in_use;
    } points[50];
    int length;
    int unk_00; // 00 00 00 00
    int unk_01; // FF FF FF FF
    char route_type;
    unsigned char num_points;
    bool in_use;
    char unk_03; // 00
    int path_length;
    int deviation;

    // OG empire_file.c route path: points every `step` pixels along the way points; path_length counts them.
    int step() const { return unk_header[0] & 0xff; }
    int calc_length() const;
    vec2i path_point(int index) const;
    int travel_months() const;
    void improve_route();
};
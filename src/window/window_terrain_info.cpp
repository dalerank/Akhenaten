#include "window_terrain_info.h"

#include "city/map.h"
#include "city/object_info.h"
#include "grid/bridge.h"
#include "grid/property.h"
#include "grid/terrain.h"
#include "grid/wall_material.h"
#include "sound/sound.h"
#include "window/building/common.h"
#include "window/message_dialog.h"
#include "js/js_struct.h"
#include "graphics/elements/ui_js.h"
#include "graphics/elements/ui_params.h"

#include <algorithm>

struct terrain_info_window_init {
    vec2i pos;
    int grid_offset;
    int terrain_type;
};
ANK_REGISTER_STRUCT_WRITER(terrain_info_window_init, pos, grid_offset, terrain_type);

static terrain_info_type terrain_info_rock_kind(const object_info& c, tile2i tile) {
    if (c.grid_offset == city_map().entry_flag.grid_offset()) {
        return terrain_info_entry_flag;
    }
    if (c.grid_offset == city_map().exit_flag.grid_offset()) {
        return terrain_info_exit_flag;
    }
    return map_terrain_is(tile, TERRAIN_ORE) ? terrain_info_ore_rock : terrain_info_rock;
}

static terrain_info_type terrain_info_wall_kind(tile2i tile) {
    switch (map_wall_material_at(tile)) {
    case WALL_MATERIAL_BRICK:
        return terrain_info_brick_wall;
    case WALL_MATERIAL_STRONG:
        return terrain_info_strong_wall;
    default:
        return terrain_info_mud_wall;
    }
}

static terrain_info_type terrain_info_kind(const object_info& c) {
    const tile2i tile(c.grid_offset);
    const bool has_building = c.bid != 0;

    if (!has_building && map_is_bridge(tile)) {
        return terrain_info_bridge;
    }
    if (map_property_is_plaza_or_earthquake(tile)) {
        if (map_terrain_is(tile, TERRAIN_ROCK)) {
            return terrain_info_earthquake;
        }
        return map_terrain_is(tile, TERRAIN_ROAD) ? terrain_info_plaza : terrain_info_none;
    }
    if (map_terrain_is(tile, TERRAIN_TREE)) {
        return terrain_info_tree;
    }
    if (map_terrain_is(tile, TERRAIN_DIKE)) {
        return terrain_info_dike;
    }
    if (!has_building && map_terrain_is(tile, TERRAIN_FLOODPLAIN)) {
        if (map_terrain_is(tile, TERRAIN_WATER)) {
            return terrain_info_floodplain_submerged;
        }
        return map_terrain_is(tile, TERRAIN_ROAD) ? terrain_info_road : terrain_info_floodplain;
    }
    if (map_terrain_is(tile, TERRAIN_MARSHLAND)) {
        return terrain_info_marshland;
    }
    if (map_terrain_is(tile, TERRAIN_DUNE)) {
        return terrain_info_dunes;
    }
    if (map_terrain_is(tile, TERRAIN_ROCK)) {
        return terrain_info_rock_kind(c, tile);
    }
    if (map_terrain_is(tile, TERRAIN_WATER) && !map_terrain_is(tile, TERRAIN_BUILDING)) {
        return terrain_info_water;
    }
    if (map_terrain_is(tile, TERRAIN_SHRUB)) {
        return terrain_info_shrub;
    }
    if (map_terrain_is(tile, TERRAIN_GARDEN)) {
        return terrain_info_garden;
    }
    if (map_terrain_is(tile, TERRAIN_ROAD) && !map_terrain_is(tile, TERRAIN_BUILDING)) {
        return terrain_info_road;
    }
    if (map_terrain_is(tile, TERRAIN_CANAL)) {
        return terrain_info_canal;
    }
    if (map_terrain_is(tile, TERRAIN_WALL)) {
        return terrain_info_wall_kind(tile);
    }
    if (!has_building && map_terrain_is(tile, TERRAIN_RUBBLE)) {
        return terrain_info_rubble;
    }
    return terrain_info_empty;
}

terrain_info_window::terrain_info_window() {
    info_windows().register_terrain(this);
}

void terrain_info_window::setup(const ui::window_params& p) {
    common_info_window::setup(p);
    related_terrain = p.related_terrain;
    help_id = p.help_id;
}

bool terrain_info_window::check(object_info &c) {
    if (c.terrain_type == terrain_info_none) {
        c.terrain_type = terrain_info_kind(c);
        if (c.terrain_type == terrain_info_none) {
            c.terrain_type = terrain_info_empty;
        }
    }
    return std::find(related_terrain.begin(), related_terrain.end(), c.terrain_type) != related_terrain.end();
}

void terrain_info_window::window_info_background(object_info &c) {
    ui_scope_property holder;
    ui.format_all(&holder);
}

void terrain_info_window::update(object_info &c) {
}

void terrain_info_window::init(object_info &c) {
    common_info_window::init(c);

    if (c.can_play_sound && !open_sounds.empty()) {
        c.can_play_sound = 0;
        const xstring &wav = open_sounds[rand() % open_sounds.size()];
        window_building_play_sound(&c, wav.c_str());
    }

    ui.begin_widget(pos);
    ui.event(terrain_info_window_init{pos, c.grid_offset, (int)c.terrain_type}, section(), __func__);
    ui.end_widget();

    xstring help = help_id;
    if (!help.empty()) {
        c.help_link = help;
    } else {
        c.help_link = {};
        help = "message_table_of_contents";
    }
    c.help_id = 0;
    window_message_setup_help_id(help);
}

#include "cursor.h"

#include "building/construction/build_planner.h"
#include "city/city_figures.h"
#include "core/archive.h"
#include "core/log.h"
#include "core/svector.h"
#include "core/vec2i.h"
#include "das/das_vm.h"
#include "figure/formation.h"
#include "figuretype/figure_transport_ship.h"
#include "grid/terrain.h"
#include "input/cursor_look.h"
#include "input/input.h"
#include "widget/widget_city.h"
#include "window/window_city_mode.h"

#include <algorithm>
#include <array>
#include <string>

struct cursor_image_config {
    vec2i hotspot;
    svector<xstring, 64> rows;
};
ANK_CONFIG_STRUCT(cursor_image_config, hotspot, rows)

struct cursor_shape_config {
    cursor_image_config scale_1;
    cursor_image_config scale_1_5;
    cursor_image_config scale_2;
};
ANK_CONFIG_STRUCT(cursor_shape_config, scale_1, scale_1_5, scale_2)

struct cursor_color_config {
    xstring symbol;
    xstring hint;
    color value = ALPHA_TRANSPARENT;
};
ANK_CONFIG_STRUCT(cursor_color_config, symbol, hint, value)

struct cursors_config_t {
    svector<cursor_color_config, 16> colors;
    cursor_shape_config arrow;
    cursor_shape_config shovel;
    cursor_shape_config sword;
};
ANK_CONFIG_STRUCT(cursors_config_t, colors, arrow, shovel, sword)

struct cursors_t {
    struct built_image {
        std::string pixels;
        cursor image{};
    };

    cursors_config_t config;
    std::array<std::array<built_image, CURSOR_SCALE_MAX>, CURSOR_MAX> built;
    int generation = 0;

    void load();
    void build(cursor_shape shape, cursor_scale scale, const cursor_image_config& image);
};

static cursors_t g_cursors;
static das_config_table_of<cursors_config_t> cursors_table("cursors");

void ANK_REGISTER_CONFIG_ITERATOR(config_load_cursors) {
    g_cursors.load();
}

void cursors_t::build(cursor_shape shape, cursor_scale scale, const cursor_image_config& image) {
    built_image& out = built[shape][scale];
    out.pixels.clear();
    const size_t width = image.rows.empty() ? 0 : image.rows.front().size();
    for (const xstring& row : image.rows) {
        if (row.size() != width) {
            logs::error("cursors: shape %d scale %d has rows of different width", shape, scale);
        }
        const size_t row_start = out.pixels.size();
        out.pixels.append(row.c_str(), std::min(row.size(), width));
        out.pixels.resize(row_start + width, ' ');
    }
    out.image = {image.hotspot.x, image.hotspot.y, (int)width, (int)image.rows.size(), out.pixels.c_str()};
}

void cursors_t::load() {
    cursors_table.load(cursors_table.name, config);
    const std::array<const cursor_shape_config*, CURSOR_MAX> shapes = {&config.arrow, &config.shovel, &config.sword};
    for (int shape = 0; shape < CURSOR_MAX; ++shape) {
        build((cursor_shape)shape, CURSOR_SCALE_1, shapes[shape]->scale_1);
        build((cursor_shape)shape, CURSOR_SCALE_1_5, shapes[shape]->scale_1_5);
        build((cursor_shape)shape, CURSOR_SCALE_2, shapes[shape]->scale_2);
    }
    ++generation;
}

const cursor* input_cursor_data(cursor_shape cursor_id, cursor_scale scale) {
    if (g_cursors.generation == 0) {
        return nullptr;
    }
    if (cursor_id < 0 || cursor_id >= CURSOR_MAX || scale < 0 || scale >= CURSOR_SCALE_MAX) {
        return nullptr;
    }
    return &g_cursors.built[cursor_id][scale].image;
}

color input_cursor_color(char symbol) {
    for (const auto& entry : g_cursors.config.colors) {
        if (entry.symbol.size() == 1 && entry.symbol.c_str()[0] == symbol) {
            return entry.value;
        }
    }
    return ALPHA_TRANSPARENT;
}

int input_cursor_generation() {
    return g_cursors.generation;
}

namespace {

// OG transport_cursor_can_embark / can_land — valid target under mouse.
// Dedicated ship cursor bitmaps are not in the engine yet; sword = allowed,
// arrow = blocked (same gating, remake stand-ins).
bool transport_cursor_can_embark(int ship_id, tile2i tile) {
    figure *f = figure_get(ship_id);
    auto *ship = f ? smart_cast<figure_transport_ship>(f) : nullptr;
    if (!ship || !ship->base.is_alive() || ship->has_troops() || !tile.valid()) {
        return false;
    }
    int fid = formations().batalion_at(tile);
    if (fid <= 0) {
        fid = formations().batalion_at_building(tile.grid_offset());
    }
    if (fid <= 0) {
        return false;
    }
    formation* m = formations().get(fid);
    return m && m->in_use && m->own_batalion && !m->in_distant_battle && m->num_figures > 0;
}

bool transport_cursor_can_land(int ship_id, tile2i tile) {
    figure *f = figure_get(ship_id);
    auto *ship = f ? smart_cast<figure_transport_ship>(f) : nullptr;
    if (!ship || !ship->base.is_alive() || !ship->has_troops() || !tile.valid()) {
        return false;
    }
    return !map_terrain_is(tile, TERRAIN_WATER | TERRAIN_DEEPWATER);
}

cursor_shape shape_for(const xstring& window) {
    const city_mode_t city_mode = city_mode_active();
    if (city_mode.mode == CITY_MODE_LEGION || city_mode.mode == CITY_MODE_WARSHIP) {
        return CURSOR_SWORD;
    } else if (city_mode.mode == CITY_MODE_TRANSPORT) {
        const int ship_id = city_mode.target_id;
        const tile2i tile = screen_city().current_tile;
        const e_transport_pick_mode mode = city_mode.pick;
        bool allowed = false;
        if (mode == TRANSPORT_PICK_FORMATION) {
            allowed = transport_cursor_can_embark(ship_id, tile);
        } else if (mode == TRANSPORT_PICK_LANDING) {
            allowed = transport_cursor_can_land(ship_id, tile);
        }
        return allowed ? CURSOR_SWORD : CURSOR_ARROW;
    } else if (window == "window_city" && city_planner().build_type == BUILDING_CLEAR_LAND) {
        return CURSOR_SHOVEL;
    }
    return CURSOR_ARROW;
}

} // namespace

void input_cursor_update(xstring window) {
    const cursor_shape shape = shape_for(window);
#if defined(__SWITCH__) || defined(__vita__)
    mouse_set_cursor(shape);
#else
    if (!input::is_touch()) {
        cursor_looks().show(shape == CURSOR_SHOVEL  ? CURSOR_LOOK_CLEAR
                            : shape == CURSOR_SWORD ? CURSOR_LOOK_ATTACK
                                                    : CURSOR_LOOK_ARROW);
    }
#endif
}

#pragma once

#include "core/vec2i.h"
#include "core/animation.h"
#include "core/color.h"
#include "window/autoconfig_window.h"

constexpr int MINIMAP_X_OFFSET = 8;
constexpr int MINIMAP_Y_OFFSET = 59;

struct minimap_config_t {
    vec2i draw_size;
    animation_t terrain_canal;
    animation_t terrain_water;
    animation_t terrain_shrub;
    animation_t terrain_tree;
    animation_t terrain_rock;
    animation_t terrain_elevation;
    animation_t terrain_road;
    animation_t terrain_bridge;
    animation_t terrain_wall;
    animation_t terrain_meadow;
    animation_t terrain_flooplain;
    animation_t terrain_marshland;
    animation_t terrain_dune;
    animation_t terrain_teal;
    animation_t terrain_bright_teal;
    animation_t terrain_dark_red;
    animation_t terrain_purple;
    animation_t terrain_lilac;
    animation_t terrain_light_yellow;
    animation_t terrain_bright_blue;
    animation_t terrain_orange;
};
ANK_CONFIG_STRUCT(minimap_config_t, draw_size, terrain_canal, terrain_water, terrain_shrub, terrain_tree, terrain_rock,
  terrain_elevation, terrain_road, terrain_bridge, terrain_wall, terrain_meadow, terrain_flooplain, terrain_marshland,
  terrain_dune, terrain_teal, terrain_bright_teal, terrain_dark_red, terrain_purple, terrain_lilac,
  terrain_light_yellow, terrain_bright_blue, terrain_orange)

struct minimap_window : public autoconfig_window_t<minimap_window> {
    minimap_config_t config;
    tile2i absolute_tile;
    vec2i draw_size;
    vec2i screen_offset;
    vec2i size;
    int cache_width;
    color enemy_color;
    int refresh_requested;
    bool draw_force = false;
    bool immediate = false;
    bool drag_from_minimap = false;
    vec2i drag_cell = {-1, -1};
    int cached_texture = 0;

    int handle_mouse();
    virtual void draw_foreground(UiFlags flags) override;
    void draw_background(int flags) override {}

    void load_config();
    virtual void init() override;
    virtual void on_mission_start() override;
    void subscribe_events();

    bool is_in_minimap(vec2i m);
    bool draw_figure(vec2i screen, tile2i point);
    void set_bounds(vec2i draw_size);
    void draw_uncached(vec2i offset);
    void draw_minimap_tile(vec2i screen, tile2i point);
    void draw_viewport_rectangle();
    void put_image(int image_id, vec2i pos, color mask = COLOR_MASK_NONE);
    void clear();
    virtual void draw(UiFlags flags) override;
};

extern minimap_window g_minimap_window;

void widget_minimap_init();
void widget_minimap_invalidate();
void widget_minimap_draw(vec2i offset, int force);
void widget_minimap_draw_border(int sidebar_x_offset);
bool widget_minimap_handle_mouse();

void widget_minimap_invalidate_preview();
void widget_minimap_invalidate_preview(vec2i generate_size);
void widget_minimap_queue_preview(vec2i box_pos, vec2i box_size, vec2i generate_size = {});

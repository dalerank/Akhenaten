#include "widget_minimap.h"

#include "building/building.h"
#include "core/profiler.h"
#include "graphics/elements/ui.h"
#include "graphics/graphics.h"
#include "graphics/render_device.h"
#include "graphics/screen.h"
#include "graphics/view/lookup.h"
#include "graphics/view/view.h"
#include "grid/bridge.h"
#include "grid/figure.h"
#include "grid/property.h"
#include "grid/random.h"
#include "grid/terrain.h"
#include "input/scroll.h"
#include "city/city_buildings.h"
#include "city/city_fog_of_war.h"
#include "game/game_events.h"
#include "scenario/scenario.h"
#include "graphics/painter.h"

#include <algorithm>

static const color ENEMY_COLOR_BY_CLIMATE[] = {COLOR_MINIMAP_ENEMY_CENTRAL, COLOR_MINIMAP_ENEMY_NORTHERN, COLOR_MINIMAP_ENEMY_DESERT};
minimap_window g_minimap_window;

static void minimap_subscribe_events() {
    g_minimap_window.subscribe_events();
}
static events::session_subscriber g_minimap_session(&minimap_subscribe_events);

template<typename F>
void city_view_foreach_minimap_tile(int x_offset, int y_offset, int absolute_x, int absolute_y, int width_tiles, int height_tiles, F callback) {
    int odd = 0;
    int y_abs = absolute_y - 4;
    int screen_y = y_offset - 4;
    for (int y_rel = -4; y_rel < height_tiles + 4; y_rel++, y_abs++, screen_y++) {
        int screen_x;
        if (odd) {
            screen_x = x_offset - 9;
            odd = 0;
        } else {
            screen_x = x_offset - 8;
            odd = 1;
        }
        int x_abs = absolute_x - 4;
        for (int x_rel = -4; x_rel < width_tiles; x_rel++, x_abs++, screen_x += 2) {
            if (x_abs >= 0 && x_abs < (2 * GRID_LENGTH) + 1 && y_abs >= 0 && y_abs < (2 * GRID_LENGTH) + 1) {
                tile2i tile = camera().screen_to_tile({x_abs, y_abs});
                callback({ screen_x, screen_y }, tile);
            }
        }
    }
}

void minimap_window::archive_load(archive arch) {
    draw_size = arch.r_vec2i("draw_size");
    set_bounds(draw_size);

    arch.r_anim("terrain_canal", terrain_canal);
    arch.r_anim("terrain_water", terrain_water);
    arch.r_anim("terrain_shrub", terrain_shrub);
    arch.r_anim("terrain_tree", terrain_tree);
    arch.r_anim("terrain_rock", terrain_rock);
    arch.r_anim("terrain_elevation", terrain_elevation);
    arch.r_anim("terrain_road", terrain_road);
    arch.r_anim("terrain_bridge", terrain_bridge);
    arch.r_anim("terrain_wall", terrain_wall);
    arch.r_anim("terrain_meadow", terrain_meadow);
    arch.r_anim("terrain_flooplain", terrain_flooplain);
    arch.r_anim("terrain_marshland", terrain_marshland);
    arch.r_anim("terrain_dune", terrain_dune);
    arch.r_anim("terrain_teal", terrain_teal);
    arch.r_anim("terrain_bright_teal", terrain_bright_teal);
    arch.r_anim("terrain_dark_red", terrain_dark_red);
    arch.r_anim("terrain_purple", terrain_purple);
    arch.r_anim("terrain_lilac", terrain_lilac);
    arch.r_anim("terrain_light_yellow", terrain_light_yellow);
    arch.r_anim("terrain_bright_blue", terrain_bright_blue);
    arch.r_anim("terrain_orange", terrain_orange);
}

void minimap_window::init() {
    set_bounds(draw_size);
}

void minimap_window::on_mission_start() {
    set_bounds(draw_size);
}

void minimap_window::subscribe_events() {
    events::subscribe([] (event_rotate_map ev) {
        widget_minimap_invalidate();
    });

    events::subscribe([] (event_rotate_map_reset ev) {
        widget_minimap_invalidate();
    });

    events::subscribe([](event_advance_day ev) { widget_minimap_invalidate(); });
    events::subscribe([](event_fog_explored ev) { widget_minimap_invalidate(); });
}

vec2i minimap_window::get_mouse_relative_pos(const mouse *m, float &xx, float &yy) {
    rel_mouse = { m->x - screen_offset.x, m->y - screen_offset.y };
    xx = rel_mouse.x / (float)size.x;
    yy = rel_mouse.y / (float)size.y;

    return rel_mouse;
}

int minimap_window::handle_mouse(const mouse *m) {
    set_bounds(draw_size);

    if (!is_in_minimap(m) || m->left.went_up || m->right.went_up) {
        mouse_last_coords = { -1, -1 };
        return false;
    }

    bool mouse_is_moving = false;
    if (m->x != mouse_last_coords.x || m->y != mouse_last_coords.y) {
        mouse_is_moving = true;
    }

    if ((m->left.went_down || m->right.went_down) || ((m->left.is_down || m->right.is_down) && mouse_is_moving)) {
        float xx, yy;
        vec2i relative = get_mouse_relative_pos(m, xx, yy);
        if (relative.x > 0 && relative.y > 0) {
            auto mm_view = camera().get_scrollable_pixel_limits();
            vec2i view_pos = camera().offset;
            vec2i view_size = camera().size_pixels;

            mm_view.max += view_size;
            vec2i city_canvas_pixels = mm_view.max - mm_view.min;
            vec2i map_pos(city_canvas_pixels.x * xx, city_canvas_pixels.y * yy);

            camera().go_to_pixel(mm_view.min + map_pos - view_size / 2, true);
            widget_minimap_invalidate();
            mouse_last_coords = { m->x, m->y };
            return true;
        }
    }
    return false;
}

bool minimap_window::is_in_minimap(const mouse *m) {
    if (m->x >= screen_offset.x
        && m->x < screen_offset.x + size.x
        && m->y >= screen_offset.y
        && m->y < screen_offset.y + size.y) {
        return true;
    }
    return false;
}

void minimap_window::draw_foreground(UiFlags flags) {
    OZZY_PROFILER_FUNCTION();

    set_bounds(draw_size);

    ui::push(ui::cmd_t::clip_set, ui::opt::Pos{screen_offset}, ui::opt::Size{size});

    draw_uncached(screen_offset);

    draw_viewport_rectangle();
    ui::push_cmd(ui::cmd_t(ui::cmd_t::clip_reset));
}

void widget_minimap_init() {
    g_minimap_window.init();
}

void widget_minimap_invalidate() {
    g_minimap_window.refresh_requested = 1;
}

void minimap_window::set_bounds(vec2i ds) {
    draw_size = ds;
    // Pharaoh sidebar inner frame is 1px narrower than 2*tile columns (see inset border at +153).
    size = {2 * ds.x - 1, ds.y};
    absolute_tile = tile2i((GRID_LENGTH - ds.x) / 2 + 1, ((2 * GRID_LENGTH) + 1 - ds.y) / 2);

    //    int camera_x, camera_y;
    tile2i camera_tile = camera().camera_mappoint;
    vec2i view_size_tiles = camera().size_tiles;

    if ((scenario_map_data()->width - ds.x) / 2 > 0) {
        if (camera_tile.x() < absolute_tile.x()) {
            absolute_tile.set_x(camera_tile.x());
        } else if (camera_tile.x() > ds.x + absolute_tile.x() - view_size_tiles.x) {
            absolute_tile.set_x(view_size_tiles.x + camera_tile.x() - ds.x);
        }
    }

    if ((2 * scenario_map_data()->height - ds.y) / 2 > 0) {
        if (camera_tile.y() < absolute_tile.y()) {
            absolute_tile.set_y(camera_tile.y());
        } else if (camera_tile.y() > ds.y + absolute_tile.y() - view_size_tiles.y) {
            absolute_tile.set_y(view_size_tiles.y + camera_tile.y() - ds.y);
        }
    }
    // ensure even height
    absolute_tile.set_y( absolute_tile.y() & ~1 );
}

bool minimap_window::draw_figure(vec2i screen, tile2i point) {
    int grid_offset = point.grid_offset();
    int colorype = map_figure_foreach_until(grid_offset, TEST_SEARCH_HAS_COLOR);
    if (colorype == FIGURE_COLOR_NONE) {
        return false;
    }

    color color = COLOR_MINIMAP_WOLF;
    switch (color) {
    case FIGURE_COLOR_SOLDIER:
        color = COLOR_MINIMAP_SOLDIER;
        break;

    case FIGURE_COLOR_ENEMY:
        color = enemy_color;
        break;

    case FIGURE_COLOR_ANIMAL:
        color = COLOR_MINIMAP_ANIMAL;
        break;
    }

    if (immediate) {
        g_render.draw_pixel(screen, color);
    } else {
        ui::push(ui::cmd_t::pixel, ui::opt::Pos{screen}, ui::opt::TextColor{color});
    }
    return true;
}

void minimap_window::put_image(int image_id, vec2i pos, color mask) {
    if (immediate) {
        make_painter().img_generic(image_id, pos, mask);
    } else if (mask == COLOR_MASK_NONE) {
        ui::image_abs(image_id, pos);
    } else {
        ui::image_abs(image_id, pos, mask);
    }
}

void minimap_window::draw_minimap_tile(vec2i screen, tile2i point) {
    int grid_offset = point.grid_offset();
    if (grid_offset < 0) {
        const int water_base = terrain_water.first_img();
        if (water_base > 0) {
            put_image(water_base + ((screen.x / 2 + screen.y) & 3), screen);
        } else {
            put_image(image_id_from_group(GROUP_MINIMAP_BLACK), screen);
        }
        return;
    }

    const e_fog_shade shade = city_fog_of_war().shade(point);
    if (shade == fog_unexplored) {
        put_image(image_id_from_group(GROUP_MINIMAP_BLACK), screen);
        return;
    }

    if (shade == fog_visible && draw_figure(screen, point)) {
        return;
    }

    int terrain = map_terrain_get(grid_offset);
    // exception for fort ground: display as empty land
    if (terrain & TERRAIN_BUILDING) {
        if (city_buildings().at(grid_offset)->type == BUILDING_FORT_GROUND) {
            terrain = 0;
        }
    }

    if (terrain & TERRAIN_BUILDING) {
        if (map_property_is_draw_tile(grid_offset)) {
            int image_id;
            building* b = city_buildings().at(grid_offset);
            //if (terrain & TERRAIN_ROAD) {
            //    if (building_is_entertainment(b->type)) {
            //        image_id = image_group(IMG_MINIMAP_BRIGHT_TEAL); // bright teal
            //    } else if (b->type == BUILDING_FESTIVAL_SQUARE) {
            //        image_id = image_group(IMG_MINIMAP_BRIGHT_TEAL); // bright teal
            //} else 
            if (b->is_extractor()) {
                image_id = terrain_dark_red.first_img(); // dark red
            } else if (b->is_harverster()) {
                image_id = terrain_dark_red.first_img(); // dark red
            } else if(b->is_workshop()) {
                image_id = terrain_dark_red.first_img(); // dark red
            } else if (b->is_entertainment()) {
                image_id = terrain_bright_teal.first_img(); // bright teal
            } else if (b->is_religion()) {
                image_id = terrain_purple.first_img(); // purple
            } else if (b->is_education()) {
                image_id = terrain_light_yellow.first_img(); // light yellow
            } else if (b->is_infrastructure()) {
                image_id = terrain_bright_blue.first_img(); // bright blue
            } else if (b->is_administration()) {
                image_id = terrain_lilac.first_img(); // lilac
            } else if (b->is_military()) {
                image_id = terrain_orange.first_img(); // orange
            } else if (b->is_beautification()) {
                image_id = terrain_teal.first_img(); // spent teal
            } else if (b->is_monument()) {
                image_id = image_id_from_group(PACK_GENERAL, 149);// , 210); // dark grey
            } else {
                image_id = b->minimap_anim.first_img();
            }

            if (!image_id) {
                image_id = terrain_teal.first_img();
            }

            auto multi_tile_size = map_property_multi_tile_size(grid_offset);
            switch (multi_tile_size) {
            case 1:
            case 2:
            case 3:
            case 4:
            case 5:
                put_image(image_id + (multi_tile_size - 1), screen + vec2i{0, -(multi_tile_size - 1)});
                break;
            case 6: // TODO: make a generalized formula?
                put_image(image_id + 2, screen + vec2i{0, -2});
                put_image(image_id + 2, screen + vec2i{+3, -5});
                put_image(image_id + 2, screen + vec2i{+6, -2});
                put_image(image_id + 2, screen + vec2i{+3, +1});
                break;
            }
        }
    } else {
        int rand = map_random_get(grid_offset);
        int image_id;
        if (map_is_bridge(grid_offset)) {
            image_id = terrain_bridge.first_img();
        } else if (terrain & TERRAIN_WATER) {
            image_id = terrain_water.first_img() + (rand & 3);
        } else if (terrain & TERRAIN_SHRUB)
            image_id = terrain_shrub.first_img() + (rand & 3);
        else if (terrain & TERRAIN_TREE)
            image_id = terrain_tree.first_img() + (rand & 3);
        else if (terrain & TERRAIN_ROCK)
            image_id = terrain_rock.first_img() + (rand & 3);
        else if (terrain & TERRAIN_ELEVATION)
            image_id = terrain_elevation.first_img() + (rand & 3);
        else if (terrain & TERRAIN_ROAD)
            image_id = terrain_road.first_img();
        else if (terrain & TERRAIN_CANAL)
            image_id = terrain_canal.first_img();
        else if (terrain & TERRAIN_WALL)
            image_id = terrain_wall.first_img();
        else if (terrain & TERRAIN_MEADOW)
            image_id = terrain_meadow.first_img() + (rand & 3);
        else if (terrain & TERRAIN_FLOODPLAIN && !(terrain & TERRAIN_WATER))
            image_id = terrain_flooplain.first_img() + (rand & 3);
        else if (terrain & TERRAIN_MARSHLAND)
            image_id = terrain_marshland.first_img() - 4 * (rand & 1);
        else if (terrain & TERRAIN_DUNE)
            image_id = terrain_dune.first_img() + (rand & 7);
        else if (terrain & TERRAIN_GARDEN)
            image_id = terrain_teal.first_img(); // spent teal
        else
            image_id = image_id_from_group(GROUP_MINIMAP_EMPTY_LAND) + (rand & 7);

        put_image(image_id, screen, shade == fog_fogged ? city_fog_of_war().config.fogged_mask : COLOR_MASK_NONE);
    }
}

void minimap_window::draw_viewport_rectangle() {
    tile2i camera_tile = camera().camera_mappoint;
    vec2i camera_pixels = camera().camera_pixel_offset_internal;
    vec2i view_size_tiles = camera().size_tiles;

    int x_offset = screen_offset.x + 2 * (camera_tile.x() - absolute_tile.x()) - 2 + camera_pixels.x / 30;
    x_offset = std::max(x_offset, screen_offset.x);

    if (x_offset + 2 * view_size_tiles.x + 4 > screen_offset.x + size.x) {
        x_offset -= 2;
    }

    int y_offset = screen_offset.y + camera_tile.y() - absolute_tile.y() + 1;
    ui::push(ui::cmd_t::draw_rect, ui::opt::Pos{vec2i{x_offset, y_offset}},
      ui::opt::Size{vec2i{view_size_tiles.x * 2 + 8, view_size_tiles.y + 3}},
      ui::opt::TextColor{COLOR_MINIMAP_VIEWPORT});
}

void minimap_window::clear() {
    g_render.clear_saved_texture(cached_texture, 0xff000000);
}

void minimap_window::draw(UiFlags flags) {
    OZZY_PROFILER_FUNCTION();
    city_view_foreach_minimap_tile(screen_offset.x, screen_offset.y, absolute_tile.x(), absolute_tile.y(), draw_size.x, draw_size.y, [this] (vec2i screen, tile2i point) {
        draw_minimap_tile(screen, point);
    });
}

void minimap_window::draw_uncached(vec2i pos) {
    screen_offset = pos;
    enemy_color = ENEMY_COLOR_BY_CLIMATE[scenario().climate];
    draw(UiFlags_None);
}

void widget_minimap_draw(vec2i offset, int force) {
    OZZY_PROFILER_FUNCTION();

    g_minimap_window.screen_offset = offset;
    g_minimap_window.draw_force = force;
    g_minimap_window.draw_foreground(0);
}

void widget_minimap_draw_border(int sidebar_x_offset) {
    const int left = sidebar_x_offset + MINIMAP_X_OFFSET - 1;
    const int top = MINIMAP_Y_OFFSET - 1;
    const int right = sidebar_x_offset + MINIMAP_X_OFFSET + g_minimap_window.size.x - 1;
    const int bottom = MINIMAP_Y_OFFSET + g_minimap_window.draw_size.y;

    ui::push(ui::cmd_t::line, ui::opt::Pos{vec2i{left + 1, top}}, ui::opt::Size{vec2i{right, top}},
      ui::opt::TextColor{COLOR_MINIMAP_DARK});
    ui::push(ui::cmd_t::line, ui::opt::Pos{vec2i{left, top + 1}}, ui::opt::Size{vec2i{left, bottom}},
      ui::opt::TextColor{COLOR_MINIMAP_DARK});
    ui::push(ui::cmd_t::line, ui::opt::Pos{vec2i{right, top + 1}}, ui::opt::Size{vec2i{right, bottom}},
      ui::opt::TextColor{COLOR_MINIMAP_LIGHT});
}

bool widget_minimap_handle_mouse(const mouse* m) {
    return g_minimap_window.handle_mouse(m);
}

namespace {

struct minimap_preview_cache {
    int texture_id = 0;
    vec2i native_size = {0, 0};
    vec2i generate_size = {0, 0}; // {0,0} = full map pixels; otherwise aspect-fit into this box
    bool dirty = true;
};

minimap_preview_cache g_minimap_preview;

vec2i fit_size_into(vec2i src, vec2i box) {
    if (src.x <= 0 || src.y <= 0 || box.x <= 0 || box.y <= 0) {
        return src;
    }
    const float sx = (float)box.x / (float)src.x;
    const float sy = (float)box.y / (float)src.y;
    const float scale = std::min(sx, sy);
    return {
        std::max(1, (int)(src.x * scale)),
        std::max(1, (int)(src.y * scale)),
    };
}

// Same 2x1 staggered pattern as city_view_foreach_minimap_tile.
void fill_with_minimap_water(vec2i pos, vec2i size) {
    painter ctx = make_painter();
    const int water_base = g_minimap_window.terrain_water.first_img();
    if (water_base <= 0) {
        ctx.fill_rect(pos, size, COLOR_BLACK);
        return;
    }

    int odd = 0;
    for (int y = -2; y < size.y + 2; y++) {
        int screen_x = odd ? pos.x - 1 : pos.x;
        odd ^= 1;
        const int screen_y = pos.y + y;
        for (; screen_x < pos.x + size.x + 2; screen_x += 2) {
            ctx.img_generic(water_base + ((screen_x / 2 + screen_y) & 3), {screen_x, screen_y});
        }
    }
}

void rebuild_minimap_preview() {
    const map_data_t *map = scenario_map_data();
    if (!map || map->width <= 0 || map->height <= 0) {
        g_minimap_preview.native_size = {0, 0};
        return;
    }

    if (camera().screentile_lookup.tables.empty()) {
        camera().init();
    }

    // Drop the previous preview texture. g_render.save_texture_from_screen only reuses a
    // texture of the same size, and the saved-texture pool holds 8 entries, so
    // leaking one per rebuild overflows it after a handful of map clicks.
    if (g_minimap_preview.texture_id > 0) {
        g_render.delete_saved_texture(g_minimap_preview.texture_id);
        g_minimap_preview.texture_id = 0;
    }

    // The playable area is a diamond in grid space (see map_grid_inside_map_area),
    // which the minimap projects onto a width x height pixel rectangle: each
    // minimap column is 2px wide and covers |x - y| <= width / 2, each row is
    // 1px tall and covers |x + y - center| <= height / 2. Sizing by the grid
    // rectangle instead (width columns, 2 * height rows) doubles the texture on
    // both axes and leaves the land as a small square in a sea of water.
    int ds_x = map->width / 2 + 1;
    int ds_y = map->height + 2;
    ds_y &= ~1;

    const int max_ds_x = std::max(8, screen_width() / 2);
    const int max_ds_y = std::max(8, screen_height() & ~1);
    ds_x = std::min(ds_x, max_ds_x);
    ds_y = std::min(ds_y, max_ds_y);
    ds_y &= ~1;

    const vec2i native = {2 * ds_x, ds_y};
    const vec2i capture_pos = {0, 0};

    const vec2i saved_draw_size = g_minimap_window.draw_size;
    const tile2i saved_absolute = g_minimap_window.absolute_tile;
    const vec2i saved_size = g_minimap_window.size;
    const vec2i saved_offset = g_minimap_window.screen_offset;
    const int saved_texture = g_minimap_window.cached_texture;
    const int saved_refresh = g_minimap_window.refresh_requested;

    g_minimap_window.draw_size = {ds_x, ds_y};
    g_minimap_window.size = native;
    g_minimap_window.absolute_tile = tile2i((GRID_LENGTH - ds_x) / 2 + 1, ((2 * GRID_LENGTH) + 1 - ds_y) / 2);
    g_minimap_window.absolute_tile.set_y(g_minimap_window.absolute_tile.y() & ~1);
    g_minimap_window.screen_offset = capture_pos;
    g_minimap_window.enemy_color = ENEMY_COLOR_BY_CLIMATE[scenario().climate];
    g_minimap_window.cached_texture = g_minimap_preview.texture_id;

    g_render.set_clip_rectangle(capture_pos, native.x, native.y);
    fill_with_minimap_water(capture_pos, native);
    g_minimap_window.immediate = true;
    g_minimap_window.draw(UiFlags_None);
    g_minimap_window.immediate = false;
    g_minimap_preview.texture_id = g_render.save_texture_from_screen(-1, capture_pos, native.x, native.y);

    vec2i final_size = native;
    const vec2i target = g_minimap_preview.generate_size;
    if (target.x > 0 && target.y > 0) {
        // Bake into exactly target size: water letterbox + aspect-fitted map.
        const vec2i fitted = fit_size_into(native, target);
        const vec2i centered = {
            capture_pos.x + (target.x - fitted.x) / 2,
            capture_pos.y + (target.y - fitted.y) / 2,
        };
        const int src_id = g_minimap_preview.texture_id;

        g_render.reset_clip_rectangle();
        g_render.set_clip_rectangle(capture_pos, target.x, target.y);
        fill_with_minimap_water(capture_pos, target);
        g_render.draw_saved_texture_to_screen(src_id, centered.x, centered.y, fitted.x, fitted.y);
        g_minimap_preview.texture_id = g_render.save_texture_from_screen(-1, capture_pos, target.x, target.y);
        g_render.delete_saved_texture(src_id);
        final_size = target;
    }

    // Wipe capture scratch so it cannot linger outside the centered dialog on large screens.
    const vec2i wipe = {
        std::max(native.x, final_size.x),
        std::max(native.y, final_size.y),
    };
    g_render.reset_clip_rectangle();
    g_render.set_clip_rectangle(capture_pos, wipe.x, wipe.y);
    make_painter().fill_rect(capture_pos, wipe, COLOR_BLACK);
    g_render.reset_clip_rectangle();

    g_minimap_window.draw_size = saved_draw_size;
    g_minimap_window.absolute_tile = saved_absolute;
    g_minimap_window.size = saved_size;
    g_minimap_window.screen_offset = saved_offset;
    g_minimap_window.cached_texture = saved_texture;
    g_minimap_window.refresh_requested = saved_refresh;

    g_minimap_preview.native_size = final_size;
    g_minimap_preview.dirty = false;
}

} // namespace

void widget_minimap_invalidate_preview() {
    g_minimap_preview.generate_size = {0, 0};
    g_minimap_preview.dirty = true;
}

void widget_minimap_invalidate_preview(vec2i generate_size) {
    g_minimap_preview.generate_size = generate_size;
    g_minimap_preview.dirty = true;
}

void widget_minimap_queue_preview(vec2i box_pos, vec2i box_size, vec2i generate_size) {
    if (box_size.x <= 0 || box_size.y <= 0) {
        return;
    }

    if (generate_size.x > 0 && generate_size.y > 0 && g_minimap_preview.generate_size != generate_size) {
        g_minimap_preview.generate_size = generate_size;
        g_minimap_preview.dirty = true;
    }

    if (g_minimap_preview.dirty || g_minimap_preview.texture_id <= 0) {
        rebuild_minimap_preview();
    }

    if (g_minimap_preview.texture_id <= 0 || g_minimap_preview.native_size.x <= 0) {
        return;
    }

    using namespace ui::opt;

    if (g_minimap_preview.native_size == box_size) {
        ui::push(ui::cmd_t::saved_texture, Pos{box_pos}, Size{box_size}, ImageId{g_minimap_preview.texture_id});
        return;
    }

    const vec2i disp = fit_size_into(g_minimap_preview.native_size, box_size);
    const vec2i centered = {
        box_pos.x + (box_size.x - disp.x) / 2,
        box_pos.y + (box_size.y - disp.y) / 2,
    };
    ui::push(ui::cmd_t::saved_texture, Pos{centered}, Size{disp}, ImageId{g_minimap_preview.texture_id});
}

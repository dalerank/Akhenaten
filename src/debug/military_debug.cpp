#include "app/app.h"
#include "dev/debug.h"

#include "city/city_warnings.h"
#include "core/string.h"
#include "figure/figure.h"
#include "figuretype/figure_enemy.h"
#include "figuretype/figure_enemy_transport.h"
#include "figuretype/figure_enemy_warship.h"
#include "game/game_events.h"
#include "graphics/image.h"
#include "graphics/image_groups.h"
#include "graphics/text.h"
#include "city/map_enemy_strength.h"
#include "city/map_soldier_strength.h"
#include "grid/water.h"
#include "input/mouse.h"
#include "scenario/scenario_invasion.h"
#include "widget/widget_city.h"

static void draw_invasion_point_tile(vec2i pixel, tile2i point, painter &ctx) {
    const int d = map_invasion_point(point);
    if (!d)
        return;

    ctx.img_generic(image_id_from_group(GROUP_TERRAIN_OVERLAY_COLORED) + 23, pixel, 0x80000000);
    text_draw((d == 1) ? "L" : "S", pixel.x + 15, pixel.y + 15, FONT_SMALL_PLAIN, COLOR_RED);
}

static void draw_soldier_strength_tile(vec2i pixel, tile2i point, painter &ctx) {
    const int d = map_soldier_strength_get(point.grid_offset());
    if (!d)
        return;

    char str[64];
    ctx.img_generic(image_id_from_group(GROUP_TERRAIN_OVERLAY_COLORED) + 23, pixel, 0x80000000);
    snprintf(str, 30, "%d", d);
    text_draw(str, pixel.x + 15, pixel.y + 15, FONT_SMALL_PLAIN, COLOR_RED);
}

static void draw_enemy_strength_tile(vec2i pixel, tile2i point, painter &ctx) {
    const int d = map_enemy_strength_get(point.grid_offset());
    if (!d)
        return;

    char str[64];
    ctx.img_generic(image_id_from_group(GROUP_TERRAIN_OVERLAY_COLORED) + 23, pixel, 0x80000000);
    snprintf(str, 30, "%d", d);
    text_draw(str, pixel.x + 15, pixel.y + 15, FONT_SMALL_PLAIN, COLOR_LIGHT_RED);
}

void ANK_REGISTER_APPLICATION_MODULE(register_military_debug) {
    game_debug().add_tile_render_handler("invasion_point", draw_invasion_point_tile);
    game_debug().add_tile_render_handler("soldier_strength", draw_soldier_strength_tile);
    game_debug().add_tile_render_handler("enemy_strength", draw_enemy_strength_tile);
}

// Dev helper (R7): spawn any land enemy figure type at tile or mouse.
declare_console_command_p(spawn_enemy_figure) {
    e_figure_type ftype = (e_figure_type)args.next_int(0);
    bstring32 sx;
    bstring32 sy;
    const bool have_x = args.next(sx);
    const bool have_y = have_x && args.next(sy);

    if (ftype <= FIGURE_NONE || ftype >= FIGURE_MAX) {
        events::emit(event_city_warning{"spawn_enemy_figure: bad type"});
        return;
    }

    tile2i spawn = tile2i::invalid;
    if (have_x && have_y) {
        int tilex = 0;
        int tiley = 0;
        parse_integer(sx, tilex);
        parse_integer(sy, tiley);
        if (tilex >= 0 && tiley >= 0) {
            spawn = tile2i(tilex, tiley);
        }
    }
    if (!spawn.valid()) {
        const mouse& m = mouse::get();
        spawn = screen_city().update_city_view_coords({m.x, m.y});
    }

    if (!spawn.valid()) {
        events::emit(event_city_warning{"spawn_enemy_figure: bad tile"});
        return;
    }

    figure* f = figure_create(ftype, spawn, DIR_0_TOP_RIGHT);
    if (!f || !f->is_valid() || !f->is_enemy()) {
        if (f && f->is_valid()) {
            f->poof();
        }
        events::emit(event_city_warning{"spawn_enemy_figure: create failed (need enemy type)"});
        return;
    }
    f->faction_id = 0;
    f->action_state = f->dcast_enemy()->enemy_initial_action();

    events::emit(event_city_warning{"Spawned enemy figure"});
}

declare_console_command_p(spawn_enemy_transport) {
    e_enemy_type enemy = (e_enemy_type)args.next_int(0);
    int tilex = args.next_int(0);
    int tiley = args.next_int(0);

    tile2i spawn = tile2i::invalid;
    if (tilex >= 0 && tiley >= 0) {
        spawn = tile2i(tilex, tiley);
    } else {
        const mouse& m = mouse::get();
        spawn = screen_city().update_city_view_coords({m.x, m.y});
    }

    if (!spawn.valid() || !map_water_find_free_tile(spawn)) {
        events::emit(event_city_warning{"No water tile for enemy transport"});
        return;
    }

    figure* f = figure_create(enemy_transport_type_for(enemy), spawn, DIR_0_TOP_RIGHT);
    if (!f || !f->is_valid()) {
        events::emit(event_city_warning{"Failed to spawn enemy transport"});
        return;
    }
    f->faction_id = 0;

    events::emit(event_city_warning{"Spawned enemy transport"});
}

declare_console_command_p(spawn_enemy_warship) {
    e_enemy_type enemy = (e_enemy_type)args.next_int(0);
    int tilex = args.next_int(0);
    int tiley = args.next_int(0);

    tile2i spawn = tile2i::invalid;
    if (tilex >= 0 && tiley >= 0) {
        spawn = tile2i(tilex, tiley);
    } else {
        const mouse& m = mouse::get();
        spawn = screen_city().update_city_view_coords({m.x, m.y});
    }

    if (!spawn.valid() || !map_water_find_free_tile(spawn)) {
        events::emit(event_city_warning{"No water tile for enemy warship"});
        return;
    }

    figure* f = figure_create(enemy_warship_type_for(enemy), spawn, DIR_0_TOP_RIGHT);
    if (!f || !f->is_valid()) {
        events::emit(event_city_warning{"Failed to spawn enemy warship"});
        return;
    }
    f->faction_id = 0;

    events::emit(event_city_warning{"Spawned enemy warship"});
}

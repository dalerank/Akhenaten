#include "core/app_module.h"
#include "dev/debug.h"

#include "building/building.h"
#include "building/construction/build_planner.h"
#include "figure/figure.h"
#include "figure/formation.h"
#include "figure/route.h"
#include "figuretype/figure_enemy_archer.h"
#include "figuretype/figure_enemy_fast_sword.h"
#include "figuretype/figure_homeless.h"
#include "figuretype/figure_immigrant.h"
#include "city/city_figures.h"
#include "graphics/image.h"
#include "graphics/image_groups.h"
#include "graphics/painter.h"
#include "graphics/render_queue.h"
#include "graphics/view/lookup.h"
#include "graphics/view/view.h"
#include "graphics/view/zoom.h"
#include "grid/image.h"
#include "grid/orientation.h"

struct figure_debug_draw_t {
    void draw(figure& f, painter& ctx);
    void draw_type(figure& f, painter& ctx);
    void draw_enemy_archer(figure_enemy_archer& archer, painter& ctx);
    void draw_enemy_fast_sword(figure_enemy_fast_sword& sword, painter& ctx);
    void draw_homeless(figure_homeless& homeless, painter& ctx);
    void draw_immigrant(figure_immigrant& immigrant, painter& ctx);
};

void figure_debug_draw_t::draw_type(figure& f, painter& ctx) {
    if (auto* archer = f.dcast<figure_enemy_archer>()) {
        draw_enemy_archer(*archer, ctx);
    } else if (auto* sword = f.dcast<figure_enemy_fast_sword>()) {
        draw_enemy_fast_sword(*sword, ctx);
    } else if (auto* homeless = f.dcast<figure_homeless>()) {
        draw_homeless(*homeless, ctx);
    } else if (auto* immigrant = f.dcast<figure_immigrant>()) {
        draw_immigrant(*immigrant, ctx);
    }
}

void figure_debug_draw_t::draw(figure& f, painter& ctx) {
    if (f.draw_mode == 0) {
        f.debug_lines_clear();
        return;
    }

    building* b = f.home();
    building* bdest = f.destination();

    // Clear previous debug lines
    auto& dlines = f.debug_lines();
    dlines.clear();

    char str[10];
    vec2i pixel = ctx.view->lookup_tile_to_pixel(f.tile);
    pixel = f.adjust_pixel_offset(pixel);
    float zoom_scale = camera_zoom().get_scale();
    pixel.x = (int)(pixel.x * zoom_scale);
    pixel.y = (int)(pixel.y * zoom_scale);
    int text_offset_x = (int)(-10 * zoom_scale);
    int text_offset_y = (int)(-80 * zoom_scale);
    int text_line_height = (int)(10 * zoom_scale);
    int text_block_spacing = (int)(80 * zoom_scale);
    pixel.x += text_offset_x;
    pixel.y += text_offset_y;
    int indent = 0;
    color col = COLOR_WHITE;

    if (!!(f.draw_mode & e_figure_draw_overlay)) {
        dlines.emplace_back().printf("ID: %d", f.id);
        dlines.emplace_back().printf("Type: %d", f.type);
        dlines.emplace_back().printf("Action: %d", f.action_state);
        dlines.emplace_back().printf("Wait: %d", f.wait_ticks);
        dlines.emplace_back().printf("Roam: %d", f.roam_length);

        if (true) {
            vec2i tp = ctx.view->lookup_tile_to_pixel(f.tile);
            if (f.tile.grid_offset() != -1)
                debug_draw_tile_box(tp.x, tp.y, COLOR_LIGHT_BLUE, COLOR_GREEN);
        }
        pixel.y += text_block_spacing;
        dlines.emplace_back().printf("Tile: (%d, %d)", f.tile.x(), f.tile.y());
        dlines.emplace_back().printf("Grid: %d", f.tile.grid_offset());
        dlines.emplace_back().printf("Progress: %d", f.progress_on_tile);
        dlines.emplace_back().printf("Path Tile: %d", f.routing_path_current_tile);
    }

    if (!!(f.draw_mode & e_figure_draw_routing)) {
        // draw path
        if (f.routing_path_id) {
            vec2i coords = ctx.view->lookup_tile_to_pixel(f.destination()->tile);
            ghost_draw::draw_building_ghost(ctx, image_id_from_group(PACK_CUSTOM, 1) + 3, coords);
            coords = ctx.view->lookup_tile_to_pixel(f.destination_tile);
            ghost_draw::draw_building_ghost(ctx, image_id_from_group(PACK_CUSTOM, 1) + 3, coords);
            int tx = f.tile.x();
            int ty = f.tile.y();
            coords = ctx.view->lookup_tile_to_pixel(f.tile);
            ctx.img_generic(image_id_from_group(PACK_CUSTOM, 1) + 3, coords * zoom_scale);
            int starting_tile_index = f.routing_path_current_tile;
            if (f.progress_on_tile >= 0 && f.progress_on_tile < 8) { // adjust half-tile offset
                starting_tile_index--;
            }

            for (int i = starting_tile_index; i < f.routing_path_length; i++) {
                int img_index = 10;
                auto pdir = figure_route_get_direction(f.routing_path_id, i);
                switch (pdir) {
                case 0:
                    ty--;
                    img_index = 0;
                    break;
                case 1:
                    tx++;
                    ty--;
                    break;
                case 2:
                    tx++;
                    img_index = 1;
                    break;
                case 3:
                    tx++;
                    ty++;
                    break;
                case 4:
                    ty++;
                    img_index = 0;
                    break;
                case 5:
                    tx--;
                    ty++;
                    break;
                case 6:
                    tx--;
                    img_index = 1;
                    break;
                case 7:
                    tx--;
                    ty--;
                    break;
                }
                coords = ctx.view->lookup_tile_to_pixel(tile2i(tx, ty));
                ctx.img_generic(image_id_from_group(PACK_CUSTOM, 1) + img_index, coords * zoom_scale);
            }
        }

        // the rest of values, on top of all else
        if (f.routing_path_id) {
            dlines.emplace_back().printf("Path ID: %d", f.routing_path_id);
            dlines.emplace_back().printf("Path Tile: %d", f.routing_path_current_tile);
            dlines.emplace_back().printf("Path Length: %d", f.routing_path_length);
        } else {
            dlines.emplace_back().printf("Roam Length: %d", f.roam_length);
            dlines.emplace_back().printf("Roam Free: %d", f.roam_wander_freely);
            dlines.emplace_back().printf("Max Roam: %d", f.max_roam_length);
        }

        dlines.emplace_back().printf("Terrain Usage: %d", f.terrain_usage);

        switch (f.direction) {
        case DIR_FIGURE_CAN_NOT_REACH:
            dlines.emplace_back().printf("Direction: %d (CANNOT_REACH)", f.direction);
            break;
        case DIR_FIGURE_REROUTE:
            dlines.emplace_back().printf("Direction: %d (REROUTE)", f.direction);
            break;
        case DIR_FIGURE_NONE:
            dlines.emplace_back().printf("Direction: %d (NONE)", f.direction);
            break;
        default:
            dlines.emplace_back().printf("Direction: %d", f.direction);
            break;
        }

        dlines.emplace_back().printf("Roam Turn: %d", f.roam_turn_direction);
        dlines.emplace_back().printf("Progress on tile %d", f.progress_on_tile);
    }

    if (!!(f.draw_mode & e_figure_draw_carry)) { // RESOURCE CARRY
        if (f.resource_id) {
            dlines.emplace_back().printf("Resource: %d", f.resource_id);
            dlines.emplace_back().printf("Amount: %d", f.resource_amount_full);
            dlines.emplace_back().printf("Collecting: %d", f.collecting_item_id);
        }
    }

    if (!!(f.draw_mode & e_figure_draw_building)) {
        dlines.emplace_back().printf("Home: %d (slot: %d)", f.homeID(),
          f.homeID() > 0 ? f.home()->get_figure_slot(&f) : -1);
        dlines.emplace_back().printf("Dest: %d (slot: %d)", f.destinationID(),
          f.destinationID() > 0 ? f.destination()->get_figure_slot(&f) : -1);
    }

    if (!!(f.draw_mode & e_figure_draw_festival)) {
        pixel.y += (int)(30 * zoom_scale);
        // debug_text(ctx, str, pixel.x, pixel.y, indent, "", unk_ph1_269, COLOR_WHITE);
        // debug_text(ctx, str, pixel.x, pixel.y + text_line_height, indent, "service[0]", data.value[0], COLOR_WHITE);
        // debug_text(ctx, str, pixel.x, pixel.y + text_line_height * 2, indent, "service[1]", data.value[1],
        // COLOR_WHITE); debug_text(ctx, str, pixel.x, pixel.y + text_line_height * 3, indent, "service[2]",
        // data.value[2], COLOR_WHITE);
        //  debug_text(ctx, str, pixel.x, pixel.y + text_line_height * 4, indent, "", festival_remaining_dances,
        //  COLOR_WHITE);
    }

    if (!!(f.draw_mode & e_figure_cross_country_move)) { // CROSS-COUNTRY MOVEMENT
        if (f.use_cross_country) {
            vec2i tp;
            if (f.tile.grid_offset() != -1) {
                tp = ctx.view->lookup_tile_to_pixel(f.tile);
                debug_draw_tile_box(tp.x, tp.y, COLOR_NULL, COLOR_GREEN);
            }
            if (f.destination_tile.grid_offset() != -1) {
                tp = ctx.view->lookup_tile_to_pixel(f.destination_tile);
                debug_draw_tile_box(tp.x, tp.y, COLOR_NULL, COLOR_FONT_YELLOW);
            }
        }
        col = f.use_cross_country ? COLOR_WHITE : COLOR_FONT_MEDIUM_GRAY;
        dlines.emplace_back().printf("CC Move: %d", f.use_cross_country);
        dlines.emplace_back().printf("CC Dir: %d", f.cc_direction);
        dlines.emplace_back().printf("CC Coords: (%d, %d)", f.cc_coords.x, f.cc_coords.y);
        dlines.emplace_back().printf("CC Dest: (%d, %d)", f.cc_destination.x, f.cc_destination.y);
        dlines.emplace_back().printf("CC Delta XY: %d", f.cc_delta_xy);
        dlines.emplace_back().printf("CC Delta: (%d, %d)", f.cc_delta.x, f.cc_delta.y);
    }

    draw_type(f, ctx);
}

void figure_debug_draw_t::draw_enemy_archer(figure_enemy_archer& archer, painter& ctx) {
    if (!(archer.base.draw_mode & e_figure_draw_routing)) {
        return;
    }

    if (archer.base.formation_id <= 0) {
        return;
    }

    formation* m = formations().get(archer.base.formation_id);
    if (!m) {
        return;
    }

    if (m->destination_building_id > 0) {
        building* target_building = building_get(m->destination_building_id)->main();
        if (target_building && target_building->state == BUILDING_STATE_VALID) {
            tile2i offset = {0, 0};
            int bsize = target_building->size - 1;
            int city_orientation = map_view_orientation() / 2;
            switch (city_orientation) {
            case 0:
                offset = {0, bsize};
                break;
            case 1:
                offset = {0, 0};
                break;
            case 2:
                offset = {bsize, 0};
                break;
            case 3:
                offset = {bsize, bsize};
                break;
            }
            vec2i target_coords = ctx.view->lookup_tile_to_pixel(target_building->tile.shifted(offset));

            auto& command = render_queue().push(ctx, render_command_t::ert_drawtile_full);
            command.image_id = map_image_at(target_building->tile);
            command.pixel = target_coords;
            command.mask = COLOR_LIGHT_RED;
            command.set_location(SOURCE_LOCATION);
        }
    }

    {
        vec2i target_coords = ctx.view->lookup_tile_to_pixel(archer.base.destination_tile);
        auto& command = render_queue().push(ctx, render_command_t::ert_drawtile);
        command.image_id = map_image_at(archer.base.destination_tile);
        command.pixel = target_coords;
        command.mask = COLOR_LIGHT_BLUE;
        command.set_location(SOURCE_LOCATION);
    }

    {
        auto& d = archer.runtime_data();
        vec2i target_coords = ctx.view->lookup_tile_to_pixel(d.last_target);
        auto& command = render_queue().push(ctx, render_command_t::ert_drawtile);
        command.image_id = map_image_at(d.last_target);
        command.pixel = target_coords;
        command.mask = COLOR_RED;
        command.set_location(SOURCE_LOCATION);
    }

    if (archer.base.target_figure_id > 0) {
        figure* target_f = figure_get(archer.base.target_figure_id);
        if (target_f && target_f->is_valid() && !target_f->is_dead()) {
            vec2i target_coords = ctx.view->lookup_tile_to_pixel(target_f->tile);
            debug_draw_tile_box(target_coords.x, target_coords.y, COLOR_YELLOW, COLOR_FONT_YELLOW);
        }
    }
}

void figure_debug_draw_t::draw_enemy_fast_sword(figure_enemy_fast_sword& sword, painter& ctx) {
    if (!(sword.base.draw_mode & e_figure_draw_routing)) {
        return;
    }

    if (sword.base.formation_id <= 0) {
        return;
    }

    formation* m = formations().get(sword.base.formation_id);
    if (!m) {
        return;
    }

    auto& dlines = sword.base.debug_lines();
    dlines.emplace_back().printf("formation_id: %d", sword.base.formation_id);
    dlines.emplace_back().printf("index_in_formation: %d", sword.base.index_in_formation);
    dlines.emplace_back().printf("destination_building_id: %d", m->destination_building_id);

    // Draw target building
    if (m->destination_building_id > 0) {
        building* target_building = building_get(m->destination_building_id)->main();
        if (target_building && target_building->state == BUILDING_STATE_VALID) {
            tile2i offset = {0, 0};
            int bsize = target_building->size - 1;
            int city_orientation = map_view_orientation() / 2;
            switch (city_orientation) {
            case 0:
                offset = {0, bsize};
                break;
            case 1:
                offset = {0, 0};
                break;
            case 2:
                offset = {bsize, 0};
                break;
            case 3:
                offset = {bsize, bsize};
                break;
            }
            vec2i target_coords = ctx.view->lookup_tile_to_pixel(target_building->tile.shifted(offset));

            auto& command = render_queue().push(ctx, render_command_t::ert_drawtile_full);
            command.image_id = map_image_at(target_building->tile);
            command.pixel = target_coords;
            command.mask = COLOR_LIGHT_RED;
            command.set_location(SOURCE_LOCATION);
        }
    }

    {
        vec2i target_coords = ctx.view->lookup_tile_to_pixel(sword.base.destination_tile);
        auto& command = render_queue().push(ctx, render_command_t::ert_drawtile);
        command.image_id = map_image_at(sword.base.destination_tile);
        command.pixel = target_coords;
        command.mask = COLOR_LIGHT_BLUE;
        command.set_location(SOURCE_LOCATION);
    }

    {
        vec2i target_coords = ctx.view->lookup_tile_to_pixel(m->destination);
        auto& command = render_queue().push(ctx, render_command_t::ert_drawtile);
        command.image_id = map_image_at(m->destination);
        command.pixel = target_coords;
        command.mask = COLOR_BLUE;
        command.set_location(SOURCE_LOCATION);
    }

    // Draw target figure
    if (sword.base.target_figure_id > 0) {
        figure* target_f = figure_get(sword.base.target_figure_id);
        if (target_f && target_f->is_valid() && !target_f->is_dead()) {
            vec2i target_coords = ctx.view->lookup_tile_to_pixel(target_f->tile);
            debug_draw_tile_box(target_coords.x, target_coords.y, COLOR_YELLOW, COLOR_FONT_YELLOW);
        }
    }
}

void figure_debug_draw_t::draw_homeless(figure_homeless& homeless, painter& ctx) {
    if (!homeless.base.draw_mode) {
        return;
    }

    char str[10];
    vec2i pixel = ctx.view->lookup_tile_to_pixel(homeless.tile());
    pixel = homeless.base.adjust_pixel_offset(pixel);
    pixel.x -= 10;
    pixel.y -= 80;
    int indent = 0;

    auto& d = homeless.runtime_data();
    if (!!(homeless.base.draw_mode & e_figure_draw_building)) {
        debug_text(ctx, str, pixel.x + 0, pixel.y + 20, indent, "", d.adv_home_building_id,
          d.adv_home_building_id > 0 ? COLOR_WHITE : COLOR_LIGHT_RED);
        debug_text(ctx, str, pixel.x + 20, pixel.y + 20, 8, ":",
          building_get(d.adv_home_building_id)->get_figure_slot(&homeless.base),
          d.adv_home_building_id > 0 ? COLOR_WHITE : COLOR_LIGHT_RED);
    }
}


void figure_debug_draw_t::draw_immigrant(figure_immigrant& immigrant, painter& ctx) {
    if (!immigrant.base.draw_mode) {
        return;
    }

    auto& d = immigrant.runtime_data();
    if (!!(immigrant.base.draw_mode & e_figure_draw_building)) {
        auto& dlines = immigrant.base.debug_lines();
        dlines.emplace_back().printf("Home: %d", d.adv_home_building_id);
    }
}

void ANK_REGISTER_APPLICATION_MODULE(register_figure_debug_draw) {
    game_debug().set_figure_render_handler([](figure& f, painter& ctx) { figure_debug_draw_t{}.draw(f, ctx); });
}

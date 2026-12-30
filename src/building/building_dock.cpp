#include "building_dock.h"

#include "building/building.h"
#include "graphics/elements/lang_text.h"
#include "grid/grid.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "io/io_buffer.h"
#include "core/config_registry.h"
#include "scenario/scenario.h"

BUILDING_RUNTIME_DATA_IMPL(building_dock)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_dock);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_dock_up);

void building_dock::on_tick(bool refresh_only) {
    auto &anim_wharf = base.anim;
    auto &d = runtime_data();
    if (anim_wharf.valid()) {
        d.docker_anim_frame++;
        d.docker_anim_frame %= (anim_wharf.max_frames * anim_wharf.frame_duration);
    }
}

bool building_dock::draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i t, color color_mask) {
    auto &anim_dockers = base.anim;
    auto &d = runtime_data();
    if (anim_dockers.valid()) {
        int img_id = anim_dockers.start_frame() + (d.docker_anim_frame / anim_dockers.frame_duration) * 4;

        auto& command = render_queue().push_sub(ctx, render_command_t::ert_generic);
        command.image_id = img_id;
        command.pixel = point + anim_dockers.pos;
        command.mask = color_mask;
        command.flags = ImgFlag_InternalOffset;
    }
    return false;
}

void building_dock::bind_dynamic(io_buffer* iob) {
    auto &d = runtime_data();
    iob->bind(BIND_SIGNATURE_INT16, &d.queued_docker_id);
    iob->bind(BIND_SIGNATURE_INT32, &base.tiles[0]);
    iob->bind(BIND_SIGNATURE_INT32, &base.tiles[1]);
    iob->bind(BIND_SIGNATURE_UINT64, d.trading_goods.data_ptr());
    iob->bind____skip(9);
    iob->bind(BIND_SIGNATURE_UINT8, &d.num_ships);
    iob->bind____skip(2);
    iob->bind____skip(1);
    iob->bind____skip(3);

    iob->bind(BIND_SIGNATURE_INT16, &d.docker_ids[0]);
    iob->bind(BIND_SIGNATURE_INT16, &d.docker_ids[1]);
    iob->bind(BIND_SIGNATURE_INT16, &d.docker_ids[2]);

    iob->bind(BIND_SIGNATURE_INT16, &d.trade_ship);
}

bool map_tile_is_connected_to_open_water(tile2i tile) {
    const tile2i river_entry = scenario().map.river_entry_point;
    if (!river_entry.valid() || !map_terrain_is_adjacent_to_water(tile, 3)) {
        return false;
    }

    auto& distances = grids().get(e_grid_id::routing_distance);
    auto& distances_backup = grids().get(e_grid_id::routing_distance_backup);
    distances.copy_to(distances_backup);
    routing().calculate_distances_water_boat(river_entry);
    const bool connected = map_terrain_is_adjacent_to_open_water(tile, 3);
    distances_backup.copy_to(distances);
    return connected;
}

void building_dock::unaccept_all_goods() {
    runtime_data().trading_goods.zeroes(64);
}

void building_dock::accept_all_goods() {
    runtime_data().trading_goods.one();
}

bool building_dock::accepts_any_goods() const {
    return runtime_data().trading_goods.is_not_zero();
}

bool building_dock::is_trade_accepted(e_resource r) const {
    return runtime_data().trading_goods.is_set(r);
}

void building_dock::toggle_good_accepted(e_resource r) {
    runtime_data().trading_goods.flip(r);
}

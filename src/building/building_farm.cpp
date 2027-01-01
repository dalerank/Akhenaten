#include "building_farm.h"

#include "core/object_property.h"
#include "city/city.h"
#include "city/city_buildings.h"
#include "city/city_plagues.h"
#include "game/resource.h"
#include "game/simulation_time.h"
#include "graphics/view/view.h"
#include "grid/floodplain.h"
#include "grid/building_tiles.h"
#include "grid/random.h"
#include "grid/figure.h"
#include "grid/building.h"
#include "grid/terrain.h"
#include "city/city_floods.h"
#include "figuretype/figure_worker.h"
#include "grid/tiles.h"
#include "das/das_vm.h"

#include <cmath>

BUILDING_RUNTIME_DATA_IMPL(building_farm)

farm_fields_t DAS_CONFIG_TABLE(farm_fields);

static constexpr color CURSED_FARM_TINT = COLOR_MASK_GRAY;

void building_farm::map_building_tiles_add_farm(e_building_type type, int building_id, tile2i tile, int progress) {
    building *b = building_get(building_id);
    map_building_tiles_add(building_id, tile, b->size, get_farm_image(type, tile), TERRAIN_BUILDING);
}

bool building_farm::target_route_tile_blocked(int grid_offset) const {
    return false;
}

int building_farm::get_crops_image(e_building_type type, int growth) {
    const auto &params = building_static_params::get(type);
    return params.first_img(animkeys().crops) + growth;
}

int building_farm::get_farm_image(e_building_type type, tile2i tile) {
    const auto &p = building_static_params::get(type);
    if (map_terrain_is(tile, TERRAIN_FLOODPLAIN)) {
        int base = p.first_img(animkeys().farmland);
        int fert_average = map_get_fertility_for_farm(tile);
        int fertility_index = std::clamp<int>(fert_average / 14, 0, 7);

        return base + fertility_index;
    }

    return p.first_img(animkeys().farm_house);
}

bool building_farm::force_draw_flat_tile(painter &ctx, tile2i tile, vec2i pixel, color mask) {
    return false;
}

void building_farm::draw_farm_worker(painter &ctx, int direction, int action, vec2i coords, color color_mask) {
    if (action < 0 || action >= e_farm_worker_count) {
        return;
    }

    pcstr anim_key = std::array{ "tiling", "seeding", "harvesting" } [action] ;

    auto &context = base.anims[0];
    context.setup(anim(anim_key));

    auto& command = render_queue().push_sub(ctx, render_command_t::ert_sprite);
    command.image_id = context.start_frame() + direction + 8 * context.current_frame();
    command.pixel = coords + context.pos;
    command.mask = color_mask;
}

const farm_fields_t::tiles_t& building_farm::field_tiles(tile2i tile) {
    return map_terrain_is(tile, TERRAIN_FLOODPLAIN) ? farm_fields.floodplain : farm_fields.meadow;
}

void building_farm::draw_crops(painter &ctx, e_building_type type, int progress, tile2i tile, vec2i point, color color_mask) {
    int image_crops = get_crops_image(type, 0);

    const auto& offsets = field_tiles(tile);
    if (offsets.empty()) {
        return;
    }

    const int step = offsets.size() >= 9 ? 200 : 400;
    for (int i = 0; i < (int)offsets.size(); i++) {
        int growth_offset = fmin(5, fmax(0, (progress - i * step) / 100));

        auto& command = render_queue().push_sub(ctx, render_command_t::ert_from_below);
        command.image_id = image_crops + growth_offset;
        command.pixel = point + offsets[i];
        command.mask = color_mask;
    }
}

bool building_farm::requested_workers() const {
    auto &d = runtime_data();
    return !d.worker_id && d.labor_days_left < figure_worker::current_params().farm_busy_labor_days;
}

void building_farm::draw_workers(painter &ctx, building *b, tile2i tile, vec2i pos) {
    if (b->num_workers == 0 || city_plagues().locusts_countdown > 0) {
        return;
    }

    const auto& offsets = field_tiles(b->tile);
    const worker_pose pose = b->is_floodplain_farm() ? floodplain_worker_pose() : meadow_worker_pose();
    if (pose.slot < 0 || pose.slot >= (int)offsets.size()) {
        return;
    }

    pos += {30, -15};
    draw_farm_worker(ctx, pose.direction, pose.action, pos + offsets[pose.slot]);
}

building_farm::worker_pose building_farm::meadow_worker_pose() const {
    const int slots = (int)field_tiles(base.tile).size();
    const int progress_max = std::max<int>(base.progress_max, 1);
    const int walked = base.progress * slots;
    const int slot = std::min(walked / progress_max, slots - 1);
    const int direction = (map_random_get(base.tile.grid_offset()) + slot) % 8;
    if (base.progress >= progress_max) {
        return {e_farm_worker_harvesting, slot, direction};
    }

    const bool sown = walked % progress_max >= progress_max / 2;
    return {sown ? e_farm_worker_seeding : e_farm_worker_tiling, slot, direction};
}

building_farm::worker_pose building_farm::floodplain_worker_pose() const {
    const int grid_offset = base.tile.grid_offset();
    const int progress = (base.progress / 10) * 10;
    if (progress < base.progress_max / 5) {
        return {e_farm_worker_seeding, 4, ((simtime().tick >> 3) + id()) & 7};
    }

    if (floods().state_is(FLOOD_STATE_IMMINENT)) {
        const int slot = map_random_get(grid_offset + simtime().day) % 7;
        return {e_farm_worker_harvesting, slot, map_random_get(grid_offset) % 7};
    }

    const int slots = (int)field_tiles(base.tile).size();
    const int slot = (int)((double)progress / (base.progress_max + 1) * slots);
    return {e_farm_worker_tiling, slot, (map_random_get(grid_offset) + slot) % 7};
}

void building_farm::on_post_load() {
    building_impl::on_post_load();
    runtime_data().is_floodplain = base.is_floodplain_farm();
    restore_tiles_if_emerged();
}

void building_farm::on_place_update_tiles(int orientation, int variant) {
    map_building_tiles_add_farm(type(), id(), tile(), 0);
}

bool building_farm::draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i t, color mask) {
    if (is_currently_flooded()) {
        return true;
    }
    draw_crops(ctx, type(), base.progress, tile(), point, mask ? mask : tint());
    draw_workers(ctx, &base, t, point);

    return true;
}

color building_farm::tint() const {
    return is_cursed_by_osiris() ? CURSED_FARM_TINT : COLOR_MASK_NONE;
}

void building_farm::draw_normal_anim(painter &ctx, vec2i pixel, tile2i tile, color mask) {
    if (!base.anim.valid()) {
        return;
    }

    if (!base.play_animation) {
        return;
    }

    vec2i pos = pixel + base.anim.pos;
    ctx.img_sprite(base.anim.start_frame() + base.anim.current_frame(), pos, mask);
}

void building_farm::on_undo() {
    map_building_tiles_add_farm(type(), id(), tile(), 0);
}

void building_farm::on_tick(bool refresh) {
    building_impl::on_tick(refresh);

    auto &d = runtime_data();
    d.is_floodplain = base.is_floodplain_farm();
    restore_tiles_if_emerged();
}

void building_farm::bind_dynamic(io_buffer* iob) {
    iob->bind____skip(22);
    iob->bind____skip(48);

    auto &d = runtime_data();
    iob->bind____skip(2);
    iob->bind____skip(1); // was produce_multiplier (removed; keep save layout)
    iob->bind(BIND_SIGNATURE_UINT16, &d.work_camp_id);
    iob->bind(BIND_SIGNATURE_UINT16, &d.worker_id);
    iob->bind(BIND_SIGNATURE_UINT8, &d.labor_state);
    iob->bind(BIND_SIGNATURE_UINT8, &d.labor_days_left);
    iob->bind____skip(2);
    iob->bind____skip(1);
}

void building_farm::add_tiles() {
    map_building_tiles_add_farm(type(), id(), tile(), 0);
}

int building_farm::expected_produce() const {
    return das_vm().script_call("farm_expected_produce", {bvariant((int32_t)base.id)}).as_int32();
}

void building_farm::add_workers(figure_id fid) {
    runtime_data().worker_id = fid;
}

void building_farm::remove_worker(figure_id fid) {
    auto &d = runtime_data();
    if (d.worker_id == fid) {
        d.worker_id = 0;
    }
}

bool building_farm::is_currently_flooded() const {
    if (!base.is_floodplain_farm()) {
        return false;
    }

    for (int _y = tile().y(); _y < tile().y() + size(); _y++) {
        for (int _x = tile().x(); _x < tile().x() + size(); _x++) {
            const int offset = MAP_OFFSET(_x, _y);
            // Nile tiles in a 3x3 edge farm stay WATER year-round — only floodplain water is inundation.
            if (map_terrain_is(offset, TERRAIN_FLOODPLAIN) && map_terrain_is(offset, TERRAIN_WATER)) {
                return true;
            }
        }
    }

    return false;
}

bool building_farm::is_cursed_by_osiris() const {
    return is_valid() && is_floodplain_farm() && map_terrain_is(tile(), TERRAIN_BUILDING)
           && floods().osiris_destroys_farms();
}

bool building_farm::allow_demolish() const {
    return !is_currently_flooded();
}

xstring building_farm::demolish_blocked_message() const {
    return is_currently_flooded() ? xstring("#cannot_demolish_flooded_farm") : xstring{};
}

void building_farm::restore_tiles_if_emerged() {
    if (!base.is_floodplain_farm() || !base.is_valid()) {
        return;
    }
    if (is_currently_flooded()) {
        return;
    }
    if (map_terrain_is(tile(), TERRAIN_BUILDING)) {
        return;
    }
    add_tiles();
}

void building_farm::update_tiles_image() {
    if (!is_currently_flooded()) {
        map_building_tiles_add_farm(type(), id(), tile(), base.progress);
    }
}

void building_farm::deplete_soil() {
    das_vm().script_call("farm_deplete_soil", {bvariant((int32_t)base.id)});
}

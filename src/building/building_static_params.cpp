#include "building_static_params.h"
#include "grid/orientation.h"

#include "core/log.h"
#include "grid/building.h"
#include "city/city.h"
#include "city/buildings.h"
#include "building/building.h"
#include "core/image_ids.h"
#include "grid/building_tiles.h"
#include "grid/terrain.h"
#include "building/construction/build_planner.h"
#include "das/das_vm.h"

#include <array>

bool building_overlay_anim::archive_load(archive arch) {
    return animation_t::archive_load(arch);
}

bool building_static_params::archive_load(archive arch) {
    // Read apart from ANK_CONFIG_STRUCT so a missing key keeps the OG default instead of
    // resetting to 0 (= TERRAIN_USAGE_ANY, which five monuments set explicitly).
    guild_worker_terrain = (e_terrain_usage)arch.r_int("guild_worker_terrain", TERRAIN_USAGE_PREFER_ROADS);
    return true;
}

building_config_model& building_static_params::config_model(e_building_type e) {
    static std::array<building_config_model, BUILDING_MAX> models;
    return models[e];
}

bool building_static_params::has_das_config(e_building_type e) {
    return das_vm().has_building_config(e);
}

void building_static_params::load_das_config(e_building_type e, building_static_params& params) {
    das_vm().building_config(e, params);
}

void building_static_params::archive_unload() {
}

void building_static_params::script_loaded() {
    for (auto& [key, anim] : animations.data) {
        anim.loaded();
    }
    animations.initialize();
    for (auto& [key, anim] : overlay_anims) {
        anim.loaded();
    }
}

void building_static_params::initialize() {
    if (building_size == 0) {
        logs::error("Building '%s' (type %d) has non-positive building_size",
            name ? name : "?", (int)type);
    }
    if (production_rate == 0) production_rate = 100;
    if (min_houses_coverage == 0) min_houses_coverage = 100;
    if (flags.need_nearby_houses_for_work && nearby_houses_radius == 0) {
        nearby_houses_radius = 6;
    }
    if (max_storage_amount == 0)
        max_storage_amount = 200;
}

void add_building(building *b, int orientation, int variant) {
    int orientation_rel = map_view_relative_orientation(orientation);
    const auto &params = b->params();
    switch (b->type) {
        // houses
    case BUILDING_HOUSE_STURDY_HUT:
    case BUILDING_HOUSE_MEAGER_SHANTY:
    case BUILDING_HOUSE_COMMON_SHANTY:
    case BUILDING_HOUSE_ROUGH_COTTAGE:
    case BUILDING_HOUSE_ORDINARY_COTTAGE:
    case BUILDING_HOUSE_MODEST_HOMESTEAD:
    case BUILDING_HOUSE_SPACIOUS_HOMESTEAD:
    case BUILDING_HOUSE_MODEST_APARTMENT:
    case BUILDING_HOUSE_SPACIOUS_APARTMENT:
    case BUILDING_HOUSE_COMMON_RESIDENCE:
    case BUILDING_HOUSE_SPACIOUS_RESIDENCE:
    case BUILDING_HOUSE_ELEGANT_RESIDENCE:
    case BUILDING_HOUSE_FANCY_RESIDENCE:
    case BUILDING_HOUSE_COMMON_MANOR:
    case BUILDING_HOUSE_SPACIOUS_MANOR:
    case BUILDING_HOUSE_ELEGANT_MANOR:
    case BUILDING_HOUSE_STATELY_MANOR:
    case BUILDING_HOUSE_MODEST_ESTATE:
    case BUILDING_HOUSE_PALATIAL_ESTATE: {
            int image_id = params.animations["house"].first_img();
            map_building_tiles_add(b->id, b->tile, b->size, image_id, TERRAIN_BUILDING);
        }
        break;

    case BUILDING_RESERVED_TRIUMPHAL_ARCH_56: {
            int image_id = image_id_from_group(GROUP_BUILDING_TRIUMPHAL_ARCH) + orientation - 1;
            map_building_tiles_add(b->id, b->tile, b->size, image_id, TERRAIN_BUILDING);
            map_terrain_add_triumphal_arch_roads(b->tile.x(), b->tile.y(), orientation);
            city_buildings_build_triumphal_obelisk();
            city_planner().reset();
        }
        break;

    default:
        b->dcast()->on_place(orientation, variant);
        break;
    }
}

uint16_t building_static_params::get_cost() const {
    const uint16_t mcost = this->cost.get();
    return mcost;
}
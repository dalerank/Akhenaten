#include "building/building_delivery_path.h"

#include "building/building.h"
#include "building/building_farm.h"
#include "building/building_fishing_wharf.h"
#include "building/building_granary.h"
#include "building/building_storage.h"
#include "building/building_storage_yard.h"
#include "city/buildings.h"
#include "city/city.h"
#include "city/city_buildings.h"
#include "city/city_industry.h"
#include "city/city_resource.h"
#include "core/calc.h"
#include "game/game_config.h"
#include "grid/road_access.h"
#include "grid/road_network.h"

namespace {

bool destination_is_storage_yard_goto(building &dest) {
    return dest.type == BUILDING_STORAGE_YARD || dest.type == BUILDING_STORAGE_ROOM
        || dest.dcast_storage_room();
}

tile2i delivery_finish_tile_for_destination(building &dest, tile2i from_tile, int road_network_id) {
    building *main = dest.main();
    if (!main || !main->is_valid()) {
        return tile2i::invalid;
    }

    if (destination_is_storage_yard_goto(dest)) {
        return main->has_road_access ? main->road_access : map_closest_road_within_radius(main->tile, 3, 1);
    }

    if (main->dcast_granary()) {
        int net = road_network_id;
        if (net <= 0) {
            net = map_road_network_get(from_tile);
        }
        tile2i finish = building_granary_access_on_network(*main, net, from_tile);
        if (finish.valid()) {
            return finish;
        }
    }

    if (main->has_road_access && main->road_access.valid()) {
        return main->road_access;
    }

    return map_closest_road_within_radius(dest.tile, dest.size, 1);
}

void resolve_prediction_access_tile(cartpusher_deliveryman_prediction &pred, tile2i from_tile, int road_network_id) {
    if (!pred.destination) {
        return;
    }
    building *dest = building_get(pred.destination);
    if (!dest || !dest->is_valid()) {
        return;
    }
    tile2i finish = delivery_finish_tile_for_destination(*dest, from_tile, road_network_id);
    if (finish.valid()) {
        pred.access_tile = finish;
    }
}

bool apply_farms_deliver_close(building &home, building_id dest_id) {
    if (!dest_id || !game_features::gameplay_change_farms_deliver_close.to_bool()) {
        return true;
    }
    if (!home.dcast_farm() && !home.dcast_fishing_wharf()) {
        return true;
    }
    building *dst = building_get(dest_id);
    if (!dst || !dst->is_valid()) {
        return false;
    }
    const int dist = calc_distance_with_penalty(home.tile, dst->tile, home.distance_from_entry, dst->distance_from_entry);
    return dist < 64;
}

} // namespace

cartpusher_deliveryman_prediction cartpusher_predict_deliveryman_destination(tile2i from_tile,
                                                                             e_resource resource,
                                                                             building &home,
                                                                             int road_network_id) {
    cartpusher_deliveryman_prediction result;
    if (resource == RESOURCE_NONE || !from_tile.valid()) {
        return result;
    }

    tile2i dst;
    if (road_network_id < 0) {
        // Cart parity: only the network under from_tile (no home fallback).
        road_network_id = map_road_network_get(from_tile);
    }
    int understaffed = 0;

    const auto finish = [&]() {
        result.understaffed = understaffed;
        resolve_prediction_access_tile(result, from_tile, road_network_id);
        return result;
    };

    // Gold → palace when staffed (OG upgraded-palace input: num_workers > 0).
    if (resource == RESOURCE_GOLD) {
        const int senate_id = city_building_stats().get_palace_id();
        building *palace = building_get(senate_id);
        if (senate_id && palace && palace->state == BUILDING_STATE_VALID && palace->num_workers > 0
            && palace->has_road_access && palace->distance_from_entry > 0
            && palace->road_network_id == road_network_id) {
            result.destination = (building_id)senate_id;
            result.access_tile = palace->road_access.valid() ? palace->road_access : palace->tile;
            result.kind = e_delivery_dest_kind::palace;
            return finish();
        }
    }

    // OG 0x0048AE50: recruiter (weapons/chariots) → workshop → SY → granary → granary even stockpiling.
    if (resource == RESOURCE_WEAPONS || resource == RESOURCE_CHARIOTS) {
        auto asker = building_get_asker_for_resource(from_tile, BUILDING_RECRUITER, resource, road_network_id,
                                                    home.distance_from_entry);
        if (asker.building_id) {
            result.destination = (building_id)asker.building_id;
            result.access_tile = asker.dest;
            result.kind = e_delivery_dest_kind::recruiter;
            return finish();
        }
    }

    {
        const int workshop_id = building_get_workshop_for_raw_material_with_room(
            from_tile, resource, home.distance_from_entry, road_network_id, dst);
        if (workshop_id) {
            result.destination = (building_id)workshop_id;
            result.access_tile = dst;
            result.kind = e_delivery_dest_kind::workshop;
            return finish();
        }
    }

    {
        const building_id warehouse_id = building_storage_yard_for_storing(from_tile, resource, home.distance_from_entry,
                                                                          road_network_id, &understaffed, dst);
        if (warehouse_id) {
            result.destination = warehouse_id;
            result.access_tile = dst;
            result.kind = e_delivery_dest_kind::storage_yard;
            return finish();
        }
    }

    {
        const int granary_food_id = building_granary_for_storing(from_tile, resource, home.distance_from_entry,
                                                                road_network_id, 0, &understaffed, &dst);
        if (granary_food_id && apply_farms_deliver_close(home, (building_id)granary_food_id)) {
            result.destination = (building_id)granary_food_id;
            result.access_tile = dst;
            result.kind = e_delivery_dest_kind::granary;
            return finish();
        }
    }

    {
        const int granary_id = building_granary_for_storing(from_tile, resource, home.distance_from_entry, road_network_id,
                                                           1, &understaffed, &dst);
        if (granary_id && apply_farms_deliver_close(home, (building_id)granary_id)) {
            result.destination = (building_id)granary_id;
            result.access_tile = dst;
            result.kind = e_delivery_dest_kind::granary;
            return finish();
        }
    }

    return finish();
}

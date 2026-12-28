#include "building_storage_yard.h"

#include "building/building_storage_room.h"
#include "building/construction/build_planner.h"
#include "city/city_finance.h"
#include "city/city.h"
#include "city/city_buildings.h"
#include "game/game_events.h"
#include "city/city_warnings.h"
#include "city/city_resource.h"
#include "core/calc.h"
#include "core/vec2i.h"
#include "empire/trade_prices.h"
#include "game/undo.h"
#include "grid/image.h"
#include "grid/building_tiles.h"
#include "grid/terrain.h"
#include "grid/road_access.h"
#include "game/game_config.h"
#include "widget/city/ornaments.h"
#include "js/js_register.h"
#include <cmath>

BUILDING_RUNTIME_DATA_IMPL(building_storage_yard)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_storage_yard);

int building_storage_yard::amount(e_resource resource) const {
    int total = 0;

    const building_storage_room *space = room();
    while (space) {
        if (space->resource() && space->resource() == resource) {
            total += space->stored_first().value;
        }
        space = space->next_room();
    }
    return total;
}

int building_storage_yard::stored_amount(e_resource resource) const {
    return amount(resource);
}

int building_storage_yard::total_stored() const {
    int total_stored = 0;
    for (e_resource r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
        total_stored += amount(r);
    }

    return total_stored;
}

int building_storage_yard::freespace(e_resource resource) {
    int freespace = 0;
    building_storage_room* space = room();
    while (space) {
        if (!space->resource()) {
            freespace += 400;
        } else if(space->resource() == resource) {
            freespace += (400 - space->stored_first().value);
        }
        space = space->next_room();
    }
    return freespace;
}

int building_storage_yard::freespace() const {
    int freespace = 0;
    const building_storage_room* space = room();
    while (space) {
        if (!space->resource()) {
            freespace += 400;
        }
        space = space->next_room();
    }

    return freespace;
}

int building_storage_yard::add_resource(e_resource resource, int amount, bool force) {
    verify_no_crash(id() > 0);

    if (!force && is_not_accepting(resource)) {
        return -1;
    }

    // check the initial provided space itself, first
    bool look_for_space = true;
    // repeat until no space left... easier than calculating all amounts by hand.
    int amount_left = amount;
    int amount_last_turn = amount;
    building_storage_room* space = room();
    while (amount_left > 0) {
        if (look_for_space) {
            bool space_found = false;
            while (space) {
                if (!space->resource() || space->resource() == resource) {
                    if (space->stored_first().value < 400) {
                        space_found = true;
                        break;
                    }
                }
                space = space->next_room();
            }

            if (!space_found) {
                return -1; // no space found at all!
            }
        }

        space->base.storage.data()[0].type = resource;
        int space_on_tile = 400 - space->stored_first().value;
        int unloading_amount = std::min<int>(space_on_tile, amount_left);
        space->stored_first().value += unloading_amount;
        space_on_tile -= unloading_amount;
        events::emit(event_stats_append_resource{resource, unloading_amount});

        if (space_on_tile == 0) {
            look_for_space = true;
        }

        space->set_image(resource);
        amount_last_turn = amount_left;
        amount_left -= unloading_amount;

        if (amount_left == amount_last_turn)
            return amount_left;
    }
    return amount_left;
}

int building_storage_yard::remove_resource(e_resource resource, int amount) {
    building_storage_room* space = room();
    while (space) {
        if (amount <= 0) {
            return 0;
        }

        if (space->resource() != resource || space->stored_first().value <= 0) {
            space = space->next_room();
            continue;
        }

        int take_amount = 0;
        if (space->stored_first().value > amount) {
            events::emit(event_stats_remove_resource{ resource, amount });
            take_amount = amount;
            amount = 0;
        } else {
            events::emit(event_stats_remove_resource{ resource, space->stored_first().value });
            take_amount = space->stored_first().value;
            amount -= take_amount;
        }
        space->take_resource(take_amount);
        space = space->next_room();
    }

    return amount;
}

void building_storage_yard::remove_resource_curse(int amount) {
    building_storage_room* space = room();
    while(space && amount > 0) {
        if (space->stored_first().value <= 0) {
            continue;
        }

        e_resource resource = space->resource();
        int take_amount = 0;
        if (space->stored_first().value > amount) {
            events::emit(event_stats_remove_resource{ resource, amount });
            take_amount = amount;
            amount = 0;
        } else {
            events::emit(event_stats_remove_resource{ resource, space->stored_first().value });
            take_amount = space->stored_first().value;
            amount -= take_amount;
        }
        space->take_resource(take_amount);
        space = space->next_room();
    }
}

constexpr int FULL_WAREHOUSE = 3200;
constexpr int THREEQ_WAREHOUSE = 2400;
constexpr int HALF_WAREHOUSE = 1600;
constexpr int QUARTER_WAREHOUSE = 800;

bool building_storage_yard::is_accepting(e_resource resource) {
    const storage_t* s = storage();

    int amount = this->amount(resource);
    bool accepting = (s->resource_state[resource] == STORAGE_STATE_ACCEPT);
    bool fool_storage = (s->resource_max_accept[resource] == FULL_WAREHOUSE);
    bool threeq_storage = (s->resource_max_accept[resource] >= THREEQ_WAREHOUSE && amount < THREEQ_WAREHOUSE);
    bool half_storage = (s->resource_max_accept[resource] >= HALF_WAREHOUSE && amount < HALF_WAREHOUSE);
    bool quart_storage = (s->resource_max_accept[resource] >= QUARTER_WAREHOUSE && amount < QUARTER_WAREHOUSE);

    return (accepting && (fool_storage || threeq_storage || half_storage || quart_storage));
}

bool building_storage_yard::is_getting(e_resource resource) {
    const storage_t* s = storage();
    if (s->resource_state[resource] != STORAGE_STATE_GET) {
        return false;
    }
    return amount(resource) < s->resource_max_get[resource];
}

bool building_storage_yard::is_not_accepting(e_resource resource) {
    return !((is_accepting(resource) || is_getting(resource)));
}

bool building_storage_yard::draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color color_mask) {
    draw_normal_anim(ctx, point, tile, color_mask);

    const auto &cover = anim("cover");
    auto& command = render_queue().push_sub(ctx, render_command_t::ert_generic);
    command.image_id = cover.first_img();
    command.pixel = point + cover.pos;
    command.mask = color_mask;

    return true;
}

building_id building_storage_yard_for_storing(tile2i tile, e_resource resource, int distance_from_entry, int road_network_id, int* understaffed, tile2i &dst) {
    int min_dist = 10000;
    int min_building_id = 0;
    for (int i = 1; i < MAX_BUILDINGS; i++) {
        building_storage_room* room = building_get(i)->dcast_storage_room();
        if (!room || !room->is_valid()) {
            continue;
        }

        if (!room->has_road_access() || room->base.distance_from_entry <= 0 || room->road_network() != road_network_id)
            continue;

        building_storage_yard* warehouse = room->yard();
        if (warehouse->is_not_accepting(resource) || warehouse->is_empty_all()) {
            continue;
        }

        if (!game_features::gameplay_change_understaffed_accept_goods) {
            int pct_workers = warehouse->worker_percentage();
            if (pct_workers < 100) {
                if (understaffed)
                    *understaffed += 1;
                continue;
            }
        }

        int dist = room->distance_with_penalty(tile, resource, distance_from_entry);
        if (dist > 0 && dist < min_dist) {
            min_dist = dist;
            min_building_id = i;
        }
    }

    // abuse null building space
    building* b = building_get(min_building_id)->main();
    if (b->has_road_access == 1) {
        map_point_store_result(b->tile, dst);
    } else {
        dst = map_has_road_access_rotation(b->orientation, b->tile, 3);
        if (!dst.valid()) {
            return 0;
        }
    }

    return min_building_id;
}

int building_storage_yard::for_getting(e_resource resource, tile2i* dst) {
    int min_dist = 10000;
    building* min_building = 0;
    for (int i = 1; i < MAX_BUILDINGS; i++) {
        building_storage_yard *other_warehouse = building_get(i)->dcast_storage_yard();
        if (!other_warehouse || !other_warehouse->is_valid()) {
            continue;
        }

        if (other_warehouse->id() == id()) {
            continue;
        }

        int amounts_stored = 0;
        building_storage_room* space = other_warehouse->room();
        const storage_t* s = space->storage();
        while (space) {
            if (space->stored_first().value > 0) {
                if (space->resource() == resource)
                    amounts_stored += space->stored_first().value;
            }
            space = space->next_room();
        }

        if (amounts_stored > 0 && !other_warehouse->is_gettable(resource)) {
            int dist = calc_distance_with_penalty(other_warehouse->tile(), tile(), base.distance_from_entry, other_warehouse->base.distance_from_entry);
            dist -= 4 * (amounts_stored / 100);
            if (dist < min_dist) {
                min_dist = dist;
                min_building = &other_warehouse->base;
            }
        }
    }
    if (min_building) {
        if (dst) {
            map_point_store_result(min_building->road_access, *dst);
        }
        return min_building->id;
    } else
        return 0;
}

void building_storage_yard::on_create(int orientation) {
    base.orientation = city_planner().global_rotation;
}

void building_storage_yard::on_post_load() {
    building_impl::on_post_load();
    map_image_set(tile(), base_img());
}

building* building_storage_yard::add_storageyard_space(int x, int y, building* prev) {
    building* b = city_buildings().create(BUILDING_STORAGE_ROOM, tile2i(x, y), 0);
    game_undo_add_building(b);
    b->prev_part_building_id = prev->id;
    prev->next_part_building_id = b->id;
    map_building_tiles_add(b->id, tile2i(x, y), 1,
      building_static_params::get(BUILDING_STORAGE_ROOM).animations["space_empty"].first_img(), TERRAIN_BUILDING);
    return b;
}

static int storage_yard_hut_corner(int global_rotation) {
    switch (global_rotation) {
    case 1:
        return 4;
    case 2:
        return 8;
    case 3:
        return 5;
    default:
        return 0;
    }
}

void building_storage_yard::on_place_update_tiles(int orientation, int variant) {
    tile2i offset[9] = {{0, 0}, {0, 1}, {1, 0}, {1, 1}, {0, 2}, {2, 0}, {1, 2}, {2, 1}, {2, 2}};
    int corner = storage_yard_hut_corner(city_planner().global_rotation);

    base.storage_id = building_storage_create(BUILDING_STORAGE_YARD, base.id);
    if (!!game_features::gameplay_change_warehouses_dont_accept) {
        building_storage_accept_none(base.storage_id);
    }
    base.prev_part_building_id = 0;

    tile2i shifted_tile = tile().shifted(offset[corner]);

    int base_image = base_img();
    map_building_tiles_add(id(), shifted_tile, 1, base_image, TERRAIN_BUILDING);

    building* prev = &base;
    for (int i = 0; i < 9; i++) {
        if (i == corner) {
            continue;
        }
        prev = add_storageyard_space(tilex() + offset[i].x(), tiley() + offset[i].y(), prev);
    }

    base.tile = tile().shifted(offset[corner]);
    game_undo_adjust_building(&base);

    prev->next_part_building_id = 0;
}

building_storage_yard *storage_yard_cast(building *b) {
    auto yard = b->dcast_storage_yard();
    if (yard) {
        return yard;
    }

    auto room = b->dcast_storage_room();
    if (room) {
        return room->yard();
    }

    return nullptr;
}

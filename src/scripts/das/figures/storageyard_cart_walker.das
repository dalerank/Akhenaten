module storageyard_cart_walker

require cart_walker
require ../buildings/stores.das

struct Config {
    plan_ticks : int = 3
    unload_ticks : int = 4
    take_ticks : int = 4
    og_take_ticks : int = 5
    granary_load : int = 400
}

let settings = Config()
let papyrus_users = fixed_array(BuildingType.scribal_school, BuildingType.library, BuildingType.industry_office)

function is_goods_source(b : Building) : bool {
    let kind = b.building_type
    return b.valid && (kind == BuildingType.granary || kind == BuildingType.storage_yard || kind == BuildingType.storage_room)
}

[figure(type=storageyard_cart)]
struct StorageyardCartWalker : CartWalker {
    function config(var p : figure_static_params) {
        p.cart_config()
        p {
            animations {
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.storageyard_cart) }
            }
        }
    }

    function before_action() {
        if (int(f.destination_building_id) != 0) {
            return
        }
        let home = f.home
        if (home.state != BuildingState.valid
            || (!home.slot_holds(BuildingSlot.service, *f) && !home.slot_holds(BuildingSlot.cartpusher, *f))) {
            f.poof()
        }
    }

    function current_shipment(home : Building) : Shipment {
        return Shipment(resource = f.resource, from = f.tile, network = f.tile.road_network, entry_distance = int(home.distance_from_entry))
    }

    function go_to(target_id : int; action : WarehouseCartAction) : bool {
        f.set_destination_building(target_id)
        if (target_id == 0) {
            return false
        }
        f.advance_action(int(action))
        return true
    }

    function go_for_goods(source_id : int; action : WarehouseCartAction; any_way : bool) : bool {
        if (!self.go_to(source_id, action)) {
            return false
        }
        if (any_way) {
            f.terrain_usage = uint8(int(TerrainUsage.prefer_roads))
        }
        return true
    }

    function top_up_load(var granary : Building) {
        if (f.load > 0) {
            return
        }
        let amount = min(settings.granary_load, granary.stock(f.resource))
        if (amount > 0) {
            granary.take_stock(f.resource, amount)
            f.set_load(f.resource, amount)
        }
    }

    function plan_food_trip(var home : Building) {
        if (f.resource == Resource.none) {
            let any_way = game_feature("gameplay_change_getting_granaries_go_offroad")
            if (!self.go_for_goods(home.getting_source(Resource.none), WarehouseCartAction.getting_food, any_way)) {
                f.poof()
            }
            return
        }
        if (home.building_type != BuildingType.granary) {
            f.advance_action(int(WarehouseCartAction.returning_with_food))
            return
        }
        let shipment = self.current_shipment(home)
        var target = shipment.to_granary(false)
        if (target == 0) {
            target = shipment.to_yard()
        }
        if (target == 0) {
            target = shipment.to_granary(true)
        }
        if (self.go_to(target, WarehouseCartAction.delivering_resource)) {
            self.top_up_load(home)
        } else {
            f.advance_action(int(WarehouseCartAction.returning_with_food))
        }
    }

    function special_consumer(shipment : Shipment) : int {
        if (shipment.resource == Resource.papyrus) {
            for (kind in papyrus_users) {
                let id = shipment.to_consumer(kind)
                if (id != 0) {
                    return id
                }
            }
        } elif (shipment.resource == Resource.timber) {
            return shipment.to_consumer(BuildingType.shipwright)
        } elif (shipment.resource == Resource.beer) {
            return shipment.to_consumer(BuildingType.senet_house)
        } elif (shipment.resource == Resource.straw || shipment.resource == Resource.gamemeat) {
            return shipment.to_consumer(BuildingType.zoo)
        }
        return 0
    }

    function other_yard(shipment : Shipment; home : Building) : int {
        let room = shipment.to_yard()
        return room != 0 && get_building(room).main.id == home.id ? 0 : room
    }

    function choose_consumer(home : Building) : int {
        let shipment = self.current_shipment(home)
        var target = game_feature("gameplay_og_warehouseman") ? 0 : self.special_consumer(shipment)
        if (target == 0 && shipment.resource == Resource.weapons) {
            target = shipment.to_consumer(BuildingType.recruiter)
        }
        if (target == 0) {
            target = shipment.to_workshop(true)
        }
        if (target == 0) {
            target = shipment.to_granary(false)
        }
        if (target == 0) {
            target = shipment.to_reluctant_granary()
        }
        if (target == 0) {
            target = self.other_yard(shipment, home)
        }
        return target != 0 ? target : shipment.to_workshop(false)
    }

    function plan_goods_trip(var home : Building) {
        if (f.resource != Resource.none) {
            self.go_to(self.choose_consumer(home), WarehouseCartAction.delivering_resource)
        } elif (!self.go_for_goods(home.getting_source(f.collecting_item), WarehouseCartAction.getting_resource, true)) {
            if (game_feature("gameplay_og_warehouseman")) {
                f.poof()
            } else {
                f.advance_action(int(WarehouseCartAction.returning_empty))
            }
        }
    }

    function plan_trip() {
        f.set_destination_building(0)
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) < settings.plan_ticks) {
            return
        }
        f.wait_ticks = int16(0)
        var home = f.home
        if (home.building_type == BuildingType.granary || home.building_type == BuildingType.food_mill) {
            self.plan_food_trip(*home)
        } else {
            self.plan_goods_trip(*home)
        }
    }

    function unload(done_action, fail_action : int) {
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) < settings.unload_ticks) {
            return
        }
        f.wait_ticks = int16(0)
        var target = f.target_building
        if (f.resource == Resource.none || f.load <= 0) {
            f.hand_path_over(*target)
            self.finish_delivery(done_action)
            return
        }
        if (target.is_store && target.accepting_amount(f.resource) <= 0) {
            f.advance_action(int(CommonAction.recalculate))
        } elif (!target.accept_load(f.resource, min(f.load, cart_settings.full_load), *f)) {
            f.advance_action(fail_action)
        } else {
            f.drop_load(cart_settings.full_load)
            f.hand_path_over(*target)
            if (f.load <= 0) {
                self.finish_delivery(done_action)
            }
        }
    }

    function choose_food_to_take(var source, home : Building) {
        var most = 0
        var chosen = Resource.none
        for (food in foods) {
            if (home.is_getting(food) && !source.is_ordered_to_get(food) && source.stock(food) > most) {
                most = source.stock(food)
                chosen = food
            }
        }
        f.collecting_item = chosen
        f.collecting_item_max = min(min(most, fetch_load(chosen)), home.store_room)
    }

    function take_at_once(var source, home : Building; done_action : WarehouseCartAction) {
        if (f.collecting_item == Resource.none) {
            self.choose_food_to_take(source, home)
        }
        let resource = f.collecting_item
        if (resource == Resource.none) {
            f.advance_action(int(CommonAction.recalculate))
            return
        }
        let from_granary = source.building_type == BuildingType.granary
        let wanted = from_granary ? settings.granary_load : fetch_load(resource)
        let left = source.take_stock(resource, wanted)
        let taken = from_granary && left > 0 && left < wanted ? left : wanted - left
        f.wait_ticks = int16(0)
        f.set_load(taken != 0 ? resource : Resource.none, taken)
        f.advance_action(taken != 0 ? int(done_action) : int(CommonAction.recalculate))
    }

    function take_by_loads(var source, home : Building; done_action : WarehouseCartAction) {
        if (f.collecting_item == Resource.none) {
            self.choose_food_to_take(source, home)
        } elif (f.collecting_item_max == 0) {
            let resource = f.collecting_item
            f.collecting_item_max = min(min(source.stock(resource), fetch_load(resource)), home.store_room)
        }
        let resource = f.collecting_item
        let held = f.load
        if (held < min(f.collecting_item_max, home.accepting_amount(resource))) {
            let left = source.take_stock(resource, cart_settings.full_load)
            f.add_load(resource, cart_settings.full_load - left)
            f.wait_ticks = int16(0)
        }
        if (f.load == held) {
            f.advance_action(int(done_action))
            f.wait_ticks = int16(settings.take_ticks)
        }
    }

    function take_goods(done_action : WarehouseCartAction) {
        let og = game_feature("gameplay_og_warehouseman")
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        f.set_animation_frame(0)
        if (int(f.wait_ticks) < (og ? settings.og_take_ticks : settings.take_ticks)) {
            return
        }
        var source = f.target_building
        var home = f.home
        if (!is_goods_source(*source) || !source.is_store || !home.is_store) {
            f.advance_action(int(done_action))
        } elif (og) {
            self.take_at_once(*source, *home, done_action)
        } else {
            self.take_by_loads(*source, *home, done_action)
        }
    }

    function return_with_goods() {
        f.drop_route_into_water()
        if (f.return_home(TerrainUsage.roads, -1)) {
            f.set_destination_building(int(f.home_building_id))
            f.advance_action(int(WarehouseCartAction.unloading_at_home))
        }
    }

    function action() {
        if (!f.home.valid) {
            f.poof()
            return
        }
        f.use_cart = true
        if (self.use_ferry()) {
            return
        }
        let state = int(f.action_state)
        if (state == int(CommonAction.recalculate) || state == int(WarehouseCartAction.created)) {
            self.plan_trip()
        } elif (state == int(WarehouseCartAction.delivering_resource)) {
            self.walk_to_target(int(WarehouseCartAction.at_delivery_building))
        } elif (state == int(WarehouseCartAction.at_delivery_building)) {
            self.unload(int(WarehouseCartAction.returning_empty), int(WarehouseCartAction.returning_empty))
        } elif (state == int(WarehouseCartAction.returning_empty)) {
            f.drop_route_into_water()
            f.return_home(TerrainUsage.roads, -1)
        } elif (state == int(WarehouseCartAction.getting_food)) {
            self.walk_to_target(int(WarehouseCartAction.at_granary_getting))
        } elif (state == int(WarehouseCartAction.getting_resource)) {
            self.walk_to_target(int(WarehouseCartAction.at_warehouse_getting_goods))
        } elif (state == int(WarehouseCartAction.at_granary_getting)) {
            self.take_goods(WarehouseCartAction.returning_with_food)
        } elif (state == int(WarehouseCartAction.at_warehouse_getting_goods)) {
            self.take_goods(WarehouseCartAction.returning_with_resource)
        } elif (state == int(WarehouseCartAction.returning_with_food)
                || state == int(WarehouseCartAction.returning_with_resource)) {
            self.return_with_goods()
        } elif (state == int(WarehouseCartAction.unloading_at_home)) {
            self.unload(-1, int(CommonAction.recalculate))
        }
    }

    function action_phrase() : string {
        let state = int(f.action_state)
        if (state == int(WarehouseCartAction.created)) {
            return "cartpusher_i_have_no_destination"
        } elif (state == int(WarehouseCartAction.delivering_goods)
                || state == int(WarehouseCartAction.delivering_resource)) {
            return "cartpusher_delivering_items"
        } elif (state == int(WarehouseCartAction.at_delivery_building)
                || state == int(WarehouseCartAction.unloading_at_home)) {
            return "cartpusher_have_no_place_for_goods"
        } elif (state == int(WarehouseCartAction.returning_empty) || state == int(WarehouseCartAction.returning_with_food)
                || state == int(WarehouseCartAction.returning_with_resource)) {
            return "cartpusher_back_to_home"
        } elif (state == int(WarehouseCartAction.getting_food)
                || state == int(WarehouseCartAction.getting_resource)) {
            return "cartpusher_road_too_long"
        } elif (state == int(WarehouseCartAction.at_granary_getting)
                || state == int(WarehouseCartAction.at_warehouse_getting_goods)) {
            return "cartpusher_i_have_time_for_rest"
        }
        return ""
    }
}

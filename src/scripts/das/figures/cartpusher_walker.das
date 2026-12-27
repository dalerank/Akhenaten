module cartpusher_walker

require service_walker
require figure_config

function cart_config(var p : auto) {
    p {
        use_cart = true
        category = FigureCategory.citizen
        max_damage = 20
        terrain_usage = TerrainUsage.roads
        can_cross_ferry = true
        boards_ferry = true

        animations {
            Anim walk { pack = Pack.spr_main; id = 43; max_frames = 12 }
            Anim idle { pack = Pack.spr_main; id = 43; max_frames = 1; loop = false }
            Anim death { pack = Pack.spr_main; id = 44; max_frames = 8; loop = false }
            Anim swim { pack = Pack.spr_main; id = 138; max_frames = 4; duration = 4 }
        }

        sounds {
            Sound cartpusher_have_no_place_for_goods { file = "cartpusher_e01.wav"; text = "#cartpusher_have_no_place_for_goods" }
            Sound cartpusher_i_have_time_for_rest { file = "cartpusher_e02.wav"; text = "#cartpusher_i_have_time_for_rest" }
            Sound cartpusher_road_too_long { file = "cartpusher_e03.wav"; text = "#cartpusher_road_too_long" }
            Sound cartpusher_i_have_no_destination { file = "cartpusher_e01.wav"; text = "#cartpusher_i_have_no_destination" }
            Sound cartpusher_back_to_home { file = "cartpusher_e02.wav"; text = "#cartpusher_back_to_home" }
            Sound cartpusher_delivering_items { file = "cartpusher_e03.wav"; text = "#cartpusher_delivering_items" }
            Sound cartpusher_disease_risk { file = "cartpusher_disease_risk.wav"; text = "#cartpusher_disease_risk" }
            Sound cartpusher_no_food_in_city { file = "cartpusher_no_food_in_city.wav"; text = "#cartpusher_no_food_in_city" }
            Sound cartpusher_city_have_no_army { file = "cartpusher_city_have_no_army.wav"; text = "#cartpusher_city_have_no_army" }
            Sound cartpusher_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
            Sound cartpusher_gods_are_angry { file = "cartpusher_gods_are_angry.wav"; text = "#cartpusher_gods_are_angry" }
            Sound cartpusher_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
            Sound cartpusher_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
            Sound cartpusher_low_entertainment { file = "cartpusher_low_entertainment.wav"; text = "#cartpusher_low_entertainment" }
            Sound cartpusher_city_is_good { file = "cartpusher_city_is_good.wav"; text = "#cartpusher_city_is_good" }
            Sound cartpusher_city_is_amazing { file = "cartpusher_city_is_amazing.wav"; text = "#cartpusher_city_is_amazing" }
        }
    }
}

struct CartWalker : ServiceWalker {
    function action_phrase() : string {
        return ""
    }

    function phrase_key() : string {
        let key = self.action_phrase()
        return empty(key) ? city_phrase("cartpusher", "cartpusher_delivering_items") : key
    }
}

[figure(type=cart_pusher)]
struct CartpusherWalker : CartWalker {
    function config(var p : figure_cartpusher_static_params) {
        p.cart_config()
        p {
            record_path = true

            animations {
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.cart_pusher) }
            }

            wait_on_calculate_destination = 30
        }
    }

    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(CartpusherAction.wait_for_ferry) || action == int(CartpusherAction.getting_food)
                || action == int(CartpusherAction.getting_resource)) {
            return "cartpusher_road_too_long"
        } elif (action == int(CommonAction.recalculate) || action == int(CartpusherAction.initial)) {
            return "cartpusher_i_have_no_destination"
        } elif (action == int(CartpusherAction.at_warehouse) || action == int(CartpusherAction.at_granary)
                || action == int(CartpusherAction.at_workshop) || action == int(CartpusherAction.at_recruiter)
                || action == int(CartpusherAction.at_warehouse_legacy) || action == int(CartpusherAction.at_granary_legacy)
                || action == int(CartpusherAction.at_workshop_legacy) || action == int(CartpusherAction.unloading_gold)) {
            return "cartpusher_have_no_place_for_goods"
        } elif (action == int(CartpusherAction.returning) || action == int(CartpusherAction.returning_legacy)
                || action == int(CartpusherAction.returning_empty) || action == int(CartpusherAction.returning_with_food)) {
            return "cartpusher_back_to_home"
        } elif (action == int(CartpusherAction.delivering_to_warehouse) || action == int(CartpusherAction.delivering_to_granary)
                || action == int(CartpusherAction.delivering_to_workshop) || action == int(CartpusherAction.delivering_to_recruiter)
                || action == int(CartpusherAction.delivering_to_warehouse_legacy) || action == int(CartpusherAction.delivering_to_granary_legacy)
                || action == int(CartpusherAction.delivering_to_workshop_legacy) || action == int(CartpusherAction.delivering_gold)
                || action == int(CartpusherAction.delivering_resource)) {
            return "cartpusher_delivering_items"
        }
        return ""
    }
}

[figure(type=storageyard_cart)]
struct StorageyardCartWalker : CartWalker {
    function config(var p : figure_cartpusher_static_params) {
        p.cart_config()
        p {
            animations {
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.storageyard_cart) }
            }
        }
    }

    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(WarehouseCartAction.created)) {
            return "cartpusher_i_have_no_destination"
        } elif (action == int(WarehouseCartAction.delivering_goods)
                || action == int(WarehouseCartAction.delivering_resource)) {
            return "cartpusher_delivering_items"
        } elif (action == int(WarehouseCartAction.at_delivery_building)
                || action == int(WarehouseCartAction.unloading_at_home)) {
            return "cartpusher_have_no_place_for_goods"
        } elif (action == int(WarehouseCartAction.returning_empty) || action == int(WarehouseCartAction.returning_with_food)
                || action == int(WarehouseCartAction.returning_with_resource)) {
            return "cartpusher_back_to_home"
        } elif (action == int(WarehouseCartAction.getting_food)
                || action == int(WarehouseCartAction.getting_resource)) {
            return "cartpusher_road_too_long"
        } elif (action == int(WarehouseCartAction.at_granary_getting)
                || action == int(WarehouseCartAction.at_warehouse_getting_goods)) {
            return "cartpusher_i_have_time_for_rest"
        }
        return ""
    }
}

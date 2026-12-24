module cartpusher_walker

require service_walker
require figure_config

function cart_config(var p : auto) {
    with (p) {
        animations.walk = Anim(pack = Pack.spr_main, id = 43, max_frames = 12)
        animations.idle = Anim(pack = Pack.spr_main, id = 43, max_frames = 1, loop = false)
        animations.death = Anim(pack = Pack.spr_main, id = 44, max_frames = 8, loop = false)
        animations.swim = Anim(pack = Pack.spr_main, id = 138, max_frames = 4, duration = 4)
        sounds.cartpusher_have_no_place_for_goods = Sound(file = "cartpusher_e01.wav", text = "#cartpusher_have_no_place_for_goods")
        sounds.cartpusher_i_have_time_for_rest = Sound(file = "cartpusher_e02.wav", text = "#cartpusher_i_have_time_for_rest")
        sounds.cartpusher_road_too_long = Sound(file = "cartpusher_e03.wav", text = "#cartpusher_road_too_long")
        sounds.cartpusher_i_have_no_destination = Sound(file = "cartpusher_e01.wav", text = "#cartpusher_i_have_no_destination")
        sounds.cartpusher_back_to_home = Sound(file = "cartpusher_e02.wav", text = "#cartpusher_back_to_home")
        sounds.cartpusher_delivering_items = Sound(file = "cartpusher_e03.wav", text = "#cartpusher_delivering_items")
        sounds.cartpusher_disease_risk = Sound(file = "cartpusher_disease_risk.wav", text = "#cartpusher_disease_risk")
        sounds.cartpusher_no_food_in_city = Sound(file = "cartpusher_no_food_in_city.wav", text = "#cartpusher_no_food_in_city")
        sounds.cartpusher_city_have_no_army = Sound(file = "cartpusher_city_have_no_army.wav", text = "#cartpusher_city_have_no_army")
        sounds.cartpusher_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
        sounds.cartpusher_gods_are_angry = Sound(file = "cartpusher_gods_are_angry.wav", text = "#cartpusher_gods_are_angry")
        sounds.cartpusher_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
        sounds.cartpusher_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
        sounds.cartpusher_low_entertainment = Sound(file = "cartpusher_low_entertainment.wav", text = "#cartpusher_low_entertainment")
        sounds.cartpusher_city_is_good = Sound(file = "cartpusher_city_is_good.wav", text = "#cartpusher_city_is_good")
        sounds.cartpusher_city_is_amazing = Sound(file = "cartpusher_city_is_amazing.wav", text = "#cartpusher_city_is_amazing")
        use_cart = true
        category = FigureCategory.citizen
        max_damage = 20
        terrain_usage = TerrainUsage.roads
        can_cross_ferry = true
        boards_ferry = true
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
        with (p) {
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.cart_pusher))
            wait_on_calculate_destination = uint8(30)
            record_path = true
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
        with (p) {
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.storageyard_cart))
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

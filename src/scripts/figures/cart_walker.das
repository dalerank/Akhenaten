module cart_walker

require service_walker public
require figure_config public
require figure_data public
require walker_actions public

struct CartConfig {
    full_load : int = 100
    ferry_wait_ticks : int = 100
    workshop_limit : int = 200
    long_haul_tiles : int = 25
}

struct CartData {
    seen_progress : uint8
}

let cart_settings = CartConfig()
let NOT_SEEN = uint8(255)
let consumers = fixed_array(BuildingType.recruiter, BuildingType.shipwright, BuildingType.scribal_school, BuildingType.library,
    BuildingType.industry_office, BuildingType.senet_house, BuildingType.zoo, BuildingType.police_station,
    BuildingType.village_palace, BuildingType.town_palace, BuildingType.city_palace)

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
            Sound cartpusher_back_to_home { file = "cartpusher_back_to_home.wav"; text = "#cartpusher_back_to_home" }
            Sound cartpusher_delivering_items { file = "cartpusher_delivering_items.wav"; text = "#cartpusher_delivering_items" }
            Sound cartpusher_disease_risk { file = "cartpusher_disease_risk.wav"; text = "#cartpusher_disease_risk" }
            Sound cartpusher_no_food_in_city { file = "cartpusher_no_food_in_city.wav"; text = "#cartpusher_no_food_in_city" }
            Sound cartpusher_city_have_no_army { file = "cartpusher_city_have_no_army.wav"; text = "#cartpusher_city_have_no_army" }
            Sound cartpusher_need_workers { file = "cartpusher_need_workers.wav"; text = "#cartpusher_need_workers" }
            Sound cartpusher_gods_are_angry { file = "cartpusher_gods_are_angry.wav"; text = "#cartpusher_gods_are_angry" }
            Sound cartpusher_city_is_bad { file = "cartpusher_city_is_bad.wav"; text = "#cartpusher_city_is_bad" }
            Sound cartpusher_much_unemployment { file = "cartpusher_much_unemployment.wav"; text = "#cartpusher_much_unemployment" }
            Sound cartpusher_low_entertainment { file = "cartpusher_low_entertainment.wav"; text = "#cartpusher_low_entertainment" }
            Sound cartpusher_city_is_good { file = "cartpusher_city_is_good.wav"; text = "#cartpusher_city_is_good" }
            Sound cartpusher_city_is_amazing { file = "cartpusher_city_is_amazing.wav"; text = "#cartpusher_city_is_amazing" }
        }
    }
}

function add_load(var f : Figure; resource : Resource; amount : int) {
    f.set_load(resource, (f.resource == Resource.none ? 0 : f.load) + amount)
}

function drop_load(var f : Figure; amount : int) {
    let left = f.load - min(amount, f.load)
    f.set_load(left > 0 ? f.resource : Resource.none, left)
}

function is_consumer(b : Building) : bool {
    for (kind in consumers) {
        if (b.building_type == kind) {
            return true
        }
    }
    return false
}

function is_full(var b : Building; resource : Resource) : bool {
    return b.is_store && b.accepting_amount(resource) <= 0
}

function accept_load(var b : Building; resource : Resource; amount : int; carrier : Figure) : bool {
    if (b.is_store) {
        return b.put_stock(resource, amount) >= 0
    }
    if (is_consumer(b)) {
        return b.receive_delivery(resource, amount, carrier)
    }
    if (b.stored_resource(resource) >= cart_settings.workshop_limit) {
        return false
    }
    b.add_raw_material(resource, amount)
    return true
}

function finish_delivery(var f : Figure; done_action : int) {
    f.record_new_path()
    f.set_inside_speed(0)
    f.advance_action(done_action)
}

function hand_over(var f : Figure; var target : Building; done_action : int) : bool {
    if (f.resource == Resource.none || f.load <= 0) {
        f.hand_path_over(target)
        f.finish_delivery(done_action)
        return true
    }
    if (is_full(target, f.resource) || !target.accept_load(f.resource, min(f.load, cart_settings.full_load), f)) {
        return false
    }
    f.drop_load(cart_settings.full_load)
    f.hand_path_over(target)
    if (f.load <= 0) {
        f.finish_delivery(done_action)
    }
    return true
}

function swims(tile : Tile) : bool {
    return tile.has_terrain(TERRAIN_WATER) && !tile.has_terrain(TERRAIN_ROAD) && !tile.is_ferry_lane
}

struct CartWalker : ServiceWalker {
    d : CartData?

    function create() {
        d.seen_progress = NOT_SEEN
    }

    function post_load() {
        f.default_post_load()
        d.seen_progress = NOT_SEEN
    }

    function use_ferry() : bool {
        let state = int(f.action_state)
        if (state == int(CartpusherAction.on_ferry)) {
            f.set_flag(FIGURE_FLAG_INVISIBLE, true)
            f.cart_image_id = 0
            return true
        }
        if (state != int(CartpusherAction.wait_for_ferry)) {
            return false
        }
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) > cart_settings.ferry_wait_ticks) {
            f.wait_ticks = int16(0)
            if (!f.is_queued_for_ferry) {
                f.set_flag(FIGURE_FLAG_INVISIBLE, false)
                f.advance_action(int(CommonAction.recalculate))
            }
        }
        return true
    }

    function walk_to_target(arrived_action : int) {
        f.drop_route_into_water()
        f.walk_to_building(*f.target_building, arrived_action, int(CommonAction.recalculate))
    }

    function animation() {
        let state = int(f.action_state)
        if (state == ACTION_CORPSE) {
            f.set_animation("death")
        } elif (state == int(CartpusherAction.on_ferry)) {
            f.set_flag(FIGURE_FLAG_INVISIBLE, true)
            f.cart_image_id = 0
        } elif (state == int(CartpusherAction.wait_for_ferry)) {
            f.set_animation("idle")
        } else {
            let stands = d.seen_progress == NOT_SEEN || d.seen_progress == f.progress_on_tile
            f.set_animation(stands ? "idle" : swims(f.tile) ? "swim" : "walk")
            d.seen_progress = f.progress_on_tile
        }
    }
    function action_phrase() : string {
        return ""
    }

    function delivery_phrase() : string {
        return f.haul_distance >= cart_settings.long_haul_tiles ? "cartpusher_road_too_long" : "cartpusher_delivering_items"
    }

    function phrase_key() : string {
        let key = self.action_phrase()
        return empty(key) ? city_phrase("cartpusher", "cartpusher_delivering_items") : key
    }
}

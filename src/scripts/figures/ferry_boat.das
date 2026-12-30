module ferry_boat

require service_walker
require figure_config
require figure_data

struct Config {
    places : int = 4
    departure_ticks : int = 100
    road_radius : int = 2
    landed_progress : int = 15
    longest_train : int = 16

    first_slowness : int = 2
    slowness_step : int = 10
    slow_ticks_limit : int = 100

    sinking_ticks : int = 33
    bubbles_frames : int = 23
}

struct FerryBoatData {
    destination_ferry : uint16
    destination : Tile
    passengers : uint16[4]
}

let settings = Config()

function chain_head(follower : Figure) : int {
    var id = int(follower.id)
    for (_ in range(settings.longest_train)) {
        id = figure_record(id).leading_figure_id
        if (id <= 0) {
            return 0
        }
        if (figure_record(id).figure_type != follower.figure_type) {
            return id
        }
    }
    return 0
}

function leader_of(follower : Figure) : int {
    let kind = follower.figure_type
    if (kind == FigureType.sled || kind == FigureType.sled_puller) {
        return follower.sled_train_leader()
    }
    let head = follower.chain_head()
    if (kind == FigureType.delivery_boy && figure_record(head).figure_type != FigureType.market_buyer) {
        return 0
    }
    return head
}

function each_follower(leader_id : int; blk : block<(var f : Figure) : void>) {
    var id = next_follower(0)
    while (id != 0) {
        var f & = unsafe(figure_record(id))
        if (f.leader_of() == leader_id) {
            invoke(blk, f)
        }
        id = next_follower(id)
    }
}

function go_aboard(var passenger : Figure) {
    passenger.action_state = int16(passenger.ferry_ride_action)
    passenger.main_image_id = uint16(0)
    passenger.cart_image_id = 0
    passenger.set_flag(FIGURE_FLAG_INVISIBLE, true)
    passenger.route_remove()
    passenger.leave_map()
    each_follower(int(passenger.id), $(var follower : Figure) {
        follower.route_remove()
        follower.leave_map()
        follower.set_flag(FIGURE_FLAG_INVISIBLE, true)
        follower.main_image_id = uint16(0)
    })
}

function go_ashore(var passenger : Figure; road : Tile) {
    if (road.valid) {
        passenger.place_off_map(road)
        passenger.progress_on_tile = uint8(settings.landed_progress)
    }
    passenger.action_state = int16(passenger.action_before_attack)
    passenger.set_flag(FIGURE_FLAG_INVISIBLE, false)
    passenger.wait_ticks = int16(0)
    passenger.enter_map()
    each_follower(int(passenger.id), $(var follower : Figure) {
        follower.place_off_map(passenger.tile)
        follower.progress_on_tile = uint8(settings.landed_progress)
        follower.set_flag(FIGURE_FLAG_INVISIBLE, false)
        follower.enter_map()
    })
}

function load_passengers(var boat : Figure; var landing : Building) {
    let count = landing.queue_size
    var d = boat.data(type<FerryBoatData>)
    var loaded = 0
    while (loaded < min(count, settings.places) && landing.queue_size > 0) {
        var passenger & = unsafe(figure_record(landing.queue_pop()))
        if (passenger.alive && int(passenger.action_state) == passenger.ferry_wait_action) {
            passenger.go_aboard()
            d.passengers[loaded] = uint16(int(passenger.id))
            loaded++
        }
    }
}

function land_passengers(var boat : Figure; landing : Building) {
    var road = landing.road_access_tile()
    if (!road.valid) {
        road = landing.closest_road(settings.road_radius)
    }
    var d = boat.data(type<FerryBoatData>)
    for (place in d.passengers) {
        var passenger & = unsafe(figure_record(int(place)))
        place = uint16(0)
        if (int(passenger.id) != 0 && passenger.alive
            && int(passenger.action_state) == passenger.ferry_ride_action) {
            passenger.go_ashore(road)
        }
    }
}

function row(var boat : Figure; landing : Building) {
    let slowness = (100 - landing.worker_percentage) / settings.slowness_step
    if (slowness < settings.first_slowness) {
        boat.move_ticks(1)
        return
    }
    boat.wait_ticks = int16(int(boat.wait_ticks) + 1)
    let ticks = int(boat.wait_ticks)
    if (ticks % slowness != 0) {
        boat.move_ticks(1)
    } elif (ticks > settings.slow_ticks_limit) {
        boat.wait_ticks = int16(0)
    }
}

[script_call]
function load_ferry_boat(boat_id, landing_id : int) {
    load_passengers(unsafe(figure_record(boat_id)), unsafe(get_building(landing_id)))
}

[script_call]
function unload_ferry_boat(boat_id, landing_id : int) {
    land_passengers(unsafe(figure_record(boat_id)), unsafe(get_building(landing_id)))
}

[script_call]
function row_ferry_boat(boat_id : int) {
    var boat & = unsafe(figure_record(boat_id))
    row(boat, *boat.home)
}

[figure(type=ferry_boat)]
struct FerryBoat : ServiceWalker {
    d : FerryBoatData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 138; max_frames = 4; duration = 4 }
                Anim swim { pack = Pack.spr_main; id = 138; max_frames = 4; duration = 4 }
                Anim death { pack = Pack.spr_main; id = 139; max_frames = 8; loop = false }
                Anim idle { pack = Pack.spr_main; id = 140; max_frames = 1 }
                Anim bubbles { pack = Pack.spr_ambient; id = 11; max_frames = 22; duration = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.ferry_boat) }
            }

            sounds {
                Sound ferry_boat_ready { file = "ferry_boat_e01.wav"; text = "#ferry_boat_ready" }
                Sound ferry_boat_going { file = "ferry_boat_e02.wav"; text = "#ferry_boat_going" }
                Sound ferry_boat_at_destination { file = "ferry_boat_e03.wav"; text = "#ferry_boat_at_destination" }
                Sound ferry_boat_returning { file = "ferry_boat_e04.wav"; text = "#ferry_boat_returning" }
                Sound ferry_boat_waiting { file = "ferry_boat_e05.wav"; text = "#ferry_boat_waiting" }
                Sound ferry_boat_disease_risk { file = "ferry_boat_disease_risk.wav"; text = "#ferry_boat_disease_risk" }
                Sound ferry_boat_no_food_in_city { file = "ferry_boat_no_food_in_city.wav"; text = "#ferry_boat_no_food_in_city" }
                Sound ferry_boat_city_have_no_army { file = "ferry_boat_city_have_no_army.wav"; text = "#ferry_boat_city_have_no_army" }
                Sound ferry_boat_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound ferry_boat_gods_are_angry { file = "ferry_boat_gods_are_angry.wav"; text = "#ferry_boat_gods_are_angry" }
                Sound ferry_boat_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound ferry_boat_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound ferry_boat_low_entertainment { file = "ferry_boat_low_entertainment.wav"; text = "#ferry_boat_low_entertainment" }
                Sound ferry_boat_city_is_good { file = "ferry_boat_city_is_good.wav"; text = "#ferry_boat_city_is_good" }
                Sound ferry_boat_city_is_amazing { file = "ferry_boat_city_is_amazing.wav"; text = "#ferry_boat_city_is_amazing" }
            }
        }
    }

    function create() {
        f.set_move_type(MOVE_WATER)
    }

    function destroy() {
        f.home.forget_figure(*f)
    }

    function drown_passengers() {
        for (place in d.passengers) {
            let id = int(place)
            place = uint16(0)
            if (id != 0) {
                each_follower(id, $(var follower : Figure) {
                    follower.kill()
                })
                figure_record(id).kill()
            }
        }
    }

    function has_passengers() : bool {
        for (place in d.passengers) {
            if (int(place) != 0) {
                return true
            }
        }
        return false
    }

    function kill() {
        self.drown_passengers()
        f.home.forget_figure(*f)
        f.home_building_id = uint16(0)
        if (int(f.action_state) != ACTION_CORPSE) {
            f.wait_ticks = int16(-1)
        }
        f.kill()
    }

    function head_for(landing : Building; dock : Tile; action : FerryBoatAction) {
        d.destination_ferry = uint16(int(landing.id))
        d.destination = dock
        f.set_destination(dock)
        f.route_remove()
        f.advance_action(int(action))
    }

    function sail_to(landing : Building) {
        let dock = landing.ferry_dock_tile()
        if (dock.valid) {
            self.head_for(landing, dock, FerryBoatAction.going_to_destination)
        } else {
            d.destination_ferry = uint16(int(landing.id))
        }
    }

    function sail_home(landing : Building) {
        self.head_for(landing, landing.ferry_dock_tile(), FerryBoatAction.returning)
    }

    function sail(landing : Building; arrived : FerryBoatAction) {
        row(*f, landing)
        f.height_adjusted_ticks = uint8(0)
        let direction = int(f.direction)
        if (direction == DIR_NONE) {
            f.advance_action(int(arrived))
        } elif (direction == DIR_REROUTE) {
            f.route_remove()
        } elif (direction == DIR_CAN_NOT_REACH) {
            f.advance_action(int(FerryBoatAction.created))
        }
    }

    function is_other_crossing(partner : Building) : bool {
        let boat = partner.slot_figure(BuildingSlot.boat)
        return (boat != null && boat.figure_type == FigureType.ferry_boat
            && int(boat.action_state) == int(FerryBoatAction.going_to_destination))
    }

    function is_time_to_go(landing, partner : Building) : bool {
        let other_crossing = self.is_other_crossing(partner)
        let waiting = landing.queue_size
        if (waiting == 0) {
            return other_crossing
        }
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        return int(f.wait_ticks) > settings.departure_ticks || waiting >= settings.places || other_crossing
    }

    function action() {
        let state = int(f.action_state)
        if (state == ACTION_CORPSE) {
            return
        }
        var landing = f.home
        if (!landing.valid || landing.building_type != BuildingType.ferry) {
            self.kill()
            return
        }
        var partner = landing.ferry_partner()
        let staffed = landing.num_workers != 0 && partner != null && partner.num_workers != 0

        if (state == int(FerryBoatAction.waiting)) {
            if (!staffed) {
                self.kill()
            } elif (self.is_time_to_go(*landing, *partner)) {
                load_passengers(*f, *landing)
                self.sail_to(*partner)
                f.wait_ticks = int16(0)
            }
        } elif (state == int(FerryBoatAction.going_to_destination)) {
            self.sail(*landing, FerryBoatAction.at_destination)
        } elif (state == int(FerryBoatAction.returning)) {
            self.sail(*landing, FerryBoatAction.unload_home)
        } elif (state == int(FerryBoatAction.at_destination)) {
            if (partner != null) {
                land_passengers(*f, *partner)
            }
            f.advance_action(int(FerryBoatAction.load_away))
        } elif (state == int(FerryBoatAction.load_away)) {
            if (partner != null) {
                load_passengers(*f, *partner)
            }
            self.sail_home(*landing)
            f.wait_ticks = int16(0)
        } elif (state == int(FerryBoatAction.unload_home)) {
            land_passengers(*f, *landing)
            f.advance_action(int(FerryBoatAction.waiting))
            f.wait_ticks = int16(0)
        } elif (state == int(FerryBoatAction.created)) {
            if (partner != null && self.has_passengers()) {
                self.sail_to(*partner)
            } else {
                self.sail_home(*landing)
            }
            if (!staffed) {
                self.kill()
            }
        }
    }

    function animation() {
        let state = int(f.action_state)
        if (state == ACTION_CORPSE) {
            let frame = int(f.wait_ticks) - settings.sinking_ticks
            if (frame >= 0) {
                f.main_image_id = uint16(f.first_image("bubbles") + min(frame, settings.bubbles_frames - 1))
                f.clear_animation_base()
            } else {
                f.set_animation("death")
            }
            return
        }
        let sailing = state == int(FerryBoatAction.going_to_destination) || state == int(FerryBoatAction.returning)
        f.set_animation(sailing ? "swim" : "idle")
    }

    function image() {
        if (f.dying) {
            f.set_default_image()
        } else {
            let direction = int(f.direction)
            f.set_directed_image(direction < DIR_NONE ? direction : int(f.previous_tile_direction))
        }
    }

    function action_phrase() : string {
        let state = int(f.action_state)
        if (state == int(FerryBoatAction.created) || state == int(FerryBoatAction.load_away)) {
            return "ferry_boat_ready"
        } elif (state == int(FerryBoatAction.going_to_destination)) {
            return "ferry_boat_going"
        } elif (state == int(FerryBoatAction.at_destination) || state == int(FerryBoatAction.unload_home)) {
            return "ferry_boat_at_destination"
        } elif (state == int(FerryBoatAction.returning)) {
            return "ferry_boat_returning"
        } elif (state == int(FerryBoatAction.waiting)) {
            return "ferry_boat_waiting"
        }
        return ""
    }

    function phrase_key() : string {
        var keys : array<string>
        let key = self.action_phrase()
        keys.add_if(!empty(key), key)
        keys.add_city_phrases("ferry_boat")
        keys.add_if(empty(keys), "ferry_boat_ready")
        return keys.pick("")
    }
}

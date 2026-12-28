module fishing_boat

require service_walker
require figure_config
require figure_data
require scenery
require math
require game/buildings/building_data
require game/buildings/wharves

struct BoatConfig {
    launch_ticks : int = 50
    fishing_ticks : int = 200
    wait_per_missing_worker : int = 5
    full_crew : int = 102
    fishing_turn : int = 2
}

struct RemakeConfig {
    fish_per_trip : int = 50
    min_fishing_ticks : int = 50
    max_storage : int = 400
    full_load : int = 100
    retry_ticks : int = 60
    warning_pause : int = 30
    blocked_message_delay : int = 12
    max_wharf_distance : int = 9999
}

struct FishingBoatData {
    had_home : bool
    spare : uint8
    failed_x : int16
    failed_y : int16
    spot : Tile
}

let boat_settings = BoatConfig()
let remake = RemakeConfig()

function on_map(tile : Tile) : bool {
    let size = map_size()
    return tile.valid && tile.x < size.x && tile.y < size.y
}

struct Boat : ServiceWalker {
    d : FishingBoatData?

    function doing(action : FishingBoatAction) : bool {
        return int(f.action_state) == int(action)
    }

    function begin(action : FishingBoatAction) {
        f.advance_action(int(action))
    }

    function free_wharf() : Building? {
        return first_wharf($(var wharf : Building) : bool {
            return !wharf.has_figure(BuildingSlot.boat) || wharf.slot_holds(BuildingSlot.boat, *f)
        })
    }

    function sail_to(tile : Tile) {
        f.set_destination(tile)
        f.route_remove()
    }

    function head_to_dock(var wharf : Building?) {
        let dock = wharf.water_access_tile(0)
        self.begin(FishingBoatAction.going_to_wharf)
        f.set_source_tile(dock)
        self.sail_to(dock)
    }

    function sail() : int {
        f.move_ticks(1)
        f.height_adjusted_ticks = uint8(0)
        return int(f.direction)
    }

    function wait(ticks : int) : bool {
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) < ticks) {
            return false
        }
        f.wait_ticks = int16(0)
        return true
    }

    function moor() {
        self.begin(FishingBoatAction.at_wharf)
        f.wait_ticks = int16(0)
    }

    function return_with_fish() {
        self.begin(FishingBoatAction.returning_with_fish)
        self.sail_to(f.source_tile)
    }

    function sink() {
        f.home.forget_figure(*f)
        f.home_building_id = uint16(0)
        f.wait_ticks = int16(0)
        spawn_shipwreck(int2(f.tile.x, f.tile.y))
        f.kill()
    }
}

struct OriginalBoat : Boat {
    function launch(var wharf : Building?) {
        if (self.wait(boat_settings.launch_ticks)) {
            wharf.fill_slot(BuildingSlot.boat, *f)
            self.head_to_dock(wharf)
        }
    }

    function sail_to_spot() {
        let direction = self.sail()
        if (direction == DIR_NONE) {
            let other = f.other_fishing_tile()
            if (other.valid) {
                self.sail_to(other)
                f.direction = f.previous_tile_direction
            } else {
                self.begin(FishingBoatAction.fishing)
                f.wait_ticks = int16(0)
            }
        } elif (direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH) {
            f.set_damage(f.damage + 1)
            self.begin(FishingBoatAction.at_wharf)
            f.set_destination(f.source_tile)
        }
    }

    function sail_home() : bool {
        let direction = self.sail()
        if (direction == DIR_NONE) {
            self.moor()
            return true
        }
        if (direction == DIR_REROUTE) {
            f.route_remove()
        } elif (direction == DIR_CAN_NOT_REACH) {
            self.sink()
        }
        return false
    }

    function wait_for_crew(var wharf : Building?) {
        let crew = wharf.worker_percentage
        if (crew <= 0 || blood_river_active() || int(wharf.data(type<WharfData>).fish_caught) > 0) {
            return
        }
        if (self.wait(boat_settings.wait_per_missing_worker * (boat_settings.full_crew - crew))) {
            let spot = closest_fishing_point(f.tile, Tile())
            if (on_map(spot)) {
                self.begin(FishingBoatAction.going_to_fish)
                self.sail_to(spot)
            }
        }
    }

    function move_to_free_wharf() {
        var berth = self.free_wharf()
        if (berth == null) {
            self.sink()
            return
        }
        f.home_building_id = berth.id
        berth.fill_slot(BuildingSlot.boat, *f)
        self.head_to_dock(berth)
        self.sail_home()
    }

    function act() {
        var wharf = f.fishing_wharf
        if (wharf == null || !wharf.valid || f.worn_out) {
            self.sink()
            return
        }
        let state = int(f.action_state)
        if (state != int(FishingBoatAction.created) && !wharf.slot_holds(BuildingSlot.boat, *f)) {
            self.move_to_free_wharf()
            return
        }
        if (state == int(FishingBoatAction.created)) {
            self.launch(wharf)
        } elif (state == int(FishingBoatAction.going_to_fish)) {
            self.sail_to_spot()
        } elif (state == int(FishingBoatAction.fishing)) {
            if (self.wait(boat_settings.fishing_ticks)) {
                self.return_with_fish()
            }
        } elif (state == int(FishingBoatAction.going_to_wharf)) {
            self.sail_home()
        } elif (state == int(FishingBoatAction.at_wharf)) {
            self.wait_for_crew(wharf)
        } elif (state == int(FishingBoatAction.returning_with_fish)) {
            if (self.sail_home()) {
                wharf.figure_spawn_delay = 1
                var data = wharf.data(type<WharfData>)
                data.fish_caught = uint8(int(data.fish_caught) + 1)
            }
        } else {
            self.begin(FishingBoatAction.created)
        }
    }
}

struct RemakeBoat : Boat {
    function closest_wharf() : Building? {
        var closest = 0
        var nearest = remake.max_wharf_distance
        let from = f.tile
        each_building(BuildingType.fishing_wharf, $(var wharf : Building) {
            let distance = sqrt(float(from.distance_sq(wharf.water_access_tile(0))))
            if (distance < float(nearest)) {
                nearest = int(distance)
                closest = int(wharf.id)
            }
        })
        return building_at(closest)
    }

    function leave_without_home() {
        if (!self.doing(FishingBoatAction.return_to_random_wharf)) {
            var wharf = self.closest_wharf()
            if (wharf == null) {
                self.sink()
                return
            }
            f.set_destination_building(int(wharf.id))
            self.sail_to(wharf.water_access_tile(0))
            self.begin(FishingBoatAction.return_to_random_wharf)
            return
        }
        f.move_ticks(1)
        let direction = int(f.direction)
        if (direction == DIR_NONE || direction == DIR_CAN_NOT_REACH || direction == DIR_REROUTE) {
            f.poof()
        }
    }

    function launch(var wharf : Building?) {
        if (!self.wait(boat_settings.launch_ticks)) {
            return
        }
        var berth = self.free_wharf()
        if (berth != null) {
            wharf.forget_figure(*f)
            f.home_building_id = berth.id
            self.head_to_dock(berth)
            d.had_home = true
        }
    }

    function sail_to_spot() {
        if (f.do_goto(f.destination, int(TerrainUsage.any), -1, -1)) {
            self.begin(FishingBoatAction.fishing)
            f.direction = f.previous_tile_direction
            f.wait_ticks = int16(0)
        } elif (int(f.direction) == DIR_CAN_NOT_REACH) {
            d.failed_x = int16(f.destination.x)
            d.failed_y = int16(f.destination.y)
            d.spot = Tile()
            self.begin(FishingBoatAction.going_to_wharf)
            self.sail_to(f.source_tile)
        }
    }

    function sail_to_wharf() {
        if (f.do_goto(f.destination, int(TerrainUsage.any), -1, -1)) {
            self.moor()
        } elif (int(f.direction) == DIR_CAN_NOT_REACH) {
            post_delayed_message(MesageCategory.fishing_blocked, "message_fishing_boats_cant_navigate",
                remake.blocked_message_delay)
            f.poof()
        }
    }

    function choose_spot() : Tile {
        if (d.spot.valid && is_fishing_point(d.spot)) {
            return d.spot
        }
        var spot = closest_fishing_point(f.tile, Tile(int(d.failed_x), int(d.failed_y)))
        if (!spot.valid) {
            d.failed_x = int16(-1)
            d.failed_y = int16(-1)
            spot = closest_fishing_point(f.tile, Tile())
        }
        d.spot = spot
        return spot
    }

    function sail_out(spot : Tile) {
        self.begin(FishingBoatAction.going_to_fish)
        self.sail_to(spot)
    }

    function wait_for_crew(var wharf : Building?) {
        let crew = wharf.worker_percentage
        if (crew <= 0 || wharf.stored_resource(Resource.fish) >= remake.full_load) {
            return
        }
        let ticks = boat_settings.wait_per_missing_worker * (boat_settings.full_crew - crew)
        if (!self.wait(ticks)) {
            return
        }
        var data = wharf.data(type<WharfData>)
        let spot = self.choose_spot()
        if (on_map(spot)) {
            data.no_fishing_points_warning = uint8(0)
            self.sail_out(spot)
            return
        }
        f.wait_ticks = int16(max(0, ticks - remake.retry_ticks))
        if (int(data.no_fishing_points_warning) == 0) {
            send_city_warning("#no_fishing_points_available")
            data.no_fishing_points_warning = uint8(remake.warning_pause)
        } else {
            data.no_fishing_points_warning = uint8(int(data.no_fishing_points_warning) - 1)
        }
    }

    function unload(var wharf : Building?) {
        wharf.figure_spawn_delay = 1
        let amount = min(remake.fish_per_trip, remake.max_storage - wharf.stored_resource(Resource.fish))
        if (amount > 0) {
            wharf.store_resource(Resource.fish, amount)
        }
    }

    function sail_home(var wharf : Building?) {
        let direction = self.sail()
        if (direction == DIR_NONE) {
            self.moor()
            self.unload(wharf)
        } elif (direction == DIR_REROUTE) {
            f.route_remove()
        } elif (direction == DIR_CAN_NOT_REACH) {
            f.poof()
        }
    }

    function act() {
        var wharf = f.fishing_wharf
        if (wharf == null) {
            self.leave_without_home()
            return
        }
        let state = int(f.action_state)
        if (wharf.num_workers == 0 && state != int(FishingBoatAction.at_wharf)
                && state != int(FishingBoatAction.returning_with_fish)) {
            f.set_destination_building(int(wharf.id))
            self.sail_to(wharf.water_access_tile(0))
            self.begin(FishingBoatAction.returning_with_fish)
            return
        }
        if (state != int(FishingBoatAction.created) && !wharf.slot_holds(BuildingSlot.boat, *f)) {
            var berth = self.free_wharf()
            if (berth != null) {
                f.home_building_id = berth.id
                berth.fill_slot(BuildingSlot.boat, *f)
                self.head_to_dock(berth)
                d.had_home = true
                self.sail_to_wharf()
                return
            } elif (d.had_home) {
                self.begin(FishingBoatAction.find_random_wharf_for_return)
                return
            } else {
                f.poof()
            }
        }
        if (state == int(FishingBoatAction.created)) {
            self.launch(wharf)
        } elif (state == int(FishingBoatAction.find_random_wharf_for_return)) {
            let closest = self.closest_wharf()
            if (closest != null) {
                f.set_destination_building(int(closest.id))
                self.begin(FishingBoatAction.return_to_random_wharf)
            } else {
                f.poof()
            }
        } elif (state == int(FishingBoatAction.return_to_random_wharf)) {
            if (self.sail() == DIR_NONE) {
                f.poof()
            }
        } elif (state == int(FishingBoatAction.going_to_fish)) {
            self.sail_to_spot()
        } elif (state == int(FishingBoatAction.fishing)) {
            if (self.wait(max(boat_settings.fishing_ticks - wharf.worker_percentage, remake.min_fishing_ticks))) {
                self.return_with_fish()
            }
        } elif (state == int(FishingBoatAction.going_to_wharf)) {
            self.sail_to_wharf()
        } elif (state == int(FishingBoatAction.random_fpoint)) {
            f.wait_ticks = int16(0)
            let spot = random_fishing_point(f.tile)
            if (on_map(spot)) {
                self.sail_out(spot)
            }
        } elif (state == int(FishingBoatAction.at_wharf)) {
            self.wait_for_crew(wharf)
        } elif (state == int(FishingBoatAction.returning_with_fish)) {
            self.sail_home(wharf)
        }
    }
}

[figure(type=fishing_boat)]
struct FishingBoat : Boat {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 134; max_frames = 4; duration = 3 }
                Anim swim { pack = Pack.spr_main; id = 134; max_frames = 4; duration = 3 }
                Anim death { pack = Pack.spr_main; id = 136; max_frames = 8; loop = false }
                Anim work { pack = Pack.spr_main; id = 135; max_frames = 9; duration = 1 }
                Anim idle { pack = Pack.spr_main; id = 137; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.fishing_boat) }
            }

            sounds {
                Sound fishing_boat_ready { file = "fishing_e01.wav"; text = "#fishing_boat_ready" }
                Sound fishing_boat_going_to_fish { file = "fishing_e02.wav"; text = "#fishing_boat_going_to_fish" }
                Sound fishing_boat_fishing { file = "fishing_e03.wav"; text = "#fishing_boat_fishing" }
                Sound fishing_boat_going_to_wharf { file = "fishing_e01.wav"; text = "#fishing_boat_going_to_wharf" }
                Sound fishing_boat_at_wharf { file = "fishing_e01.wav"; text = "#fishing_boat_at_wharf" }
                Sound fishing_boat_returning_with_fish { file = "fishing_e02.wav"; text = "#fishing_boat_returning_with_fish" }
                Sound fishing_boat_looking_for_spot { file = "fishing_e02.wav"; text = "#fishing_boat_looking_for_spot" }
                Sound fishing_boat_disease_risk { file = "fishing_boat_disease_risk.wav"; text = "#fishing_boat_disease_risk" }
                Sound fishing_boat_no_food_in_city { file = "fishing_boat_no_food_in_city.wav"; text = "#fishing_boat_no_food_in_city" }
                Sound fishing_boat_city_have_no_army { file = "fishing_boat_city_have_no_army.wav"; text = "#fishing_boat_city_have_no_army" }
                Sound fishing_boat_need_workers { file = "fishing_boat_need_workers.wav"; text = "#fishing_boat_need_workers" }
                Sound fishing_boat_gods_are_angry { file = "fishing_boat_gods_are_angry.wav"; text = "#fishing_boat_gods_are_angry" }
                Sound fishing_boat_city_is_bad { file = "fishing_boat_city_is_bad.wav"; text = "#fishing_boat_city_is_bad" }
                Sound fishing_boat_much_unemployment { file = "fishing_boat_much_unemployment.wav"; text = "#fishing_boat_much_unemployment" }
                Sound fishing_boat_low_entertainment { file = "fishing_boat_low_entertainment.wav"; text = "#fishing_boat_low_entertainment" }
                Sound fishing_boat_city_is_good { file = "fishing_boat_city_is_good.wav"; text = "#fishing_boat_city_is_good" }
                Sound fishing_boat_city_is_amazing { file = "fishing_boat_city_is_amazing.wav"; text = "#fishing_boat_city_is_amazing" }
            }
        }
    }

    function create() {
        f.set_move_type(MOVE_WATER)
    }

    function destroy() {
        f.home.forget_figure(*f)
    }

    function action() {
        if (!f.alive) {
            return
        }
        if (fishing_boat_remake()) {
            var boat = RemakeBoat(f = f, d = d)
            boat.act()
        } else {
            var boat = OriginalBoat(f = f, d = d)
            boat.act()
        }
    }

    function kill() {
        if (f.alive) {
            self.sink()
        }
    }

    function animation() {
        let state = int(f.action_state)
        if (state == int(FishingBoatAction.fishing)) {
            f.set_animation("work")
        } elif (state == int(FishingBoatAction.created) || state == int(FishingBoatAction.at_wharf)) {
            f.set_animation("idle")
        } elif (state == ACTION_CORPSE) {
            f.set_animation("death")
        } else {
            f.set_animation("walk")
        }
    }

    function image() {
        let state = int(f.action_state)
        if (state == ACTION_CORPSE) {
            f.set_default_image()
            return
        }
        var direction = int(f.direction) < DIR_NONE ? int(f.direction) : int(f.previous_tile_direction)
        if (state == int(FishingBoatAction.fishing)) {
            direction -= boat_settings.fishing_turn
        }
        f.main_image_id = uint16(f.turned_image(direction))
    }

    function action_phrase() : string {
        if (self.doing(FishingBoatAction.created)) {
            return "fishing_boat_ready"
        } elif (self.doing(FishingBoatAction.going_to_fish)) {
            return "fishing_boat_going_to_fish"
        } elif (self.doing(FishingBoatAction.fishing)) {
            return "fishing_boat_fishing"
        } elif (self.doing(FishingBoatAction.going_to_wharf)) {
            return "fishing_boat_going_to_wharf"
        } elif (self.doing(FishingBoatAction.at_wharf)) {
            return "fishing_boat_at_wharf"
        } elif (self.doing(FishingBoatAction.returning_with_fish)) {
            return "fishing_boat_returning_with_fish"
        } elif (self.doing(FishingBoatAction.random_fpoint) || self.doing(FishingBoatAction.find_random_wharf_for_return)
                || self.doing(FishingBoatAction.return_to_random_wharf)) {
            return "fishing_boat_looking_for_spot"
        }
        return ""
    }

    function phrase_key() : string {
        let key = self.action_phrase()
        return empty(key) ? city_phrase("fishing_boat", "fishing_boat_ready") : key
    }
}

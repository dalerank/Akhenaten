module funeral_walker

require service_walker
require figure_data
require figure_config

enum Action {
    created = 0
    going_to_tomb = 1
    arrived = 2
    abort = 3
}

struct Config {
    entrance_near_radius : int = 2
    entrance_far_radius : int = 6
    tomb_radius : int = 8
    entry_radius : int = 4
    min_footprint : int = 3
}

struct FuneralData {
    tomb_id : uint16
}

let settings = Config()

function is_road(tile : Tile) : bool {
    return tile.valid && tile.has_terrain(TERRAIN_ROAD | TERRAIN_FERRY_ROUTE)
}

function road_near_entrance(tomb : Building) : Tile {
    let entrance = tomb.monument_access_point
    if (!entrance.valid || is_road(entrance)) {
        return entrance
    }
    let near = entrance.closest_road(settings.entrance_near_radius)
    return near.valid ? near : entrance.closest_road(settings.entrance_far_radius)
}

function tomb_road(tomb : Building) : Tile {
    let near = road_near_entrance(tomb)
    if (near.valid) {
        return near
    }
    if (tomb.has_road_access && is_road(tomb.road_access)) {
        return tomb.road_access
    }
    if (tomb.size >= settings.min_footprint) {
        let access = tomb.road_access_tile()
        if (access.valid) {
            return access
        }
    }
    return tomb.tile.closest_road(settings.tomb_radius)
}

function tomb_destination(var tomb : Building) : Tile {
    let road = tomb_road(tomb)
    if (road.valid) {
        return road
    }
    let entrance = tomb.monument_access_point
    if (entrance.valid) {
        return entrance
    }
    if (tomb.has_road_access && tomb.road_access.valid) {
        return tomb.road_access
    }
    let access = tomb.access_tile()
    return access.valid ? access : tomb.tile
}

function is_marching(action : int) : bool {
    return action == int(Action.created) || action == int(Action.going_to_tomb) || action == int(Action.arrived)
}

function is_lost(action : int) : bool {
    return !is_marching(action) && action != int(Action.abort) && action != ACTION_CORPSE
}

function mourns(var f : Figure; tomb_id : int) : bool {
    return int(f.destination_building_id) == tomb_id || int(data(f, type<FuneralData>).tomb_id) == tomb_id
}

function find_procession(tomb_id : int; lost : bool) : Figure? {
    for (id in range(1, MAX_FIGURES)) {
        var f = figure_at(id)
        if (f != null && f.figure_type == FigureType.funeral_walker && mourns(*f, tomb_id)) {
            let action = int(f.action_state)
            if (lost ? is_lost(action) : is_marching(action)) {
                return f
            }
        }
    }
    return null
}

function start_procession() : Figure? {
    let entry = city_entry_tile()
    if (!entry.valid) {
        return null
    }
    let road = entry.closest_road(settings.entry_radius)
    var f = figure_create(FigureType.funeral_walker, road.valid ? road : entry, DIR_TOP_RIGHT)
    return f.alive ? f : null
}

[script_call]
function spawn_funerals(ignore_road : bool) : int {
    if (!burial_provisions_complete()) {
        return 0
    }
    var first = 0
    var tomb_id = next_tomb_awaiting_funeral(0)
    while (tomb_id != 0) {
        let tomb & = unsafe(get_building(tomb_id))
        if (find_procession(tomb_id, false) == null && (ignore_road || tomb_road(tomb).valid)) {
            var f = find_procession(tomb_id, true)
            if (f == null) {
                f = start_procession()
            }
            if (f != null) {
                data(*f, type<FuneralData>).tomb_id = uint16(tomb_id)
                f.set_destination_building(tomb_id)
                f.advance_action(int(Action.created))
                if (first == 0) {
                    first = int(f.id)
                }
            }
        }
        tomb_id = next_tomb_awaiting_funeral(tomb_id)
    }
    return first
}

[script_call]
function tomb_has_road(id : int) : bool {
    var tomb = building_at(id)
    return tomb != null && is_road(tomb_destination(*tomb))
}

[script_call]
function funeral_day() {
    spawn_funerals(false)
}

[figure(type=funeral_walker)]
struct FuneralWalker : ServiceWalker {
    d : FuneralData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.any
            can_cross_ferry = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 116; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 117; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.funeral_walker) }
            }

            sounds {
                Sound funeral_walker_ready { file = "funeral_walker_ready.wav"; text = "#funeral_walker_ready" }
                Sound funeral_walker_going_to_tomb { file = "funeral_walker_going_to_tomb.wav"; text = "#funeral_walker_going_to_tomb" }
                Sound funeral_walker_arrived { file = "funeral_walker_arrived.wav"; text = "#funeral_walker_arrived" }
                Sound funeral_walker_lost_path { file = "funeral_walker_lost_path.wav"; text = "#funeral_walker_lost_path" }
                Sound funeral_walker_disease_risk { file = "funeral_walker_disease_risk.wav"; text = "#funeral_walker_disease_risk" }
                Sound funeral_walker_no_food_in_city { file = "funeral_walker_no_food_in_city.wav"; text = "#funeral_walker_no_food_in_city" }
                Sound funeral_walker_city_have_no_army { file = "funeral_walker_city_have_no_army.wav"; text = "#funeral_walker_city_have_no_army" }
                Sound funeral_walker_need_workers { file = "funeral_walker_need_workers.wav"; text = "#funeral_walker_need_workers" }
                Sound funeral_walker_gods_are_angry { file = "funeral_walker_gods_are_angry.wav"; text = "#funeral_walker_gods_are_angry" }
                Sound funeral_walker_city_is_bad { file = "funeral_walker_city_is_bad.wav"; text = "#funeral_walker_city_is_bad" }
                Sound funeral_walker_much_unemployment { file = "funeral_walker_much_unemployment.wav"; text = "#funeral_walker_much_unemployment" }
                Sound funeral_walker_low_entertainment { file = "funeral_walker_low_entertainment.wav"; text = "#funeral_walker_low_entertainment" }
                Sound funeral_walker_city_is_good { file = "funeral_walker_city_is_good.wav"; text = "#funeral_walker_city_is_good" }
                Sound funeral_walker_city_is_amazing { file = "funeral_walker_city_is_amazing.wav"; text = "#funeral_walker_city_is_amazing" }
            }
        }
    }

    function create() {
        f.roam_wander_freely = true
        f.set_move_type(MOVE_TERRAIN)
    }

    function post_load() {
        f.default_post_load()
        if (int(d.tomb_id) == 0) {
            d.tomb_id = f.destination_building_id
        } elif (int(f.destination_building_id) == 0) {
            f.destination_building_id = d.tomb_id
        }
        if (int(d.tomb_id) == 0) {
            return
        }
        if (is_lost(int(f.action_state))) {
            f.advance_action(int(Action.created))
        }
        var tomb = building_at(int(d.tomb_id))
        if (is_marching(int(f.action_state)) && tomb != null) {
            f.set_destination(tomb_destination(*tomb))
        }
    }

    function roaming() {
    }

    function target_tomb() : Building? {
        if (int(d.tomb_id) == 0) {
            d.tomb_id = f.destination_building_id
        }
        return building_at(int(d.tomb_id))
    }

    function set_off() {
        var tomb = self.target_tomb()
        if (tomb == null || !tomb.awaits_funeral) {
            f.poof()
            return
        }
        f.set_destination_building(int(tomb.id))
        f.set_destination(tomb_destination(*tomb))
        f.route_remove()
        f.advance_action(int(Action.going_to_tomb))
    }

    function arrive() {
        var tomb = self.target_tomb()
        if (tomb != null) {
            tomb.finish_funeral()
        }
        f.poof()
    }

    function walk() {
        if (self.target_tomb() == null) {
            f.poof()
            return
        }
        f.do_goto(f.destination, int(TerrainUsage.any), int(Action.arrived), int(Action.abort))
        let state = int(f.action_state)
        if (state == int(Action.arrived)) {
            self.arrive()
        } elif (state == int(Action.abort)) {
            f.poof()
        }
    }

    function action() {
        let state = int(f.action_state)
        if (state == int(Action.created)) {
            self.set_off()
        } elif (state == int(Action.going_to_tomb)) {
            self.walk()
        } elif (state == int(Action.arrived)) {
            self.arrive()
        } elif (state == int(Action.abort)) {
            f.poof()
        }
    }

    function animation() {
        f.set_animation(int(f.action_state) == ACTION_CORPSE ? "death" : "walk")
    }

    function action_phrase() : string {
        let state = int(f.action_state)
        if (state == int(Action.created)) {
            return "funeral_walker_ready"
        } elif (state == int(Action.going_to_tomb)) {
            return "funeral_walker_going_to_tomb"
        } elif (state == int(Action.arrived)) {
            return "funeral_walker_arrived"
        } elif (state == int(Action.abort)) {
            return "funeral_walker_lost_path"
        }
        return ""
    }

    function phrase_key() : string {
        let key = self.action_phrase()
        return empty(key) ? city_phrase("funeral_walker", "funeral_walker_ready") : key
    }
}

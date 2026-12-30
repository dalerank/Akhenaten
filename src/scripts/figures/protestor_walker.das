module protestor_walker

require malcontent
require walker_actions
require figure_config

enum Action {
    waiting = 8
    hunting = 9
}

struct Config {
    protest_ticks : int = 200
    start_ticks : int = 10
    road_radius : int = 2
    look_ticks : int = 40
    retry_wait_ticks : int = 32
    random_wait_ticks : int = 10
    speed_factor : int = 2
    catch_distance : int = 1
    search_distance : int = 10000
    happiness_loss : int = 15
}

struct Prey {
    figure_id : int
    building_id : int
    tile : Tile
}

let settings = Config()

function is_noble_house(var b : Building) : bool {
    return b.has_nobles && b.valid && b.house_population > 0
}

function harass(var house : Building) {
    house.house_happiness = max(0, house.house_happiness - settings.happiness_loss)
}

function living_noble(id : int) : Figure? {
    var f = figure_at(id)
    return f != null && f.figure_type == FigureType.nobles ? f : null
}

function scare(var noble : Figure) {
    noble.action_state = int16(int(NobleAction.returning))
    noble.route_remove()
    harass(*noble.home)
}

function create_protestor(var house : Building) : bool {
    city_sentiment().protesters++
    let road = house.closest_road(settings.road_radius)
    if (!road.valid) {
        return false
    }
    var f = figure_create(FigureType.protester, road, DIR_BOTTOM_LEFT)
    if (!f.alive) {
        return false
    }
    f.wait_ticks = int16(settings.start_ticks + (int(house.map_random_7bit) & 0xf))
    f.advance_action(int(Action.waiting))
    f.set_flag(FIGURE_FLAG_CRIMINAL, true)
    return true
}

struct NobleHunt {
    f : Figure?

    function closest_noble() : Prey {
        var prey : Prey
        var closest = settings.search_distance
        for (id in range(1, MAX_FIGURES)) {
            let noble = living_noble(id)
            if (noble != null) {
                let distance = f.tile.distance_to(noble.tile)
                if (distance < closest) {
                    closest = distance
                    prey = Prey(figure_id = id, tile = noble.tile)
                }
            }
        }
        return prey
    }

    function closest_noble_house() : Prey {
        var prey : Prey
        var closest = settings.search_distance
        each_building($(var b : Building) {
            if (is_noble_house(b)) {
                let road = b.road_access.valid ? b.road_access : b.tile
                let distance = f.tile.distance_to(road)
                if (distance < closest) {
                    closest = distance
                    prey = Prey(building_id = int(b.id), tile = road)
                }
            }
        })
        return prey
    }

    function look_for_prey() {
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) <= settings.look_ticks) {
            return
        }
        var prey = self.closest_noble()
        if (prey.figure_id == 0) {
            prey = self.closest_noble_house()
        }
        if (prey.figure_id == 0 && prey.building_id == 0) {
            f.poof()
            return
        }
        f.target_figure_id = uint16(prey.figure_id)
        f.set_destination_building(prey.building_id)
        f.set_destination(prey.tile)
        f.advance_action(int(Action.hunting))
        f.wait_ticks = int16(0)
        f.route_remove()
    }

    function lost_or_caught_noble() : bool {
        var noble = living_noble(int(f.target_figure_id))
        if (noble == null) {
            f.target_figure_id = uint16(0)
            f.advance_action(int(Action.waiting))
            f.wait_ticks = int16(settings.retry_wait_ticks)
            return true
        }
        f.set_destination(noble.tile)
        if (f.tile.distance_to(noble.tile) <= settings.catch_distance) {
            scare(*noble)
            f.poof()
            return true
        }
        return false
    }

    function reach_prey() {
        if (int(f.target_figure_id) > 0) {
            var noble = living_noble(int(f.target_figure_id))
            if (noble != null) {
                scare(*noble)
            }
        } elif (is_noble_house(*f.target_building)) {
            harass(*f.target_building)
        }
    }

    function chase() {
        if (int(f.target_figure_id) > 0 && self.lost_or_caught_noble()) {
            return
        }
        f.move_ticks(max(1, int(f.speed_multiplier)) * settings.speed_factor)
        let direction = int(f.direction)
        if (direction == DIR_NONE) {
            self.reach_prey()
            f.poof()
        } elif (direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH) {
            f.poof()
        }
    }

    function action() {
        f.set_flag(FIGURE_FLAG_CRIMINAL, true)
        let state = int(f.action_state)
        if (state == ACTION_CORPSE) {
            return
        } elif (state == int(Action.waiting)) {
            self.look_for_prey()
        } elif (state == int(Action.hunting)) {
            self.chase()
        } else {
            f.advance_action(int(Action.waiting))
            random_next()
            f.wait_ticks = int16((random_byte() & 0x7f) % settings.random_wait_ticks)
        }
    }
}

[figure(type=protester)]
struct ProtestorWalker : MalcontentWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.crime
            category = FigureCategory.criminal
            max_damage = 12
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 32; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 33; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.protester) }
            }

            sounds {
                Sound protestor_we_want_justice { file = "protestor_we_want_justice.wav"; text = "#protestor_we_want_justice" }
                Sound protestor_tax_too_high { file = "protestor_tax_too_high.wav"; text = "#protestor_tax_too_high" }
                Sound protestor_wages_too_low { file = "protestor_wages_too_low.wav"; text = "#protestor_wages_too_low" }
                Sound protestor_no_jobs { file = "protestor_no_jobs.wav"; text = "#protestor_no_jobs" }
                Sound protestor_no_food_in_city { file = "protestor_no_food_in_city.wav"; text = "#protestor_no_food_in_city" }
                Sound protestor_city_have_no_army { file = "protestor_city_have_no_army.wav"; text = "#protestor_city_have_no_army" }
                Sound protestor_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound protestor_gods_are_angry { file = "protestor_gods_are_angry.wav"; text = "#protestor_gods_are_angry" }
                Sound protestor_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound protestor_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound protestor_low_entertainment { file = "protestor_low_entertainment.wav"; text = "#protestor_low_entertainment" }
                Sound protestor_city_is_good { file = "protestor_city_is_good.wav"; text = "#protestor_city_is_good" }
                Sound protestor_city_is_amazing { file = "protestor_city_is_amazing.wav"; text = "#protestor_city_is_amazing" }
            }
        }
    }

    function protest() {
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) > settings.protest_ticks) {
            f.poof()
            f.set_animation_frame(0)
        }
    }

    function action() {
        if (game_feature("gameplay_change_protestor_hunt_nobles")) {
            var hunt = NobleHunt(f = f)
            hunt.action()
        } else {
            self.protest()
        }
    }

    function animation() {
        f.set_animation(int(f.action_state) == ACTION_CORPSE ? "death" : "walk")
    }

    function phrase_key() : string {
        let grievance = self.complaint("protestor")
        if (!empty(grievance)) {
            return grievance
        }
        var keys : array<string>
        keys.push("protestor_we_want_justice")
        self.add_gossip(keys, "protestor")
        return keys.pick("")
    }
}

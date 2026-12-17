module ostrich

require akhenaten
require math
require figure_data
require animal

enum Action {
    choose = 8
    move = 9
    walk = 10
    hunted = ACTION_HUNTED
    alert = 14
    alerted_by_mate = 15
    flee = 16
    stampede = 17
    rest = 18
    graze = 19
    spawned = 24
    corpse = ACTION_CORPSE
    at_rest = 196
}

struct Config {
    scared_ticks : int = 128
    rest_base_ticks : int = 150
    rest_random_ticks : int = 150
    no_tile_wait_ticks : int = 100
    dying_ticks : int = 500
    alert_ticks : int = 20
    death_frames : int = 8
}

let config = Config()

struct OstrichData {
    applied_damage : int8
    scared_ticks : uint8
}

function operator . action(f : Figure) : Action {
    return unsafe(reinterpret<Action>(int(f.action_state)))
}

function advance_action(var f : Figure; action : Action) {
    f.advance_action(int(action))
}

class Ostrich : Animal {
    d : OstrichData?

    function Ostrich(var fig : Figure) {
        f = unsafe(addr(fig))
        d = fig.data(type<OstrichData>)
    }

    function move_speed() : int {
        let speed = int(f.speed_multiplier)
        return speed == 0 ? 0 : max(1, speed)
    }

    function begin_choose() {
        f.advance_action(Action.choose)
    }

    function begin_rest_or_graze() {
        random_next()
        f.wait_ticks = int16(config.rest_base_ticks + random_byte() % max(1, config.rest_random_ticks))
        f.advance_action((random_byte() & 1) != 0 ? Action.rest : Action.graze)
    }

    function walk_near_destination() {
        let destination = f.herd_destination
        let home = f.herd_home
        let center = tile_valid(destination) ? destination : (tile_valid(home) ? home : f.tile)

        random_next()
        let first = random_byte() % HERD_LAYOUT_SPOTS
        for (i in range(HERD_LAYOUT_SPOTS)) {
            let t = center + herd_layout_offset((first + i) % HERD_LAYOUT_SPOTS)
            if (map_is_inside(t) && (map_terrain(t) & TERRAIN_IMPASSABLE_OSTRICH) == 0) {
                f.set_destination(t)
                f.route_remove()
                f.advance_action(Action.walk)
                return
            }
        }
        f.wait_ticks = int16(config.no_tile_wait_ticks)
    }

    function alert() {
        f.advance_action(Action.alert)
        f.wait_ticks = int16(config.alert_ticks)
    }

    function start_flee() {
        self.walk_near_destination()
        if (f.action == Action.walk) {
            f.advance_action(Action.flee)
        } else {
            self.alert()
        }
    }

    function keep_tile_direction() {
        f.direction = f.previous_tile_direction
    }

    function walk() {
        let speed = self.move_speed()
        if (speed <= 0) {
            return
        }
        f.move_ticks(speed)
        let direction = int(f.direction)
        if (direction == DIR_REROUTE) {
            f.route_remove()
            self.keep_tile_direction()
        } elif (direction == DIR_CAN_NOT_REACH) {
            self.keep_tile_direction()
            f.route_remove()
            self.begin_choose()
            f.wait_ticks = int16(int(f.index_in_formation) * 5)
        } elif (direction == DIR_NONE) {
            self.keep_tile_direction()
            self.begin_rest_or_graze()
        }
    }

    function flee() {
        let speed = self.move_speed()
        if (speed <= 0) {
            return
        }
        f.move_ticks(speed * 2)
        let direction = int(f.direction)
        if (direction == DIR_REROUTE) {
            f.route_remove()
            self.keep_tile_direction()
            self.alert()
        } elif (direction == DIR_CAN_NOT_REACH || direction == DIR_NONE) {
            self.keep_tile_direction()
            self.alert()
        }
    }

    function scare() {
        f.set_flag(FIGURE_FLAG_SCARED, true)
        d.scared_ticks = uint8(config.scared_ticks)
    }

    function override action() {
        city_add_animal()

        f.terrain_usage = uint8(TERRAIN_USAGE_ANIMAL)
        f.use_cross_country = false
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)

        if (int(d.scared_ticks) > 0) {
            d.scared_ticks = uint8(int(d.scared_ticks) - 1)
        }
        if (int(d.scared_ticks) == 0) {
            f.set_flag(FIGURE_FLAG_SCARED, false)
        }

        if (int(d.applied_damage) > 0) {
            d.applied_damage = int8(0)
            if (config.scared_ticks > 0) {
                self.scare()
            }
            self.start_flee()
            return
        }

        let state = f.action
        if (f.is_scared && state != Action.flee && state != Action.stampede && state != Action.walk
                && state != Action.hunted && state != Action.corpse) {
            self.start_flee()
            return
        }

        if (state == Action.corpse) {
            return
        } elif (state == Action.hunted) {
            if (int(f.wait_ticks) == 0) {
                f.play_die_sound()
            }
            f.wait_ticks = int16(int(f.wait_ticks) + 1)
            if (int(f.wait_ticks) > config.dying_ticks) {
                f.advance_action(Action.corpse)
            }
        } elif (state == Action.spawned) {
            f.wait_ticks = int16(int(f.wait_ticks) - 1)
            if (int(f.wait_ticks) < 1) {
                self.begin_choose()
            } else {
                f.set_flag(FIGURE_FLAG_INVISIBLE, true)
            }
        } elif (state == Action.choose) {
            self.begin_rest_or_graze()
        } elif (state == Action.rest) {
            f.wait_ticks = int16(max(int(f.wait_ticks) - 1, 0))
            if (int(f.wait_ticks) == 0) {
                self.walk_near_destination()
            }
        } elif (state == Action.graze || state == Action.at_rest) {
            f.wait_ticks = int16(int(f.wait_ticks) - 1)
            if (int(f.wait_ticks) <= 0) {
                f.advance_action(Action.rest)
            }
        } elif (state == Action.move || state == Action.walk) {
            self.walk()
        } elif (state == Action.alert || state == Action.alerted_by_mate) {
            if (!f.is_scared && int(f.wait_ticks) > 0) {
                f.wait_ticks = int16(int(f.wait_ticks) - 1)
                if (int(f.wait_ticks) < 1) {
                    self.begin_choose()
                }
            }
        } elif (state == Action.flee || state == Action.stampede) {
            self.flee()
        } else {
            self.begin_choose()
        }
    }

    function override animation() {
        let state = f.action
        if (state == Action.spawned) {
            return
        }
        if (state == Action.hunted || state == Action.corpse) {
            f.set_animation("death")
        } elif (state == Action.rest || state == Action.choose) {
            f.set_animation("idle")
        } elif (state == Action.graze || state == Action.at_rest) {
            f.set_animation("eating")
        } elif (state == Action.alert || state == Action.alerted_by_mate) {
            f.set_animation("eating")
            f.set_animation_frame(0)
        } else {
            f.set_animation("walk")
        }
    }

    function override image() {
        let state = f.action
        if (state == Action.spawned) {
            f.main_image_id = uint16(0)
            return
        }
        if (state != Action.hunted && state != Action.corpse) {
            f.set_default_image()
            return
        }
        let first = f.first_image("death")
        if (first <= 0) {
            return
        }
        let last = config.death_frames - 1
        let frame = state == Action.hunted ? min(int(f.wait_ticks), last) : last
        f.main_image_id = uint16(first + frame)
    }

    function override damaged(damage : int) {
        d.applied_damage = int8(int(d.applied_damage) + damage)
    }

    function override herd_moved() {
        self.begin_choose()
    }

    function override herd_rest() {
        self.begin_rest_or_graze()
    }

    function override herd_scare() {
        let state = f.action
        if (state == Action.hunted || state == Action.corpse || config.scared_ticks == 0) {
            return
        }
        self.scare()
        if (state != Action.flee && state != Action.stampede) {
            self.start_flee()
        }
    }

    function override move_to() {
        f.route_remove()
        f.advance_action(Action.walk)
    }
}

[es(type=ostrich, on=action)]
function act(var f : Figure) {
    new Ostrich(f).action()
}

[es(type=ostrich, on=animation)]
function animate(var f : Figure) {
    new Ostrich(f).animation()
}

[es(type=ostrich, on=image)]
function pick_image(var f : Figure) {
    new Ostrich(f).image()
}

[es(type=ostrich, on=damaged)]
function damaged(var f : Figure; damage : int) {
    new Ostrich(f).damaged(damage)
}

[es(type=ostrich, on=herd_moved)]
function herd_moved(var f : Figure) {
    new Ostrich(f).herd_moved()
}

[es(type=ostrich, on=herd_rest)]
function herd_rest(var f : Figure) {
    new Ostrich(f).herd_rest()
}

[es(type=ostrich, on=herd_scare)]
function herd_scare(var f : Figure) {
    new Ostrich(f).herd_scare()
}

[es(type=ostrich, on=move_to)]
function move_to(var f : Figure) {
    new Ostrich(f).move_to()
}

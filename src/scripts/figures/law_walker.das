module law_walker

require service_walker public
require figure_data public
require walker_actions public

struct LawWalkerConfig {
    home_road_radius : int = 2
    walk_frames : int = 12
}

let law_walker_settings = LawWalkerConfig()

struct LawWalkerData {
    wait_ticks_next_target : uint8
    walk_frame : uint8
}

function is_action(f : Figure; action : LawWalkerAction) : bool {
    return int(f.action_state) == int(action)
}

function advance_action(var f : Figure; action : LawWalkerAction) {
    f.advance_action(int(action))
}

struct LawWalker : HomeWalker {
    d : LawWalkerData?

    function acquire_attack() {
        f.set_flag(FIGURE_FLAG_IN_ATTACK, true)
    }

    function home_road() : Tile {
        return f.home.closest_road(law_walker_settings.home_road_radius)
    }

    function leave_home() {
        d.walk_frame = uint8(0)
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        if (int(f.wait_ticks) > 0) {
            return
        }
        if (!self.home_road().valid) {
            f.poof()
            return
        }
        f.advance_action(LawWalkerAction.roaming)
        f.roam_length = int16(0)
    }

    function return_home() {
        let road = self.home_road()
        if (!road.valid) {
            f.poof()
            return
        }
        f.advance_action(LawWalkerAction.returning)
        f.set_destination(road)
        f.route_remove()
    }

    function walk_home() {
        f.move_ticks(int(f.speed_multiplier))
        let direction = int(f.direction)
        if (direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH) {
            f.poof()
        } elif (direction == DIR_NONE) {
            f.advance_action(LawWalkerAction.entering_exiting)
            f.set_destination(f.home.tile)
            f.roam_length = int16(0)
        }
    }

    function on_walk_cycle(finished : bool) {
    }

    function on_attack_tick() {
    }

    function chase() {
        f.advance_action(LawWalkerAction.created)
    }

    function patrol() {
        f.terrain_usage = uint8(TerrainUsage.roads)
        let frame = int(d.walk_frame) + 1
        let finished = frame >= law_walker_settings.walk_frames
        d.walk_frame = uint8(finished ? 0 : frame)
        self.on_walk_cycle(finished)

        if (f.in_attack) {
            self.on_attack_tick()
            f.fight()
        } elif (f.is_action(LawWalkerAction.roaming)) {
            f.roam_length = int16(int(f.roam_length) + 1)
            if (int(f.roam_length) >= int(f.max_roam_length)) {
                self.return_home()
            }
            f.roam_ticks(int(f.speed_multiplier))
        } elif (f.is_action(LawWalkerAction.returning)) {
            self.walk_home()
        } elif (f.is_action(LawWalkerAction.entering_exiting)) {
            f.enter_home()
        } elif (f.is_action(LawWalkerAction.created)) {
            self.leave_home()
        } elif (f.is_action(LawWalkerAction.chase)) {
            self.chase()
        } elif (int(f.action_state) != ACTION_CORPSE) {
            f.advance_action(LawWalkerAction.created)
        }
    }

    function action() {
        self.patrol()
    }

    function animation() {
        f.set_default_animation()
        if (int(f.action_state) == ACTION_CORPSE) {
            f.set_animation("death")
        } else {
            f.set_animation(f.in_attack ? "attack" : "walk")
        }
    }
}

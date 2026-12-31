module native

require walker_actions
require figure_config

struct Config {
    roam_length : int = 800
    start_ticks : int = 10
    start_spread_mask : int = 3
}

let settings = Config()

[figure(type=indigenous_native)]
struct Native : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.native
            max_damage = 10
            max_roam_length = 800
            terrain_usage = TerrainUsage.any
            minimap_color = MinimapFigureColor.animal

            animations {
                Anim walk { pack = Pack.enemy_barbarian; id = 3; max_frames = 12 }
                Anim death { pack = Pack.enemy_barbarian; id = 4; max_frames = 8; loop = false }
                Anim attack { pack = Pack.enemy_barbarian; id = 5; max_frames = 12; loop = false }
                Anim cart { pack = Pack.spr_main; id = 52; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.indigenous_native) }
            }
        }
    }

    function set_hostile(hostile : bool) {
        f.set_flag(FIGURE_FLAG_ENEMY, hostile)
        f.set_flag(FIGURE_FLAG_FRIENDLY, !hostile)
    }

    function is_lost() : bool {
        return int(f.direction) == DIR_REROUTE || int(f.direction) == DIR_CAN_NOT_REACH
    }

    function has_arrived() : bool {
        return int(f.direction) == DIR_NONE
    }

    function go_to_meeting() {
        let meeting & = unsafe(get_building(int(f.home.native_meeting_center_id)))
        if (meeting.state != BuildingState.valid) {
            return
        }
        let place = meeting.adjacent_land_tile()
        if (place.valid) {
            f.action_state = int16(int(NativeAction.going_to_meeting))
            f.set_destination(place)
        }
    }

    function go_to_attack() {
        let party & = unsafe(get_formation(0))
        f.action_state = int16(int(NativeAction.attacking))
        f.set_destination(party.destination)
        f.set_destination_building(int(party.destination_building_id))
    }

    function wait_at_home() {
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) <= settings.start_ticks + (int(f.id) & settings.start_spread_mask)) {
            return
        }
        f.wait_ticks = int16(0)
        if (native_attack_active()) {
            self.go_to_attack()
        } else {
            self.go_to_meeting()
        }
        f.route_remove()
    }

    function attack() {
        f.terrain_usage = uint8(int(TerrainUsage.enemy))
        self.set_hostile(true)
        count_attacking_native()
        f.move_ticks(1)
        if (self.has_arrived() || self.is_lost()) {
            f.action_state = int16(int(NativeAction.created))
            self.set_hostile(false)
        }
    }

    function walk_to_meeting() {
        f.move_ticks(1)
        if (self.is_lost()) {
            f.poof()
        } elif (self.has_arrived()) {
            f.action_state = int16(int(NativeAction.returning))
            f.set_destination(f.source_tile)
        }
    }

    function walk_home() {
        f.move_ticks(1)
        if (self.has_arrived() || self.is_lost()) {
            f.poof()
        }
    }

    function action() {
        if (f.tile.has_terrain(TERRAIN_WATER) && f.tile.has_terrain(TERRAIN_FLOODPLAIN)) {
            f.poof()
            return
        }
        f.terrain_usage = uint8(int(TerrainUsage.any))
        f.use_cross_country = false
        f.max_roam_length = int16(settings.roam_length)
        if (f.home.state != BuildingState.valid || !f.home.slot_holds(BuildingSlot.service, *f)) {
            f.poof()
            return
        }
        if (f.in_attack) {
            f.fight()
            return
        }

        let state = int(f.action_state)
        if (state == ACTION_CORPSE) {
            return
        }
        if (state == int(NativeAction.attacking)) {
            self.attack()
        } elif (state == int(NativeAction.created)) {
            self.wait_at_home()
        } elif (state == int(NativeAction.going_to_meeting)) {
            self.walk_to_meeting()
        } elif (state == int(NativeAction.returning)) {
            self.walk_home()
        } else {
            f.action_state = int16(int(NativeAction.created))
        }
    }

    function animation() {
        if (int(f.action_state) == ACTION_CORPSE) {
            f.set_animation("death")
        } elif (f.in_attack || int(f.direction) == DIR_ATTACK) {
            f.set_animation("attack")
        } else {
            f.set_animation("walk")
        }
    }
}

[figure(type=native_trader)]
struct NativeTrader : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.native
            max_damage = 10

            animations {
                Anim walk { pack = Pack.spr_main; id = 45; max_frames = 12 }
                Anim body { pack = Pack.spr_main; id = 43 }
                Anim corpse { pack = Pack.spr_main; id = 44 }
                Anim cart { pack = Pack.spr_main; id = 52; max_frames = 1 }
            }
        }
    }
}

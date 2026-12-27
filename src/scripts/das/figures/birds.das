module birds

require figure_config
require grazing_animal

struct BirdsConfig {
    flock_ticks : int = 50
    ticks_per_frame : int = 2
}

let flight = BirdsConfig()

struct BirdsData {
    grazing : GrazingData
    flock_tick : uint8
}

[figure(type=birds)]
struct Birds : GrazingAnimal {
    override settings = GrazingConfig(death_frames = 25)
    flock : BirdsData?

    function config(var p : figure_static_params) {
        p {
            herd_size = 7
            category = FigureCategory.animal
            max_damage = 100
            terrain_usage = TerrainUsage.animal
            speed_mult = 1

            animations {
                Anim walk { pack = Pack.spr_main; id = 114; max_frames = 25 }
                Anim death { pack = Pack.spr_main; id = 115; max_frames = 25; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.birds) }
            }
        }
    }

    function herd_center() : Tile {
        let home = f.herd_home
        return home.valid ? home : f.tile
    }

    function begin_rest() {
        self.wait_for_rest()
        f.advance_action(Action.rest)
    }

    function start_flee() {
        self.walk_near_herd()
        f.advance_action(f.action == Action.walk ? Action.flee : Action.alert)
    }

    function idle() {
        if (f.action == Action.at_rest) {
            self.begin_choose()
            return
        }
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        if (int(f.wait_ticks) < 1) {
            self.walk_near_herd()
        }
    }

    function action() {
        let landed = f.action == Action.spawned
        let tick = int(flock.flock_tick) + 1
        flock.flock_tick = uint8(tick >= flight.flock_ticks ? 0 : tick)
        super.action()
        if (landed && f.action == Action.choose) {
            flock.flock_tick = uint8(0)
        }
    }

    function animation() {
        let state = f.action
        if (state == Action.spawned) {
            return
        }
        f.set_animation(state == Action.hunted || state == Action.corpse ? "death" : "walk")
    }

    function image() {
        let state = f.action
        if (state == Action.spawned) {
            f.main_image_id = uint16(0)
        } elif (state == Action.hunted || state == Action.corpse) {
            let first = f.first_image("death")
            let frame = int(f.wait_ticks)
            f.main_image_id = uint16(first > 0 && frame < settings.death_frames ? first + frame : 0)
        } else {
            let first = f.first_image("walk")
            if (first > 0) {
                f.main_image_id = uint16(first + int(flock.flock_tick) / flight.ticks_per_frame)
            }
        }
    }
}

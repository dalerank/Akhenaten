module ballista

require figure_config
require figure_data
require walker_actions

struct Config {
    drawn_height : int = 45
    height_ticks : int = 10
    look_ticks : int = 20
    aim_ticks : int = 10
    reload_ticks : int = 23
    default_range : int = 15
    images_per_step : int = 8
    crew_corner : int2[4] = fixed_array(int2(0, 0), int2(1, 0), int2(1, 1), int2(0, 1))
}

struct BallistaData {
    shooting : uint8
}

let settings = Config()

[figure(type=ballista)]
struct Ballista : FigureRecord {
    d : BallistaData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 100
            missile_delay = 100
            missile_range = 15
            terrain_usage = TerrainUsage.walls
            minimap_color = MinimapFigureColor.animal

            animations {
                Anim walk { pack = Pack.spr_ambient; id = 17; max_frames = 8 }
                Anim fire { pack = Pack.spr_ambient; id = 19; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.ballista) }
            }
        }
    }

    function has_crew() : bool {
        let tower = f.home
        return (tower.state == BuildingState.valid && tower.slot_holds(BuildingSlot.ballista, *f)
            && tower.num_workers > 0 && tower.has_figure(BuildingSlot.service))
    }

    function stand_on_tower() {
        let corner = settings.crew_corner[camera_orientation() / 2]
        let tower = f.home.tile
        f.stand_at(Tile(tower.x + corner.x, tower.y + corner.y))
    }

    function find_target() : Tile {
        let reach = int(f.params().missile_range)
        return f.missile_target(reach > 0 ? reach : settings.default_range)
    }

    function look_for_target(delay : int) {
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) <= settings.look_ticks) {
            return
        }
        f.wait_ticks = int16(0)
        if (self.find_target().valid) {
            f.action_state = int16(int(BallistaAction.firing))
            f.wait_ticks_missile = uint8(delay)
        }
    }

    function shoot(delay : int) {
        f.wait_ticks_missile = uint8(int(f.wait_ticks_missile) + 1)
        if (int(f.wait_ticks_missile) <= delay) {
            return
        }
        d.shooting = uint8(1)
        let target = self.find_target()
        if (!target.valid) {
            f.action_state = int16(int(BallistaAction.looking))
            return
        }
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        f.direction = uint8(throw_direction(f.tile, target))
        if (int(f.wait_ticks) == settings.aim_ticks) {
            f.fire_missile(target, FigureType.javelin)
        } elif (int(f.wait_ticks) > settings.reload_ticks) {
            f.wait_ticks = int16(0)
            f.wait_ticks_missile = uint8(0)
        }
    }

    function action() {
        d.shooting = uint8(0)
        f.terrain_usage = uint8(int(TerrainUsage.walls))
        f.use_cross_country = false
        f.height_adjusted_ticks = uint8(settings.height_ticks)
        f.current_height = settings.drawn_height
        if (!self.has_crew()) {
            f.poof()
            return
        }
        self.stand_on_tower()

        let delay = int(f.params().missile_delay)
        let state = int(f.action_state)
        if (state == ACTION_CORPSE) {
            f.poof()
        } elif (state == int(BallistaAction.looking)) {
            self.look_for_target(delay)
        } elif (state == int(BallistaAction.firing)) {
            self.shoot(delay)
        } else {
            f.action_state = int16(int(BallistaAction.looking))
        }
    }

    function animation() {
        let direction = (f.image_direction + 8) % 8
        let shooting = int(f.action_state) == int(BallistaAction.firing) && int(d.shooting) != 0
        let step = shooting ? int(f.wait_ticks) / 2 : 0
        let first = f.first_image(shooting ? "fire" : "walk")
        f.main_image_id = uint16(first + step * settings.images_per_step + direction)
    }
}

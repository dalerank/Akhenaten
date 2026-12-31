module tower_sentry_walker

require guard
require figure_config
require figure_data
require walker_actions

struct Config {
    max_roam_length : int = 800
    look_ticks : int = 40
    rest_ticks : int = 40
    missile_range : int = 10
    ferry_wait_ticks : int = 100
    tile_ticks : int = 15

    lifted_ticks : int = 10
    wall_height : int = 18
    gatehouse_ticks : int = 24

    far_patrol : int = 8
    near_patrol : int = 3
    wall_search_radius : int = 6
    lost_search_radius : int = 2
    collapse_radius : int = 1
    patrol_side : int2[4] = fixed_array(int2(0, -1), int2(1, 0), int2(0, 1), int2(-1, 0))
}

struct SentryData {
    ticks_since_look : uint8
}

let settings = Config()

function is_action(f : Figure; action : TowerSentryAction) : bool {
    return int(f.action_state) == int(action)
}

function advance_action(var f : Figure; action : TowerSentryAction) {
    f.advance_action(int(action))
}

function put_back_on_wall(var f : Figure) {
    let wall = wall_near(f.tile.x, f.tile.y, settings.lost_search_radius)
    if (wall.valid) {
        f.route_remove()
        f.progress_on_tile = uint8(1)
        f.stand_at(wall)
        f.set_tile(wall)
        f.action_state = int16(int(TowerSentryAction.returning))
        f.set_destination(f.source_tile)
    } else {
        let tower = f.home.tile
        f.set_source_tile(tower)
        f.stand_at(tower)
        f.action_state = int16(int(TowerSentryAction.at_rest))
        f.route_remove()
    }
}

function each_sentry(blk : block<(var f : Figure) : void>) {
    var id = next_figure(0)
    while (id != 0) {
        var f & = unsafe(figure_record(id))
        if (f.figure_type == FigureType.tower_sentry) {
            invoke(blk, f)
        }
        id = next_figure(id)
    }
}

[script_call]
function reroute_tower_sentries() {
    each_sentry($(var f : Figure) {
        if (!f.tile.wall_passable) {
            put_back_on_wall(f)
        }
    })
}

[script_call]
function kill_tower_sentries_at(at : int2) {
    each_sentry($(var f : Figure) {
        if (!figure_view(int(f.id)).dead && f.tile.distance_to(Tile(at.x, at.y)) <= settings.collapse_radius) {
            f.poof()
        }
    })
}

[figure(type=tower_sentry)]
struct TowerSentryWalker : GuardWalker {
    d : SentryData?

    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.crime
            category = FigureCategory.armed
            max_damage = 40
            attack_value = 6
            is_soldier = true
            terrain_usage = TerrainUsage.walls
            max_roam_length = settings.max_roam_length
            missile_delay = 40
            missile_attack_value = 6
            boards_ferry = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 54; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 55; max_frames = 8; loop = false }
                Anim fire { pack = Pack.spr_main; id = 56; max_frames = 12 }
                Anim attack { pack = Pack.spr_main; id = 197; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.tower_sentry) }
            }

            sounds {
                Sound tower_sentry_no_enemies_sighted { file = "guard_e01.wav"; text = "#tower_sentry_no_enemies_sighted" }
                Sound tower_sentry_ready_approaching_enemy { file = "guard_e02.wav"; text = "#tower_sentry_ready_approaching_enemy" }
                Sound tower_sentry_no_trouble_defeating_army { file = "guard_e03.wav"; text = "#tower_sentry_no_trouble_defeating_army" }
                Sound tower_sentry_enemy_is_fierce { file = "guard_e04.wav"; text = "#tower_sentry_enemy_is_fierce" }
                Sound tower_sentry_disease_risk { file = "tower_sentry_disease_risk.wav"; text = "#tower_sentry_disease_risk" }
                Sound tower_sentry_no_food_in_city { file = "tower_sentry_no_food_in_city.wav"; text = "#tower_sentry_no_food_in_city" }
                Sound tower_sentry_need_workers { file = "tower_sentry_need_workers.wav"; text = "#tower_sentry_need_workers" }
                Sound tower_sentry_gods_are_angry { file = "tower_sentry_gods_are_angry.wav"; text = "#tower_sentry_gods_are_angry" }
                Sound tower_sentry_city_is_bad { file = "tower_sentry_city_is_bad.wav"; text = "#tower_sentry_city_is_bad" }
                Sound tower_sentry_much_unemployment { file = "tower_sentry_much_unemployment.wav"; text = "#tower_sentry_much_unemployment" }
                Sound tower_sentry_low_entertainment { file = "tower_sentry_low_entertainment.wav"; text = "#tower_sentry_low_entertainment" }
                Sound tower_sentry_city_is_good { file = "tower_sentry_city_is_good.wav"; text = "#tower_sentry_city_is_good" }
                Sound tower_sentry_city_is_amazing { file = "tower_sentry_city_is_amazing.wav"; text = "#tower_sentry_city_is_amazing" }
            }
        }
    }

    function on_duty() : bool {
        let tower = f.home
        return tower.state == BuildingState.valid && tower.slot_holds(BuildingSlot.service, *f)
    }

    function is_travelling() : bool {
        return (f.is_action(TowerSentryAction.going_to_tower) || f.is_action(TowerSentryAction.on_ferry)
            || f.is_action(TowerSentryAction.wait_for_ferry))
    }

    function look_for_target() {
        if (enemy_formations() <= 0 || f.in_attack || int(f.action_state) == ACTION_CORPSE
            || int(f.in_building_wait_ticks) != 0 || self.is_travelling()) {
            return
        }
        d.ticks_since_look = uint8(int(d.ticks_since_look) + 1)
        if (int(d.ticks_since_look) < settings.look_ticks) {
            return
        }
        d.ticks_since_look = uint8(0)
        if (f.missile_target(settings.missile_range).valid) {
            f.action_state = int16(int(TowerSentryAction.firing))
            f.set_destination(f.tile)
        }
    }

    function wall_towards_patrol_side(distance : int) : Tile {
        let side = settings.patrol_side[f.home.roam_direction / 2]
        let tower = f.home.tile
        return wall_near(tower.x + side.x * distance, tower.y + side.y * distance, settings.wall_search_radius)
    }

    function turn_patrol_side() {
        f.home.roam_direction = (f.home.roam_direction + 2) % 8
    }

    function choose_patrol_goal() : Tile {
        let far = self.wall_towards_patrol_side(settings.far_patrol)
        if (far.valid) {
            self.turn_patrol_side()
            return far
        }
        for (_ in 0..4) {
            let near = self.wall_towards_patrol_side(settings.near_patrol)
            self.turn_patrol_side()
            if (near.valid) {
                return near
            }
        }
        return Tile()
    }

    function rest() {
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) <= settings.rest_ticks) {
            return
        }
        f.wait_ticks = int16(0)
        let goal = self.choose_patrol_goal()
        if (goal.valid) {
            f.advance_action(TowerSentryAction.patrolling)
            f.set_destination(goal)
            f.route_remove()
        }
    }

    function return_to_tower() {
        f.advance_action(TowerSentryAction.returning)
        f.set_destination(f.source_tile)
        f.route_remove()
    }

    function is_lost() : bool {
        let direction = int(f.direction)
        return direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH
    }

    function patrol() {
        f.move_ticks(1)
        if (int(f.direction) == DIR_NONE) {
            self.return_to_tower()
        } elif (self.is_lost()) {
            f.advance_action(TowerSentryAction.at_rest)
        }
    }

    function finish_step() {
        f.progress_on_tile = uint8(int(f.progress_on_tile) + 1)
        if (int(f.progress_on_tile) < settings.tile_ticks) {
            f.advance_tick()
        } else {
            f.progress_on_tile = uint8(settings.tile_ticks)
        }
    }

    function shoot() {
        self.finish_step()
        f.wait_ticks_missile = uint8(int(f.wait_ticks_missile) + 1)
        if (int(f.wait_ticks_missile) <= int(f.params().missile_delay)) {
            return
        }
        let target = f.missile_target(settings.missile_range)
        if (target.valid) {
            f.play_attack_sound()
            f.direction = uint8(throw_direction(f.tile, target))
            f.wait_ticks_missile = uint8(0)
            f.fire_missile(target, FigureType.javelin)
        } else {
            self.return_to_tower()
        }
    }

    function walk_back() {
        f.move_ticks(1)
        if (int(f.direction) == DIR_NONE) {
            f.advance_action(TowerSentryAction.at_rest)
        } elif (self.is_lost()) {
            f.poof()
        }
    }

    function walk_to_tower() {
        let prefers_roads = game_feature.gameplay_change_tower_sentries_go_offroad
        f.terrain_usage = uint8(int(prefers_roads ? TerrainUsage.prefer_roads : TerrainUsage.any))
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        f.height_adjusted_ticks = uint8(0)
        f.move_ticks(1)
        if (int(f.direction) == DIR_NONE) {
            f.set_source_tile(f.home.tile)
            f.stand_at(f.home.tile)
            f.advance_action(TowerSentryAction.at_rest)
            f.route_remove()
        } elif (self.is_lost()) {
            f.poof()
        }
    }

    function wait_for_ferry() {
        f.terrain_usage = uint8(int(TerrainUsage.any))
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) > settings.ferry_wait_ticks) {
            f.wait_ticks = int16(0)
            if (!f.is_queued_for_ferry) {
                f.poof()
            }
        }
    }

    function climb() {
        if (f.tile.has_terrain(TERRAIN_WALL)) {
            f.current_height = settings.wall_height
        } elif (f.tile.has_terrain(TERRAIN_GATEHOUSE)) {
            f.in_building_wait_ticks = uint8(settings.gatehouse_ticks)
        } elif (!self.is_travelling()) {
            f.poof()
        }
        if (int(f.in_building_wait_ticks) != 0) {
            f.in_building_wait_ticks = uint8(int(f.in_building_wait_ticks) - 1)
            f.height_adjusted_ticks = uint8(0)
        }
    }

    function before_action() {
        if (!self.on_duty()) {
            f.poof()
        }
    }

    function action() {
        f.terrain_usage = uint8(int(TerrainUsage.walls))
        f.use_cross_country = false
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        f.height_adjusted_ticks = uint8(settings.lifted_ticks)
        f.max_roam_length = int16(settings.max_roam_length)
        if (!self.on_duty()) {
            f.poof()
            return
        }

        self.look_for_target()
        if (f.is_action(TowerSentryAction.attack)) {
            f.play_attack_sound()
            f.fight()
        } elif (f.is_action(TowerSentryAction.at_rest)) {
            self.rest()
        } elif (f.is_action(TowerSentryAction.patrolling)) {
            self.patrol()
        } elif (f.is_action(TowerSentryAction.firing)) {
            self.shoot()
        } elif (f.is_action(TowerSentryAction.returning)) {
            self.walk_back()
        } elif (f.is_action(TowerSentryAction.going_to_tower)) {
            self.walk_to_tower()
        } elif (f.is_action(TowerSentryAction.on_ferry)) {
            f.terrain_usage = uint8(int(TerrainUsage.any))
        } elif (f.is_action(TowerSentryAction.wait_for_ferry)) {
            self.wait_for_ferry()
        } elif (int(f.action_state) != ACTION_CORPSE) {
            f.advance_action(TowerSentryAction.at_rest)
        }
        self.climb()
    }

    function animation() {
        if (int(f.action_state) == ACTION_CORPSE) {
            f.set_animation("death")
        } elif (f.is_action(TowerSentryAction.firing)) {
            f.set_animation("fire")
        } elif (f.is_action(TowerSentryAction.attack) || f.in_attack) {
            f.set_animation("attack")
        } elif (!f.is_action(TowerSentryAction.on_ferry)) {
            f.set_animation("walk")
        }
    }

    function phrase_key() : string {
        if (f.is_action(TowerSentryAction.attack) || f.is_action(TowerSentryAction.firing)) {
            return "tower_sentry_ready_approaching_enemy"
        }
        return self.guard_phrase("tower_sentry")
    }
}

module hunter_walker

require gatherer
require figure_config

struct Config {
    attack_distance : int = 3
    shoot_tick : int = 9
    shoot_timeout : int = 300
    retry_ticks : int = 20
    out_of_range_ticks : int = 12
    stuck_ticks : int = 60
    scare_radius : int = 16
    max_prey_considered : int = 30
    meat_load : int = 100
}

let settings = Config()

function hunter_config(var p : figure_static_params) {
    p {
        category = FigureCategory.armed
        max_damage = 30
        attack_value = 4
        missile_attack_value = 4
        terrain_usage = TerrainUsage.prefer_roads
        record_path = true

        animations {
            Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.ostrich_hunter) }
        }
    }
}

function advance_action(var f : Figure; action : OstrichHunterAction) {
    f.advance_action(int(action))
}

function is_action(f : Figure; action : OstrichHunterAction) : bool {
    return int(f.action_state) == int(action)
}

function is_hunter(f : Figure) : bool {
    let kind = f.figure_type
    return kind == FigureType.antelope_hunter || kind == FigureType.ostrich_hunter || kind == FigureType.birds_hunter
}

function carries_prey(f : Figure) : bool {
    return (f.is_action(OstrichHunterAction.move_packed) || f.is_action(OstrichHunterAction.move_random_packed)
        || f.is_action(OstrichHunterAction.look_random_packed))
}

function go_to_prey(var f : Figure; prey_id : int) {
    f.advance_action(OstrichHunterAction.going_to_pickup_point)
    scare_herds(figure_view(prey_id).tile, settings.scare_radius)
}

[script_call]
function hunter_spear_hit(hunter_id, prey_id : int) {
    var hunter & = unsafe(get_figure(hunter_id))
    if (!hunter.is_hunter()) {
        return
    }
    hunter.target_figure_id = uint16(prey_id)
    hunter.set_destination(figure_view(prey_id).tile)
    hunter.go_to_prey(prey_id)
}

[script_call]
function hunter_spear_miss(hunter_id : int) {
    var hunter & = unsafe(get_figure(hunter_id))
    if (!hunter.is_hunter() || hunter.carries_prey() || hunter.is_action(OstrichHunterAction.going_to_pickup_point)
            || hunter.is_action(OstrichHunterAction.pickup_animal) || hunter.is_action(OstrichHunterAction.unloading)) {
        return
    }
    let prey_id = int(hunter.target_figure_id)
    if (prey_id != 0 && prey_is_downed(prey_id)) {
        hunter.advance_action(OstrichHunterAction.going_to_pickup_point)
        return
    }
    hunter.wait_ticks = int16(0)
    hunter.advance_action(OstrichHunterAction.recalculate)
}

struct HunterWalker : Gatherer {
    function prey_type() : FigureType {
        return FigureType.none
    }

    function forget_lost_prey() {
        let prey = figure_view(int(f.target_figure_id))
        if (prey == null || prey.valid && prey.figure_type == self.prey_type()) {
            return
        }
        if (prey.valid && prey.targeted_by_figure_id == int(f.id)) {
            set_targeted_by(prey.id, 0)
        }
        f.target_figure_id = uint16(0)
    }

    function stands_still() : bool {
        return (f.is_action(OstrichHunterAction.wait_for_action) || f.is_action(OstrichHunterAction.hunt)
            || f.is_action(OstrichHunterAction.pickup_animal) || f.is_action(OstrichHunterAction.unloading))
    }

    function unload_or_look_around() {
        f.advance_action(f.home.touches(f.tile) ? OstrichHunterAction.unloading : OstrichHunterAction.look_random_packed)
    }

    function get_unstuck() {
        if (self.stands_still() || f.tile != f.previous_tile) {
            f.movement_ticks_watchdog = uint8(0)
            return
        }
        f.movement_ticks_watchdog = uint8(int(f.movement_ticks_watchdog) + 1)
        if (int(f.movement_ticks_watchdog) <= settings.stuck_ticks) {
            return
        }
        f.movement_ticks_watchdog = uint8(0)
        f.route_remove()
        if (f.carries_prey()) {
            self.unload_or_look_around()
        } elif (!f.is_action(OstrichHunterAction.going_to_pickup_point) || int(f.target_figure_id) == 0) {
            f.advance_action(OstrichHunterAction.recalculate)
        }
    }

    function may_hunt(prey_id : int) : bool {
        let hunter_id = figure_view(prey_id).targeted_by_figure_id
        return (!prey_is_downed(prey_id) && (hunter_id == 0 || hunter_id == int(f.id) || !figure_view(hunter_id).valid
            || get_figure(hunter_id).home.id == f.home.id))
    }

    function find_prey() {
        f.route_remove()
        let prey_id = f.closest_by_land(self.prey_type(), settings.max_prey_considered, $(id : int) {
            return self.may_hunt(id)
        })
        f.target_figure_id = uint16(prey_id)
        set_targeted_by(prey_id, int(f.id))
        f.advance_action(prey_id != 0 ? OstrichHunterAction.chase_prey : OstrichHunterAction.return_home)
    }

    function wait_for_prey(prey_id : int) {
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        if (int(f.wait_ticks) <= 0) {
            f.advance_action(prey_id != 0 ? OstrichHunterAction.chase_prey : OstrichHunterAction.recalculate)
        }
    }

    function in_range(prey : FigureView) : bool {
        let offset = f.tile - prey.tile
        return max(abs(offset.x), abs(offset.y)) < settings.attack_distance
    }

    function chase(prey : FigureView) {
        if (self.in_range(prey) || f.do_goto(prey.tile, int(TerrainUsage.prefer_roads), int(OstrichHunterAction.hunt),
                int(OstrichHunterAction.recalculate))) {
            f.wait_ticks = int16(0)
            f.direction = uint8(throw_direction(f.tile, prey.tile))
            f.advance_action(OstrichHunterAction.hunt)
        } elif (int(f.direction) == DIR_REROUTE) {
            f.target_figure_id = uint16(0)
            f.wait_ticks = int16(settings.retry_ticks)
            f.advance_action(OstrichHunterAction.wait_for_action)
        }
    }

    function shoot(prey : FigureView) {
        if (!self.in_range(prey)) {
            f.wait_ticks = int16(settings.out_of_range_ticks)
            f.advance_action(OstrichHunterAction.wait_for_action)
            return
        }
        if (int(f.wait_ticks) == settings.shoot_tick) {
            f.throw_spear(prey.tile, FigureType.hunter_spear)
        }
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) > settings.shoot_timeout) {
            f.advance_action(OstrichHunterAction.recalculate)
        }
    }

    function pick_up(prey_id : int) {
        if (prey_id != 0) {
            get_figure(prey_id).poof()
        }
        f.target_figure_id = uint16(0)
        if (f.animation_finished) {
            f.set_load(Resource.gamemeat, settings.meat_load)
            f.say("")
            f.advance_action(OstrichHunterAction.move_packed)
        }
    }

    function look_around() {
        let tile = f.free_tile_around(int(TerrainUsage.prefer_roads))
        if (!tile.valid) {
            f.advance_action(OstrichHunterAction.move_packed)
            return
        }
        f.advance_action(OstrichHunterAction.move_random_packed)
        f.set_destination(tile)
    }

    function unload() {
        if (f.animation_finished) {
            f.home.store_resource(Resource.gamemeat, settings.meat_load)
            f.set_load(Resource.none, 0)
            f.hand_path_to_home()
            f.poof()
        }
    }

    function action() {
        self.forget_lost_prey()
        self.get_unstuck()
        let prey_id = int(f.target_figure_id)
        let waits = f.is_action(OstrichHunterAction.wait_for_action)
        let chases = f.is_action(OstrichHunterAction.chase_prey)
        let shoots = f.is_action(OstrichHunterAction.hunt)
        let fetches = f.is_action(OstrichHunterAction.going_to_pickup_point)
        if ((waits || chases || shoots) && prey_id != 0 && prey_is_downed(prey_id)) {
            f.go_to_prey(prey_id)
        } elif (waits) {
            self.wait_for_prey(prey_id)
        } elif ((chases || shoots || fetches) && prey_id == 0) {
            f.advance_action(OstrichHunterAction.recalculate)
        } elif (chases) {
            self.chase(*figure_view(prey_id))
        } elif (shoots) {
            self.shoot(*figure_view(prey_id))
        } elif (fetches) {
            f.do_goto(figure_view(prey_id).tile, int(TerrainUsage.prefer_roads), int(OstrichHunterAction.pickup_animal),
                int(OstrichHunterAction.going_to_pickup_point))
        } elif (f.is_action(OstrichHunterAction.recalculate)) {
            self.find_prey()
        } elif (f.is_action(OstrichHunterAction.return_home)) {
            f.return_home(TerrainUsage.prefer_roads, -1)
        } elif (f.is_action(OstrichHunterAction.pickup_animal)) {
            self.pick_up(prey_id)
        } elif (f.is_action(OstrichHunterAction.move_packed)) {
            if (!f.return_home(TerrainUsage.prefer_roads, int(OstrichHunterAction.unloading))
                    && int(f.direction) == DIR_REROUTE) {
                self.unload_or_look_around()
            }
        } elif (f.is_action(OstrichHunterAction.look_random_packed)) {
            self.look_around()
        } elif (f.is_action(OstrichHunterAction.move_random_packed)) {
            f.do_goto(f.destination, int(TerrainUsage.prefer_roads), int(OstrichHunterAction.move_packed),
                int(OstrichHunterAction.move_packed))
        } elif (f.is_action(OstrichHunterAction.unloading)) {
            self.unload()
        }
    }

    function animation() {
        if (f.is_action(OstrichHunterAction.chase_prey) || f.is_action(OstrichHunterAction.going_to_pickup_point)
                || f.is_action(OstrichHunterAction.return_home)) {
            f.set_animation("walk")
        } elif (f.is_action(OstrichHunterAction.recalculate) || f.is_action(OstrichHunterAction.wait_for_action)) {
            f.set_animation("fight")
        } elif (f.is_action(OstrichHunterAction.hunt)) {
            f.set_animation("hunt")
        } elif (f.is_action(OstrichHunterAction.pickup_animal)) {
            f.set_animation("pack")
        } elif (f.carries_prey()) {
            f.set_animation("move_pack")
        } elif (f.is_action(OstrichHunterAction.unloading)) {
            f.set_animation("unpack")
        }
    }

    function action_phrase() : string {
        if (f.is_action(OstrichHunterAction.investigate)) {
            return "hunter_investigate"
        } elif (f.is_action(OstrichHunterAction.chase_prey)) {
            return "hunter_chase"
        } elif (f.is_action(OstrichHunterAction.hunt)) {
            return "hunter_hunting"
        } elif (f.is_action(OstrichHunterAction.move_packed)) {
            return "hunter_back"
        } elif (f.is_action(OstrichHunterAction.move_random_packed)) {
            return "hunter_reroute_packed"
        } elif (f.is_action(OstrichHunterAction.look_random_packed)) {
            return "hunter_look_packed"
        } elif (f.is_action(OstrichHunterAction.unloading)) {
            return "hunter_unloading"
        }
        return ""
    }

    function phrase_key() : string {
        let key = self.action_phrase()
        return empty(key) ? city_phrase("hunter", "hunter_back") : key
    }
}

[figure(type=antelope_hunter)]
struct AntelopeHunterWalker : HunterWalker {
    function prey_type() : FigureType {
        return FigureType.antelope
    }

    function config(var p : figure_static_params) {
        p.hunter_config()
        p {
            animations {
                Anim walk { pack = Pack.spr_ambient; id = 36; max_frames = 12 }
                Anim death { pack = Pack.spr_ambient; id = 37; max_frames = 8; loop = false }
                Anim hunt { pack = Pack.spr_ambient; id = 38; max_frames = 12; loop = false }
                Anim fight { pack = Pack.spr_ambient; id = 39; max_frames = 12 }
                Anim pack { pack = Pack.spr_ambient; id = 41; max_frames = 18; loop = false }
                Anim unpack {
                    pack = Pack.spr_ambient
                    id = 41
                    max_frames = 18
                    loop = false
                    start_frame = 17
                    reverse = true
                }
                Anim move_pack { pack = Pack.spr_ambient; id = 42; max_frames = 12 }
            }

            sounds {
                Sound hunter_investigate { file = "hunter_antelope_investigate.wav"; text = "#hunter_antelope_investigate" }
                Sound hunter_chase { file = "hunter_antelope_chase.wav"; text = "#hunter_antelope_chase" }
                Sound hunter_hunting { file = "hunter_antelope_hunting.wav"; text = "#hunter_antelope_hunting" }
                Sound hunter_back { file = "hunter_antelope_back.wav"; text = "#hunter_antelope_back" }
                Sound hunter_reroute_packed { file = "hunter_antelope_reroute_packed.wav"; text = "#hunter_antelope_reroute_packed" }
                Sound hunter_look_packed { file = "hunter_antelope_look_packed.wav"; text = "#hunter_antelope_look_packed" }
                Sound hunter_unloading { file = "hunter_antelope_unloading.wav"; text = "#hunter_antelope_unloading" }
                Sound hunter_disease_risk { file = "hunter_antelope_disease_risk.wav"; text = "#hunter_antelope_disease_risk" }
                Sound hunter_no_food_in_city { file = "hunter_antelope_no_food_in_city.wav"; text = "#hunter_antelope_no_food_in_city" }
                Sound hunter_city_have_no_army { file = "hunter_antelope_city_have_no_army.wav"; text = "#hunter_antelope_city_have_no_army" }
                Sound hunter_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound hunter_gods_are_angry { file = "hunter_antelope_gods_are_angry.wav"; text = "#hunter_antelope_gods_are_angry" }
                Sound hunter_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound hunter_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound hunter_low_entertainment { file = "hunter_antelope_low_entertainment.wav"; text = "#hunter_antelope_low_entertainment" }
                Sound hunter_city_is_good { file = "hunter_antelope_city_is_good.wav"; text = "#hunter_antelope_city_is_good" }
                Sound hunter_city_is_amazing { file = "hunter_antelope_city_is_amazing.wav"; text = "#hunter_antelope_city_is_amazing" }
            }
        }
    }
}

[figure(type=ostrich_hunter)]
struct OstrichHunterWalker : HunterWalker {
    function prey_type() : FigureType {
        return FigureType.ostrich
    }

    function config(var p : figure_static_params) {
        p.hunter_config()
        p {
            animations {
                Anim walk { pack = Pack.spr_main; id = 45; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 46; max_frames = 8; loop = false }
                Anim hunt { pack = Pack.spr_main; id = 47; max_frames = 12; loop = false }
                Anim fight { pack = Pack.spr_main; id = 48; max_frames = 12 }
                Anim pack { pack = Pack.spr_main; id = 50; max_frames = 12; loop = false }
                Anim unpack {
                    pack = Pack.spr_main
                    id = 50
                    max_frames = 12
                    loop = false
                    start_frame = 11
                    reverse = true
                }
                Anim move_pack { pack = Pack.spr_main; id = 51; max_frames = 12 }
            }

            sounds {
                Sound hunter_investigate { file = "hunter_ostrich_investigate.wav"; text = "#hunter_ostrich_investigate" }
                Sound hunter_chase { file = "hunter_ostrich_chase.wav"; text = "#hunter_ostrich_chase" }
                Sound hunter_hunting { file = "hunt_ostrich_e01.wav"; text = "#hunter_ostrich_hunting" }
                Sound hunter_back { file = "hunt_ostrich_e02.wav"; text = "#hunter_ostrich_back" }
                Sound hunter_reroute_packed { file = "hunter_ostrich_reroute_packed.wav"; text = "#hunter_ostrich_reroute_packed" }
                Sound hunter_look_packed { file = "hunter_ostrich_look_packed.wav"; text = "#hunter_ostrich_look_packed" }
                Sound hunter_unloading { file = "hunter_ostrich_unloading.wav"; text = "#hunter_ostrich_unloading" }
                Sound hunter_disease_risk { file = "hunter_ostrich_disease_risk.wav"; text = "#hunter_ostrich_disease_risk" }
                Sound hunter_no_food_in_city { file = "hunter_ostrich_no_food_in_city.wav"; text = "#hunter_ostrich_no_food_in_city" }
                Sound hunter_city_have_no_army { file = "hunter_ostrich_city_have_no_army.wav"; text = "#hunter_ostrich_city_have_no_army" }
                Sound hunter_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound hunter_gods_are_angry { file = "hunter_ostrich_gods_are_angry.wav"; text = "#hunter_ostrich_gods_are_angry" }
                Sound hunter_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound hunter_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound hunter_low_entertainment { file = "hunter_ostrich_low_entertainment.wav"; text = "#hunter_ostrich_low_entertainment" }
                Sound hunter_city_is_good { file = "hunter_ostrich_city_is_good.wav"; text = "#hunter_ostrich_city_is_good" }
                Sound hunter_city_is_amazing { file = "hunter_ostrich_city_is_amazing.wav"; text = "#hunter_ostrich_city_is_amazing" }
            }
        }
    }
}

[figure(type=birds_hunter)]
struct BirdsHunterWalker : HunterWalker {
    function prey_type() : FigureType {
        return FigureType.birds
    }

    function config(var p : figure_static_params) {
        p.hunter_config()
        p {
            animations {
                Anim walk { pack = Pack.spr_main; id = 184; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 185; max_frames = 8; loop = false }
                Anim fight { pack = Pack.spr_main; id = 186; max_frames = 12 }
                Anim hunt { pack = Pack.spr_main; id = 186; max_frames = 12; loop = false }
                Anim pack { pack = Pack.spr_main; id = 186; max_frames = 12; loop = false }
                Anim unpack {
                    pack = Pack.spr_main
                    id = 186
                    max_frames = 12
                    loop = false
                    start_frame = 11
                    reverse = true
                }
                Anim move_pack { pack = Pack.spr_main; id = 184; max_frames = 12 }
            }

            sounds {
                Sound hunter_investigate { file = "hunter_birds_investigate.wav"; text = "#hunter_birds_investigate" }
                Sound hunter_chase { file = "hunter_birds_chase.wav"; text = "#hunter_birds_chase" }
                Sound hunter_hunting { file = "hunt_bird_e01.wav"; text = "#hunter_birds_hunting" }
                Sound hunter_back { file = "hunt_bird_e02.wav"; text = "#hunter_birds_back" }
                Sound hunter_reroute_packed { file = "hunter_birds_reroute_packed.wav"; text = "#hunter_birds_reroute_packed" }
                Sound hunter_look_packed { file = "hunter_birds_look_packed.wav"; text = "#hunter_birds_look_packed" }
                Sound hunter_unloading { file = "hunter_birds_unloading.wav"; text = "#hunter_birds_unloading" }
                Sound hunter_disease_risk { file = "hunter_birds_disease_risk.wav"; text = "#hunter_birds_disease_risk" }
                Sound hunter_no_food_in_city { file = "hunter_birds_no_food_in_city.wav"; text = "#hunter_birds_no_food_in_city" }
                Sound hunter_city_have_no_army { file = "hunter_birds_city_have_no_army.wav"; text = "#hunter_birds_city_have_no_army" }
                Sound hunter_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound hunter_gods_are_angry { file = "hunter_birds_gods_are_angry.wav"; text = "#hunter_birds_gods_are_angry" }
                Sound hunter_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound hunter_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound hunter_low_entertainment { file = "hunter_birds_low_entertainment.wav"; text = "#hunter_birds_low_entertainment" }
                Sound hunter_city_is_good { file = "hunter_birds_city_is_good.wav"; text = "#hunter_birds_city_is_good" }
                Sound hunter_city_is_amazing { file = "hunter_birds_city_is_amazing.wav"; text = "#hunter_birds_city_is_amazing" }
            }
        }
    }
}

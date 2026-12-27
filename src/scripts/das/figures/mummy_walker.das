module mummy_walker

require service_walker
require plague_random
require figure_data
require figure_config

enum Action {
    created = 0
    roaming = 1
}

struct Config {
    road_radius : int = 6
    roam_min : int = 25
    roam_spread : int = 50
}

struct MummyData {
    step : uint8
}

let settings = Config()
let burial_places = fixed_array(
    BuildingType.mortuary, BuildingType.pyramid, BuildingType.mausoleum, BuildingType.small_royal_tomb,
    BuildingType.medium_royal_tomb, BuildingType.large_royal_tomb, BuildingType.grand_royal_tomb
)

function is_burial_place(building_type : BuildingType) : bool {
    let id = int(building_type)
    if (id > int(BuildingType.mud_tower) && id < int(BuildingType.temple_complex_osiris)) {
        return true
    }
    for (place in burial_places) {
        if (place == building_type) {
            return true
        }
    }
    return false
}

function burial_road(b : Building) : Tile {
    return b.road_access.closest_road(settings.road_radius)
}

function count_mummies() : int {
    var count = 0
    for (id in range(1, MAX_FIGURES)) {
        let other = figure_view(id)
        if (other.valid && other.figure_type == FigureType.mummy) {
            count++
        }
    }
    return count
}

function leave_grave(var f : Figure; var grave : Building) {
    f.advance_action(int(Action.roaming))
    f.roam_from(grave)
    f.roam_length = int16(0)
}

[script_call]
function start_mummy_plague(amount : int) : int {
    plagues().mummies_max = amount
    var graves : array<int>
    for (id in range(1, MAX_BUILDINGS)) {
        let b = building_at(id)
        if (b != null && is_burial_place(b.building_type) && burial_road(*b).valid) {
            graves.push(id)
        }
    }
    if (empty(graves)) {
        return 0
    }
    var grave = building_at(graves[random_15bit() % length(graves)])
    var f = figure_create(FigureType.mummy, burial_road(*grave), DIR_BOTTOM_LEFT)
    if (!f.alive) {
        return 0
    }
    f.wait_ticks = int16(0)
    leave_grave(*f, *grave)
    log_info("[disaster] mummies from building {int(grave.id)}, max={amount}")
    return int(f.id)
}

[figure(type=mummy)]
struct MummyWalker : ServiceWalker {
    d : MummyData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.hostile
            is_enemy = true
            max_damage = 20
            attack_value = 8
            defense_value = 2
            terrain_usage = TerrainUsage.any
            max_roam_length = 480

            animations {
                Anim walk { pack = Pack.expansion_spr; id = 40; max_frames = 12 }
                Anim attack { pack = Pack.expansion_spr; id = 41; max_frames = 11 }
                Anim idle { pack = Pack.expansion_spr; id = 42; max_frames = 12 }
                Anim death { pack = Pack.expansion_spr; id = 40; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.expansion; id = 1; offset = 8 }
            }

            sounds {
                Sound mummy_risen { file = "mummy_risen.wav"; text = "#mummy_risen" }
                Sound mummy_walks_streets { file = "mummy_walks_streets.wav"; text = "#mummy_walks_streets" }
                Sound mummy_attacking { file = "mummy_attacking.wav"; text = "#mummy_attacking" }
                Sound mummy_disease_risk { file = "mummy_disease_risk.wav"; text = "#mummy_disease_risk" }
                Sound mummy_no_food_in_city { file = "mummy_no_food_in_city.wav"; text = "#mummy_no_food_in_city" }
                Sound mummy_city_have_no_army { file = "mummy_city_have_no_army.wav"; text = "#mummy_city_have_no_army" }
                Sound mummy_need_workers { file = "mummy_need_workers.wav"; text = "#mummy_need_workers" }
                Sound mummy_gods_are_angry { file = "mummy_gods_are_angry.wav"; text = "#mummy_gods_are_angry" }
                Sound mummy_city_is_bad { file = "mummy_city_is_bad.wav"; text = "#mummy_city_is_bad" }
                Sound mummy_much_unemployment { file = "mummy_much_unemployment.wav"; text = "#mummy_much_unemployment" }
                Sound mummy_low_entertainment { file = "mummy_low_entertainment.wav"; text = "#mummy_low_entertainment" }
                Sound mummy_city_is_good { file = "mummy_city_is_good.wav"; text = "#mummy_city_is_good" }
                Sound mummy_city_is_amazing { file = "mummy_city_is_amazing.wav"; text = "#mummy_city_is_amazing" }
            }
        }
    }

    function create() {
        f.set_flag(FIGURE_FLAG_CRIMINAL, true)
        f.advance_action(int(Action.created))
    }

    function roaming() {
    }

    function raise_victim(victim : FigureView) {
        if (!victim.dead || count_mummies() >= plagues().mummies_max) {
            return
        }
        var risen = figure_create(FigureType.mummy, victim.tile, DIR_BOTTOM_LEFT)
        if (!risen.alive) {
            return
        }
        risen.wait_ticks = int16(random_15bit() % settings.roam_spread + settings.roam_min)
        var grave = f.home
        if (grave.valid) {
            leave_grave(*risen, *grave)
        } else {
            risen.advance_action(int(Action.roaming))
            risen.roam_wander_freely = true
        }
    }

    function roam_streets() {
        f.roam_length = int16(int(f.roam_length) + 1)
        if (int(f.roam_length) >= int(f.max_roam_length) && !f.tile.closest_road(settings.road_radius).valid) {
            f.poof()
            return
        }
        d.step = uint8(int(d.step) + 1)
        if ((int(d.step) & 1) == 1) {
            f.roam_ticks(1)
        }
    }

    function action() {
        if (!f.alive) {
            return
        }
        let opponent = int(f.opponent_id)
        let state = int(f.action_state)
        if (opponent > 0) {
            self.raise_victim(*figure_view(opponent))
            f.set_flag(FIGURE_FLAG_IN_ATTACK, true)
            f.fight()
        } elif (state == int(Action.created)) {
            f.advance_action(int(Action.roaming))
            f.roam_wander_freely = true
        } elif (state == int(Action.roaming)) {
            self.roam_streets()
        }
    }

    function animation() {
        if (int(f.action_state) == ACTION_CORPSE || !f.alive) {
            f.set_animation("death")
        } else {
            f.set_animation(f.in_attack ? "attack" : "walk")
        }
    }

    function acquire_attack() {
        f.set_flag(FIGURE_FLAG_IN_ATTACK, true)
    }

    function action_phrase() : string {
        let state = int(f.action_state)
        if (state == int(Action.created)) {
            return "mummy_risen"
        } elif (state == int(Action.roaming)) {
            return "mummy_walks_streets"
        }
        return ""
    }

    function phrase_key() : string {
        var keys : array<string>
        let key = f.plays_animation("attack") ? "mummy_attacking" : self.action_phrase()
        keys.add_if(!empty(key), key)
        keys.add_city_phrases("mummy")
        keys.add_if(empty(keys), "mummy_walks_streets")
        return keys.pick("")
    }
}

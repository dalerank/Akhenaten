module robber_walker

require malcontent
require tombs
require engine_natives
require ../buildings/building_data.das
require ../buildings/mansion_savings.das
require figure_config

enum Action {
    waiting = 8
    going_to_rob = 9
    fleeing = 10
}

enum PalaceRobberAction {
    created = 120
    moving = 121
    hiding = 122
    leaving = 123
}

struct Config {
    start_ticks : int = 10
    road_radius : int = 2
    look_ticks : int = 40
    random_wait_ticks : int = 10
    speed_factor : int = 2
    flee_ticks : int = 10
    cart_theft : int = 100
    days_between_popups : int = 90
}

struct PalaceRobberConfig {
    lifetime_ticks : int = 200
    min_yearly_taxes : int = 20
    tax_divider : int = 4
    max_theft : int = 400
    max_theft_without_taxes : int = 100
}

struct MansionThiefConfig {
    min_crime_chance : int = 10
    chance_divider : int = 10
    min_percent : int = 10
    random_percent : int = 40
    min_theft : int = 10
    max_theft : int = 200
    random_max_theft : int = 50
}

struct TreasuryBuilding {
    building : BuildingType
    warning : string
}

let settings = Config()
let palace_robber = PalaceRobberConfig()
let mansion_thief = MansionThiefConfig()

let treasuries = fixed_array(
    TreasuryBuilding(building = BuildingType.village_palace, warning = "#tax_collector_robbed"),
    TreasuryBuilding(building = BuildingType.town_palace, warning = "#tax_collector_robbed"),
    TreasuryBuilding(building = BuildingType.tax_collector, warning = "#tax_collector_robbed"),
    TreasuryBuilding(building = BuildingType.tax_collector_upgraded, warning = "#tax_collector_robbed"),
    TreasuryBuilding(building = BuildingType.courthouse, warning = "#courthouse_robbed"),
    TreasuryBuilding(building = BuildingType.village_palace_up, warning = "#palace_robbed"),
    TreasuryBuilding(building = BuildingType.town_palace_up, warning = "#palace_robbed"),
    TreasuryBuilding(building = BuildingType.city_palace, warning = "#palace_robbed")
)

function treasury_warning(b : Building) : string {
    for (treasury in treasuries) {
        if (treasury.building == b.building_type) {
            return treasury.warning
        }
    }
    return ""
}

function is_robber_remake() : bool {
    return game_feature("gameplay_change_robber_remake")
}

function robbery_message(key : string; amount : int; place : Tile) {
    if (!is_robber_remake()) {
        return
    }
    let popup = int(city_sentiment().last_mugger_message) <= 0
    if (popup) {
        city_sentiment().last_mugger_message = int16(settings.days_between_popups)
    }
    send_city_message(popup, key, amount, place)
}

function rob_treasury_from_afar(place : Tile) {
    let taxes = taxes_this_year()
    var stolen = 0
    if (taxes > palace_robber.min_yearly_taxes) {
        stolen = taxes / palace_robber.tax_divider
        if (stolen > palace_robber.max_theft) {
            stolen = palace_robber.max_theft - random_byte() / 2
        }
    } elif (city_finance_treasury() > 0) {
        stolen = (random_byte() / 2) % palace_robber.max_theft_without_taxes
        if (stolen == 0) {
            return
        }
    } else {
        return
    }
    robbery_message("message_tutorial_crime", stolen, place)
    steal_from_treasury(stolen)
}

function mansion_theft_amount() : int {
    let savings = kingdom().personal_savings
    var amount = savings * (mansion_thief.min_percent + random_byte() % mansion_thief.random_percent) / 100
    if (amount > mansion_thief.max_theft) {
        amount = mansion_thief.max_theft - random_byte() % mansion_thief.random_max_theft
    }
    return min(max(amount, mansion_thief.min_theft), savings)
}

function find_unguarded_mansion() : Building? {
    for (mansion in MANSIONS) {
        for (i in range(tracked_buildings(mansion.building))) {
            var b = building_at(tracked_building(mansion.building, i))
            if (b != null && b.state == BuildingState.valid && b.has_road_access && !is_guarded(*b)) {
                return b
            }
        }
    }
    return null
}

function has_robbers() : bool {
    for (id in range(1, MAX_FIGURES)) {
        let robber = figure_at(id)
        if (robber != null && robber.figure_type == FigureType.robber) {
            return true
        }
    }
    return false
}

function rob_mansion_from_afar() {
    let crime_chance = 100 - int(city_sentiment().value)
    if (crime_chance < mansion_thief.min_crime_chance || !has_robbers()) {
        return
    }
    if (random_byte() % 100 > crime_chance / mansion_thief.chance_divider || kingdom().personal_savings <= 0) {
        return
    }
    let mansion = find_unguarded_mansion()
    if (mansion == null) {
        return
    }
    let amount = mansion_theft_amount()
    lose_savings(amount)
    count_crime()
    share_mansion_savings()
    robbery_message("thief_stole_savings", amount, mansion.tile)
}

function has_criminal_out(var house : Building) : bool {
    var f = house.slot_figure(BuildingSlot.service)
    if (f == null || f.home.id != house.id) {
        return false
    }
    return f.figure_type == FigureType.robber || f.figure_type == FigureType.tomb_rober
}

function create_criminal(var house : Building; tomb_robber : bool) {
    if (has_criminal_out(house)) {
        return
    }
    let road = house.closest_road(settings.road_radius)
    if (!road.valid) {
        return
    }
    let robs_tombs = tomb_robber && !game_feature("gameplay_change_tomb_robber_remake")
    var f = figure_create(robs_tombs ? FigureType.tomb_rober : FigureType.robber, road, DIR_BOTTOM_LEFT)
    if (!f.alive) {
        return
    }
    f.set_home(house)
    house.fill_slot(BuildingSlot.service, *f)
    f.wait_ticks = int16(settings.start_ticks + (int(house.map_random_7bit) & 0xf))
    city_sentiment().criminals++
    if (!robs_tombs && is_robber_remake()) {
        f.advance_action(int(PalaceRobberAction.created))
        rob_treasury_from_afar(f.tile)
    } else {
        f.advance_action(int(Action.waiting))
    }
}

[figure(type=robber)]
struct RobberWalker : MalcontentWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.crime
            category = FigureCategory.criminal
            max_damage = 12
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 32; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 33; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.robber) }
            }

            sounds {
                Sound robber_maybe_stealing_will_get_attention { file = "thief_e01.wav"; text = "#robber_maybe_stealing_will_get_attention" }
                Sound robber_i_take_what_i_want { file = "thief_e02.wav"; text = "#robber_i_take_what_i_want" }
                Sound robber_more_profitable_than_other_jobs { file = "thief_e03.wav"; text = "#robber_more_profitable_than_other_jobs" }
                Sound robber_take_take_take { file = "thief_e04.wav"; text = "#robber_take_take_take" }
                Sound robber_tax_too_high { file = "robber_tax_too_high.wav"; text = "#robber_tax_too_high" }
                Sound robber_wages_too_low { file = "robber_wages_too_low.wav"; text = "#robber_wages_too_low" }
                Sound robber_no_jobs { file = "robber_no_jobs.wav"; text = "#robber_no_jobs" }
                Sound robber_no_food_in_city { file = "robber_no_food_in_city.wav"; text = "#robber_no_food_in_city" }
                Sound robber_city_have_no_army { file = "robber_city_have_no_army.wav"; text = "#robber_city_have_no_army" }
                Sound robber_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound robber_gods_are_angry { file = "robber_gods_are_angry.wav"; text = "#robber_gods_are_angry" }
                Sound robber_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound robber_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound robber_low_entertainment { file = "robber_low_entertainment.wav"; text = "#robber_low_entertainment" }
                Sound robber_city_is_good { file = "robber_city_is_good.wav"; text = "#robber_city_is_good" }
                Sound robber_city_is_amazing { file = "robber_city_is_amazing.wav"; text = "#robber_city_is_amazing" }
            }
        }
    }

    function find_rich_building() : int {
        let has_savings = kingdom().personal_savings > 0
        let has_treasury = city_finance_treasury() > 0
        if (!has_savings && !has_treasury) {
            return 0
        }
        var targets : array<int>
        var doors : array<int>
        each_building($(var b : Building) {
            let pays = is_mansion(b) ? has_savings : (has_treasury && int(b.tax_income_or_storage) > 0
                && !empty(treasury_warning(b)))
            if (pays) {
                targets.push(int(b.id))
                doors.push((b.road_access.valid ? b.road_access : b.tile).grid_offset)
            }
        })
        let closest = f.first_reachable(doors)
        return closest >= 0 ? targets[closest] : 0
    }

    function look_for_money() {
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) <= settings.look_ticks) {
            return
        }
        let id = self.find_rich_building()
        if (id == 0) {
            f.poof()
            return
        }
        let target & = unsafe(get_building(id))
        f.set_destination(target.road_access.valid ? target.road_access : target.tile)
        f.set_destination_building(id)
        f.advance_action(int(Action.going_to_rob))
        f.wait_ticks = int16(0)
        f.route_remove()
    }

    function rob_mansion(var mansion : Building) {
        let amount = kingdom().personal_savings * robber_steal_percent() / 100
        if (amount <= 0) {
            return
        }
        lose_savings(amount)
        var stored = mansion.data(type<MansionData>)
        stored.personal_savings = stored.personal_savings >= amount ? stored.personal_savings - amount : 0
        count_crime()
        send_city_warning("#thief_stole_savings")
        robbery_message("thief_stole_savings", amount, f.tile)
    }

    function rob_treasury(var b : Building) {
        let warning = treasury_warning(b)
        let amount = int(b.tax_income_or_storage) * robber_steal_percent() / 100
        if (empty(warning) || amount <= 0) {
            return
        }
        share_treasury()
        steal_from_treasury(amount)
        send_city_warning(warning)
        robbery_message("message_tutorial_crime", amount, f.tile)
    }

    function rob_destination() {
        var b = f.target_building
        if (!b.valid) {
            return
        }
        if (is_mansion(*b)) {
            self.rob_mansion(*b)
        } else {
            self.rob_treasury(*b)
        }
    }

    function go_to_rob() {
        f.move_ticks(max(1, int(f.speed_multiplier)) * settings.speed_factor)
        let direction = int(f.direction)
        if (direction == DIR_NONE) {
            self.rob_destination()
            f.poof()
        } elif (direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH) {
            f.poof()
        }
    }

    function flee_with_gold() {
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) > settings.flee_ticks) {
            record_stolen(settings.cart_theft)
            send_city_warning("#gold_miner_robbed")
            robbery_message("message_tutorial_crime", settings.cart_theft, f.tile)
            f.poof()
        }
    }

    function head_to_palace() {
        let palace_id = city_get_palace_id()
        let road = get_building(palace_id).closest_road(settings.road_radius)
        if (road.valid) {
            f.set_destination(road)
            f.set_destination_building(palace_id)
            f.advance_action(int(PalaceRobberAction.moving))
            f.route_remove()
        } else {
            f.advance_action(int(PalaceRobberAction.leaving))
        }
    }

    function walk_to_palace() {
        f.move_ticks(1)
        let direction = int(f.direction)
        if (direction == DIR_NONE) {
            f.poof()
        } elif (direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH) {
            f.advance_action(int(PalaceRobberAction.created))
            f.route_remove()
        }
    }

    function visit_palace() {
        f.terrain_usage = uint8(TerrainUsage.any)
        let state = int(f.action_state)
        if (state == int(PalaceRobberAction.created)) {
            f.wait_ticks = int16(0)
            self.head_to_palace()
        } elif (state == int(PalaceRobberAction.leaving)) {
            f.wait_ticks = int16(0)
            if (f.do_goto(city_exit_point(), int(TerrainUsage.any), -1, -1)) {
                f.poof()
            }
        } elif (state == int(PalaceRobberAction.moving)) {
            f.wait_ticks = int16(0)
            self.walk_to_palace()
        } elif (state == int(PalaceRobberAction.hiding)) {
            f.poof()
        } elif (state == int(Action.fleeing)) {
            self.flee_with_gold()
        } else {
            f.advance_action(int(PalaceRobberAction.created))
        }
        if (int(f.action_state) != int(Action.fleeing)) {
            f.wait_ticks = int16(int(f.wait_ticks) + 1)
            if (int(f.wait_ticks) > palace_robber.lifetime_ticks) {
                f.poof()
                f.set_animation_frame(0)
            }
        }
    }

    function rob_rich_building() {
        f.terrain_usage = uint8(TerrainUsage.roads)
        let state = int(f.action_state)
        if (state == ACTION_CORPSE) {
            return
        } elif (state == int(Action.waiting)) {
            self.look_for_money()
        } elif (state == int(Action.going_to_rob)) {
            self.go_to_rob()
        } elif (state == int(Action.fleeing)) {
            self.flee_with_gold()
        } else {
            f.advance_action(int(Action.waiting))
            random_next()
            f.wait_ticks = int16((random_byte() & 0x7f) % settings.random_wait_ticks)
        }
    }

    function action() {
        if (is_robber_remake()) {
            self.visit_palace()
        } else {
            self.rob_rich_building()
        }
    }

    function animation() {
        f.set_animation(int(f.action_state) == ACTION_CORPSE ? "death" : "walk")
    }

    function phrase_key() : string {
        let grievance = self.complaint("robber")
        if (!empty(grievance)) {
            return grievance
        }
        var keys : array<string>
        keys.push("robber_maybe_stealing_will_get_attention")
        keys.push("robber_i_take_what_i_want")
        keys.push("robber_more_profitable_than_other_jobs")
        keys.push("robber_take_take_take")
        self.add_gossip(keys, "robber")
        return keys.pick("")
    }
}

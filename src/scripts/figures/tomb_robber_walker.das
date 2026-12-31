module tomb_robber_walker

require malcontent
require tombs
require figure_data
require figure_config

enum Action {
    waiting = 8
    going_to_tomb = 9
}

enum RaidAction {
    created = 120
    going_to_tomb = 121
    stealing = 122
    fleeing = 123
    caught = 124
}

struct Config {
    max_active : int = 2
    road_radius : int = 4
    start_ticks : int = 10
    random_start_mask : int = 0xf
    alarm_ticks : int = 10
    look_ticks : int = 40
    random_wait_ticks : int = 10
    speed_factor : int = 2
    kill_reward : int = 1
}

struct RaidConfig {
    max_sentiment : int = 30
    sentiment_shift : int = 50
    theft_penalty : int = 10
    sealed_tomb_penalty : int = 25
    arrest_percent : int = 75
    professional_min_loads : int = 20
    professional_odds : int = 24
    professional_robbers : int = 2
}

struct TombRobberData {
    tomb_id : uint16
    threat_only : uint8
    stole : uint8
    kill_bonus_done : uint8
}

struct Target {
    building_id : int
    threat : bool
    distance : int = INT_MAX
}

let settings = Config()
let raid_settings = RaidConfig()

function is_raid() : bool {
    return game_feature.gameplay_change_tomb_robber_remake
}

function take_closer(var target : Target; b : Building; distance : int; threat : bool) {
    if (distance < target.distance) {
        target = Target(building_id = int(b.id), threat = threat, distance = distance)
    }
}

function is_robbed(tomb : Building; provisions : bool) : bool {
    return tomb.is_tomb && (provisions || tomb.monument_carried_over())
}

function closest_tomb(origin : Tile) : Target {
    let provisions = tombs_have_provisions()
    var target = Target()
    each_building($(var b : Building) {
        if (is_robbed(b, provisions)) {
            take_closer(target, b, origin.distance_to(b.tile), b.monument_carried_over())
        }
    })
    return target
}

function raided_tomb() : Target {
    fill_tombs_with_dispatched_loads()
    let start = city_entry_tile()
    var full = Target()
    var bare = Target()
    var carried_over = Target()
    each_building($(var b : Building) {
        if (b.is_tomb && !b.is_unfinished_monument) {
            let distance = start.distance_to(b.tile)
            if (b.monument_carried_over()) {
                take_closer(carried_over, b, distance, true)
            } elif (has_burial_loads(b)) {
                take_closer(full, b, distance, false)
            } else {
                take_closer(bare, b, distance, false)
            }
        }
    })
    return full.building_id != 0 ? full : carried_over.building_id != 0 ? carried_over : bare
}

function city_has_target() : bool {
    let target = is_raid() ? raided_tomb() : closest_tomb(city_entry_tile())
    return target.building_id != 0
}

function free_places() : int {
    var active = 0
    for (id in range(1, MAX_FIGURES)) {
        let robber = figure_at(id)
        if (robber != null && robber.figure_type == FigureType.tomb_rober) {
            active++
        }
    }
    return settings.max_active - active
}

function create_tomb_robber(place : Tile) : int {
    if (!place.valid) {
        return 0
    }
    let road = place.closest_road(settings.road_radius)
    var f = figure_create(FigureType.tomb_rober, road.valid ? road : place, DIR_BOTTOM_LEFT)
    if (!f.alive) {
        return 0
    }
    f.advance_action(is_raid() ? int(RaidAction.created) : int(Action.waiting))
    f.wait_ticks = int16(settings.start_ticks + (random_byte() & settings.random_start_mask))
    city_sentiment().criminals++
    raise_alarm(settings.alarm_ticks)
    return int(f.id)
}

function city_invites_raid() : bool {
    let sentiment = city().sentiment
    return sentiment < raid_settings.max_sentiment && random_byte() >= sentiment + raid_settings.sentiment_shift
}

[script_call]
function send_tomb_robber(forced : bool) : int {
    if (free_places() <= 0) {
        return 0
    }
    let attracted = is_raid() ? tombs_have_provisions() : tombs_attract_robbers()
    if (!attracted || !city_has_target()) {
        return 0
    }
    if (!forced && (!is_raid() || !city_invites_raid())) {
        return 0
    }
    return create_tomb_robber(city_entry_tile())
}

[script_call]
function send_tomb_robbers(count : int) : int {
    let robbers = min(count, free_places())
    if (robbers <= 0) {
        return 0
    }
    let target = is_raid() ? raided_tomb() : closest_tomb(city_entry_tile())
    if (target.building_id == 0 || !target.threat && !tombs_have_provisions() && !tombs_attract_robbers()) {
        return 0
    }
    let entry = city_entry_tile()
    var first = 0
    for (i in range(robbers)) {
        let road = i > 0 ? entry.closest_road(settings.road_radius + i) : entry
        let id = create_tomb_robber(road.valid ? road : entry)
        if (first == 0) {
            first = id
        }
    }
    if (first != 0) {
        popup_message("message_crime_wave")
    }
    return first
}

[script_call]
function tomb_robbers_month() {
    if (!is_raid()) {
        return
    }
    send_tomb_robber(false)
    if (total_burial_loads() >= raid_settings.professional_min_loads
        && random_byte() % raid_settings.professional_odds == 0) {
        send_tomb_robbers(raid_settings.professional_robbers)
    }
}

function lose_reputation(var d : TombRobberData; penalty : int; warning : string) {
    d.stole = uint8(1)
    kingdom().change_rating(-penalty)
    send_city_warning(warning)
}

function raid_tomb(var d : TombRobberData; var tomb : Building) : bool {
    if (int(d.threat_only) != 0 || tomb.monument_carried_over()) {
        lose_reputation(d, raid_settings.sealed_tomb_penalty, "#tomb_robbers_plundered")
        return true
    }
    if (!steal_first_load(tomb)) {
        return false
    }
    lose_reputation(d, raid_settings.theft_penalty, "#tomb_robbers_stole_provisions")
    return true
}

function rob_tomb(var d : TombRobberData; var tomb : Building) : bool {
    let penalty = tomb_robbery_penalty()
    if (tomb.monument_carried_over()) {
        lose_reputation(d, penalty, is_mausoleum(tomb) ? "#mausoleum_plundered" : "#tomb_robbers_plundered")
    } else {
        steal_dearest_load(tomb)
        lose_reputation(d, penalty / 2, "#tomb_robbers_stole_provisions")
    }
    return true
}

function plunder(var d : TombRobberData) : bool {
    var tomb & = unsafe(get_building(int(d.tomb_id)))
    if (int(d.stole) != 0 || !tomb.valid) {
        return false
    }
    return is_raid() ? raid_tomb(d, tomb) : rob_tomb(d, tomb)
}

[script_call]
function plunder_tomb(robber_id : int) : bool {
    var robber = figure_at(robber_id)
    return plunder(*robber.data(type<TombRobberData>))
}

[script_call]
function catch_tomb_robber(robber_id : int; forced : bool) : bool {
    var robber = figure_at(robber_id)
    if (robber == null || !is_raid()) {
        return false
    }
    let state = int(robber.action_state)
    if (state == int(RaidAction.caught)) {
        return true
    }
    let d = robber.data(type<TombRobberData>)
    if (state == int(RaidAction.fleeing) && int(d.stole) != 0 && int(d.threat_only) == 0) {
        return false
    }
    if (!forced && random_byte() % 100 >= raid_settings.arrest_percent) {
        return false
    }
    robber.advance_action(int(RaidAction.caught))
    send_city_warning("#tomb_robber_caught")
    return true
}

function head_to_tomb(var f : Figure; var d : TombRobberData; target : Target) {
    var tomb & = unsafe(get_building(target.building_id))
    d.tomb_id = uint16(target.building_id)
    d.threat_only = uint8(target.threat ? 1 : 0)
    f.set_destination_building(target.building_id)
    f.set_destination(tomb_entrance(tomb))
    f.route_remove()
}

struct Raid {
    f : Figure?
    d : TombRobberData?

    function look_for_tomb() {
        let target = raided_tomb()
        if (target.building_id == 0 || !target.threat && !tombs_have_provisions()) {
            f.advance_action(int(RaidAction.fleeing))
            return
        }
        head_to_tomb(*f, *d, target)
        f.advance_action(int(RaidAction.going_to_tomb))
    }

    function walk_to_tomb() {
        if (!get_building(int(d.tomb_id)).valid) {
            f.advance_action(int(RaidAction.fleeing))
        } elif (f.do_goto(f.destination, int(TerrainUsage.any), int(RaidAction.stealing), int(RaidAction.fleeing))) {
            f.wait_ticks = int16(0)
            f.advance_action(int(RaidAction.stealing))
        }
    }

    function steal() {
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) > TICKS_IN_DAY / 2) {
            plunder(*d)
            f.advance_action(int(RaidAction.fleeing))
        }
    }

    function action() {
        let state = int(f.action_state)
        if (state == int(RaidAction.created)) {
            self.look_for_tomb()
        } elif (state == int(RaidAction.going_to_tomb)) {
            self.walk_to_tomb()
        } elif (state == int(RaidAction.stealing)) {
            self.steal()
        } elif (state == int(RaidAction.fleeing)) {
            if (f.do_goto(city_exit_tile(), int(TerrainUsage.any), -1, -1)) {
                f.poof()
            }
        } elif (state == int(RaidAction.caught)) {
            f.poof()
        } else {
            f.advance_action(int(RaidAction.created))
        }
    }
}

[figure(type=tomb_rober)]
struct TombRobberWalker : MalcontentWalker {
    d : TombRobberData?

    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.crime
            category = FigureCategory.criminal
            max_damage = 10
            speed_mult = uint8(2)
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 32; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 33; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.tomb_rober) }
            }

            sounds {
                Sound tomb_robber_gold_should_be_for_living { file = "robber_e01.wav"; text = "#tomb_robber_gold_should_be_for_living" }
                Sound tomb_robber_just_think_of_the_fortune { file = "robber_e02.wav"; text = "#tomb_robber_just_think_of_the_fortune" }
                Sound tomb_robber_tax_too_high { file = "tomb_robber_tax_too_high.wav"; text = "#tomb_robber_tax_too_high" }
                Sound tomb_robber_wages_too_low { file = "tomb_robber_wages_too_low.wav"; text = "#tomb_robber_wages_too_low" }
                Sound tomb_robber_no_jobs { file = "tomb_robber_no_jobs.wav"; text = "#tomb_robber_no_jobs" }
                Sound tomb_robber_no_food_in_city { file = "tomb_robber_no_food_in_city.wav"; text = "#tomb_robber_no_food_in_city" }
                Sound tomb_robber_city_have_no_army { file = "tomb_robber_city_have_no_army.wav"; text = "#tomb_robber_city_have_no_army" }
                Sound tomb_robber_need_workers { file = "tomb_robber_need_workers.wav"; text = "#tomb_robber_need_workers" }
                Sound tomb_robber_gods_are_angry { file = "tomb_robber_gods_are_angry.wav"; text = "#tomb_robber_gods_are_angry" }
                Sound tomb_robber_city_is_bad { file = "tomb_robber_city_is_bad.wav"; text = "#tomb_robber_city_is_bad" }
                Sound tomb_robber_much_unemployment { file = "tomb_robber_much_unemployment.wav"; text = "#tomb_robber_much_unemployment" }
                Sound tomb_robber_low_entertainment { file = "tomb_robber_low_entertainment.wav"; text = "#tomb_robber_low_entertainment" }
                Sound tomb_robber_city_is_good { file = "tomb_robber_city_is_good.wav"; text = "#tomb_robber_city_is_good" }
                Sound tomb_robber_city_is_amazing { file = "tomb_robber_city_is_amazing.wav"; text = "#tomb_robber_city_is_amazing" }
            }
        }
    }

    function create() {
        f.set_flag(FIGURE_FLAG_CRIMINAL, true)
    }

    function post_load() {
        f.set_flag(FIGURE_FLAG_CRIMINAL, true)
    }

    function reward_kill() {
        if (int(d.kill_bonus_done) == 0 && int(f.opponent_id) > 0) {
            d.kill_bonus_done = uint8(1)
            kingdom().change_rating(settings.kill_reward)
            send_city_warning("#tomb_robber_caught")
        }
    }

    function closest_reachable_tomb() : Target {
        let provisions = tombs_have_provisions()
        var targets : array<Target>
        var doors : array<int>
        each_building($(var b : Building) {
            if (is_robbed(b, provisions)) {
                targets.push(Target(building_id = int(b.id), threat = b.monument_carried_over()))
                doors.push(tomb_entrance(b).grid_offset)
            }
        })
        let closest = f.first_reachable(doors)
        return closest >= 0 ? targets[closest] : Target()
    }

    function look_for_tomb() {
        let target = self.closest_reachable_tomb()
        if (target.building_id == 0) {
            f.poof()
            return
        }
        f.wait_ticks = int16(0)
        head_to_tomb(*f, *d, target)
        f.advance_action(int(Action.going_to_tomb))
    }

    function walk_to_tomb() {
        f.move_ticks(max(1, int(f.speed_multiplier)) * settings.speed_factor)
        let direction = int(f.direction)
        if (direction == DIR_NONE) {
            plunder(*d)
            f.poof()
        } elif (direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH) {
            f.poof()
        }
    }

    function sneak_to_tomb() {
        f.terrain_usage = uint8(TerrainUsage.prefer_roads)
        let state = int(f.action_state)
        if (state == ACTION_CORPSE) {
            self.reward_kill()
        } elif (state == int(Action.waiting)) {
            f.wait_ticks = int16(int(f.wait_ticks) + 1)
            if (int(f.wait_ticks) > settings.look_ticks) {
                self.look_for_tomb()
            }
        } elif (state == int(RaidAction.created)) {
            self.look_for_tomb()
        } elif (state == int(Action.going_to_tomb) || state == int(RaidAction.going_to_tomb)) {
            self.walk_to_tomb()
        } else {
            f.advance_action(int(Action.waiting))
            random_next()
            f.wait_ticks = int16((random_byte() & 0x7f) % settings.random_wait_ticks)
        }
    }

    function action() {
        if (is_raid()) {
            var raid = Raid(f = f, d = d)
            raid.action()
        } else {
            self.sneak_to_tomb()
        }
    }

    function animation() {
        f.set_animation(int(f.action_state) == ACTION_CORPSE ? "death" : "walk")
    }

    function action_phrase() : string {
        let state = int(f.action_state)
        if (state == int(RaidAction.created) || state == int(RaidAction.going_to_tomb)) {
            return "tomb_robber_gold_should_be_for_living"
        } elif (state == int(RaidAction.stealing) || state == int(RaidAction.fleeing)
                || state == int(RaidAction.caught)) {
            return "tomb_robber_just_think_of_the_fortune"
        }
        return ""
    }

    function phrase_key() : string {
        let problem = self.complaint("tomb_robber")
        if (!empty(problem)) {
            return problem
        }
        let key = self.action_phrase()
        if (!empty(key)) {
            return key
        }
        var keys : array<string>
        keys.push("tomb_robber_gold_should_be_for_living")
        keys.push("tomb_robber_just_think_of_the_fortune")
        self.add_gossip(keys, "tomb_robber")
        return keys.pick("")
    }
}

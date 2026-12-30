require tests/events
require tests/invasions

// Enhanced: an invasion waits 8 days, frozen, and is resolved by the strength of both sides: -10 of the Kingdom rating for a
// lost battle, +25 and the event of the invasion for a won one. At most 8 invasions wait, natives never do.

let AUTO_RESOLVE = "gameplay_enhanced_auto_resolve_invasions"
let DAYS_TO_WAIT = 8
let MOST_WAITING = 8
let SAVE = "test_auto_resolve.svx"

function start_resolving() {
    set_feature(AUTO_RESOLVE, false)
    test_clear_enemy_formations()
    set_feature(AUTO_RESOLVE, true)
}

function invade(size, invasion_id : int; tag : int = 0; x : int = 2; enemy : EnemyType = EnemyType.barbarian) : int {
    let army = ForeignArmy(enemy = enemy, size = size, invasion_id = invasion_id, on_completed_tag = tag)
    let seq = invade_west(army, x)
    check(seq > 0, "the invasion {invasion_id} starts")
    test_pump_frames(4)
    return seq
}

function add_reward(tag, amount : int) {
    create_chain_event(ChainEvent(tag_id = tag, kind = EventType.reputation_increase, amount = amount))
}

function check_waiting(count : int; what : string) {
    check_equal(invasion_auto_resolve_pending_count(), count, "invasions that wait {what}")
}

function check_frozen(seq : int; want : bool; what : string) {
    check_equal(invasion_auto_resolve_is_seq_frozen(seq) != 0, want, "{what} is frozen")
}

function resolve() {
    check(invasion_auto_resolve_enemy_strength() > 0, "the strength of the enemy")
    check_equal(invasion_auto_resolve_try_now(), 1, "the battle is resolved")
}

function check_feature_off() {
    set_feature(AUTO_RESOLVE, false)
    invade(8, 11)
    check_waiting(0, "with the feature off")
}

function check_lost_battle() {
    start_resolving()
    add_reward(7201, 2)
    let rating = city_rating_kingdom()
    let seq = invade(6, 12, 7201)
    check_waiting(1, "before the lost battle")
    check_frozen(seq, true, "the army")
    check_equal(invasion_auto_resolve_is_frozen(12), 1, "the invasion 12 is frozen")
    check_equal(invasion_auto_resolve_head_days_left(), DAYS_TO_WAIT, "days to the battle")
    resolve()
    test_pump_frames(2)
    check_waiting(0, "after the lost battle")
    check_equal(test_count_enemy_figures(), 0, "enemies after the lost battle")
    check_equal(city_rating_kingdom(), rating - 10, "the Kingdom rating after the lost battle")
}

function check_army_is_gone() {
    start_resolving()
    let rating = city_rating_kingdom()
    invade(4, 31, 7201)
    test_clear_enemy_formations()
    check_waiting(0, "without an army")
    check_equal(city_rating_kingdom(), rating, "the Kingdom rating without a battle")
}

function check_days() {
    start_resolving()
    let first = invade(4, 21)
    let second = invade(4, 22, 0, 3)
    check_equal(invasion_auto_resolve_head_days_left(), DAYS_TO_WAIT, "days of the first army")
    for (_ in range(3)) {
        invasion_auto_resolve_update_day()
    }
    check_equal(invasion_auto_resolve_head_days_left(), DAYS_TO_WAIT - 2, "days left after 3 days, the first is free")
    check_waiting(2, "one after the other")
    check_frozen(first, true, "the first army")
    check_frozen(second, true, "the second army")
    set_feature(AUTO_RESOLVE, false)
    check_waiting(0, "when the feature is switched off")
}

function check_natives() {
    start_resolving()
    invade_west(ForeignArmy(mode = AttackFaction.natives, size = 5, invasion_id = 13), 3)
    test_pump_frames(3)
    check_waiting(0, "when natives rise")
}

function raise_army(soldiers : int) {
    test_set_treasury(100000)
    let recruiter = place_military(BuildingType.recruiter)
    test_fort_update_recruit_status(place_fort(BuildingType.fort_archers))
    for (soldier in range(soldiers)) {
        check(recruit_soldier(recruiter), "the soldier {soldier} is recruited")
    }
}

function check_won_battles() {
    start_resolving()
    add_reward(7202, 3)
    var rating = city_rating_kingdom()
    invade(4, 41, 7202)
    raise_army(16)
    resolve()
    test_pump_frames(2)
    check_waiting(0, "after the won battle")
    check_equal(test_count_enemy_figures(), 0, "enemies after the won battle")
    check_equal(city_rating_kingdom(), rating + 25 + 3, "the Kingdom rating after the won battle")

    start_resolving()
    add_reward(7211, 1)
    rating = city_rating_kingdom()
    invade(3, 71, 7211)
    resolve()
    let next = invade(2, 72, 0, 4)
    check_waiting(1, "after a won battle and a new invasion")
    check_frozen(next, true, "the new army")
    check_equal(city_rating_kingdom(), rating + 25 + 1, "the Kingdom rating after one of two battles")
}

function check_army_of_egypt() {
    start_resolving()
    let seq = invade(4, 42, 0, 2, EnemyType.egyptian)
    check_waiting(1, "when Egypt attacks")
    check_frozen(seq, true, "the army of Egypt")
}

function check_full_queue() {
    start_resolving()
    for (i in range(MOST_WAITING)) {
        invade(2, 50 + i, 0, 2 + i % 4)
    }
    check_waiting(MOST_WAITING, "at most")
    let extra = invade(2, 59, 0, 6)
    check_waiting(MOST_WAITING, "after one more invasion")
    check_frozen(extra, false, "one army more")
}

function check_save() {
    start_resolving()
    let seq = invade(3, 61)
    let days = invasion_auto_resolve_head_days_left()
    save_and_load(SAVE)
    set_feature(AUTO_RESOLVE, true)
    check_waiting(1, "after loading")
    check_frozen(seq, true, "the loaded army")
    check_equal(invasion_auto_resolve_head_days_left(), days, "days to the battle after loading")
}

[export]
function run_test() {
    test_ensure_city_session()
    test_clear_enemy_formations()
    check_feature_off()
    check_lost_battle()
    check_army_is_gone()
    check_days()
    check_natives()
    check_army_of_egypt()
    check_full_queue()
    check_save()
    check_won_battles()
    set_feature(AUTO_RESOLVE, false)
    test_clear_enemy_formations()
}

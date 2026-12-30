require tests/events
require tests/random_streams

struct QualityStep {
    chance : int
    change : int
}

let STEPS = fixed_array(
    QualityStep(chance = 2, change = 100), QualityStep(chance = 3, change = 80), QualityStep(chance = 5, change = 60),
    QualityStep(chance = 10, change = 40), QualityStep(chance = 15, change = 20), QualityStep(chance = 30, change = 0),
    QualityStep(chance = 15, change = -20), QualityStep(chance = 10, change = -40), QualityStep(chance = 5, change = -60),
    QualityStep(chance = 3, change = -80), QualityStep(chance = 2, change = -100)
)

let FIRST_QUALITIES = fixed_array(0, 30, 50, 70, 100)
let ROLLS = 2000
let EVENTS = 24

function step_of(roll : int) : int {
    var chance = 0
    for (step in STEPS) {
        chance += step.chance
        if (roll < chance) {
            return step.change
        }
    }
    return 0
}

function next_seed(seed : int) : int {
    return int(int64(seed) * 16807l % 2147483647l)
}

function check_rolls() {
    var seed = 12345
    var seen : table<int>
    for (i in range(ROLLS)) {
        seed = next_seed(seed)
        let first = seed
        seed = next_seed(seed)
        let quality = FIRST_QUALITIES[i % length(FIRST_QUALITIES)]
        let before = i * 7 % 101
        test_random_set_state(first, seed)
        test_floods_set_quality(quality, before)
        test_floods_update_next_params()

        let random = lfsr_next(first)
        let step = step_of((random & 0x7fff) % 99 + 1)
        check_equal(test_floods_quality_next(), clamp(quality + step, 0, 100), "the roll {i} of the quality {quality}")
        check_equal(test_random_iv1(), random, "the random numbers the roll {i} takes")
        check_equal(city_floods_quality_current(), before, "the quality of the flood {i} that comes")
        seen.insert(step)
    }
    check_equal(length(seen), length(STEPS), "the steps that were rolled")
}

function check_events(kind : EventType; direction : int) {
    for (i in range(EVENTS)) {
        let quality = i * 13 % 101
        test_floods_set_quality(quality, quality)
        let random = crt_number(crt_next(test_crt_sync_state31())) % 8
        fire_event(ChainEvent(kind = kind))
        let want = clamp(quality + direction * (random + 3) * 10, 0, 100)
        check_equal(test_floods_quality_next(), want, "the event {i} of {kind} at the quality {quality}")
    }
}

[export]
function run_test() {
    test_reload_city_session()
    check_rolls()
    check_events(EventType.failed_flood, -1)
    check_events(EventType.perfect_flood, 1)
}

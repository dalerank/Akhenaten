require tests/integral_test

let CURSES = 900
let CURSE_MONTHS = 12
let RATING = 80
let RATING_LOSS = 15
let STATE_BITS = 0x7fffffffu

enum Curse {
    harsh_trade
    kingdom
    no_traders
    unknown
}

function next_state(state : uint) : uint {
    return (state * 214013u + 2531011u) & STATE_BITS
}

function remainder(state : uint) : uint {
    return (state >> 16u) % 3u
}

function expected_curse(state : uint) : Curse {
    let first = next_state(state)
    if (remainder(first) == 0u) {
        return Curse.harsh_trade
    }
    return remainder(next_state(first)) == 1u ? Curse.kingdom : Curse.no_traders
}

function curse_of_ra() : Curse {
    test_run_console_command("god_major_curse {int(God.god_ra)}")
    let got = int3(test_ra_harsh_trade_months(), test_ra_no_traders_months(), test_kingdom_rating())
    if (got == int3(CURSE_MONTHS, 0, RATING)) {
        return Curse.harsh_trade
    }
    if (got == int3(0, 0, RATING - RATING_LOSS)) {
        return Curse.kingdom
    }
    return got == int3(0, CURSE_MONTHS, RATING) ? Curse.no_traders : Curse.unknown
}

[export]
function run_test() {
    test_reload_city_session()
    var counts : int[4]
    var wrong = 0
    for (_ in range(CURSES)) {
        test_ra_clear_curse_months()
        test_kingdom_set_rating(RATING)
        let expected = expected_curse(uint(test_crt_sync_state31()))
        let curse = curse_of_ra()
        wrong += curse == expected ? 0 : 1
        counts[int(curse)]++
    }
    check_equal(wrong, 0, "curses that are not those of the original")
    let traders = counts[int(Curse.no_traders)]
    let harsh = counts[int(Curse.harsh_trade)]
    let kingdom = counts[int(Curse.kingdom)]
    check(traders > harsh && harsh > kingdom, "4/9 no traders, 3/9 harsh trade, 2/9 kingdom: {counts}")
}

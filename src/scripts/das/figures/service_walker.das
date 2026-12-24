module service_walker

struct PhraseLimits {
    workers_needed : int = 10
    angry_god_mood : int = 51
    low_kingdom_rating : int = 30
    months_without_festival : int = 6
}

let phrase_limits = PhraseLimits()

function no_army() : bool {
    return city().num_forts < 1
}

function need_workers() : bool {
    return city().workers_needed >= phrase_limits.workers_needed
}

function gods_are_angry() : bool {
    for (god in range(MAX_GODS)) {
        if (god_known(god) && god_mood(god) < phrase_limits.angry_god_mood) {
            return true
        }
    }
    return false
}

function low_reputation() : bool {
    return city().kingdom_rating < phrase_limits.low_kingdom_rating
}

function low_entertainment() : bool {
    return city().months_since_festival > phrase_limits.months_without_festival
}

function add_if(var keys : array<string>; condition : bool; key : string) {
    if (condition) {
        keys.push(key)
    }
}

function pick(keys : array<string>; fallback : string) : string {
    let count = length(keys)
    return count == 0 ? fallback : keys[crt_random(count)]
}

struct ServiceWalker {
    f : Figure?

    function phrase_key() : string {
        return ""
    }

    function setup_phrase() {
        f.say(self.phrase_key())
    }
}

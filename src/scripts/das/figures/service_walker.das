module service_walker

struct PhraseLimits {
    workers_needed : int = 10
    many_workers_needed : int = 20
    unemployment_percentage : int = 15
    angry_god_mood : int = 51
    low_kingdom_rating : int = 30
    months_without_festival : int = 6
    months_after_festival : int = 6
}

let phrase_limits = PhraseLimits()

function no_army() : bool {
    return city().num_forts < 1
}

function need_workers() : bool {
    return city().workers_needed >= phrase_limits.workers_needed
}

function need_many_workers() : bool {
    return city().workers_needed >= phrase_limits.many_workers_needed
}

function high_unemployment() : bool {
    return city().unemployment_percentage >= phrase_limits.unemployment_percentage
}

function gods_are_angry() : bool {
    for (god in range(MAX_GODS)) {
        if (god_known(god) && god_mood(god) < phrase_limits.angry_god_mood) {
            return true
        }
    }
    return false
}

function mood_is(cause : LowMoodReason) : bool {
    return city().low_mood_cause == int(cause)
}

function low_reputation() : bool {
    return city().kingdom_rating < phrase_limits.low_kingdom_rating
}

function low_entertainment() : bool {
    return city().months_since_festival > phrase_limits.months_without_festival
}

function festival_was_near() : bool {
    for (god in range(MAX_GODS)) {
        if (god_known(god) && god_months_since_festival(god) < phrase_limits.months_after_festival) {
            return true
        }
    }
    return false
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

function add_city_phrases(var keys : array<string>; prefix : string) {
    keys.add_if(city().health < 30, "{prefix}_disease_risk")
    keys.add_if(mood_is(LowMoodReason.no_food), "{prefix}_no_food_in_city")
    keys.add_if(no_army(), "{prefix}_city_have_no_army")
    keys.add_if(need_workers(), "{prefix}_need_workers")
    keys.add_if(gods_are_angry(), "{prefix}_gods_are_angry")
    keys.add_if(low_reputation(), "{prefix}_city_is_bad")
    keys.add_if(mood_is(LowMoodReason.no_jobs), "{prefix}_much_unemployment")
    keys.add_if(low_entertainment(), "{prefix}_low_entertainment")
    keys.add_if(city().sentiment > 50, "{prefix}_city_is_good")
    keys.add_if(city().sentiment > 90, "{prefix}_city_is_amazing")
}

function city_phrase(prefix, fallback : string) : string {
    var keys : array<string>
    keys.add_city_phrases(prefix)
    return keys.pick(fallback)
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

struct HomeWalker : ServiceWalker {
    function before_action() {
        if (!f.lives_at_home) {
            f.poof()
        }
    }
}

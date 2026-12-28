module crime_rules

require engine_natives
require ../figures/protestor_walker.das
require ../figures/robber_walker.das
require ../figures/tomb_robber_walker.das
require ../figures/tombs.das

struct CrimeRules {
    max_risk : int = 1000
    min_population : int = 300
    days_between_growth : int = 8
    neutral_sentiment : int = 80
    sentiment_per_point : int = 5
    ra_altar_relief : int = 2
    days_between_criminals : int = 10
    criminals_per_citizen : float = 0.02
    tomb_robbers_at_once : int = 3
}

struct ProtestRules {
    calm_happiness : int = 50
    min_risk : int = 300
}

let crime_settings = CrimeRules()
let protest_settings = ProtestRules()

function is_inhabited(b : Building) : bool {
    return b.is_lived_in && b.house_population > 0
}

[script_call]
function update_house_crime() {
    let grows = game_day() % crime_settings.days_between_growth == 0
    let too_small = population().current < crime_settings.min_population
    let relief = temple_complex_has_altar(BuildingType.temple_complex_ra) ? crime_settings.ra_altar_relief : 0
    let mood = (crime_settings.neutral_sentiment - city().sentiment) / crime_settings.sentiment_per_point
    each_building($(var b : Building) {
        if (is_inhabited(b)) {
            var risk = b.crime_risk
            if (grows) {
                risk = too_small ? 0 : risk + b.house_model().crime_risk.get()
            }
            b.crime_risk = clamp(risk + mood - relief, 0, crime_settings.max_risk)
        }
    })
}

function send_house_criminals() {
    var criminals = int(double(population().current) * double(crime_settings.criminals_per_citizen))
    var tomb_robbers = tombs_attract_robbers() ? crime_settings.tomb_robbers_at_once : 0
    each_building($(var b : Building) {
        if (criminals > 0 && is_inhabited(b) && b.crime_risk >= crime_settings.max_risk) {
            create_criminal(b, tomb_robbers > 0)
            b.crime_risk = b.house_model().crime_risk_base.get()
            criminals--
            tomb_robbers--
        }
    })
}

function send_protestor() {
    var unhappiest = 0
    var happiness = protest_settings.calm_happiness
    each_building($(var b : Building) {
        if (is_inhabited(b) && b.house_happiness < happiness) {
            happiness = b.house_happiness
            unhappiest = int(b.id)
        }
    })
    let sentiment = city().sentiment
    let patience = sentiment < 30 ? 50 : sentiment < 60 ? 40 : 20
    if (unhappiest == 0 || random_byte() < sentiment + patience) {
        return
    }
    var house & = unsafe(get_building(unhappiest))
    if (house.crime_risk > protest_settings.min_risk && create_protestor(house)) {
        house.crime_risk -= protest_settings.min_risk
    }
}

[script_call]
function send_criminals() {
    if (absolute_day() % crime_settings.days_between_criminals == 0) {
        send_house_criminals()
    }
    if (game_feature("gameplay_change_protestor_hunt_nobles")) {
        send_protestor()
    }
    if (game_feature("gameplay_change_robber_remake")) {
        rob_mansion_from_afar()
    }
}

function house_with_most_crime() : int {
    var house = 0
    var risk = 0
    each_building($(var b : Building) {
        if (is_inhabited(b) && b.crime_risk > risk && !has_criminal_out(b)) {
            risk = b.crime_risk
            house = int(b.id)
        }
    })
    return house
}

[script_call]
function start_crime_wave(criminals : int) {
    if (is_raid()) {
        send_tomb_robbers(criminals)
        return
    }
    let robs_tombs = tombs_attract_robbers()
    for (_ in range(criminals)) {
        let house = house_with_most_crime()
        if (house != 0) {
            create_criminal(unsafe(get_building(house)), robs_tombs)
        }
    }
    popup_message("message_crime_wave")
}

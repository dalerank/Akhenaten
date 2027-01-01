module city_tools

require daslib/enum_trait
require daslib/json_boost
require daslib/strings_boost
require engine_natives
require tool_table public

struct Goal {
    now : int
    goal : int
}

struct CityGoals {
    culture : Goal
    prosperity : Goal
    monuments : Goal
    kingdom : Goal
    population : Goal
}

struct CityMoney {
    treasury : int
    tax_percent : int
    taxed_people_percent : int
    wages : int
    wages_of_the_kingdom : int
}

struct CityPeople {
    total : int
    room_in_houses : int
    in_manors : int
    in_shanties : int
    mood : int
    health : int
    criminals : int
    workers_available : int
    workers_needed : int
    unemployed_percent : int
    food_feeds_people : int
}

struct CityStock {
    goods : string
    in_yards : int
    in_granaries : int
}

struct CityGod {
    name : string
    mood : int
    months_since_festival : int
}

struct CityRequest {
    goods : string
    amount : int
    months_to_comply : int
}

struct CityArmy {
    enemies : int
    invading_enemies : int
    forts : int
    battalions : int
    soldiers : int
    months_until_distant_battle : int
}

struct CityReport {
    scenario : string
    free_play : bool
    won : bool
    ratings : CityGoals
    money : CityMoney
    people : CityPeople
    army : CityArmy
    stock : array<CityStock>
    gods : array<CityGod>
    requests : array<CityRequest>
}

struct CityMessage {
    year : int
    month : int
    read : bool
    title : string
    text : string
}

function stock_rows() : array<CityStock> {
    var rows : array<CityStock>
    for (goods in type<Resource>) {
        let yards = city_yards_stored(int(goods))
        let granaries = city_granary_stored(int(goods))
        if (goods != Resource.none && (yards > 0 || granaries > 0)) {
            rows.push(CityStock(goods = "{goods}", in_yards = yards, in_granaries = granaries))
        }
    }
    return <- rows
}

function god_rows() : array<CityGod> {
    var rows : array<CityGod>
    for (god in range(MAX_GODS)) {
        if (city_god_is_known(god)) {
            rows.push(CityGod(name = to_lower(replace(city_god_name(god), "GOD_", "")), mood = god_mood(god),
                months_since_festival = god_months_since_festival(god)))
        }
    }
    return <- rows
}

function request_rows() : array<CityRequest> {
    var rows : array<CityRequest>
    for (index in range(imperial_visible_request_count())) {
        let request & = unsafe(kingdom_request(index))
        rows.push(CityRequest(goods = "{request.resource}", amount = request.goods,
            months_to_comply = request.months_to_comply))
    }
    return <- rows
}

function city_report(args : Arguments) : ToolReply {
    let town & = unsafe(city())
    let people & = unsafe(population())
    let troops & = unsafe(army())
    var report = CityReport(scenario = scenario_name(), free_play = town.open_play, won = town.mission_won)
    report.ratings = CityGoals(
        culture = Goal(now = town.culture_rating, goal = win_goal("culture")),
        prosperity = Goal(now = town.prosperity_rating, goal = win_goal("prosperity")),
        monuments = Goal(now = town.monument_rating, goal = win_goal("monuments")),
        kingdom = Goal(now = town.kingdom_rating, goal = win_goal("kingdom")),
        population = Goal(now = people.current, goal = win_goal("population")))
    report.money = CityMoney(treasury = city_finance_treasury(), tax_percent = town.tax_percentage,
        taxed_people_percent = town.percentage_taxed_people, wages = finance().wages,
        wages_of_the_kingdom = finance().wages_kingdom)
    report.people = CityPeople(total = people.current, room_in_houses = people.room_in_houses,
        in_manors = people.in_manors, in_shanties = people.in_shanties, mood = town.sentiment, health = town.health,
        criminals = town.criminals, workers_available = labor().available, workers_needed = labor().needed,
        unemployed_percent = labor().unemployment_percentage, food_feeds_people = food_supply_percentage())
    report.army = CityArmy(enemies = troops.enemies, invading_enemies = town.invading_enemies, forts = town.num_forts,
        battalions = troops.battalions, soldiers = troops.soldiers,
        months_until_distant_battle = troops.months_until_battle)
    report.stock <- stock_rows()
    report.gods <- god_rows()
    report.requests <- request_rows()
    return answer(report)
}

function year_money(year : YearFinance) : string {
    let income = sprint_json(year.income, false)
    let expenses = sprint_json(year.expenses, false)
    return "\{\"income\":{income},\"expenses\":{expenses},\"net\":{year.net_in_out},\"balance\":{year.balance}}"
}

function city_finance_report(args : Arguments) : ToolReply {
    return done("\{\"this_year\":{year_money(finance_this_year())},\"last_year\":{year_money(finance_last_year())}}")
}

function message_title(index : int) : string {
    if (city_message_eventmsg_body_id(index) != -1) {
        return scenario_event_msg_text(city_message_eventmsg_title_id(index), 0)
    }
    return lang_message_title_text(city_message_mm_text_id(index))
}

function message_text(index : int) : string {
    let body = city_message_eventmsg_body_id(index)
    return body != -1 ? scenario_event_msg_text(body, 0) : lang_message_content_text(city_message_mm_text_id(index))
}

function city_messages(args : Arguments) : ToolReply {
    var rows : array<CityMessage>
    for (index in range(min(city_message_count(), args.integer("limit", 20)))) {
        rows.push(CityMessage(year = city_message_year(index), month = city_message_month(index) + 1,
            read = city_message_is_read(index), title = message_title(index), text = without_marks(message_text(index))))
    }
    return answer(rows)
}

function add_city_tools(var tools : ToolTable) {
    tools {
        Tool city_report {
            about = "How the city is doing: ratings and the goals of the mission, money, people, workers, army, goods in store, gods, requests of the kingdom. food_feeds_people is how many people the food the city makes can feed."
            city = true
            run = @@city_report
        }

        Tool city_finance {
            about = "Income and expenses of this year and of the last one."
            city = true
            run = @@city_finance_report
        }

        Tool messages {
            about = "The messages the player got in this city, as the messages window lists them."
            city = true
            run = @@city_messages
            Argument limit {
                kind = ArgumentKind.integer
                about = "how many messages, 20 when it is not given"
                least = 1
                most = 200
            }
        }
    }
}

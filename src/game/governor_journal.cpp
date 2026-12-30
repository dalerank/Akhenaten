#include "game/governor_journal.h"

#include "building/building.h"
#include "building/building_house.h"
#include "city/buildings.h"
#include "city/city_finance.h"
#include "city/city_health.h"
#include "city/city_kingdome_relations.h"
#include "city/city_labor.h"
#include "city/city_population.h"
#include "city/city_religion.h"
#include "city/city_resource.h"
#include "city/city_sentiment.h"
#include "city/city_taxes.h"
#include "city/labor_category.h"
#include "city/ratings.h"
#include "core/calc.h"
#include "core/log.h"
#include "core/vfs/vfs.h"
#include "core/xvalue.h"
#include "empire/empire.h"
#include "empire/empire_city.h"
#include "game/game_config.h"
#include "game/game_events.h"
#include "game/simulation_time.h"
#include "platform/platform.h"

#include <cctype>
#include <cstdio>
#include <cstring>

const e_journal_rule_tokens_t e_journal_rule_tokens;
const e_journal_outcome_tokens_t e_journal_outcome_tokens;
static const e_labor_category_tokens_t journal_labor_tokens;

governor_journal_t& governor_journal() {
    return xvalue<governor_journal_t>::ref();
}

governor_journal_t::scope_t::scope_t(e_journal_rule rule, e_building_type want, journal_values_t why) {
    governor_journal_t& journal = governor_journal();
    if (!journal.open()) {
        return;
    }
    _live = true;
    _rule = rule;
    _want = want;
    journal.put_values(_why, why);
    _parent = journal._top;
    journal._top = this;
}

governor_journal_t::scope_t::~scope_t() {
    if (!_live) {
        return;
    }
    governor_journal_t& journal = governor_journal();
    if (journal._top == this) {
        journal._top = _parent;
    }
    if (journal.open()) {
        journal.finish_scope(*this);
    }
}

bool governor_journal_t::enabled() const {
    return _forced || game_features::gameopt_governor_journal.to_bool();
}

void governor_journal_t::open_reference(int mission, int seed) {
    close(_owner);
    if (!enabled()) {
        return;
    }
    bstring64 file;
    file.printf("m%03d_%d.jsonl", mission, seed);
    start(e_owner_reference, file.c_str(), false, {{"governor", "reference"}, {"mission", mission}, {"seed", seed}});
}

void governor_journal_t::open_city(int mission, pcstr name) {
    if (!enabled() || open()) {
        return;
    }
    bstring64 stem;
    for (pcstr c = name; c && *c && stem.len() < 48; ++c) {
        const char ch[2] = {std::isalnum((unsigned char)*c) ? (char)std::tolower((unsigned char)*c) : '_', 0};
        stem.append(ch);
    }
    if (stem.empty()) {
        stem.printf("m%03d", mission);
    }
    bstring128 file;
    file.printf("city_%s.jsonl", stem.c_str());
    start(e_owner_city, file.c_str(), true, {{"governor", "city"}, {"mission", mission}, {"city", name}});
}

void governor_journal_t::start(e_owner owner, pcstr file, bool append, journal_values_t header) {
    if (!_subscribed) {
        _subscribed = true;
        events::subscribe_permanent([](event_game_exit_requested) {
            governor_journal_t& journal = governor_journal();
            journal.close(journal.owner());
        });
    }
    const vfs::path folder(platform.user_directory(), "/governor");
    vfs::create_folders(folder);
    _path.printf("%s/%s", folder.c_str(), file);
    if (!append) {
        FILE* f = vfs::file_open_os(_path.c_str(), "wb");
        if (f) {
            fclose(f);
        }
    }
    _owner = owner;
    _top = nullptr;
    _streaks.clear();
    _last_month = -1;
    _buffer.clear();
    begin_line("start");
    put_values(_line, header);
    end_line();
    flush();
}

void governor_journal_t::close(e_owner owner) {
    if (_owner == e_owner_none || _owner != owner) {
        return;
    }
    end_streaks();
    flush();
    _owner = e_owner_none;
    _top = nullptr;
}

void governor_journal_t::flush() {
    if (_buffer.empty() || _path.empty()) {
        return;
    }
    FILE* f = vfs::file_open_os(_path.c_str(), "ab");
    if (!f) {
        logs::error("[governor_journal] cannot write %s", _path.c_str());
        _buffer.clear();
        return;
    }
    fwrite(_buffer.data(), 1, _buffer.size(), f);
    fclose(f);
    _buffer.clear();
}

void governor_journal_t::searched(const journal_search_t& search) {
    if (!open()) {
        return;
    }
    if (!_top) {
        scope_t scope(e_journal_rule_other);
        searched(search);
        return;
    }
    scope_t& scope = *_top;
    ++scope._search_count;
    if (scope._searches.size() == scope._searches.capacity()) {
        scope._searches.erase(scope._searches.begin());
    }
    scope._searches.push_back(search);
    if (search.placed.valid() && (search.type != BUILDING_ROAD || scope._placed_type == BUILDING_NONE)) {
        scope._placed = search.placed;
        scope._placed_type = search.type;
    }
}

void governor_journal_t::placed(e_building_type type, tile2i tile, bool ok) {
    if (!open()) {
        return;
    }
    journal_search_t search;
    search.type = type;
    search.center = tile;
    search.tried = 1;
    search.placed = ok ? tile : tile2i::invalid;
    searched(search);
}

void governor_journal_t::why(journal_values_t values) {
    if (!_top) {
        return;
    }
    for (const journal_value_t& value : values) {
        bstring64 key;
        key.printf("\"%s\":", value.key);
        if (_top->_why.find(key.c_str()) == std::string::npos) {
            put_values(_top->_why, {value});
        }
    }
}

void governor_journal_t::want(e_building_type type) {
    if (_top) {
        _top->_want = type;
    }
}

void governor_journal_t::outcome(e_journal_outcome outcome, pcstr detail) {
    if (!_top) {
        return;
    }
    _top->_outcome = outcome;
    if (detail) {
        _top->_detail = detail;
    }
}

void governor_journal_t::detail(pcstr text) {
    if (_top && text) {
        _top->_detail = text;
    }
}

void governor_journal_t::refused_search(e_building_type type, tile2i center, int radius, bool hire) {
    if (!open()) {
        return;
    }
    journal_search_t search{type, center, radius};
    search.hire_refused = hire;
    search.mode_refused = !hire;
    searched(search);
}

void governor_journal_t::act(e_journal_rule rule, pcstr action, journal_values_t why) {
    if (!open()) {
        return;
    }
    begin_line("decision");
    put_token("rule", e_journal_rule_tokens.name(rule), "e_journal_rule_");
    put_text("act", action);
    put_token("out", e_journal_outcome_tokens.name(e_journal_outcome_done), "e_journal_outcome_");
    std::string values;
    put_values(values, why);
    if (!values.empty()) {
        put_key("why");
        _line += '{';
        _line += values;
        _line += '}';
    }
    end_line();
}

bool governor_journal_t::refusal(e_journal_outcome outcome) {
    return outcome >= e_journal_outcome_no_site;
}

e_journal_outcome governor_journal_t::derive(const scope_t& scope) {
    if (scope._outcome != e_journal_outcome_none && scope._outcome != e_journal_outcome_done) {
        return scope._outcome;
    }
    if (scope._placed.valid()) {
        return e_journal_outcome_placed;
    }
    if (scope._outcome == e_journal_outcome_done || scope._searches.empty()) {
        return scope._outcome;
    }
    const journal_search_t& last = scope._searches.back();
    if (last.hire_refused) {
        return e_journal_outcome_no_labour;
    }
    if (last.mode_refused) {
        return e_journal_outcome_not_allowed;
    }
    if (city_finance().is_out_of_money()) {
        return e_journal_outcome_no_funds;
    }
    if (!last.tried && last.no_road && !last.outside_zone && !last.kept_free) {
        return e_journal_outcome_no_road;
    }
    return e_journal_outcome_no_site;
}

void governor_journal_t::finish_scope(scope_t& scope) {
    const e_journal_outcome outcome = derive(scope);
    if (outcome == e_journal_outcome_none) {
        return;
    }
    e_building_type want = scope._placed_type != BUILDING_NONE ? scope._placed_type : scope._want;
    if (want == BUILDING_NONE && !scope._searches.empty()) {
        want = scope._searches.back().type;
    }
    const int day = simtime().absolute_day(true);
    if (refusal(outcome)) {
        for (streak_t& streak : _streaks) {
            if (streak.rule == scope._rule && streak.want == want && streak.outcome == outcome) {
                ++streak.count;
                streak.last_day = day;
                return;
            }
        }
        _streaks.push_back({scope._rule, want, outcome, day, day, 1});
    } else {
        end_streak(scope._rule, want);
    }
    begin_line("decision");
    put_token("rule", e_journal_rule_tokens.name(scope._rule), "e_journal_rule_");
    if (want != BUILDING_NONE) {
        put_token("want", e_building_type_tokens.name(want), "BUILDING_");
    }
    put_token("out", e_journal_outcome_tokens.name(outcome), "e_journal_outcome_");
    if (outcome == e_journal_outcome_placed) {
        put_tile("at", scope._placed);
    }
    if (!scope._detail.empty()) {
        put_text("detail", scope._detail.c_str());
    }
    if (!scope._why.empty()) {
        put_key("why");
        _line += '{';
        _line += scope._why;
        _line += '}';
    }
    if (scope._search_count) {
        put_int("tries", scope._search_count);
        put_key("search");
        _line += '[';
        for (size_t i = 0; i < scope._searches.size(); ++i) {
            if (i) {
                _line += ',';
            }
            put_search(scope._searches[i]);
        }
        _line += ']';
    }
    end_line();
}

void governor_journal_t::end_streak(e_journal_rule rule, e_building_type want) {
    for (size_t i = 0; i < _streaks.size();) {
        if (_streaks[i].rule == rule && _streaks[i].want == want) {
            write_streak(_streaks[i]);
            _streaks.erase(_streaks.begin() + i);
        } else {
            ++i;
        }
    }
}

void governor_journal_t::write_streak(const streak_t& streak) {
    if (streak.count > 1) {
        begin_line("repeat");
        put_token("rule", e_journal_rule_tokens.name(streak.rule), "e_journal_rule_");
        if (streak.want != BUILDING_NONE) {
            put_token("want", e_building_type_tokens.name(streak.want), "BUILDING_");
        }
        put_token("out", e_journal_outcome_tokens.name(streak.outcome), "e_journal_outcome_");
        put_int("from", streak.first_day);
        put_int("to", streak.last_day);
        put_int("count", streak.count);
        end_line();
    }
}

void governor_journal_t::end_streaks() {
    for (const streak_t& streak : _streaks) {
        write_streak(streak);
    }
    _streaks.clear();
}

void governor_journal_t::month() {
    const int month = simtime().year * 12 + simtime().month;
    if (!open() || month == _last_month) {
        return;
    }
    _last_month = month;
    begin_line("month");
    put_int("pop", city_population().current);
    put_int("room", city_population().room_in_houses);
    put_int("funds", city_finance().treasury());
    put_int("tax", city_taxes().tax_percentage);
    put_int("taxed_people", city_taxes().percentage_taxed_people);
    put_int("wages", city_finance().wages);
    put_int("unemployment", city_labor().unemployment_percentage);
    put_int("unemployed", city_labor().workers_unemployed);
    put_int("workers_needed", city_labor().workers_needed);
    put_int("mood", city_sentiment().value);
    put_int("health", city_health().value);
    put_int("food_stored", city_resource().granary_total_stored);
    put_int("food_months", city_resource().food_supply_months);
    put_int("food_needed", city_resource().food_needed_per_month);
    put_key("ratings");
    _line += '{';
    _first_field = true;
    put_int("culture", city_ratings().culture);
    put_int("prosperity", city_ratings().prosperity);
    put_int("monument", city_ratings().monument);
    put_int("kingdom", city_kingdome().rating);
    _line += '}';
    _first_field = false;
    auto& stats = city_building_stats();
    for (const bool houses : {true, false}) {
        put_key(houses ? "houses" : "buildings");
        _line += '{';
        _first_field = true;
        for (int type = BUILDING_NONE + 1; type < BUILDING_MAX; ++type) {
            const bool house = type >= BUILDING_HOUSE_CRUDE_HUT && type <= BUILDING_HOUSE_PALATIAL_ESTATE;
            const int count = house == houses ? stats.count_total((e_building_type)type) : 0;
            pcstr name = e_building_type_tokens.name((e_building_type)type);
            if (count > 0 && name) {
                std::string key;
                append_token(key, name, "BUILDING_");
                put_int(key.c_str(), count);
            }
        }
        _line += '}';
        _first_field = false;
    }
    put_key("labour_short");
    _line += '{';
    _first_field = true;
    for (int category = 0; category < LABOR_CATEGORY_SIZE; ++category) {
        const labor_category& labor = city_labor().categories[category];
        const int short_by = labor.workers_needed - labor.workers_allocated;
        pcstr name = journal_labor_tokens.name((e_labor_category)category);
        if (short_by > 0 && name) {
            std::string key;
            append_token(key, name, "LABOR_CATEGORY_");
            put_int(key.c_str(), short_by);
        }
    }
    _line += '}';
    _first_field = false;
    put_unstaffed();
    put_services();
    put_gods();
    put_money("money", city_finance().this_year_view());
    if (simtime().month == 0) {
        put_money("last_year", city_finance().last_year_view());
    }
    put_goods();
    end_line();
    flush();
}

void governor_journal_t::put_unstaffed() {
    std::vector<int> idle(BUILDING_MAX, 0);
    buildings_valid_do([&](building& b) {
        idle[b.type] += b.is_main() && b.max_workers > 0 && !b.num_workers && !b.is_floodplain_farm();
    });
    put_key("unstaffed");
    _line += '{';
    _first_field = true;
    for (int type = BUILDING_NONE + 1; type < BUILDING_MAX; ++type) {
        pcstr name = e_building_type_tokens.name((e_building_type)type);
        if (idle[type] && name) {
            std::string key;
            append_token(key, name, "BUILDING_");
            put_int(key.c_str(), idle[type]);
        }
    }
    _line += '}';
    _first_field = false;
}

void governor_journal_t::put_gods() {
    put_key("gods");
    _line += '{';
    _first_field = true;
    for (const god_state* god : city_gods().known_gods()) {
        std::string key;
        append_token(key, e_god_tokens.name(god->type), "GOD_");
        put_key(key.c_str());
        _line += '[' + std::to_string(god->mood) + ',' + std::to_string(god->wrath_bolts) + ']';
    }
    _line += '}';
    _first_field = false;
}

void governor_journal_t::put_services() {
    using housed_t = building_house::runtime_data_t;
    struct service_t {
        e_building_type type;
        uint8_t housed_t::* reached;
    };
    static constexpr service_t services[]
      = {{BUILDING_PHYSICIAN, &housed_t::physician}, {BUILDING_APOTHECARY, &housed_t::apothecary},
        {BUILDING_DENTIST, &housed_t::dentist}, {BUILDING_MORTUARY, &housed_t::mortuary},
        {BUILDING_WATER_SUPPLY, &housed_t::water_supply}, {BUILDING_TAX_COLLECTOR, &housed_t::tax_coverage},
        {BUILDING_COURTHOUSE, &housed_t::magistrate}, {BUILDING_BAZAAR, &housed_t::bazaar_access},
        {BUILDING_FIREHOUSE, nullptr}, {BUILDING_ARCHITECT_POST, nullptr}, {BUILDING_POLICE_STATION, nullptr}};
    put_key("services");
    _line += '{';
    _first_field = true;
    for (const service_t& service : services) {
        std::vector<tile2i> sites;
        buildings_valid_do([&](building& b) { sites.push_back(b.tile); }, service.type);
        if (sites.empty()) {
            continue;
        }
        int closest = 0;
        for (size_t i = 0; i < sites.size(); ++i) {
            for (size_t j = i + 1; j < sites.size(); ++j) {
                const int gap = calc_maximum_distance(sites[i], sites[j]);
                closest = !closest || gap < closest ? gap : closest;
            }
        }
        int missed = 0;
        buildings_house_do([&](building_house* house) {
            if (service.reached && house->base.is_main() && !(house->runtime_data().*service.reached)) {
                missed += house->house_population();
            }
        });
        std::string key;
        append_token(key, e_building_type_tokens.name(service.type), "BUILDING_");
        put_key(key.c_str());
        bstring64 state;
        state.printf("[%d,%d,%d]", (int)sites.size(), closest, missed);
        _line += state.c_str();
    }
    _line += '}';
    _first_field = false;
}

void governor_journal_t::put_money(pcstr key, const finance_overview& year) {
    const std::pair<pcstr, int> amounts[] = {{"taxes", year.income.taxes}, {"exports", year.income.exports},
      {"gold", year.income.gold_delivered}, {"donated", year.income.donated}, {"imports", year.expenses.imports},
      {"wages", year.expenses.wages}, {"construction", year.expenses.construction},
      {"interest", year.expenses.interest}, {"salary", year.expenses.salary}, {"stolen", year.expenses.stolen},
      {"tribute", year.expenses.tribute}, {"requests", year.expenses.requests_and_festivals}};
    put_key(key);
    _line += '{';
    _first_field = true;
    for (const auto& [name, amount] : amounts) {
        if (amount) {
            put_int(name, amount);
        }
    }
    _line += '}';
    _first_field = false;
}

void governor_journal_t::put_goods() {
    put_key("goods");
    _line += '{';
    _first_field = true;
    for (int r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
        const e_resource resource = (e_resource)r;
        int sold = 0;
        int quota = 0;
        for (const empire_city& city : empire().get_cities()) {
            if (city.in_use && city.is_open && city.buys_resource[r]) {
                sold += city.get_route().traded(resource);
                quota += city.get_route().limit(resource);
            }
        }
        const int stock = city_resource().yards_stored(resource);
        pcstr name = e_resource_tokens.name(resource);
        if (name && (stock || quota)) {
            std::string key;
            append_token(key, name, "RESOURCE_");
            put_key(key.c_str());
            bstring64 amounts;
            amounts.printf("[%d,%d,%d]", stock, sold, quota);
            _line += amounts.c_str();
        }
    }
    _line += '}';
    _first_field = false;
}

void governor_journal_t::result(int won_month, pcstr failed) {
    if (!open()) {
        return;
    }
    end_streaks();
    begin_line("result");
    put_int("won_month", won_month);
    if (failed && *failed) {
        put_text("failed", failed);
    }
    end_line();
}

void governor_journal_t::begin_line(pcstr kind) {
    _line.clear();
    _line += '{';
    _first_field = true;
    put_text("kind", kind);
    put_int("day", simtime().absolute_day(true));
    put_key("date");
    bstring64 date;
    date.printf("[%d,%d,%d]", simtime().year, simtime().month, simtime().day);
    _line += date.c_str();
}

void governor_journal_t::end_line() {
    _line += "}\n";
    _buffer += _line;
    _line.clear();
}

void governor_journal_t::put_key(pcstr key) {
    if (!_first_field) {
        _line += ',';
    }
    _first_field = false;
    _line += '"';
    _line += key;
    _line += "\":";
}

void governor_journal_t::put_int(pcstr key, int value) {
    put_key(key);
    _line += std::to_string(value);
}

void governor_journal_t::put_text(pcstr key, pcstr text) {
    put_key(key);
    append_escaped(_line, text);
}

void governor_journal_t::put_token(pcstr key, pcstr token, pcstr prefix) {
    put_key(key);
    _line += '"';
    append_token(_line, token, prefix);
    _line += '"';
}

void governor_journal_t::put_tile(pcstr key, tile2i tile) {
    put_key(key);
    bstring32 pair;
    pair.printf("[%d,%d]", tile.x(), tile.y());
    _line += pair.c_str();
}

void governor_journal_t::put_search(const journal_search_t& search) {
    _line += '{';
    _first_field = true;
    put_token("type", e_building_type_tokens.name(search.type), "BUILDING_");
    if (search.center.valid()) {
        put_tile("near", search.center);
    }
    if (search.radius) {
        put_int("r", search.radius);
    }
    put_int("tried", search.tried);
    const std::pair<pcstr, int> skips[] = {{"off_map", search.off_map}, {"no_road", search.no_road},
      {"zone", search.outside_zone}, {"kept", search.kept_free}};
    for (const auto& [key, count] : skips) {
        if (count) {
            put_int(key, count);
        }
    }
    if (search.candidates >= 0) {
        put_int("cand", search.candidates);
        put_key("best");
        _line += '[';
        for (size_t i = 0; i < search.best.size(); ++i) {
            bstring64 site;
            site.printf("%s[%d,%d,%d]", i ? "," : "", search.best[i].tile.x(), search.best[i].tile.y(),
              search.best[i].score);
            _line += site.c_str();
        }
        _line += ']';
    }
    if (search.hire_refused) {
        put_int("hire_refused", 1);
    }
    if (search.mode_refused) {
        put_int("mode_refused", 1);
    }
    if (search.placed.valid()) {
        put_tile("at", search.placed);
    }
    _line += '}';
    _first_field = false;
}

void governor_journal_t::put_values(std::string& out, journal_values_t values) const {
    for (const journal_value_t& value : values) {
        if (!out.empty()) {
            out += ',';
        }
        out += '"';
        out += value.key;
        out += "\":";
        if (value.prefix) {
            out += '"';
            append_token(out, value.text, value.prefix);
            out += '"';
        } else if (value.text) {
            append_escaped(out, value.text);
        } else {
            out += std::to_string(value.number);
        }
    }
}

void governor_journal_t::append_escaped(std::string& out, pcstr text) {
    out += '"';
    for (pcstr c = text ? text : ""; *c; ++c) {
        if (*c == '"' || *c == '\\') {
            out += '\\';
            out += *c;
        } else if ((unsigned char)*c < 0x20) {
            out += ' ';
        } else {
            out += *c;
        }
    }
    out += '"';
}

void governor_journal_t::append_token(std::string& out, pcstr token, pcstr prefix) {
    if (!token) {
        out += "none";
        return;
    }
    const size_t skip = std::strlen(prefix);
    if (!std::strncmp(token, prefix, skip)) {
        token += skip;
    }
    for (; *token; ++token) {
        out += (char)std::tolower((unsigned char)*token);
    }
}

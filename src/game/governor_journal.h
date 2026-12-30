#pragma once

#include "building/building_type.h"
#include "core/bstring.h"
#include "core/point.h"
#include "core/svector.h"
#include "core/tokenum.h"

#include <initializer_list>
#include <string>
#include <vector>

enum e_journal_rule {
    e_journal_rule_other,
    e_journal_rule_plan,
    e_journal_rule_housing,
    e_journal_rule_districts,
    e_journal_rule_services,
    e_journal_rule_town,
    e_journal_rule_hamlets,
    e_journal_rule_workforce,
    e_journal_rule_food,
    e_journal_rule_farming,
    e_journal_rule_supply,
    e_journal_rule_works,
    e_journal_rule_keep_works,
    e_journal_rule_guard_works,
    e_journal_rule_income,
    e_journal_rule_beauty,
    e_journal_rule_shrines,
    e_journal_rule_architects,
    e_journal_rule_street,
    e_journal_rule_roads,
    e_journal_rule_camps,
    e_journal_rule_square,
    e_journal_rule_gods,
    e_journal_rule_health,
    e_journal_rule_crime,
    e_journal_rule_requests,
    e_journal_rule_damage,
    e_journal_rule_repair,
    e_journal_rule_ruins,
    e_journal_rule_army,
    e_journal_rule_defend,
    e_journal_rule_funds,
    e_journal_rule_labour,
    e_journal_rule_jobs,
    e_journal_rule_trade,
    e_journal_rule_mood,
    e_journal_rule_tax,
    e_journal_rule_wages,
    e_journal_rule_salary,
    e_journal_rule_festival,
    e_journal_rule_gifts,
    e_journal_rule_monument,
    e_journal_rule_goal,
    e_journal_rule_exports,
    e_journal_rule_count
};
using e_journal_rule_tokens_t = token_holder<e_journal_rule, e_journal_rule_other, e_journal_rule_count>;
extern const e_journal_rule_tokens_t e_journal_rule_tokens;

enum e_journal_outcome {
    e_journal_outcome_none,
    e_journal_outcome_placed,
    e_journal_outcome_done,
    e_journal_outcome_no_site,
    e_journal_outcome_no_road,
    e_journal_outcome_no_funds,
    e_journal_outcome_no_labour,
    e_journal_outcome_not_allowed,
    e_journal_outcome_blocked,
    e_journal_outcome_waiting,
    e_journal_outcome_failed,
    e_journal_outcome_count
};
using e_journal_outcome_tokens_t = token_holder<e_journal_outcome, e_journal_outcome_none, e_journal_outcome_count>;
extern const e_journal_outcome_tokens_t e_journal_outcome_tokens;

struct journal_value_t {
    pcstr key;
    int number;
    pcstr text;
    pcstr prefix;

    journal_value_t(pcstr k, int v) : key(k), number(v), text(nullptr), prefix(nullptr) {}
    journal_value_t(pcstr k, pcstr t) : key(k), number(0), text(t ? t : ""), prefix(nullptr) {}
    journal_value_t(pcstr k, pcstr token, pcstr strip) : key(k), number(0), text(token), prefix(strip) {}
};
using journal_values_t = std::initializer_list<journal_value_t>;

struct finance_overview;

struct journal_site_t {
    tile2i tile;
    int score;
};

struct journal_search_t {
    e_building_type type = BUILDING_NONE;
    tile2i center = tile2i::invalid;
    int radius = 0;
    int tried = 0;
    int off_map = 0;
    int no_road = 0;
    int outside_zone = 0;
    int kept_free = 0;
    int candidates = -1;
    svector<journal_site_t, 3> best;
    bool hire_refused = false;
    bool mode_refused = false;
    tile2i placed = tile2i::invalid;
};

class governor_journal_t {
public:
    enum e_owner { e_owner_none, e_owner_reference, e_owner_city };

    class scope_t {
    public:
        explicit scope_t(e_journal_rule rule, e_building_type want = BUILDING_NONE, journal_values_t why = {});
        ~scope_t();
        scope_t(const scope_t&) = delete;
        scope_t& operator=(const scope_t&) = delete;

    private:
        friend class governor_journal_t;

        bool _live = false;
        scope_t* _parent = nullptr;
        e_journal_rule _rule = e_journal_rule_other;
        e_building_type _want = BUILDING_NONE;
        e_journal_outcome _outcome = e_journal_outcome_none;
        std::string _why;
        std::string _detail;
        svector<journal_search_t, 3> _searches;
        int _search_count = 0;
        tile2i _placed = tile2i::invalid;
        e_building_type _placed_type = BUILDING_NONE;
    };

    bool enabled() const;
    void set_forced(bool forced) { _forced = forced; }
    bool open() const { return _owner != e_owner_none; }
    e_owner owner() const { return _owner; }

    void open_reference(int mission, int seed);
    void open_city(int mission, pcstr name);
    void close(e_owner owner);
    void flush();

    void searched(const journal_search_t& search);
    void placed(e_building_type type, tile2i tile, bool ok);
    void why(journal_values_t values);
    void want(e_building_type type);
    void outcome(e_journal_outcome outcome, pcstr detail = nullptr);
    void detail(pcstr text);
    void refused_search(e_building_type type, tile2i center, int radius, bool hire);
    void act(e_journal_rule rule, pcstr action, journal_values_t why);
    void month();
    void result(int won_month, pcstr failed);

private:
    struct streak_t {
        e_journal_rule rule = e_journal_rule_other;
        e_building_type want = BUILDING_NONE;
        e_journal_outcome outcome = e_journal_outcome_none;
        int first_day = 0;
        int last_day = 0;
        int count = 0;
    };

    void start(e_owner owner, pcstr file, bool append, journal_values_t header);
    void finish_scope(scope_t& scope);
    void end_streak(e_journal_rule rule, e_building_type want);
    void write_streak(const streak_t& streak);
    void end_streaks();
    void begin_line(pcstr kind);
    void end_line();
    void put_key(pcstr key);
    void put_int(pcstr key, int value);
    void put_text(pcstr key, pcstr text);
    void put_token(pcstr key, pcstr token, pcstr prefix);
    void put_tile(pcstr key, tile2i tile);
    void put_search(const journal_search_t& search);
    void put_unstaffed();
    void put_services();
    void put_gods();
    void put_money(pcstr key, const finance_overview& year);
    void put_goods();
    void put_values(std::string& out, journal_values_t values) const;
    static void append_escaped(std::string& out, pcstr text);
    static void append_token(std::string& out, pcstr token, pcstr prefix);
    static e_journal_outcome derive(const scope_t& scope);
    static bool refusal(e_journal_outcome outcome);

    e_owner _owner = e_owner_none;
    bool _forced = false;
    bool _subscribed = false;
    int _last_month = -1;
    bstring256 _path;
    std::string _buffer;
    std::string _line;
    bool _first_field = true;
    scope_t* _top = nullptr;
    std::vector<streak_t> _streaks;
};

governor_journal_t& governor_journal();

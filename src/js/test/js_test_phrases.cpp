#include "js/test/js_test_common.h"
#include "city/city_resource.h"
#include "city/coverage.h"
#include "city/city_kingdome_relations.h"
#include "city/city_religion.h"
#include "city/city_sentiment.h"
#include "city/city_health.h"
#include "city/city_labor.h"
#include "city/city.h"
#include "city/city_figures.h"
#include "city/city_population.h"
#include "city/city_problems.h"
#include "core/bstring.h"
#include "core/xstring.h"
#include "figure/figure.h"
#include "figure/figure_phrase.h"

namespace {

    xstring weights_string(const city_problem_weights& w) {
        bstring128 s;
        for (uint8_t v : w.weights) {
            s.append_fmt("%d,", v);
        }
        s.append_fmt("%d,%d", w.total, w.none ? 1 : 0);
        return xstring(s.c_str());
    }

} // namespace

// Keeps the weights for __test_city_problem_weights / _pick / _next.
void ANK_FUNCTION_UNIFIED(__test_city_problem_load)(const bvariant_map& args) {
    city_problem_inputs in;
    in.health = args.i32("health", 0);
    in.food_supply_months = args.i32("food_supply_months", 0);
    in.invasion_running = args.bool_or_def("invasion_running", false);
    in.has_defenders = args.bool_or_def("has_defenders", false);
    in.favour_army_sent = args.bool_or_def("favour_army_sent", false);
    in.workers_allocated = args.i32("workers_allocated", 0);
    in.workers_needed = args.i32("workers_needed", 0);
    in.lowest_god_mood = args.i32("lowest_god_mood", 0);
    in.kingdom_rating = args.i32("kingdom_rating", 0);
    in.population = args.i32("population", 0);
    in.workers_unemployed = args.i32("workers_unemployed", 0);
    in.average_entertainment = args.i32("average_entertainment", 0);
    city_problem_last_weights() = city_problem_compute_weights(in);
}

// Returns "w0,..,w7,total,none".
static xstring __test_city_problem_weights() {
    return weights_string(city_problem_last_weights());
}
ANK_FUNCTION(__test_city_problem_weights)

static int __test_city_problem_pick(int random7) {
    return city_problem_pick(city_problem_last_weights(), random7);
}
ANK_FUNCTION_1(__test_city_problem_pick)

static int __test_city_problem_next(int phrase) {
    return city_problem_next(phrase);
}
ANK_FUNCTION_1(__test_city_problem_next)

static bool __test_city_problem_other_loaded(int phrase) {
    return city_problem_other_loaded(phrase);
}
ANK_FUNCTION_1(__test_city_problem_other_loaded)

// Puts the city into a state with no problem at all: every OG weight is calm.
static void __test_city_problem_calm() {
    city_health().value = 100;
    city_resource().food_supply_months = 12;
    for (auto& category : city_labor().categories) {
        category.workers_allocated = 0;
        category.workers_needed = 0;
    }
    for (auto& god : city_gods().gods) {
        god.mood = 100;
    }
    city_kingdome().rating = 100;
    city_population().current = 0;
    city_labor().workers_unemployed = 0;
    city_labor().unemployment_percentage = 0;
    city_labor().workers_needed = 0;
    city_avg_coverage().average_entertainment = 100;
    city_sentiment().value = 100;
}
ANK_FUNCTION(__test_city_problem_calm)

static void __test_city_problem_set(xstring key, int value) {
    if (key == "health") {
        city_health().value = value;
    } else if (key == "food_months") {
        city_resource().food_supply_months = (uint8_t)value;
    } else if (key == "kingdom") {
        city_kingdome().rating = (uint8_t)value;
    } else if (key == "entertainment") {
        city_avg_coverage().average_entertainment = value;
    } else if (key == "sentiment") {
        city_sentiment().value = value;
    } else if (key == "low_mood_cause") {
        city_sentiment().low_mood_cause = value;
    } else if (key == "unemployment_percentage") {
        city_labor().unemployment_percentage = (int8_t)value;
    } else if (key == "workers_needed") {
        city_labor().workers_needed = value;
    } else if (key == "god_mood") {
        for (auto& god : city_gods().gods) {
            god.mood = (uint8_t)value;
        }
    }
}
ANK_FUNCTION_2(__test_city_problem_set)

static void __test_figure_set_phrase_state(int fid, int action, int min_max_seen) {
    figure* f = figure_get(fid);
    if (!f || !f->is_valid()) {
        return;
    }
    f->action_state = (short)action;
    f->min_max_seen = (uint8_t)min_max_seen;
}
ANK_FUNCTION_3(__test_figure_set_phrase_state)

// Runs the OG phrase choice; returns "group:phrase:file".
static xstring __test_figure_phrase(int fid) {
    figure* f = figure_get(fid);
    if (!f || !f->is_valid()) {
        return {};
    }
    f->dcast()->setup_phrase();
    bstring128 s;
    s.printf("%d:%d:%s", f->phrase_group, f->phrase_id, f->phrase_sound.c_str());
    return xstring(s.c_str());
}
ANK_FUNCTION_1(__test_figure_phrase)

static xstring __test_figure_sound(int fid, pcstr key) {
    figure* f = figure_get(fid);
    return f && f->is_valid() ? f->dcast()->get_sound_reaction(xstring(key)).sound : xstring();
}
ANK_FUNCTION_2(__test_figure_sound)

static void __test_figure_set_phrase(int fid, int group, int phrase) {
    figure* f = figure_get(fid);
    if (!f || !f->is_valid()) {
        return;
    }
    f->phrase_group = (uint8_t)group;
    f->phrase_id = (int8_t)phrase;
    figure_phrase_apply(*f);
}
ANK_FUNCTION_3(__test_figure_set_phrase)

// The figure's current phrase without choosing a new one: "group:phrase:file".
static xstring __test_figure_phrase_now(int fid) {
    figure* f = figure_get(fid);
    if (!f || !f->is_valid()) {
        return {};
    }
    bstring128 s;
    s.printf("%d:%d:%s", f->phrase_group, f->phrase_id, f->phrase_sound.c_str());
    return xstring(s.c_str());
}
ANK_FUNCTION_1(__test_figure_phrase_now)

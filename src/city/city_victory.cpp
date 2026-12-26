#include "city/city_victory.h"
#include "city/city_figures.h"
#include "city/city_kingdome_relations.h"
#include "city/city_finance.h"
#include "city/ratings.h"
#include "game/sim_schedule.h"

#include "building/building_type.h"
#include "city/city.h"
#include "city/city_population.h"
#include "core/vfs/vfs.h"
#include "game/difficulty.h"
#include "game/game_config.h"
#include "io/gamestate/boilerplate.h"
#include "js/js_register.h"
#include "core/app_module.h"
#include "das/das_vm.h"
#include "core/profiler.h"
#include "core/xvalue.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "scenario/criteria.h"
#include "scenario/scenario.h"

#include <algorithm>

victory_rules_t DAS_CONFIG_TABLE(victory_rules);

city_victory_t& city_victory() {
    return xvalue<city_victory_t>::ref();
}

class victory_system : public sim_system {
public:
    const char* name() const override { return "victory"; }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_victory, SIM_PHASE_DAY, [](int) { city_victory().victory_check(); }});
    }
    void on_reset() override { city_victory().reset(); }
};

void ANK_REGISTER_APPLICATION_MODULE(register_victory_system) {
    static victory_system system;
    g_simulation.register_system(&system);
}

void city_victory_t::reset() {
    state = e_victory_state_none;
    force_win = false;
    force_lost = false;
    lost_by_population = false;
    lost_can_replay = false;
    script_goals.clear();
}

void city_victory_t::set_script_goal(const xstring& name, bool met) {
    for (script_goal_t& goal : script_goals) {
        if (goal.name == name) {
            goal.met = met;
            return;
        }
    }
    script_goals.push_back({name, met});
}

bool city_victory_t::script_goals_met() const {
    return std::all_of(script_goals.begin(), script_goals.end(), [](const script_goal_t& goal) { return goal.met; });
}

void city_victory_t::victory_check() {
    if (!scenario().is_open_play) {
        const bvariant_map args{{"population", city_population().current}};
        emit("event_update_victory_state", args);
    }
    das_vm().script_call("victory_check");
}

int city_victory_end_year() {
    int end_year = scenario_criteria().max_year();
    if (scenario().win_criteria.time_limit.enabled) {
        end_year += victory_rules.time_limit_extra_years.get();
    }
    return end_year;
}

int city_count_houses_at_least(int min_level) {
    if (min_level < HOUSE_CRUDE_HUT) {
        min_level = HOUSE_CRUDE_HUT;
    }

    int count = 0;
    for (int level = min_level; level < HOUSE_LEVEL_MAX; level++) {
        count += city_population().housing_type_counts[level];
    }
    return count;
}

static bool burial_provisions_complete() {
    for (int r = RESOURCES_MIN; r < RESOURCES_MAX; r++) {
        const auto& bp = scenario().monuments.burial_provisions[r];
        if (bp.dispatched < bp.required) {
            return false;
        }
    }
    return true;
}

// The remake's editor-events fix: a time limit ends the mission even with the goals met, and survival wins at the
// end year when the mission has no other goal.
static e_victory_state fixed_editor_events_time_check(e_victory_state st, bool& has_goals) {
    const auto& wc = scenario().win_criteria;
    const bool had_goals = has_goals;
    if (simtime().year >= city_victory_end_year()) {
        if (wc.time_limit.enabled) {
            st = e_victory_state_lost;
        } else if (wc.survival_time.enabled) {
            if (!had_goals) {
                st = e_victory_state_won;
            } else if (st != e_victory_state_won) {
                st = e_victory_state_lost;
            }
        }
    } else if (wc.survival_time.enabled) {
        st = e_victory_state_none;
    }

    if (wc.time_limit.enabled || wc.survival_time.enabled) {
        has_goals = true;
    }
    return st;
}

e_victory_state city_victory_t::determine_state() {
    const auto& wc = scenario().win_criteria;
    lost_by_population = false;

    e_victory_state st = e_victory_state_won;
    int goals = 0;
    if (wc.culture.enabled) {
        goals++;
        if (city_ratings().culture < wc.culture.goal) {
            st = e_victory_state_none;
        }
    }
    if (wc.prosperity.enabled) {
        goals++;
        if (city_ratings().prosperity < wc.prosperity.goal) {
            st = e_victory_state_none;
        }
    }
    if (wc.population.enabled) {
        goals++;
        if (city_population().current < wc.population.goal) {
            st = e_victory_state_none;
        }
    }
    if (wc.monuments.enabled) {
        goals++;
        if (city_ratings().monument < wc.monuments.goal || !burial_provisions_complete()) {
            st = e_victory_state_none;
        }
    }
    if (wc.kingdom.enabled) {
        goals++;
        if (city_kingdome().rating < wc.kingdom.goal) {
            st = e_victory_state_none;
        }
    }
    if (wc.housing_count.enabled && wc.housing_count.goal != 0) {
        goals++;
        const int min_level = wc.housing_level.enabled ? wc.housing_level.goal : 0;
        if (city_count_houses_at_least(min_level) < wc.housing_count.goal) {
            st = e_victory_state_none;
        }
    }
    if (!script_goals_met()) {
        st = e_victory_state_none;
    }

    if (!!game_features::gameplay_fix_editor_events) {
        bool has_goals = goals > 0;
        if (!has_goals) {
            st = e_victory_state_none;
        }
        st = fixed_editor_events_time_check(st, has_goals);
        goals = has_goals ? 1 : 0;
    } else {
        const bool time_limit = wc.time_limit.enabled;
        const bool survival = wc.survival_time.enabled;
        bool check_time = true;
        if (goals <= 0) {
            st = e_victory_state_none;
            goals += time_limit ? 1 : 0;
            goals += survival ? 1 : 0;
        } else if (st == e_victory_state_won && !survival) {
            check_time = false;
        }

        if (check_time) {
            if (simtime().year >= city_victory_end_year()) {
                if (time_limit) {
                    st = e_victory_state_lost;
                } else if (survival && st == e_victory_state_none) {
                    st = e_victory_state_lost;
                }
            } else if (survival) {
                st = e_victory_state_none;
            }
        }
    }

    const auto& figures = city_figures();
    const int invaders = figures.total_invading_enemies();
    const int fraction = std::max(1, victory_rules.lost_population_fraction);
    if (invaders > figures.soldiers + victory_rules.lost_population_extra_enemies
        && city_population().current < city_population().highest_ever / fraction) {
        st = e_victory_state_lost;
        lost_by_population = true;
    }
    if (invaders > 0 && city_population().current <= 0) {
        st = e_victory_state_lost;
        lost_by_population = true;
    }

    if (goals <= 0) {
        st = e_victory_state_none;
    }
    return st;
}

void city_victory_t::lost_cleanup() {
    if (scenario().scmode != e_scenario_custom_map) {
        lost_can_replay = true;
        return;
    }
    const xstring& map = scenario().scenario_name;
    lost_can_replay = !map.empty() && vfs::file_exists(fullpath_maps(map.c_str()));
}

e_defeat_options city_victory_t::defeat_options() const {
    if (!lost_by_population) {
        if (!lost_can_replay) {
            return e_defeat_options_new_game;
        }
        if (scenario().win_criteria.time_limit.enabled && difficulty().get() > DIFFICULTY_VERY_EASY) {
            return e_defeat_options_lower_difficulty;
        }
    }
    return lost_can_replay ? e_defeat_options_replay : e_defeat_options_new_game;
}

void city_victory_t::lower_difficulty() {
    const int value = std::min<int>(difficulty().get() - 1, victory_rules.lower_difficulty_max);
    difficulty().set((e_difficulty)value);
}

void city_victory_t::continue_governing(int months) {
    scenario().has_won = true;
    scenario().continue_months_left += months;
    scenario().continue_months_chosen = months;
    city_kingdome().salary_rank = 0;
    city_kingdome().salary_amount = 0;
}

// OG city_victory_score (monument_city.c); OG has no guard against the first month (months 0).
int city_victory_score(int months, int monument_weight) {
    const double m = std::max(months, 1);
    const double weight = monument_weight;
    const int ratings = city_kingdome().rating + city_ratings().prosperity + city_ratings().culture;
    const double rating_part = (double)ratings * ((double)city_population().current * 0.002);
    const double monument_part = (weight / (m * m * 0.00015625)) * (weight * 20.0);
    double score = monument_part + rating_part;
    score = score + (double)(int)city_finance().treasury() / (m * 0.03333333333333333);
    score = score * (((double)difficulty().get() + 1.0) * 0.3333333333333333);
    return (int)(int64_t)score - city_finance().cheated_money;
}

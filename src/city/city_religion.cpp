#include "city_religion.h"
#include "city/buildings.h"
#include "city/city_population.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "core/app_module.h"
#include "game/sim_schedule.h"
#include "city/city_religion_chunks.h"
#include "core/xvalue.h"
#include "io/chunk_serializer.h"

#include "building/construction_blessing.h"
#include "city/coverage.h"
#include "city/city.h"
#include "game/game_events.h"
#include "city/city_message.h"
#include "core/profiler.h"
#include "core/calc.h"
#include "core/log.h"
#include "core/random.h"
#include "game/game_config.h"
#include "scenario/scenario.h"
#include "game/difficulty.h"
#include "core/stable_array.h"
#include "das/das_vm.h"
#include "core/config_registry.h"

#include <algorithm>
#include <array>

e_god_tokens_t ANK_CONFIG_ENUM(e_god_tokens);

stable_array<god_state::static_params_t> DAS_CONFIG_TABLE(god_buildings);

struct god_mood_bolts_t {
    int min_mood;
    int_dcy happy_ankhs;
    int_dcy wrath_bolts;
};
static std::vector<god_mood_bolts_t> god_mood_bolts;
static das_table_reset reset_god_mood_bolts([] { god_mood_bolts.clear(); });

void city_gods_t::add_mood_bolts(int min_mood, const std::vector<int>& happy_ankhs,
  const std::vector<int>& wrath_bolts) {
    if (happy_ankhs.size() != DIFFICULTY_MAX || wrath_bolts.size() != DIFFICULTY_MAX) {
        logs::warn("[gods] row for mood %d is ignored: %d ankhs and %d bolts instead of one per difficulty", min_mood,
          (int)happy_ankhs.size(), (int)wrath_bolts.size());
        return;
    }
    god_mood_bolts_t& row = god_mood_bolts.emplace_back();
    row.min_mood = min_mood;
    row.happy_ankhs.value = happy_ankhs;
    row.wrath_bolts.value = wrath_bolts;
}

city_gods_t& city_gods() {
    return xvalue<city_gods_t>::ref();
}

void city_gods_t::reset() {
    *this = {};
    for (auto& god : gods) {
        god.type = e_god(std::distance(gods, &god));
        god.target_mood = 50;
        god.mood = 50;
    }
}

int city_gods_t::coverage_avg(e_god god) {
    return coverage[god];
}

int city_gods_t::god_coverage_total(e_god god, e_building_type shrine, e_building_type temple,
  e_building_type complex) {
    switch (is_god_known(god)) {
    default:
        return 0;

    case GOD_STATUS_KNOWN: {
        const int shrine_cov = 300 * city_building_stats().count_active(shrine);
        const int temple_cov = 750 * city_building_stats().count_active(temple);
        const int complex_cov = 8000 * city_building_stats().count_active(complex);
        const int total_cov = shrine_cov + temple_cov + complex_cov;
        return total_cov;
    }

    case GOD_STATUS_PATRON: {
        const int shrine_cov = 150 * city_building_stats().count_active(shrine);
        const int temple_cov = 375 * city_building_stats().count_active(temple);
        const int complex_cov = 8000 * city_building_stats().count_active(complex);
        const int total_cov = shrine_cov + temple_cov + complex_cov;
        return total_cov;
    }
    }
}

void city_gods_t::calc_coverage() {
    int pop = city_population().current;

    int known_gods_num = 0;
    for (e_god i = GOD_OSIRIS; i < MAX_GODS; ++i) {
        if (is_god_known((e_god)i) != GOD_STATUS_UNKNOWN) {
            known_gods_num++;
        }
    }

    if (known_gods_num <= 0) {
        return;
    }

    auto god_coverage_pct = [this, pop](e_god g, e_building_type s, e_building_type t, e_building_type c) {
        return std::min(calc_percentage(god_coverage_total(g, s, t, c), pop), 100);
    };

    coverage[GOD_OSIRIS]
      = god_coverage_pct(GOD_OSIRIS, BUILDING_SHRINE_OSIRIS, BUILDING_TEMPLE_OSIRIS, BUILDING_TEMPLE_COMPLEX_OSIRIS);
    coverage[GOD_RA] = god_coverage_pct(GOD_RA, BUILDING_SHRINE_RA, BUILDING_TEMPLE_RA, BUILDING_TEMPLE_COMPLEX_RA);
    coverage[GOD_PTAH]
      = god_coverage_pct(GOD_PTAH, BUILDING_SHRINE_PTAH, BUILDING_TEMPLE_PTAH, BUILDING_TEMPLE_COMPLEX_PTAH);
    coverage[GOD_SETH]
      = god_coverage_pct(GOD_SETH, BUILDING_SHRINE_SETH, BUILDING_TEMPLE_SETH, BUILDING_TEMPLE_COMPLEX_SETH);
    coverage[GOD_BAST]
      = god_coverage_pct(GOD_BAST, BUILDING_SHRINE_BAST, BUILDING_TEMPLE_BAST, BUILDING_TEMPLE_COMPLEX_BAST);

    int result = coverage[GOD_OSIRIS] + coverage[GOD_RA] + coverage[GOD_PTAH] + coverage[GOD_SETH] + coverage[GOD_BAST];

    coverage_common = (result / known_gods_num);
}

city_gods_t::god_states city_gods_t::known_gods() {
    god_states r;
    for (e_god i = GOD_OSIRIS; i < MAX_GODS; ++i) {
        if (is_god_known((e_god)i) != GOD_STATUS_UNKNOWN) {
            r.push_back(&gods[i]);
        }
    }

    return r;
}

e_god_status city_gods_t::is_god_known(e_god god) {
    return gods[god].is_known;
}

e_god city_gods_t::patron_or_local_god() const {
    for (const e_god_status status : {GOD_STATUS_PATRON, GOD_STATUS_KNOWN}) {
        for (e_god god = GOD_OSIRIS; god < MAX_GODS; ++god) {
            if (gods[god].is_known == status) {
                return god;
            }
        }
    }
    return GOD_OSIRIS;
}

void city_gods_t::set_god_known(e_god god, e_god_status v) {
    gods[god].is_known = v;
}

void city_gods_t::call_god(e_god god, pcstr act) {
    static constexpr std::array<pcstr, MAX_GODS> names = {"osiris", "ra", "ptah", "seth", "bast"};
    if (god >= GOD_OSIRIS && god < MAX_GODS) {
        das_vm().script_call(bstring64(names[god], "_", act).c_str());
    }
}

void city_gods_t::perform_major_blessing(e_god god, bool force_construction) {
    if (!construction_blessing().try_bless(god, true, force_construction)) {
        call_god(god, "major_blessing");
    }
}

void city_gods_t::perform_minor_blessing(e_god god, bool force_construction) {
    if (!construction_blessing().try_bless(god, false, force_construction)) {
        call_god(god, "minor_blessing");
    }
}

void city_gods_t::perform_major_curse(e_god god) {
    call_god(god, "major_curse");
}

void city_gods_t::perform_minor_curse(e_god god) {
    call_god(god, "minor_curse");
}

void city_gods_t::update_curses_and_blessings(e_god randm_god, e_god_event force) {
    if (randm_god >= MAX_GODS) {
        if (calculate_least_happy_god()) {
            randm_god = (e_god)(least_happy_god - 1);
        }
    }

    // perform curses/blessings
    if (randm_god < MAX_GODS) {
        god_state* god = &gods[randm_god];

        if (force == GOD_EVENT_MAJOR_BLESSING
            || (force == GED_EVENT_UNKNOWN && god->happy_ankhs == 50 && god->months_since_festival < 15)) {
            /* ***** MAJOR BLESSINGS ***** */
            perform_major_blessing((e_god)randm_god);
            god->happy_ankhs = 0;
            god->mood = calc_bound(god->mood - 30, 0, 100);
        } else if (force == GOD_EVENT_MINOR_BLESSING
                   || (force == -1 && god->happy_ankhs > 19 && god->months_since_festival < 15)) {
            /* ***** MINOR BLESSINGS ***** */
            perform_minor_blessing(randm_god);
            god->happy_ankhs = 0;
            god->mood = calc_bound(god->mood - 12, 0, 100);
        } else if (force == GOD_EVENT_MAJOR_CURSE
                   || (force == -1 && god->wrath_bolts == 50 && god->months_since_festival > 3)) {
            /* ***** MAJOR CURSES ***** */
            perform_major_curse(randm_god);
            god->wrath_bolts = 0;
            god->mood = calc_bound(god->mood + 30, 0, 100);
        } else if (force == GOD_EVENT_MINOR_CURSE
                   || (force == -1 && god->wrath_bolts > 19 && god->months_since_festival > 3)) {
            /* ***** MINOR CURSES ***** */
            perform_minor_curse(randm_god);
            god->wrath_bolts = 0;
            god->mood = calc_bound(god->mood + 12, 0, 100);
        }
    }
}

void city_gods_t::calculate_gods_mood_targets() {
    const auto& known = known_gods();
    if (scenario().env.gods_least_mood > 0) {
        for (auto* god : known) {
            god->target_mood = scenario().env.gods_least_mood;
            god->mood = scenario().env.gods_least_mood;
        }
        return;
    }

    // base happiness: percentage of houses covered
    for (auto* god : known) {
        god->target_mood = coverage_avg(god->type);
    }

    int max_temples = 0;
    e_god max_god = GOD_UNKNOWN;

    int min_temples = 100000;
    e_god min_god = GOD_UNKNOWN;

    for (auto* god : known) {
        int num_temples = 0;
        switch (god->type) {
        case GOD_OSIRIS:
            num_temples = city_building_stats().count_total({BUILDING_TEMPLE_OSIRIS, BUILDING_TEMPLE_COMPLEX_OSIRIS});
            break;
        case GOD_RA:
            num_temples = city_building_stats().count_total({BUILDING_TEMPLE_RA, BUILDING_TEMPLE_COMPLEX_RA});
            break;
        case GOD_PTAH:
            num_temples = city_building_stats().count_total({BUILDING_TEMPLE_PTAH, BUILDING_TEMPLE_COMPLEX_PTAH});
            break;
        case GOD_SETH:
            num_temples = city_building_stats().count_total({BUILDING_TEMPLE_SETH, BUILDING_TEMPLE_COMPLEX_SETH});
            break;
        case GOD_BAST:
            num_temples = city_building_stats().count_total({BUILDING_TEMPLE_BAST, BUILDING_TEMPLE_COMPLEX_BAST});
            break;

        default:
            assert(false);
        }

        if (num_temples == max_temples) {
            max_god = GOD_UNKNOWN;
        } else if (num_temples > max_temples) {
            max_temples = num_temples;
            max_god = god->type;
        }

        if (num_temples == min_temples) {
            min_god = GOD_UNKNOWN;
        } else if (num_temples < min_temples) {
            min_temples = num_temples;
            min_god = god->type;
        }
    }

    // happiness factor based on months since festival (max 40)
    for (auto* god : known) {
        int festival_penalty = god->months_since_festival;
        if (festival_penalty > 40)
            festival_penalty = 40;

        god->target_mood = calc_bound(god->target_mood + 12 - festival_penalty, 0, 100);
    }

    //    if (!(config_get(CONFIG_GP_CH_JEALOUS_GODS))) {
    //        if (max_god < MAX_GODS) {
    //            if (city_data.religion.gods[max_god].target_mood >= 50)
    //                city_data.religion.gods[max_god].target_mood = 100;
    //            else
    //                city_data.religion.gods[max_god].target_mood += 50;
    //        }
    //        if (min_god < MAX_GODS)
    //            city_data.religion.gods[min_god].target_mood -= 25;
    //    }

    int points = calc_bound((city_population().current - 350) / 50, 0, 5);
    int min_mood = 50 - 10 * points;
    int max_mood = 50 + 10 * points;

    for (auto* god : known) {
        god->target_mood = calc_bound(god->target_mood, min_mood, max_mood);
    }
}

void city_gods_t::update_mood(e_god randm_god) {
    const auto& known = known_gods();
    for (auto* god : known) {
        if (god->mood < god->target_mood) {
            god->mood++;
        } else if (god->mood > god->target_mood) {
            god->mood--;
        }

        god->mood = std::max(god->mood, scenario().env.gods_least_mood);

        if (god->mood > 50) 
            god->curse_done = false;

        if (god->mood < 50)
            god->blessing_done = false;
    }

    // update anger/happiness/bolt icons/etc.
    if (is_god_known(randm_god) != GOD_STATUS_UNKNOWN) { // OG code checks "randm_god < MAX_GODS" which is
                                                         // redundant.
        god_state* god = &gods[randm_god];
        if (god->mood >= 50) {
            god->wrath_bolts = 0;
        }

        for (const auto& band : god_mood_bolts) {
            if (god->mood >= band.min_mood) {
                god->happy_ankhs = (uint8_t)std::min(god->happy_ankhs + band.happy_ankhs.get(), 50);
                god->wrath_bolts = (uint8_t)std::min(god->wrath_bolts + band.wrath_bolts.get(), 50);
                break;
            }
        }
    }

    for (auto& god : gods) {
        if (god.mood < 50) {
            god.happy_ankhs = 0;
        }

        if (god.mood > 50) {
            god.wrath_bolts = 0;
        }
    }
}

template<typename T>
void reduce_month(T &m) { if (m > 0) { m--; }};

void city_gods_t::update_monthly_data(e_god randm_god) {
    // update festival counter
    const auto& known = known_gods();
    for (auto* god : known) {
        god->months_since_festival++;
    }

    // OG gods.c discard_random_roll(): one crt rand() is thrown away before the monthly event.
    anti_scum_random_15bit();
    update_curses_and_blessings(randm_god, (e_god_event)-1);

    // post city message about the gods being angery
    int min_happiness = 100;
    for (auto* god : known) {
        if (god->mood < min_happiness) {
           min_happiness = god->mood;
        }
    }

    if (angry_message_delay > 0) {
        angry_message_delay--;
    } else if (min_happiness < 30) { // message delay = 0 and there's a god with mood < 30
        angry_message_delay = 20;
        if (min_happiness < 10) {
            messages::popup("message_gods_wrathful", 0, 0);
        }
    }

    // update status effects with limited durations
    reduce_month(ra_slightly_increased_trading_months_left);
    reduce_month(ra_harshly_reduced_trading_months_left);
    reduce_month(ra_slightly_reduced_trading_months_left);
    reduce_month(ra_150_export_profits_months_left);
    reduce_month(ra_no_traders_months_left);
}

void city_gods_t::update() {
    OZZY_PROFILER_FUNCTION();
    calc_coverage();
    calculate_gods_mood_targets();

    // OG gods.c draws the daily god before checking whether gods are enabled.
    e_god randm_god = e_god(anti_scum_random_15bit() % MAX_GODS);

    if (!game_features::gameopt_gods_enabled) {
        return;
    }

    update_mood(randm_god);

    //        perform_minor_blessing(GOD_PTAH); // TODO: DEBUGGING
    //        BAST_houses_destruction();

    // at the start of every month
    if (simtime().day == 0) {
        update_monthly_data(randm_god);
    }
}

e_god city_gods_t::find_least_happy_god() const {
    e_god max_god = GOD_UNKNOWN;
    int max_wrath = 0;
    // first, check who's the most enraged (number of bolts)
    for (const god_state& god : gods) {
        if (god.is_known != GOD_STATUS_UNKNOWN && god.wrath_bolts > max_wrath) {
            max_god = god.type;
            max_wrath = god.wrath_bolts;
        }
    }

    if (max_god != GOD_UNKNOWN) {
        return max_god;
    }

    int min_happiness = 40;
    // lastly, check who's the least happy
    for (const god_state& god : gods) {
        if (god.is_known != GOD_STATUS_UNKNOWN && god.mood < min_happiness) {
            max_god = god.type;
            min_happiness = god.mood;
        }
    }

    return max_god;
}

bool city_gods_t::calculate_least_happy_god() {
    least_happy_god = find_least_happy_god();
    return least_happy_god != GOD_OSIRIS || gods[GOD_OSIRIS].wrath_bolts > 0;
}

int city_gods_t::god_happiness(e_god god_id) {
    return gods[god_id].mood;
}

int city_gods_t::god_wrath_bolts(e_god god_id) {
    return gods[god_id].wrath_bolts;
}

int city_gods_t::god_happy_angels(e_god god_id) {
    return gods[god_id].happy_ankhs;
}

e_god_mood city_gods_t::least_mood() {
    int least_god_happiness = 100;
    const auto& known = known_gods();
    for (auto* god : known) {
        int happiness = god_happiness(god->type);
        if (happiness < least_god_happiness) {
            least_god_happiness = happiness;
        }
    }

    if (least_god_happiness < 10) {
        return GOD_MOOD_WRATHFUL;
    } else if (least_god_happiness < 20) {
        return GOD_MOOD_VERY_ANGRY;
    } else if (least_god_happiness < 40) {
        return GOD_MOOD_ANGRY;
    } else if (least_god_happiness < 51) {
        return GOD_MOOD_INDIFIRENT;
    } else if (least_god_happiness < 65) {
        return GOD_MOOD_FINE;
    } else if (least_god_happiness < 80) {
        return GOD_MOOD_PLEASURE;
    } else {
        return GOD_MOOD_EXALTED;
    }
}

int city_gods_t::months_since_festival(e_god god_id) {
    return gods[god_id].months_since_festival;
}

int city_gods_t::months_since_last_festival() {
    uint32_t since_last_festival_months = 999;
    for (auto &g : gods) {
        since_last_festival_months = std::min<int>(since_last_festival_months, g.months_since_festival);
    }

    return since_last_festival_months;
}

e_god city_gods_t::get_least_happy_god() {
    return (e_god)(this->least_happy_god - 1);
}

int city_gods_t::spirit_of_seth_power() {
    return seth_crush_enemy_troops;
}

void city_gods_t::spirit_of_seth_mark_used() {
    seth_crush_enemy_troops = 0;
}

const god_state::static_params_t &god_state::static_params() const {
    return god_buildings[type];
}

class gods_sim_system : public sim_system {
public:
    const char* name() const override { return "religion"; }
    void on_reset() override { city_gods().reset(); }
    void push_save_sections() override { g_chunk_io.push_chunk<city_gods_chunk>(city_gods_chunk::size, false); }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_religion, SIM_PHASE_TICK, [](int) { city_gods().update(); }, 1});
    }
};

void ANK_REGISTER_APPLICATION_MODULE(register_religion_system) {
    static gods_sim_system system;
    g_simulation.register_system(&system);
}

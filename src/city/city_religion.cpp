#include "city_religion.h"
#include "city/buildings.h"
#include "city/city_kingdome_relations.h"
#include "city/city_population.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "core/app_module.h"
#include "game/sim_schedule.h"
#include "city/city_religion_chunks.h"
#include "core/xvalue.h"
#include "io/chunk_serializer.h"

#include "building/construction_blessing.h"
#include "building/building_granary.h"
#include "building/building_storage_yard.h"
#include "building/building_house.h"
#include "city/coverage.h"
#include "city/city.h"
#include "game/game_events.h"
#include "city/city_health.h"
#include "city/city_message.h"
#include "core/profiler.h"
#include "core/calc.h"
#include "core/log.h"
#include "core/random.h"
#include "figure/formation.h"
#include "city_floods.h"
#include "game/game_config.h"
#include "grid/routing/routing.h"
#include "ratings.h"
#include "scenario/scenario_invasion.h"
#include "scenario/scenario.h"
#include "city_religion_seth.h"
#include "city_religion_osiris.h"
#include "city_religion_ra.h"
#include "city_religion_ptah.h"
#include "city_religion_bast.h"
#include "core/console_command.h"
#include "city/city_warnings.h"
#include "game/difficulty.h"
#include "core/stable_array.h"
#include "das/das_vm.h"
#include "core/config_registry.h"

#include <algorithm>
#include <array>

e_god_tokens_t ANK_CONFIG_ENUM(e_god_tokens);
e_god_short_tokens_t e_god_short_tokens;

e_god find_god_id_from_short_name(pcstr god_name) {
    for (const auto& it: e_god_short_tokens.values) {
        if (!::strcmp(god_name, it.name)) {
            return (e_god)it.id;
        }
    }
    return GOD_UNKNOWN;
}

declare_console_command_p(god_minor_blessing) {
    e_god god = find_god_id_from_short_name(args.next_str().c_str());
    if (god != GOD_UNKNOWN) {
        city_gods().perform_minor_blessing(god, /*force_construction=*/true);
        events::emit(event_city_warning{ "Cheated minor blessing" });
    }
}

declare_console_command_p(god_major_blessing) {
    int god_id = args.next_int(0);
    city_gods().perform_major_blessing((e_god)god_id, /*force_construction=*/true);

    events::emit(event_city_warning{ "Casted major upset" });
}

declare_console_command_p(god_minor_curse) {
    int god_id = args.next_int(0);
    city_gods().perform_minor_curse((e_god)god_id);

    events::emit(event_city_warning{ "Casted major upset" });
}

declare_console_command_p(god_major_curse) {
    int god_id = args.next_int(0);
    city_gods().perform_major_curse((e_god)god_id);

    events::emit(event_city_warning{ "Casted upset" });
}

declare_console_command_p(ra_no_trade) {
    int nomonth = args.next_int(0);

    city_gods().ra_no_traders_months_left = nomonth;
    city_gods().ra_harshly_reduced_trading_months_left = nomonth;
    events::emit(event_city_console_text{bstring64("Ra no month trade ", nomonth).c_str()});
}

declare_console_command_p(reset_god_moods) {
    for (auto& god : city_gods().gods) {
        god.target_mood = 50;
        god.mood = 50;
        god.wrath_bolts = 0;
        god.happy_ankhs = 0;
        god.blessing_done = false;
        god.curse_done = false;
    }
    out.println("God moods reset to initial values (50)");
}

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

city_god* city_gods_t::get(e_god god) {
    switch (god) {
    case GOD_OSIRIS: return &god_osiris;
    case GOD_RA: return &god_ra;
    case GOD_PTAH: return &god_ptah;
    case GOD_SETH: return &god_seth;
    case GOD_BAST: return &god_bast;
    }

    return nullptr;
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


bool city_gods_t::PTAH_warehouse_restock() {
    // fill warehouses with gems, clay, pottery, flax, linen, or jewelry
    e_resource resources[6] = {RESOURCE_GEMS, RESOURCE_CLAY, RESOURCE_POTTERY, RESOURCE_FLAX, RESOURCE_LINEN, RESOURCE_LUXURY_GOODS};

    building_storage_yard* chosen_yard = nullptr;
    int lowest_stock_found = 10000;
    buildings_valid_do<building_storage_yard>([&] (building_storage_yard *warehouse) {
        int total_stored = 0;
        for (int j = 0; j < 6; ++j) {
            total_stored += warehouse->amount(resources[j]);
        }

        if (total_stored > 0 && total_stored < lowest_stock_found) {
            lowest_stock_found = total_stored;
            chosen_yard = warehouse;
        }
    });

    e_resource chosen_resource = RESOURCE_NONE;
    int lowest_resource_found = 10000;
    if (lowest_stock_found > 0 && chosen_yard != nullptr) {
        for (int i = 0; i < 6; ++i) {
            int stored = chosen_yard->amount(resources[i]);
            if (stored > 0 && stored < lowest_resource_found) {
                lowest_resource_found = stored;
                chosen_resource = resources[i];
            }
        }

        if (chosen_resource > 0) {
            chosen_yard->add_resource(chosen_resource, 999999, /*force*/true); // because I'm lazy.
            bool was_added = (chosen_yard->amount(chosen_resource) == lowest_resource_found);
            return !was_added;
        }
    }

    return false;
}

bool city_gods_t::PTAH_industry_restock() {
    if (!is_god_known(GOD_PTAH)) {
        return false;
    }

    // restocks shipwrights, weavers and jewelers
    e_building_type industries[3] = {BUILDING_SHIPWRIGHT, BUILDING_WEAVER_WORKSHOP, BUILDING_JEWELS_WORKSHOP};
    e_resource industry_resource[3] = {RESOURCE_NONE, RESOURCE_LINEN, RESOURCE_LUXURY_GOODS};

    // search for industries
    int industries_found = 0;
    for (int i = 0; i < 3; ++i) {
        if (city_building_stats().count_total(industries[i]) > 0
            || (industry_resource[i] != RESOURCE_NONE
                && city_building_stats().count_industry_active(industry_resource[i]) > 0)) {
            industries_found++;
        } else {
            industries[i] = BUILDING_NONE;
        }
    }

    if (industries_found == 0) {
        return false;
    }

    int randm = anti_scum_random_15bit() % industries_found;
    int industry = 0;

    for (int i = 0; i < 3; ++i) {
        if (industries[i] > 0) {
            if (industry++ == randm) {
                for (int j = 1; j < MAX_BUILDINGS; j++) {
                    building* b = building_get(j);
                    if (b->state != BUILDING_STATE_VALID || b->type != industries[i])
                        continue;

                    b->stored_first().value = std::clamp<short>(b->stored_first().value , 200, 9999);
                }
                return true;
            }
        }
    }
    return false;
}

bool city_gods_t::PTAH_warehouse_destruction() {
    if (!is_god_known(GOD_PTAH)) {
        return false;
    }

    // destroy the "best" warehouse found (most stocked up)
    int max_stored = 0;
    building_storage_yard* max_building = nullptr;

    for (int i = 1; i < MAX_BUILDINGS; i++) {
        building_storage_yard *warehouse = building_get(i)->dcast_storage_yard();
        if (!warehouse || !warehouse->is_valid())
            continue;

        int total_stored = 0;
        for (e_resource r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
            total_stored += warehouse->amount(r);
        }

        if (total_stored > max_stored) {
            max_stored = total_stored;
            max_building = warehouse;
        }
    }

    if (max_building == nullptr) {
        return false;
    }
    //    message_manager().disable_sound_for_next_message();
    //    city_message_post(false, MESSAGE_FIRE, max_building->type, max_building->tile.grid_offset());
    max_building->base.destroy_by_fire();
    routing().update_land();
    return true;
}

bool city_gods_t::PTAH_industry_destruction() {
    // destroys random industry, if found
    e_building_type industries[6] = {BUILDING_GOLD_MINE, BUILDING_GEMSTONE_MINE, BUILDING_CLAY_PIT, BUILDING_SHIPWRIGHT, BUILDING_WEAVER_WORKSHOP, BUILDING_JEWELS_WORKSHOP};
    e_resource industry_resource[6] = {RESOURCE_GOLD, RESOURCE_GEMS, RESOURCE_CLAY, RESOURCE_NONE, RESOURCE_LINEN, RESOURCE_LUXURY_GOODS};

    // search for industries
    int industries_found = 0;
    for (int i = 0; i < 6; ++i) {
        if (city_building_stats().count_total(industries[i]) > 0
            || (industry_resource[i] != RESOURCE_NONE
                && city_building_stats().count_industry_active(industry_resource[i]) > 0)) {
            industries_found++;
        } else {
            industries[i] = BUILDING_NONE;
        }
    }

    if (industries_found == 0) {
        return false;
    }

    int randm = anti_scum_random_15bit() % industries_found;
    int industry = 0;
    for (int i = 0; i < 6; ++i) {
        if (industries[i] > 0) {
            if (industry++ == randm) {
                for (int j = 1; j < MAX_BUILDINGS; j++) {
                    building* b = building_get(j);
                    if (b->state != BUILDING_STATE_VALID)
                        continue;

                    if (b->type == industries[i]) {
                        b->destroy_by_fire();
                        //                        FUN_0046cf10((int)building_id,0);
                        //                        FUN_004693e0(building_id,1);
                    }
                }
                //                FUN_0053adb0(0x11);
                //                FUN_00517090();
                //                FUN_00517380();
                routing().update_land();
                return true;
            }
        }
    }
    return false;
}

static bool SETH_ships_destruction() {
    // TODO
    //                figure_sink_all_ships();
    //                city_data.religion.neptune_sank_ships = 1;
    return 0;
}


static bool BAST_refill_houses_and_bazaar() {
    // TODO
    //            city_sentiment_change_happiness(25);
    // TODO
    //            city_sentiment_set_max_happiness(40);
    //            city_sentiment_change_happiness(-10);
    //            if (city_city_health().value >= 80)
    //                city_health_change(-50);
    //            else if (city_city_health().value >= 60)
    //                city_health_change(-40);
    //            else
    //                city_health_change(-20);
    //            city_data.religion.venus_curse_active = true;
    //            city_sentiment_update();
    return 0;
}

static int compare_house_level(int A, int B) {
    auto housea = building_get(A)->dcast_house();
    auto houseb = building_get(B)->dcast_house();

    const e_house_level hA = housea->house_level();
    const e_house_level hB = houseb->house_level();

    if (hA < hB)
        return -1;
    else if (hA > hB)
        return 1;

    return 0;
}

static void rearrange_CHILD(int arr[20], int first, int last) {
    if (first >= last)
        return;

    int A, B;
    while (first < last) {
        A = first;
        B = first + 1;

        while (B <= last) {
            if (compare_house_level(arr[B], arr[A]) > 0) // A is more evolved
                A = B;
            B++;
        }
        std::swap(arr[A], arr[last]);
        last--;
    }
}

static void rearrange_dark_magic(int arr[20]) {
    auto DBG = (int(*)[20])arr;

    int cache_first[30];
    int cache_last[30];
    int j = 0;

    int first = 0;
    int last = 19;

    int A, B;
    int size;

REDO:
    size = last - first + 1; // starts with 20
    if (size > 8) {
        std::swap(arr[first], arr[size / 2]);

        A = first;
        B = last + 1;

        while (true) {
            // finds the first house better than than the one at the top!
            do {
                A++;
                if (A > last)
                    break;
            } while (compare_house_level(arr[A], arr[first]) < 1);

            // finds the last house worse than the one at the top!
            do {
                B--;
                if (B <= first)
                    break;
            } while (compare_house_level(arr[B], arr[first]) > -1);

            if (A > B)
                break;
            else // continue the loop
                std::swap(arr[A], arr[B]);
        }

        std::swap(arr[first], arr[B]);
        if (B - 1 - first < last - A) {
            if (A < last) {
                cache_first[j] = A;
                cache_last[j] = last;
                j++;
            }
            if (first + 1 < B) {
                last = B - 1;
                goto REDO;
            }
        } else {
            if (first + 1 < B) {
                cache_first[j] = first;
                cache_last[j] = B - 1;
                j++;
            }

            if (A < last) {
                first = A;
                goto REDO;
            }
        }
    } else {
        rearrange_CHILD(arr, first, last);
    }

    j--;
    if (j < 0)
        return;
    first = cache_first[j];
    last = cache_last[j];
    goto REDO;
}

bool city_gods_t::BAST_houses_destruction() {
    int houses[20] = {0};
    int houses_found = 0;
    // first, find the first 20 houses
    for (int i = 1; i < MAX_BUILDINGS; ++i) {
        building* b = building_get(i);
        if (b->state != BUILDING_STATE_VALID || !b->is_house())
            continue;
        if (houses_found < 20)
            houses[houses_found++] = i; // add to the list
        else
            break; // found 20 houses, job done!
    }

    if (houses_found > 19) {
        rearrange_dark_magic(houses); // ???????????????
                                      //        FUN_00561c09(houses_array,20,4,&LAB_004c42d0);
        for (int i = 20; i < MAX_BUILDINGS; ++i) {
            auto house = building_get(i)->dcast_house();
            if (!house || house->state() != BUILDING_STATE_VALID) {
                continue;
            }

            int this_house_level = house->house_level();
            int last_house_level = building_get(houses[19])->dcast_house()->house_level();
            if (this_house_level > last_house_level) { // found house more evolved than the initial 20 houses

                // where to stuff this new house? find the appropriate spot index
                for (int j = 0; j < 20; ++j) {
                    if (building_get(houses[j])->dcast_house()->house_level() < this_house_level) {
                        // found a spot! the next in the list is an inferior house -- shift all the
                        // items in the list from this point onward down ONE SLOT, and insert here.
                        for (int k = 19; k > j; --k)
                            houses[k] = houses[k - 1]; // copy from above slot
                        houses[j] = i;                 // assign the new building to the original slot
                        break;
                    }
                }
            }
            // didn't find any better houses, OR we filled the 20 houses completely AGAIN
        }
    }

    if (houses_found > 0) {
        for (int i = 0; i < houses_found; ++i) {
            if (houses[i] != 0) {
                building_get(houses[i])->destroy_by_fire();
            }
        }
        routing().update_land();
        return true;
    }
    return false;
}

void city_gods_t::perform_major_blessing(e_god god, bool force_construction) {
    if (construction_blessing().try_bless(god, true, force_construction)) {
        return;
    }

    bool success = false;
    switch (god) {
    case GOD_OSIRIS:
        if (anti_scum_random_bool()) {
            // OG: city flag until the next floodplain harvest wave (all floodplain farms).
            osiris_double_farm_yield_days = 1;
            osiris_double_farm_yield_used = false;
            messages::god(GOD_OSIRIS, "message_blessing_from_osiris" );
            return;
        } else {
            // better next flood quality
            floods().adjust_next_quality((anti_scum_random_15bit() % 3 * 5 + 10) * 2);
            messages::god(GOD_OSIRIS, "message_blessing_inundation_from_osiris" );
            return;
        }
        break;

    case GOD_RA:
        if (anti_scum_random_bool()) {
            // exports sell for 150% profits for the next 12 months
            ra_150_export_profits_months_left = 12;
            messages::god(GOD_RA, "message_blessing_trade_from_ra" );
            return;
        } else {
            // increased kingdom by 15
            city_kingdome().change(15);
            messages::god(GOD_RA, "message_blessing_ra_kingdom" );
            return;
        }
        break;

    case GOD_PTAH:
        // gems, clay, pottery, flax, linen, or jewelry in storage yards
        success = PTAH_warehouse_restock();
        messages::god(GOD_PTAH, success ? "message_blessing_trade_from_ptah" : "message_blessing_from_ptah");
        return;

    case GOD_SETH:
        seth_crush_enemy_troops = 10;
        messages::god(GOD_SETH, "message_blessing_trade_from_seth");
        return;

    case GOD_BAST:
        // fills houses and bazaars
        BAST_refill_houses_and_bazaar();
        messages::god(GOD_BAST, "message_blessing_from_bast");
        return;
    }
}

void city_gods_t::perform_minor_blessing(e_god god, bool force_construction) {
    if (construction_blessing().try_bless(god, false, force_construction)) {
        return;
    }

    auto god_ptr = get(god);
    if (god_ptr) {
        god_ptr->perform_minor_blessing();
    }
}

void city_gods_t::perform_major_curse(e_god god) {
    auto god_ptr = get(god);
    if (god_ptr) {
        god_ptr->perform_major_curse();
    }
}

void city_gods_t::perform_minor_curse(e_god god) {
    auto god_ptr = get(god);
    if (god_ptr) {
        god_ptr->perform_minor_curse();
    }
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

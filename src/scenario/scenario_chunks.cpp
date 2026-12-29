#include "scenario/scenario_chunks.h"
#include "city/city_religion.h"

#include "scenario/scenario.h"
#include "io/io_buffer.h"
#include "city/city.h"

void scenario_mission_index_chunk::bind_data(io_buffer* iob) {
    // Chunk is 4 bytes; INT8 truncated custom mission ids > 127 (e.g. mission
    // 129).
    iob->bind(BIND_SIGNATURE_INT32, &scenario().campaign_scenario_id);
}

void scenario_info_chunk::bind_data(io_buffer* iob) {
    iob->bind(BIND_SIGNATURE_INT16, &scenario().start_year);
    iob->bind____skip(2);
    iob->bind(BIND_SIGNATURE_INT16, &scenario().empire.id);
    iob->bind____skip(4);
    for (int i = 0; i < MAX_GODS; i++) {
        iob->bind(BIND_SIGNATURE_UINT8, &city_gods().gods[i].is_known);
        iob->bind____skip(1);
    }
    iob->bind____skip(10);
    iob->bind____skip(2); // 2 bytes ???        03 00

    iob->bind(BIND_SIGNATURE_INT32, &scenario().finance.initial_funds);
    iob->bind(BIND_SIGNATURE_INT16, &scenario().enemy_id);
    iob->bind____skip(6);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().map.width);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().map.height);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().map.start_offset);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().map.border_size);
    iob->bind(BIND_SIGNATURE_XSTR, scenario().subtitle, MAX_SUBTITLE);
    iob->bind(BIND_SIGNATURE_XSTR, scenario().brief_description, MAX_BRIEF_DESCRIPTION);

    iob->bind(BIND_SIGNATURE_INT16, &scenario().image_id);
    iob->bind(BIND_SIGNATURE_INT16, &scenario().is_open_play);
    iob->bind(BIND_SIGNATURE_INT16, &scenario().player_rank);

    iob->bind_hvector_point_tiles_xy_u16(scenario().herd_points_predator);

    iob->bind_hvector_tiles_xy_u16(scenario().fishing_points, MAX_FISH_POINTS);

    iob->bind(BIND_SIGNATURE_UINT16, &scenario().alt_predator_type);

    for (int i = 0; i < MAX_PREDATOR_HERD_POINTS; i++) {
        auto& herds = scenario().herd_points_predator;
        auto type = i < (int)herds.size() ? herds[i].type : herd_point_t{}.type;
        iob->bind(BIND_SIGNATURE_UINT16, &type);
        if (iob->is_read_access()) {
            herds[i].type = type;
        }
    }
    iob->bind____skip(34);

    iob->bind_hvector_tiles_xy_u16(scenario().invasion_points_land, MAX_INVASION_POINTS_LAND);
    iob->bind_hvector_tiles_xy_u16(scenario().invasion_points_sea, MAX_INVASION_POINTS_SEA);

    iob->bind____skip(36); // 18 * 2

    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.culture.goal);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.prosperity.goal);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.monuments.goal);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.kingdom.goal);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.housing_count.goal);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.housing_level.goal);

    iob->bind(BIND_SIGNATURE_UINT8, &scenario().win_criteria.culture.enabled);
    iob->bind(BIND_SIGNATURE_UINT8, &scenario().win_criteria.prosperity.enabled);
    iob->bind(BIND_SIGNATURE_UINT8, &scenario().win_criteria.monuments.enabled);
    iob->bind(BIND_SIGNATURE_UINT8, &scenario().win_criteria.kingdom.enabled);
    iob->bind(BIND_SIGNATURE_UINT8, &scenario().win_criteria.housing_count.enabled);
    iob->bind(BIND_SIGNATURE_UINT8, &scenario().win_criteria.housing_level.enabled);

    iob->bind____skip(6); // ???
                          //    iob->bind(BIND_SIGNATURE_INT32, &scenario().earthquake.severity);
                          //    iob->bind(BIND_SIGNATURE_INT16, scenario().earthquake.private_access(_Y)ear); // ??

    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.time_limit.enabled);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.time_limit.years);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.survival_time.enabled);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.survival_time.years);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.population.enabled);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.population.goal);

    iob->bind(BIND_SIGNATURE_UINT32, scenario().earthquake_point);

    iob->bind(BIND_SIGNATURE_UINT32, scenario().map.entry_point);

    iob->bind(BIND_SIGNATURE_UINT32, scenario().map.exit_point);

    // junk 4a
    iob->bind____skip(28); // 14 * 2
    iob->bind____skip(4);  // 2 * 2 (58, 64)

    iob->bind(BIND_SIGNATURE_UINT32, scenario().map.river_entry_point);
    iob->bind(BIND_SIGNATURE_UINT32, scenario().map.river_exit_point);

    iob->bind(BIND_SIGNATURE_INT32, &scenario().finance.rescue_loan);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.milestone25_year);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.milestone50_year);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().win_criteria.milestone75_year);

    // junk 4b
    iob->bind____skip(10); // 3 * 4 (usually go n, n+2, n+1497)
    iob->bind(BIND_SIGNATURE_UINT8, &scenario().env.has_animals);
    iob->bind(BIND_SIGNATURE_UINT8, &scenario().env.flotsam_enabled);
    iob->bind(BIND_SIGNATURE_UINT8, &scenario().climate);

    // junk 4e
    iob->bind____skip(1);
    iob->bind____skip(1); // used?
    iob->bind____skip(1); // used?
    iob->bind____skip(8);

    int tmp = 0;
    iob->bind(BIND_SIGNATURE_UINT8, &tmp);
    iob->bind(BIND_SIGNATURE_UINT8, &scenario().player_faction);

    // junk 4f
    iob->bind____skip(1); // -1 or -31
    iob->bind____skip(1); // -1

    iob->bind_hvector_point_tiles_xy_i32(scenario().herd_points_prey);
    for (int i = 0; i < scenario_data_t::SCENARIO_PAK_RESERVED_INT16S; i++) {
        iob->bind(BIND_SIGNATURE_INT16, &scenario().pak_reserved[i]);
    }

    iob->bind_hvector_tiles_xy_i32(scenario().disembark_points, MAX_DISEMBARK_POINTS);

    iob->bind(BIND_SIGNATURE_UINT32, &scenario().debt_interest_rate);

    iob->bind(BIND_SIGNATURE_UINT16, &scenario().monuments.first);
    iob->bind(BIND_SIGNATURE_UINT16, &scenario().monuments.second);
    iob->bind(BIND_SIGNATURE_UINT16, &scenario().monuments.third);

    // junk 6a
    iob->bind____skip(2);

    for (int i = 0; i < RESOURCES_MAX; ++i)
        iob->bind(BIND_SIGNATURE_UINT32, &scenario().monuments.burial_provisions[i].required);
    for (int i = 0; i < RESOURCES_MAX; ++i)
        iob->bind(BIND_SIGNATURE_UINT32, &scenario().monuments.burial_provisions[i].dispatched);

    iob->bind(BIND_SIGNATURE_UINT32, &scenario().current_pharaoh);
    iob->bind(BIND_SIGNATURE_UINT32, &scenario().player_incarnation);

    ///

    if (iob->is_read_access()) {
        scenario().is_saved = true;
    }
}

void scenario_carry_settings_chunk::bind_data(io_buffer* iob) {
    iob->bind(BIND_SIGNATURE_INT32, &scenario().settings.starting_kingdom);
    iob->bind____skip(4); // legacy starting_personal_savings (mission
                          // scripts set kingdome savings)
    iob->bind(BIND_SIGNATURE_INT32, &scenario().campaign_mission_rank);
}

void scenario_is_custom_chunk::bind_data(io_buffer* iob) {
    iob->bind(BIND_SIGNATURE_UINT8, &scenario().scmode);
    iob->bind____skip(3);
}

void scenario_map_name_chunk::bind_data(io_buffer* iob) {
    iob->bind(BIND_SIGNATURE_XSTR, scenario().scenario_name, MAX_SCENARIO_NAME);
}

void city_scenario_chunk::bind_data(io_buffer* iob) {
    iob->bind(BIND_SIGNATURE_INT32, &scenario().has_won);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().continue_months_left);
    iob->bind(BIND_SIGNATURE_INT32, &scenario().continue_months_chosen);
    verify_no_crash(iob->get_offset() == city_scenario_chunk::size);
}

#include "scenario.h"
#include "city/city_kingdome_relations.h"
#include "city/city_religion.h"
#include "game/simulation.h"
#include "core/app_module.h"
#include "game/sim_schedule.h"
#include "io/chunk_serializer.h"
#include "scenario/scenario_chunks.h"

#include "io/io_buffer.h"
#include "city/campaign_carry.h"
#include "city/city.h"
#include "building/building_gatehouse.h"
#include "building/building_house.h"
#include "building/building_temple_complex.h"
#include "building/monument_pyramid.h"
#include "building/construction/build_planner.h"
#include "city/city_buildings.h"
#include "city/city_local_cults.h"
#include "city/city_taxes.h"
#include "city/city_resource.h"
#include "city/ratings.h"
#include "core/custom_span.hpp"
#include "das/das_vm.h"
#include "empire/trade_route.h"
#include "earthquake.h"
#include "scenario_event_manager.h"
#include "scenario/mission_script.h"
#include "game/difficulty.h"
#include "game/mission.h"
#include "core/log.h"
#include "grid/building.h"
#include "grid/terrain.h"

#include "js/js_register.h"

#include <algorithm>
#include <cstring>
#include <initializer_list>

scenario_data_t& scenario() {
    static scenario_data_t instance;
    return instance;
}

std::unordered_set<custom_mission_config> ANK_VARIABLE(custom_missions);

void ANK_REGISTER_CONFIG_ITERATOR(config_load_scenario_load_meta_data) {
    mission_id_t missionid(scenario().campaign_scenario_id);

    das_vm().reload_missions();
    scenario().load_metadata(missionid, /*is_new_mission*/ true);
    js_register_mission_vars(scenario().vars);
}

int get_custom_mission_id(xstring mission) {
    for (const auto& m : custom_missions) {
        if (m.filename == mission) {
            return m.mission_id;
        }
    }

    verify_no_crash(false && "no custom scenario config");
    return -1;
}

void scenario_data_t::init() {
    campaign_scenario_id = 0;
    campaign_mission_rank = 0;
    carry_troops_mask = 0;
    carry_monuments = false;
    reset_personal_savings = false;
    scmode = e_scenario_normal;
    starting_kingdom_difficulty = ::difficulty().get();
    if (debt_interest_rate <= 0) {
        debt_interest_rate = 10;
    }
}

void scenario_data_t::init_starting_kingdom() {
    settings.starting_kingdom = ::difficulty().starting_kingdom(starting_kingdom_difficulty);
}

void scenario_data_t::distant_battle_set_enemy_travel_months(int value) {
    empire.distant_battle_enemy_travel_months = value;
}

int scenario_data_t::startup_funds() const {
    const int funds = meta.initial_funds.get();
    if (funds > 0) {
        return funds;
    }

    return difficulty.adjust_money(finance.initial_funds);
}

int scenario_data_t::rescue_loan() const {
    const int loan = meta.rescue_loans.get();
    if (loan > 0) {
        return loan;
    }

    return difficulty.loan_money(finance.rescue_loan);
}

bool scenario_data_t::burial_provisions_complete() const {
    return std::all_of(std::begin(monuments.burial_provisions) + RESOURCES_MIN, std::end(monuments.burial_provisions),
      [](const auto& goods) { return goods.dispatched >= goods.required; });
}

int scenario_data_t::debt_interest() const {
    const int rate = meta.debt_interest.get();
    if (rate > 0) {
        return rate;
    }
    if (debt_interest_rate > 0) {
        return debt_interest_rate;
    }
    return 10;
}

// Percent of the taxed amount the city keeps: the mission's tax_percentage, else the system table.
int scenario_data_t::city_tax_percentage() const {
    if (!meta.tax_percentage.value.empty()) {
        return meta.tax_percentage.get();
    }
    return finance_tax_rules.tax_percentage.get();
}

// Custom maps made with the original editor have no JS mission config: rebuild
// allowed_buildings from the map's own editor flags (pak_reserved slots 1..45),
// plus the buildings the original game never gates (housing, farms, industry,
// guilds, temples of known gods, monuments chosen in the editor).
static void scenario_allow_list(scenario_data_t& sc, std::initializer_list<e_building_type> types) {
    for (const e_building_type t : types) {
        sc.allowed_buildings[t] = true;
    }
}

void scenario_data_t::apply_editor_allowed_buildings() {
    memset(allowed_buildings, 0, sizeof(allowed_buildings));

    scenario_allow_list(*this, {
        BUILDING_HOUSE_VACANT_LOT, BUILDING_CLEAR_LAND, BUILDING_ROAD, BUILDING_WELL,
        BUILDING_FIREHOUSE, BUILDING_ARCHITECT_POST, BUILDING_POLICE_STATION,
        BUILDING_GRAIN_FARM, BUILDING_BARLEY_FARM, BUILDING_FLAX_FARM, BUILDING_LETTUCE_FARM,
        BUILDING_POMEGRANATES_FARM, BUILDING_CHICKPEAS_FARM, BUILDING_HENNA_FARM, BUILDING_FIGS_FARM,
        BUILDING_HUNTING_LODGE, BUILDING_CATTLE_RANCH,
        BUILDING_POTTERY_WORKSHOP, BUILDING_BREWERY_WORKSHOP, BUILDING_JEWELS_WORKSHOP,
        BUILDING_WEAVER_WORKSHOP, BUILDING_PAPYRUS_WORKSHOP, BUILDING_BRICKS_WORKSHOP,
        BUILDING_LAMP_WORKSHOP, BUILDING_PAINT_WORKSHOP,
        BUILDING_STONEMASONS_GUILD, BUILDING_CARPENTERS_GUILD, BUILDING_BRICKLAYERS_GUILD, BUILDING_ARTISANS_GUILD,
    });

    // Original editor slots (group 67 texts) -> Akhenaten building types.
    struct slot_type { int slot; e_building_type type; };
    static const slot_type slots[] = {
      {1, BUILDING_CLAY_PIT},
      {1, BUILDING_REED_GATHERER},
      {1, BUILDING_WOOD_CUTTERS},
      {1, BUILDING_STONE_QUARRY},
      {1, BUILDING_LIMESTONE_QUARRY},
      {1, BUILDING_GRANITE_QUARRY},
      {1, BUILDING_SANDSTONE_QUARRY},
      {1, BUILDING_COPPER_MINE},
      {1, BUILDING_GEMSTONE_MINE},
      {2, BUILDING_GOLD_MINE},
      {3, BUILDING_WATER_LIFT},
      {4, BUILDING_IRRIGATION_DITCH},
      {5, BUILDING_FISHING_WHARF},
      {5, BUILDING_SHIPWRIGHT},
      {6, BUILDING_WORK_CAMP},
      {7, BUILDING_GRANARY},
      {8, BUILDING_BAZAAR},
      {9, BUILDING_STORAGE_YARD},
      {10, BUILDING_DOCK},
      {10, BUILDING_DOCK_UP},
      {11, BUILDING_BOOTH},
      {11, BUILDING_JUGGLER_SCHOOL},
      {12, BUILDING_BANDSTAND},
      {12, BUILDING_CONSERVATORY},
      {13, BUILDING_PAVILLION},
      {13, BUILDING_DANCE_SCHOOL},
      {14, BUILDING_SENET_HOUSE},
      {15, BUILDING_FESTIVAL_SQUARE},
      {16, BUILDING_SCRIBAL_SCHOOL},
      {17, BUILDING_LIBRARY},
      {18, BUILDING_WATER_SUPPLY},
      {19, BUILDING_DENTIST},
      {20, BUILDING_APOTHECARY},
      {21, BUILDING_PHYSICIAN},
      {22, BUILDING_MORTUARY},
      {23, BUILDING_TAX_COLLECTOR},
      {24, BUILDING_COURTHOUSE},
      {25, BUILDING_VILLAGE_PALACE},
      {25, BUILDING_TOWN_PALACE},
      {25, BUILDING_CITY_PALACE},
      {26, BUILDING_PERSONAL_MANSION},
      {26, BUILDING_FAMILY_MANSION},
      {26, BUILDING_DYNASTY_MANSION},
      {27, BUILDING_ROADBLOCK},
      {28, BUILDING_LOW_BRIDGE},
      {29, BUILDING_FERRY},
      {30, BUILDING_GARDENS},
      {31, BUILDING_PLAZA},
      {32, BUILDING_SMALL_STATUE},
      {32, BUILDING_MEDIUM_STATUE},
      {32, BUILDING_LARGE_STATUE},
      {33, BUILDING_MUD_WALL},
      {33, BUILDING_BRICK_WALL},
      {33, BUILDING_WALL},
      {34, BUILDING_MUD_TOWER},
      {34, BUILDING_BRICK_TOWER},
      {34, BUILDING_TOWER},
      {35, BUILDING_DECORATIVE_GATEHOUSE},
      {36, BUILDING_RECRUITER},
      {37, BUILDING_FORT_INFANTRY},
      {38, BUILDING_FORT_ARCHERS},
      {39, BUILDING_FORT_CHARIOTEERS},
      {40, BUILDING_MILITARY_ACADEMY},
      {41, BUILDING_WEAPONSMITH},
      {42, BUILDING_CHARIOTS_WORKSHOP},
      {43, BUILDING_WARSHIP_WHARF},
      {43, BUILDING_SHIPWRIGHT},
      {44, BUILDING_TRANSPORT_WHARF},
      {44, BUILDING_SHIPWRIGHT},
      {45, BUILDING_ZOO},
    };
    for (const auto &s : slots) {
        if (pak_editor_allow_flag(s.slot)) {
            allowed_buildings[s.type] = true;
        }
    }

    // Temples, shrines and temple complexes of the gods known in this map.
    const e_building_type god_buildings[MAX_GODS][3] = {
        { BUILDING_TEMPLE_OSIRIS, BUILDING_SHRINE_OSIRIS, BUILDING_TEMPLE_COMPLEX_OSIRIS },
        { BUILDING_TEMPLE_RA, BUILDING_SHRINE_RA, BUILDING_TEMPLE_COMPLEX_RA },
        { BUILDING_TEMPLE_PTAH, BUILDING_SHRINE_PTAH, BUILDING_TEMPLE_COMPLEX_PTAH },
        { BUILDING_TEMPLE_SETH, BUILDING_SHRINE_SETH, BUILDING_TEMPLE_COMPLEX_SETH },
        { BUILDING_TEMPLE_BAST, BUILDING_SHRINE_BAST, BUILDING_TEMPLE_COMPLEX_BAST },
    };
    for (int god = 0; god < MAX_GODS; god++) {
        if (city_gods().gods[god].is_known != GOD_STATUS_UNKNOWN) {
            for (const e_building_type t : god_buildings[god]) {
                allowed_buildings[t] = true;
            }
        }
    }

    // Monuments chosen in the editor (OG monument def ids, see city/monument_rating.das).
    auto allow_monument_def = [this] (int def_id) {
        switch (def_id) {
        case 1: allowed_buildings[BUILDING_SMALL_BENT_PYRAMID] = true; break;
        case 2: allowed_buildings[BUILDING_MEDIUM_BENT_PYRAMID] = true; break;
        case 3: allowed_buildings[BUILDING_SMALL_MUDBRICK_PYRAMID] = true; break;
        case 4: allowed_buildings[BUILDING_MEDIUM_MUDBRICK_PYRAMID] = true; break;
        case 5: allowed_buildings[BUILDING_LARGE_MUDBRICK_PYRAMID] = true; break;
        case 6: allowed_buildings[BUILDING_MUDBRICK_PYRAMID_COMPLEX] = true; break;
        case 7: allowed_buildings[BUILDING_GRAND_MUDBRICK_PYRAMID_COMPLEX] = true; break;
        case 8: allowed_buildings[BUILDING_SMALL_STEPPED_PYRAMID] = true; break;
        case 9: allowed_buildings[BUILDING_MEDIUM_STEPPED_PYRAMID] = true; break;
        case 10: allowed_buildings[BUILDING_LARGE_STEPPED_PYRAMID] = true; break;
        case 11: allowed_buildings[BUILDING_STEPPED_PYRAMID_COMPLEX] = true; break;
        case 12: allowed_buildings[BUILDING_GRAND_STEPPED_PYRAMID_COMPLEX] = true; break;
        case 13: allowed_buildings[BUILDING_SMALL_PYRAMID] = true; break;
        case 14: allowed_buildings[BUILDING_MEDIUM_PYRAMID] = true; break;
        case 15: allowed_buildings[BUILDING_LARGE_PYRAMID] = true; break;
        case 16: allowed_buildings[BUILDING_PYRAMID_COMPLEX] = true; break;
        case 17: allowed_buildings[BUILDING_GRAND_PYRAMID_COMPLEX] = true; break;
        case 18: allowed_buildings[BUILDING_SMALL_MASTABA] = true; break;
        case 19: allowed_buildings[BUILDING_MEDIUM_MASTABA] = true; break;
        case 20: allowed_buildings[BUILDING_LARGE_MASTABA] = true; break;
        case 21: allowed_buildings[BUILDING_SPHINX] = true; break;
        case 22: allowed_buildings[BUILDING_SMALL_OBELISK] = true; break;
        case 23: allowed_buildings[BUILDING_LARGE_OBELISK] = true; break;
        case 24: allowed_buildings[BUILDING_SUN_TEMPLE] = true; break;
        case 25: case 26: case 27: allowed_buildings[BUILDING_MAUSOLEUM] = true; break;
        case 28: allowed_buildings[BUILDING_PHAROS_LIGHTHOUSE] = true; break;
        case 29: allowed_buildings[BUILDING_ALEXANDRIA_LIBRARY] = true; break;
        case 30: allowed_buildings[BUILDING_CAESAREUM] = true; break;
        case 31: allowed_buildings[BUILDING_COLOSSI] = true; break;
        case 32: allowed_buildings[BUILDING_TEMPLE_OF_LUXOR] = true; break;
        case 33: allowed_buildings[BUILDING_SMALL_ROYAL_TOMB] = true; break;
        case 34: allowed_buildings[BUILDING_MEDIUM_ROYAL_TOMB] = true; break;
        case 35: allowed_buildings[BUILDING_LARGE_ROYAL_TOMB] = true; break;
        case 36: allowed_buildings[BUILDING_GRAND_ROYAL_TOMB] = true; break;
        case 37: allowed_buildings[BUILDING_ABU_SIMBEL] = true; break;
        default: break;
        }
    };
    allow_monument_def(monuments.first);
    allow_monument_def(monuments.second);
    allow_monument_def(monuments.third);
}

void scenario_data_t::load_metadata(const mission_id_t& missionid, bool is_new_mission) {
    fog_of_war = {};
    meta.map_buildings.clear();
    meta.start_ratings = {};
    init_resources.clear();
    if (const mission_script_t::ptr script = mission_script_t::find(missionid)) {
        apply_mission_config(script->config, is_new_mission);
        vars.insert(script->vars);
    } else {
        apply_editor_allowed_buildings();
    }

    // Keep pak rate if present; otherwise default 10%. Mission meta ladder is read via debt_interest().
    if (debt_interest_rate <= 0) {
        debt_interest_rate = 10;
    }

    if (is_new_mission) {
        events.load_mission_metadata(missionid);
    }
}

void scenario_data_t::apply_mission_config(const mission_config_t& config, bool is_new_mission) {
    const auto overlay = [](tile2i& point, vec2i scripted) {
        if (scripted.x >= 0 && scripted.y >= 0) {
            point = tile2i(scripted.x, scripted.y);
        }
    };
    const auto tiles = [](auto& points, const mission_config_t::point_list& scripted) {
        points.clear();
        for (size_t i = 0; i < scripted.size() && i < points.capacity(); ++i) {
            points.push_back(tile2i(scripted[i].x, scripted[i].y));
        }
    };
    const auto herds = [](auto& points, const auto& scripted) {
        points.clear();
        for (size_t i = 0; i < scripted.size() && i < points.capacity(); ++i) {
            const mission_herd_t& herd = scripted[i];
            points.push_back(
              {tile2i(herd.tile.x, herd.tile.y), herd.animal, (int16_t)herd.count, (int16_t)herd.radius});
        }
    };

    meta.initial_funds = config.initial_funds;
    meta.rescue_loans = config.rescue_loans;
    meta.tax_percentage = config.tax_percentage;
    meta.debt_interest = config.debt_interest;
    meta.map_buildings = config.map_buildings;
    meta.start_ratings = config.start_ratings;
    const auto growth = [](vec2i range) { return vegetation_opt{(int8_t)range.y, (int8_t)range.x}; };
    env = {config.env.flotsam_enabled, config.env.has_animals, (uint8_t)config.env.gods_least_mood,
      config.env.hide_nilometer, growth(config.env.marshland_grow), growth(config.env.tree_grow)};

    if (config.player_rank >= 0) {
        city_kingdome().player_rank = std::min(config.player_rank, 10);
    }

    memset(allowed_buildings, 0, sizeof(allowed_buildings));
    for (const e_building_type type : config.buildings) {
        allowed_buildings[type] = true;
    }
    for (const e_resource resource : config.init_resources) {
        init_resources.push_back({resource, true});
    }

    carry_troops_mask = (config.carry_infantry ? TROOP_CARRY_MASK_INFANTRY : 0)
                        | (config.carry_archers ? TROOP_CARRY_MASK_ARCHER : 0)
                        | (config.carry_charioteers ? TROOP_CARRY_MASK_CHARIOT : 0);
    carry_monuments = config.carry_monuments;
    reset_personal_savings = config.reset_personal_savings;
    if (is_new_mission && reset_personal_savings) {
        city_kingdome().campaign_carry_personal_savings = 0;
    }

    const auto goal = [](const mission_goal_t& scripted) { return win_criteria_t{scripted.enabled, scripted.goal}; };
    const auto years
      = [](const mission_goal_t& scripted) { return win_criteria_time_t{scripted.enabled, scripted.goal}; };
    const mission_goals_t& goals = config.goals;
    win_criteria = {goal(goals.population), goal(goals.culture), goal(goals.prosperity), goal(goals.monuments),
      goal(goals.kingdom), goal(goals.housing_count), goal(goals.housing_level), years(goals.time_limit),
      years(goals.survival_time), goals.milestone25_year, goals.milestone50_year, goals.milestone75_year,
      goals.next_mission};
    fog_of_war = config.fog_of_war;
    if (!config.briefing_speech.empty() || !config.victory_speech.empty()) {
        sounds = {config.briefing_speech, config.victory_speech};
    }

    overlay(map.entry_point, config.entry_point);
    overlay(map.exit_point, config.exit_point);
    overlay(map.river_entry_point, config.river_entry_point);
    overlay(map.river_exit_point, config.river_exit_point);
    overlay(earthquake_point, config.earthquake_point);
    tiles(invasion_points_land, config.invasion_points_land);
    tiles(invasion_points_sea, config.invasion_points_sea);
    tiles(disembark_points, config.disembark_points);
    tiles(fishing_points, config.fishing_points);
    herds(herd_points_predator, config.predators);
    herds(herd_points_prey, config.prey);

    city_local_cults().load_mission_unlocks({config.local_cults.begin(), config.local_cults.end()});

    // The list replaces the one of the map; on a save load the dispatched goods are kept.
    if (!config.burial_provisions.empty()) {
        for (auto& provision : monuments.burial_provisions) {
            provision.required = 0;
            if (is_new_mission) {
                provision.dispatched = 0;
            }
        }
    }
    for (const mission_goods_t& goods : config.burial_provisions) {
        monuments.burial_provisions[goods.resource].required = goods.amount;
    }
}

void scenario_data_t::place_map_buildings() const {
    const int planner_rotation = city_planner().global_rotation;
    for (const auto& row : meta.map_buildings) {
        place_map_building(row);
    }
    city_planner().global_rotation = planner_rotation;

    city_ratings().culture = meta.start_ratings.culture;
    city_ratings().prosperity = meta.start_ratings.prosperity;
    city_ratings().monument = meta.start_ratings.monument;
}

bool scenario_data_t::add_complex_upgrade(int complex_id, e_building_type upgrade) const {
    return das_vm()
      .script_call("upgrade_temple_complex", {bvariant((int32_t)complex_id), bvariant((int32_t)upgrade)})
      .as_bool();
}

void scenario_data_t::place_map_building(const scenario_map_building_t& row) const {
    auto* complex = city_buildings().at(row.origin())->main()->dcast_temple_complex();
    if (complex && add_complex_upgrade(complex->id(), row.type)) {
        return;
    }

    city_planner().global_rotation = row.orientation;
    building* b = city_buildings().create(row.type, row.origin(), row.orientation);
    if (b->id <= 0) {
        logs::error("[scenario] no room for the map building '%s'", row.hint.c_str());
        return;
    }
    add_building(b, row.orientation, row.variant);
    b->state = BUILDING_STATE_VALID;
    b->dcast()->on_map_start(row);
}

bool scenario_data_t::map_building_fits(const scenario_map_building_t& row) const {
    struct area_t {
        tile2i tile;
        vec2i size;
        bool road = false;
    };
    svector<area_t, 4> areas;
    const auto& params = building_static_params::get(row.type);
    if (params.flags.is_house) {
        const int size = std::max(row.size, 1);
        areas.push_back({row.origin(), {size, size}});
    } else if (row.type == BUILDING_STORAGE_YARD) {
        areas.push_back({row.origin(), {3, 3}});
    } else if (params.flags.is_fort) {
        areas.push_back({row.origin(), {3, 3}});
        const vec2i ground = das_vm().script_call("fort_ground_offset").vec2i_or_def({});
        areas.push_back({row.origin().shifted(ground), {4, 4}});
    } else if (params.flags.is_temple_complex) {
        const auto decor = building_temple_complex::decor_area(row.origin(), row.orientation);
        areas.push_back({decor.origin, decor.size});
    } else if (row.type == BUILDING_DECORATIVE_GATEHOUSE) {
        for (const auto& part : building_decorative_gatehouse::current_params().place(row.origin(), row.orientation)) {
            areas.push_back({part.tile, {part.size, part.size}, part.road});
        }
    } else if (params.flags.is_monument) {
        areas.push_back({row.origin(), building_pyramid::params_for_type(row.type).init_tiles});
    } else {
        areas.push_back({row.origin(), {params.building_size, params.building_size}, row.type == BUILDING_ROADBLOCK});
    }

    constexpr int player_terrain = TERRAIN_TREE | TERRAIN_SHRUB | TERRAIN_GARDEN | TERRAIN_ROAD | TERRAIN_CANAL
                                   | TERRAIN_RUBBLE | TERRAIN_ACCESS_RAMP | TERRAIN_DIKE | TERRAIN_SUBMERGED_ROAD;
    for (const auto& area : areas) {
        const int blocked = area.road ? (player_terrain & ~TERRAIN_ROAD) : player_terrain;
        for (int dy = 0; dy < area.size.y; ++dy) {
            for (int dx = 0; dx < area.size.x; ++dx) {
                const tile2i tile = tile2i(area.tile).shifted(dx, dy);
                if (!map_grid_is_inside(tile, 1) || map_building_at(tile) || map_terrain_is(tile, blocked)) {
                    logs::info("[scenario] older save: '%s' (%s) at %d,%d not added, tile %d,%d is taken",
                      row.hint.c_str(), params.name, row.tile.x, row.tile.y, tile.x(), tile.y());
                    return false;
                }
            }
        }
    }
    return true;
}

void scenario_data_t::add_missing_map_buildings() const {
    const int planner_rotation = city_planner().global_rotation;
    int added = 0;
    int skipped = 0;
    svector<int, 8> added_complexes;
    for (const auto& row : meta.map_buildings) {
        const auto& params = building_static_params::get(row.type);
        if (params.needs.altar || params.needs.oracle) {
            auto* complex = city_buildings().at(row.origin())->main()->dcast_temple_complex();
            const bool added_now
              = complex
                && std::find(added_complexes.begin(), added_complexes.end(), complex->id()) != added_complexes.end();
            if (added_now && add_complex_upgrade(complex->id(), row.type)) {
                ++added;
            } else {
                logs::info("[scenario] older save: '%s' (%s) not added, its temple complex was not added",
                  row.hint.c_str(), params.name);
                ++skipped;
            }
            continue;
        }

        city_planner().global_rotation = row.orientation;
        if (!map_building_fits(row)) {
            ++skipped;
            continue;
        }

        ++added;
        if (params.flags.is_house) {
            const int vacant_lot = building_static_params::get(BUILDING_HOUSE_VACANT_LOT).first_img(animkeys().preview);
            const int size = std::max(row.size, 1);
            for (int dy = 0; dy < size; ++dy) {
                for (int dx = 0; dx < size; ++dx) {
                    building_house::create_vacant_lot(row.origin().shifted(dx, dy), vacant_lot);
                }
            }
            continue;
        }

        scenario_map_building_t empty_row;
        empty_row.hint = row.hint;
        empty_row.type = row.type;
        empty_row.tile = row.tile;
        empty_row.orientation = row.orientation;
        empty_row.variant = row.variant;
        place_map_building(empty_row);
        if (params.flags.is_temple_complex) {
            added_complexes.push_back(map_building_at(row.origin()));
        }
    }
    city_planner().global_rotation = planner_rotation;
    city_buildings().map_start_missing = false;
    logs::info("[scenario] older save: %d start buildings added, %d not added", added, skipped);
}

void scenario_data_t::bind_data(io_buffer* iob, size_t size) {
    assert(size == 2000);
    char data[2000] = { 0 };
    if (iob->is_read_access()) {
        iob->bind(BIND_SIGNATURE_RAW, &data, sizeof(data));
        // A damaged save may leave the chunk without a terminator.
        vars.load(std::string(data, strnlen(data, sizeof(data))));
    } else {
        std::string save_data = vars.save();
        if (save_data.size() >= sizeof(data)) {
            // Keep whole "key=value\n" lines only, so the truncated text still loads.
            const size_t last_newline = save_data.rfind('\n', sizeof(data) - 2);
            const size_t keep = (last_newline == std::string::npos) ? 0 : last_newline + 1;
            logs::error("scenario vars: %u bytes do not fit the %u-byte save chunk, saving the first %u",
              (unsigned)save_data.size(), (unsigned)sizeof(data), (unsigned)keep);
            save_data.resize(keep);
        }
        memcpy(data, save_data.data(), save_data.size());
        iob->bind(BIND_SIGNATURE_RAW, &data, sizeof(data));
    }
}

bool scenario_data_t::building_allowed(e_building_type building_type) const {
    if (building_type == BUILDING_DOCK_UP) {
        return allowed_buildings[BUILDING_DOCK] || allowed_buildings[BUILDING_DOCK_UP];
    }
    return allowed_buildings[building_type];
}

void scenario_data_t::allow_building(e_building_type btype, bool allow) {
    allowed_buildings[btype] = allow;
    if (btype == BUILDING_DOCK) {
        allowed_buildings[BUILDING_DOCK_UP] = allow;
    }
}

int16_t scenario_data_t::pak_editor_allow_flag(int slot) const {
    if (slot < 1 || slot > SCENARIO_EDITOR_ALLOW_SLOTS) {
        return 0;
    }
    return pak_reserved[slot - 1];
}

int scenario_data_t::editor_allow_mapped_types(int slot, e_building_type* out, int max_out) {
    if (!out || max_out <= 0) {
        return 0;
    }
    switch (slot) {
    case scenario_data_t::EDITOR_ALLOW_SLOT_BRIDGE:
        out[0] = BUILDING_LOW_BRIDGE;
        return 1;
    case scenario_data_t::EDITOR_ALLOW_SLOT_FERRY:
        out[0] = BUILDING_FERRY;
        return 1;
    default:
        return 0;
    }
}

// fancy lambdas! probably gonna create many problems down the road. :3
e_scenario_mode scenario_data_t::mode() {
    return scmode;
}

bool scenario_data_t::is_scenario_id(xspan<int> missions) {
    const bool is_custom_map = scmode != e_scenario_normal;
    if (is_custom_map) {
        return false;
    }

    for (const int rank : missions) {
        if (campaign_scenario_id == rank - 1) {
            return true;
        }
    }

    return false;
}

void scenario_data_t::set_name(pcstr name) {
    scenario_name = (name && *name) ? name : "";
}

void scenario_data_t::update() {
    scenario_earthquake_process();
    events.update_tick();
    //scenario_slave_revolt_process();
}

class scenario_system : public sim_system {
public:
    const char* name() const override { return "scenario"; }
    void on_reset() override {
        scenario().campaign_scenario_id = -1;
        scenario().set_name("");
        scenario().vars.clear();
    }
    void push_save_sections() override { g_chunk_io.push_chunk<city_scenario_chunk>(city_scenario_chunk::size, false); }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_scenario, SIM_PHASE_TICK_END, [](int) { scenario().update(); }});
    }
};

const e_climate_tokens_t ANK_CONFIG_ENUM(e_climate_tokens);

void ANK_REGISTER_APPLICATION_MODULE(register_scenario_system) {
    static scenario_system system;
    g_simulation.register_system(&system);
}

#include "js/js_game.h"
#include "empire/empire.h"
#include "city/city_figures.h"
#include "city/city_resource.h"
#include "city/city_houses.h"
#include "city/coverage.h"
#include "city/city_mission.h"
#include "city/city_kingdome_relations.h"
#include "city/ratings.h"
#include "city/city_migration.h"
#include "city/city_sentiment.h"
#include "city/city_health.h"

#include "building/building_type.h"
#include "game/localization.h"
#include "core/profiler.h"
#include "city/city.h"
#include "city/map.h"
#include "city/city_bookmarks.h"
#include "city/city_floods.h"
#include "city/entertainment.h"
#include "city/city_labor.h"
#include "city/city_message.h"
#include "game/localization.h"
#include "scenario/scenario.h"
#include "scenario/scenario_invasion.h"
#include "scenario/distant_battle.h"
#include "scenario/request.h"
#include "figure/enemy_army.h"
#include "figure/formation.h"

#include "city/city_population.h"
#include "city/city_victory.h"

void __city_ratings_set_monument(int new_value) {
    city_ratings().monument = new_value;
}
ANK_FUNCTION_1(__city_ratings_set_monument)

void __city_set_scenario_enemy_id(int enemy_id) {
    scenario().enemy_id = (e_enemy_type)enemy_id;
}
ANK_FUNCTION_1(__city_set_scenario_enemy_id)

int __city_rating_kingdom() {
    return city_kingdome().rating;
}
ANK_FUNCTION(__city_rating_kingdom)

int __city_population() {
    return city_population().current;
}
ANK_FUNCTION(__city_population)

int __city_health_rating() {
    return city_health().value;
}
ANK_FUNCTION(__city_health_rating)

int __city_player_rank() {
    return city_kingdome().player_rank;
}
ANK_FUNCTION(__city_player_rank)

pcstr __city_player_name() { return city_player_name(); }
ANK_FUNCTION(__city_player_name)

int __formation_get_num_forts() {
    return formations().num_forts();
}
ANK_FUNCTION(__formation_get_num_forts)

int __formation_get_max_forts() {
    return formations().max_forts();
}
ANK_FUNCTION(__formation_get_max_forts)

int __enemy_army_total_enemy_formations() {
    return enemy_armies().total_enemy_formations();
}
ANK_FUNCTION(__enemy_army_total_enemy_formations)

// 1 if this invasion met buildings_to_destroy and left; used for pak invasion refuse chains.
int __enemy_army_achieved_destroy_goal(int invasion_id) {
    enemy_army* army = enemy_armies().get_editable((uint8_t)invasion_id);
    if (!army || army->buildings_to_destroy == 0) {
        return 0;
    }
    return army->buildings_destroyed >= army->buildings_to_destroy ? 1 : 0;
}
ANK_FUNCTION_1(__enemy_army_achieved_destroy_goal)

std::optional<bvariant> __city_get_battalion_property(int fid, pcstr property) {
    const auto form = formations().get(formations().get_battalion_id_from_index(fid + 1));
    if (!form) {
        return {};
    }

    return archive_helper::get(*form, property, true);
}
ANK_FUNCTION_2(__city_get_battalion_property)

std::optional<bvariant> __city_get_rating_property(pcstr property) {
    return archive_helper::get(city_ratings(), property, true);
}
ANK_FUNCTION_1(__city_get_rating_property)

std::optional<bvariant> __city_rating_prosperity_explanation_now(pcstr property) {
    return archive_helper::get(city_ratings().prosperity_explanation_now(), property, true);
}
ANK_FUNCTION_1(__city_rating_prosperity_explanation_now)

int __city_rating_culture_now() {
    return city_ratings().culture_rating_now().rating;
}
ANK_FUNCTION(__city_rating_culture_now)

int __city_rating_culture_explanation_now() {
    return city_ratings().culture_rating_now().explanation;
}
ANK_FUNCTION(__city_rating_culture_explanation_now)

std::optional<bvariant> __city_get_avg_coverage_property(pcstr property) {
    return archive_helper::get(city_avg_coverage(), property, true);
}
ANK_FUNCTION_1(__city_get_avg_coverage_property)

std::optional<bvariant> __city_get_sentiment_property(pcstr property) {
    return archive_helper::get(city_sentiment(), property, true);
}
ANK_FUNCTION_1(__city_get_sentiment_property)

std::optional<bvariant> __city_get_migration_property(pcstr property) {
    return archive_helper::get(city_migration(), property, true);
}
ANK_FUNCTION_1(__city_get_migration_property)

int __city_figures_total_invading_enemies() {
    return city_figures().total_invading_enemies();
}
ANK_FUNCTION(__city_figures_total_invading_enemies)

std::optional<bvariant> __city_get_population_property(pcstr property) {
    return archive_helper::get(city_population(), property, true);
}
ANK_FUNCTION_1(__city_get_population_property)

int __city_population_monthly_count() {
    return city_population().monthly.count;
}
ANK_FUNCTION(__city_population_monthly_count)

int __city_population_at_month(int max_months, int month) {
    return city_population().at_month(max_months, month);
}
ANK_FUNCTION_2(__city_population_at_month)

int __city_population_at_age(int index) {
    if (index < 0 || index >= 100) {
        return 0;
    }
    return city_population().at_age[index];
}
ANK_FUNCTION_1(__city_population_at_age)

void __city_population_set_at_age(int index, int value) {
    if (index < 0 || index >= 100) {
        return;
    }
    if (value < 0) {
        value = 0;
    } else if (value > 65535) {
        value = 65535;
    }
    city_population().at_age[index] = (uint16_t)value;
}
ANK_FUNCTION_2(__city_population_set_at_age)

int __city_population_at_level(int index) {
    if (index < 0 || index >= HOUSE_LEVEL_MAX) {
        return 0;
    }
    return city_population().at_level[index];
}
ANK_FUNCTION_1(__city_population_at_level)

int __city_total_housing_buildings() {
    return city_population().total_housing_buildings();
}
ANK_FUNCTION(__city_total_housing_buildings)

int __city_housing_type_count_at(int index) {
    if (index < 0 || index >= HOUSE_LEVEL_MAX) {
        return 0;
    }
    return city_population().housing_type_counts[index];
}
ANK_FUNCTION_1(__city_housing_type_count_at)

int __city_count_houses_at_least(int min_level) {
    return city_count_houses_at_least(min_level);
}
ANK_FUNCTION_1(__city_count_houses_at_least)

int __city_houses_demanding_goods_at(int index) {
    if (index < 0 || index > 3) {
        return 0;
    }
    return city_population().houses_demanding_goods[index];
}
ANK_FUNCTION_1(__city_houses_demanding_goods_at)

int __city_open_housing_capacity() {
    return city_population().room_in_houses;
}
ANK_FUNCTION(__city_open_housing_capacity)

int __city_total_housing_capacity() {
    return city_population().total_capacity;
}
ANK_FUNCTION(__city_total_housing_capacity)

int __city_population_average_age() {
    return city_population().average_age();
}
ANK_FUNCTION(__city_population_average_age)

int __city_population_yearly_births() {
    return city_population().yearly_births;
}
ANK_FUNCTION(__city_population_yearly_births)

int __city_population_yearly_deaths() {
    return city_population().yearly_deaths;
}
ANK_FUNCTION(__city_population_yearly_deaths)

int __city_resource_operating_granaries() {
    return city_resource().granaries.operating;
}
ANK_FUNCTION(__city_resource_operating_granaries)

int __city_resource_food_supply_months() {
    return city_resource().food_supply_months;
}
ANK_FUNCTION(__city_resource_food_supply_months)

int __city_resource_food_types_available_num() {
    return city_resource().food_types_available_num();
}
ANK_FUNCTION(__city_resource_food_types_available_num)

int __city_resource_food_types_eaten_max() {
    return city_resource().food_types_eaten_max();
}
ANK_FUNCTION(__city_resource_food_types_eaten_max)

int __city_resource_granary_total_stored() {
    return city_resource().granary_total_stored;
}
ANK_FUNCTION(__city_resource_granary_total_stored)

int __city_resource_food_needed_per_month() {
    return city_resource().food_needed_per_month;
}
ANK_FUNCTION(__city_resource_food_needed_per_month)

int __city_resource_luxury_goods_kinds() {
    return city_resource().luxury_goods_kinds;
}
ANK_FUNCTION(__city_resource_luxury_goods_kinds)

int __city_resource_food_produced_last_month() {
    return city_resource().food_produced_last_month();
}
ANK_FUNCTION(__city_resource_food_produced_last_month)

int __city_resource_food_consumed_last_month() {
    return city_resource().food_consumed_last_month();
}
ANK_FUNCTION(__city_resource_food_consumed_last_month)

int __city_migration_newcomers() {
    return city_migration().newcomers;
}
ANK_FUNCTION(__city_migration_newcomers)

int __city_migration_percentage() {
    return city_migration().percentage;
}
ANK_FUNCTION(__city_migration_percentage)

int __city_migration_no_room_for_immigrants() {
    return city_migration().no_room_for_immigrants() ? 1 : 0;
}
ANK_FUNCTION(__city_migration_no_room_for_immigrants)

int __city_migration_problems_cause() {
    return city_migration().problems_cause();
}
ANK_FUNCTION(__city_migration_problems_cause)

bvariant_map __city_migration_caps() {
    bvariant_map result;
    for (const auto& [reason, cap] : city_migration().get_migration_caps()) {
        result[reason] = bvariant(cap);
    }
    return result;
}
ANK_FUNCTION(__city_migration_caps)

int __scenario_invasion_exists_upcoming() {
    return invasions().exists_upcoming() ? 1 : 0;
}
ANK_FUNCTION(__scenario_invasion_exists_upcoming)

int __distant_battle_kingdome_army_is_traveling() {
    return distant_battles().kingdome_army_is_traveling();
}
ANK_FUNCTION(__distant_battle_kingdome_army_is_traveling)

int __distant_battle_months_until_battle() {
    return distant_battles().battle.months_until_battle;
}
ANK_FUNCTION(__distant_battle_months_until_battle)

int __scenario_requests_active_count() {
    return scenario_requests().active_count();
}
ANK_FUNCTION(__scenario_requests_active_count)

std::optional<bvariant> __city_get_entertainment_property(pcstr property) {
    return archive_helper::get(city_entertainment(), property, true);
}
ANK_FUNCTION_1(__city_get_entertainment_property)

std::optional<bvariant> __city_get_labor_category_property(int index, pcstr property) {
    if (index < 0 || index >= LABOR_CATEGORY_SIZE) {
        return {};
    }
    return archive_helper::get(city_labor().categories[index], property, true);
}
ANK_FUNCTION_2(__city_get_labor_category_property)

void __city_bookmark_set(int index, tile2i tile) {
    city_bookmarks().set(index, tile);
}
ANK_FUNCTION_2(__city_bookmark_set)

tile2i __city_bookmark_get(int index) {
    return city_bookmarks().get(index);
}
ANK_FUNCTION_1(__city_bookmark_get)

e_resource __city_allowed_foods(int index) {
    return city_resource().allowed_foods(index);
}
ANK_FUNCTION_1(__city_allowed_foods)

int __city_workers_diff() {
    return city_labor().workers_unemployed - city_labor().workers_needed;
}
ANK_FUNCTION(__city_workers_diff)

tile2i __city_message_next_problem_area_grid_offset() {
    return tile2i(message_manager().next_problem_area_grid_offset());
}
ANK_FUNCTION(__city_message_next_problem_area_grid_offset)

int __city_map_entry_flag_offset() {
    return city_map().entry_flag.grid_offset();
}
ANK_FUNCTION(__city_map_entry_flag_offset)

int __city_map_exit_flag_offset() {
    return city_map().exit_flag.grid_offset();
}
ANK_FUNCTION(__city_map_exit_flag_offset)

void __city_message_sort_and_compact() {
    message_manager().sort_and_compact();
}
ANK_FUNCTION(__city_message_sort_and_compact)

int __city_message_count() {
    return message_manager().count();
}
ANK_FUNCTION(__city_message_count)

int __city_message_problem_area_count() {
    return message_manager().problem_area_count();
}
ANK_FUNCTION(__city_message_problem_area_count)

int __city_message_month(int message_index) {
    return message_manager().get(message_index).month;
}
ANK_FUNCTION_1(__city_message_month)

int __city_message_year(int message_index) {
    return message_manager().get(message_index).year;
}
ANK_FUNCTION_1(__city_message_year)

bool __city_message_is_read(int message_index) {
    return message_manager().get(message_index).is_read;
}
ANK_FUNCTION_1(__city_message_is_read)

int __city_message_eventmsg_body_id(int message_index) {
    return message_manager().get(message_index).eventmsg_body_id;
}
ANK_FUNCTION_1(__city_message_eventmsg_body_id)

int __city_message_eventmsg_title_id(int message_index) {
    return message_manager().get(message_index).eventmsg_title_id;
}
ANK_FUNCTION_1(__city_message_eventmsg_title_id)

int __city_message_mm_text_id(int message_index) {
    return message_manager().get(message_index).MM_text_id;
}
ANK_FUNCTION_1(__city_message_mm_text_id)

int __city_message_lang_category(int message_index) {
    const int mm_id = message_manager().get_text_id(message_index);
    return (int)localization().message(mm_id).message_type;
}
ANK_FUNCTION_1(__city_message_lang_category)

void __city_message_delete(int message_index) {
    message_manager().remove(message_index);
}
ANK_FUNCTION_1(__city_message_delete)

void __city_message_mark_read(int message_index) {
    message_manager().mark_read(message_index);
}
ANK_FUNCTION_1(__city_message_mark_read)

int __city_message_param1(int message_index) {
    return message_manager().get(message_index).param1;
}
ANK_FUNCTION_1(__city_message_param1)

int __city_message_param2(int message_index) {
    return message_manager().get(message_index).param2;
}
ANK_FUNCTION_1(__city_message_param2)

int __city_message_sequence(int message_index) {
    return message_manager().get(message_index).sequence;
}
ANK_FUNCTION_1(__city_message_sequence)

int __city_message_find_index_by_sequence(int sequence) {
    return message_manager().find_index_by_sequence(sequence);
}
ANK_FUNCTION_1(__city_message_find_index_by_sequence)

int __popup_message_category_for_key(xstring key) {
    return (int)popup_message_category_for_key(key);
}
ANK_FUNCTION_1(__popup_message_category_for_key)

bool __popup_messages_want_banner(int cat) {
    return popup_messages_want_banner((e_popup_message_category)cat);
}
ANK_FUNCTION_1(__popup_messages_want_banner)

void __popup_messages_set_banner(int cat, bool banner) {
    popup_messages_set_banner((e_popup_message_category)cat, banner);
}
ANK_FUNCTION_2(__popup_messages_set_banner)

std::optional<bvariant> __city_get_coverage_property(pcstr property) {
    return archive_helper::get(city_coverage(), property, true);
}
ANK_FUNCTION_1(__city_get_coverage_property)

std::optional<bvariant> __city_get_house_demands_property(pcstr property) {
    return archive_helper::get(city_houses().culture_demands(), property, true);
}
ANK_FUNCTION_1(__city_get_house_demands_property)

std::optional<bvariant> __city_get_house_demands_requiring_property(pcstr property) {
    return archive_helper::get(city_houses().requiring, property, true);
}
ANK_FUNCTION_1(__city_get_house_demands_requiring_property)

std::optional<bvariant> __city_get_house_demands_missing_property(pcstr property) {
    return archive_helper::get(city_houses().missing, property, true);
}
ANK_FUNCTION_1(__city_get_house_demands_missing_property)

bool __city_can_produce_resource(int resource) {
    return empire().can_produce_resource((e_resource)resource);
}
ANK_FUNCTION_1(__city_can_produce_resource)

ANK_GLOBAL_OBJECT(city_mission(), __city_mission, fired_message_shown, victory_message_shown);

ANK_GLOBAL_OBJECT(city_victory(), __city_victory, state, force_win, force_lost, lost_by_population, lost_can_replay);

void __city_victory_reset() {
    city_victory().reset();
}
ANK_FUNCTION(__city_victory_reset)

int __city_victory_determine_state(bool script_goals_met) {
    return city_victory().determine_state(script_goals_met);
}
ANK_FUNCTION_1(__city_victory_determine_state)

void __city_victory_lost_cleanup() {
    city_victory().lost_cleanup();
}
ANK_FUNCTION(__city_victory_lost_cleanup)

int __city_victory_defeat_options() {
    return city_victory().defeat_options();
}
ANK_FUNCTION(__city_victory_defeat_options)

void __city_victory_lower_difficulty() {
    city_victory().lower_difficulty();
}
ANK_FUNCTION(__city_victory_lower_difficulty)

int __city_victory_end_year() {
    return city_victory_end_year();
}
ANK_FUNCTION(__city_victory_end_year)

int __city_victory_score(int months, int monument_weight) {
    return city_victory_score(months, monument_weight);
}
ANK_FUNCTION_2(__city_victory_score)

void js_register_city_objects(js_State *J) {
}

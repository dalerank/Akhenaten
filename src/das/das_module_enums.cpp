#include "daScript/daScript.h"

#include "building/building.h"
#include "building/building_house.h"
#include "building/construction/build_planner.h"
#include "city/city_floods.h"
#include "city/city_religion.h"
#include "city/city_victory.h"
#include "city/constants.h"
#include "city/labor_category.h"
#include "core/log.h"
#include "core/tokenum.h"
#include "das/das_types.h"
#include "figuretype/figure_soldier.h"
#include "figuretype/figure_trader_ship.h"
#include "figuretype/figure_transport_ship.h"
#include "figuretype/figure_war_ship.h"
#include "graphics/font.h"
#include "grid/grid.h"
#include "grid/image_context.h"
#include "grid/water_supply.h"
#include "input/cursor_look.h"
#include "platform/app_updater.h"
#include "window/window_city_mode.h"
#include "scenario/mission_timeline.h"
#include "scenario/scenario.h"

#include <array>
#include <cctype>
#include <string>
#include <typeindex>
#include <unordered_map>
#include <vector>

namespace {

    struct das_enums_t {
        das::Module* module = nullptr;
        std::unordered_map<std::type_index, das::EnumerationPtr> by_type;

        static das_enums_t& instance() {
            static das_enums_t enums;
            return enums;
        }

        static bool is_identifier(const std::string& name) {
            if (name.empty() || !(isalpha((unsigned char)name[0]) || name[0] == '_')) {
                return false;
            }
            for (char c : name) {
                if (!isalnum((unsigned char)c) && c != '_') {
                    return false;
                }
            }
            return true;
        }

        static std::string lower(std::string text) {
            for (char& c : text) {
                c = (char)tolower((unsigned char)c);
            }
            return text;
        }

        static std::string cpp_name(std::string_view type_name) {
            std::string name(type_name.substr(0, type_name.find('\0')));
            if (name.compare(0, 5, "enum ") == 0) {
                name = name.substr(5);
            }
            if (const auto at = name.rfind("::"); at != std::string::npos) {
                name = name.substr(at + 2);
            }
            return name;
        }

        static std::string das_name(const std::string& cpp) {
            std::string source = cpp.compare(0, 2, "e_") == 0 ? cpp.substr(2) : cpp;
            std::string result;
            bool upper = true;
            for (char c : source) {
                if (c == '_') {
                    upper = true;
                    continue;
                }
                result += upper ? (char)toupper((unsigned char)c) : c;
                upper = false;
            }
            return result;
        }

        static void strip_common_prefix(std::vector<std::string>& names) {
            if (names.size() < 2) {
                return;
            }
            std::string prefix = names[0];
            for (const std::string& name : names) {
                size_t n = 0;
                while (n < prefix.size() && n < name.size() && prefix[n] == name[n]) {
                    n++;
                }
                prefix.resize(n);
            }
            const auto cut = prefix.rfind('_');
            if (cut == std::string::npos) {
                return;
            }
            prefix.resize(cut + 1);
            for (const std::string& name : names) {
                if (name.size() <= prefix.size()) {
                    return;
                }
            }
            for (std::string& name : names) {
                name = name.substr(prefix.size());
            }
        }

        static void strip_leading_number(std::vector<std::string>& names) {
            for (std::string& name : names) {
                size_t n = 0;
                while (n < name.size() && isdigit((unsigned char)name[n])) {
                    n++;
                }
                if (n > 0 && n < name.size() && name[n] == '_') {
                    name = name.substr(n + 1);
                }
            }
        }

        static bool usable(const std::vector<std::string>& names) {
            std::vector<std::string> seen;
            for (const std::string& name : names) {
                if (!is_identifier(name) || isdigit((unsigned char)name[0])) {
                    return false;
                }
                for (const std::string& other : seen) {
                    if (other == name) {
                        return false;
                    }
                }
                seen.push_back(name);
            }
            return true;
        }

        static das::Type base_type(int size, bool is_signed) {
            switch (size) {
            case 1:
                return is_signed ? das::Type::tInt8 : das::Type::tUInt8;
            case 2:
                return is_signed ? das::Type::tInt16 : das::Type::tUInt16;
            case 8:
                return is_signed ? das::Type::tInt64 : das::Type::tUInt64;
            default:
                return is_signed ? das::Type::tInt : das::Type::tUInt;
            }
        }

        void add(const std::type_info& type, std::string_view type_name, int size, bool is_signed,
          const std::vector<token>& tokens) {
            if (!module || by_type.count(std::type_index(type))) {
                return;
            }
            std::vector<std::string> cpp_values;
            std::vector<int> ids;
            for (const token& t : tokens) {
                const std::string value = t.name ? cpp_name(t.name) : "";
                if (is_identifier(value)) {
                    cpp_values.push_back(value);
                    ids.push_back(t.id);
                }
            }
            if (cpp_values.empty()) {
                return;
            }

            std::vector<std::string> names = cpp_values;
            strip_common_prefix(names);
            strip_leading_number(names);
            strip_common_prefix(names);
            for (std::string& name : names) {
                name = lower(name);
            }
            if (!usable(names)) {
                names.clear();
                for (const std::string& value : cpp_values) {
                    names.push_back(lower(value));
                }
            }

            const std::string cpp = cpp_name(type_name);
            const std::string name = das_name(cpp);
            if (module->findEnum(name)) {
                logs::warn("[das] enum %s from %s is already defined, skipped", name.c_str(), cpp.c_str());
                return;
            }
            das::EnumerationPtr en = new das::Enumeration(name);
            en->cppName = cpp;
            en->baseType = base_type(size, is_signed);
            en->external = true;
            for (size_t i = 0; i < names.size(); i++) {
                en->addIEx(names[i], cpp_values[i], ids[i], das::LineInfo());
            }
            if (module->addEnumeration(en, true)) {
                by_type[std::type_index(type)] = en;
            }
        }

        static void table(const std::type_info& type, std::string_view type_name, int size, bool is_signed,
          const token* values, int count, const token& end) {
            std::vector<token> tokens(values, values + count);
            tokens.push_back(end);
            instance().add(type, type_name, size, is_signed, tokens);
        }

        static void ignore_flat(int, pcstr) {}

        template <typename E, typename Holder>
        void add_holder(std::string_view name, const Holder& holder) {
            std::vector<token> tokens(holder.values.begin(), holder.values.begin() + Holder::N);
            add(typeid(E), name, (int)sizeof(E), std::is_signed_v<std::underlying_type_t<E>>, tokens);
        }

        template <typename E, E First, E Last>
        void add_range(std::string_view name) {
            static const token_holder<E, First, (E)(Last + 1)> tokens;
            add_holder<E>(name, tokens);
        }

        void add_aliases(const std::type_info& type, const std::vector<token>& tokens) {
            for (const token& alias : tokens) {
                by_type.at(std::type_index(type))->addIEx(alias.name, alias.name, alias.id, das::LineInfo());
            }
        }

        void add_walker_actions() {
            add_range<e_reed_gatherer_action, ACTION_8_REED_GATHERER_RECALCULATE, ACTION_14_REED_GATHERER_CREATED>(
              "e_reed_gatherer_action");
            add_range<e_tomb_artisan_action, ACTION_11_TOMB_ARTISAN_GOING, ACTION_16_TOMB_ARTISAN_RETURN_HOME>(
              "e_tomb_artisan_action");
            add_range<e_warship_action, ACTION_8_WARSHIP_WAITING, ACTION_24_WARSHIP_ATTACKING_SHIP>("e_warship_action");
            add_range<e_soldier_action, ACTION_0_SOLDIER_AT_REST, ACTION_18_SOLDIER_ON_SHIP>("e_soldier_action");
            add_range<figure_warship::e_order, figure_warship::e_order_none, figure_warship::e_order_move_to_tile>(
              "e_warship_order");
            add_range<e_transport_pick_mode, TRANSPORT_PICK_MOVE, TRANSPORT_PICK_LANDING>("e_transport_pick_mode");
            add_range<e_trade_ship_rule, TRADE_SHIP_NONE, TRADE_SHIP_SELLING>("e_trade_ship_rule");
            add_range<e_house_coverage, HOUSE_COVERAGE_BOOTH_JUGGLER, HOUSE_COVERAGE_ZOOKEEPER>("e_house_coverage");
            add_range<e_scenario_mode, e_scenario_normal, e_scenario_custom_map>("e_scenario_mode");
            add_range<e_updater_state, UPDATER_OFF, UPDATER_FAILED>("e_updater_state");
            add_range<e_goal_monument, GOAL_MONUMENT_NONE, GOAL_MONUMENT_ABU_SIMBEL>("e_goal_monument");
            add_range<e_event_sender, EVENT_SENDER_USUAL, EVENT_SENDER_PHARAOH>("e_event_sender");
            add_range<e_event_reason, EVENT_REASON_AUTOMATIC, EVENT_REASON_SPECIFIC>("e_event_reason");
            add_range<e_event_action, EVENT_ACTION_COMPLETED, EVENT_ACTION_DEFEAT>("e_event_action");
            add_range<e_empire_access, EMPIRE_ACCESS_UNCHANGED, EMPIRE_ACCESS_OPEN>("e_empire_access");
            add_range<e_labor_state, LABOR_STATE_NONE, LABOR_STATE_JUST_ENTERED>("e_labor_state");
            add_range<e_flood_state, FLOOD_STATE_IMMINENT, FLOOD_STATE_FARMABLE>("e_flood_state");
            add_range<e_osiris_curse, OSIRIS_CURSE_NONE, OSIRIS_CURSE_PENDING>("e_osiris_curse");
            add_range<e_ferry_placement, FERRY_PLACEMENT_NONE, FERRY_PLACEMENT_FIRST_EXISTING>("e_ferry_placement");
            add_range<e_terrain_image_context, CONTEXT_WATER, CONTEXT_GRASSCORNERS>("e_terrain_image_context");
            add_range<e_cursor_look, CURSOR_LOOK_ARROW, CURSOR_LOOK_TRADE>("e_cursor_look");
            add_range<e_flight_step, FLIGHT_STEP_FLYING, FLIGHT_STEP_EXPIRED>("e_flight_step");

            const std::vector<token> transport_actions
              = {{"ACTION_211_TRANSPORT_SHIP_WAITING", ACTION_211_TRANSPORT_SHIP_WAITING},
                {"ACTION_212_TRANSPORT_SHIP_GOING_TO_WHARF", ACTION_212_TRANSPORT_SHIP_GOING_TO_WHARF},
                {"ACTION_213_TRANSPORT_SHIP_DOCKED", ACTION_213_TRANSPORT_SHIP_DOCKED},
                {"ACTION_214_TRANSPORT_SHIP_SAILING", ACTION_214_TRANSPORT_SHIP_SAILING},
                {"ACTION_215_TRANSPORT_SHIP_EVADING", ACTION_215_TRANSPORT_SHIP_EVADING},
                {"ACTION_216_TRANSPORT_SHIP_GOING_TO_SHIPWRIGHT", ACTION_216_TRANSPORT_SHIP_GOING_TO_SHIPWRIGHT},
                {"ACTION_217_TRANSPORT_SHIP_QUEUED_AT_SHIPWRIGHT", ACTION_217_TRANSPORT_SHIP_QUEUED_AT_SHIPWRIGHT},
                {"ACTION_218_TRANSPORT_SHIP_GOING_TO_LEGION", ACTION_218_TRANSPORT_SHIP_GOING_TO_LEGION},
                {"ACTION_219_TRANSPORT_SHIP_GOING_TO_LANDING", ACTION_219_TRANSPORT_SHIP_GOING_TO_LANDING},
                {"ACTION_220_TRANSPORT_SHIP_RETURNING_TO_LANDING", ACTION_220_TRANSPORT_SHIP_RETURNING_TO_LANDING},
                {"ACTION_221_TRANSPORT_SHIP_GOING_TO_REQUEST", ACTION_221_TRANSPORT_SHIP_GOING_TO_REQUEST},
                {"ACTION_222_TRANSPORT_SHIP_AWAY_ON_REQUEST", ACTION_222_TRANSPORT_SHIP_AWAY_ON_REQUEST},
                {"ACTION_223_TRANSPORT_SHIP_RETURNING_FROM_REQUEST", ACTION_223_TRANSPORT_SHIP_RETURNING_FROM_REQUEST}};
            add(typeid(e_transport_ship_action), "e_transport_ship_action", (int)sizeof(e_transport_ship_action),
              std::is_signed_v<std::underlying_type_t<e_transport_ship_action>>, transport_actions);
        }
    };

} // namespace

void das_bind_enums(das::Module& module) {
    das_enums_t& enums = das_enums_t::instance();
    enums.module = &module;

    static const e_labor_category_tokens_t labor_tokens;
    std::vector<token> labor_categories = {{"LABOR_CATEGORY_NONE", LABOR_CATEGORY_NONE}};
    labor_categories.insert(labor_categories.end(), labor_tokens.values.begin(),
      labor_tokens.values.begin() + e_labor_category_tokens_t::N);
    enums.add(typeid(e_labor_category), "e_labor_category", (int)sizeof(e_labor_category),
      std::is_signed_v<std::underlying_type_t<e_labor_category>>, labor_categories);

    static const e_font_tokens_t font_tokens;
    std::vector<token> fonts = {{"FONT_INVALID", FONT_INVALID}};
    fonts.insert(fonts.end(), font_tokens.values.begin(), font_tokens.values.begin() + e_font_tokens_t::N);
    enums.add(typeid(e_font), "e_font", (int)sizeof(e_font), std::is_signed_v<std::underlying_type_t<e_font>>, fonts);

    for (config::EnumIterator* s = config::EnumIterator::tail; s; s = s->next) {
        s->func({&das_enums_t::ignore_flat, &das_enums_t::table});
    }

    static const token_holder<e_building_flag, e_building_fancy, (e_building_flag)(e_building_non_deletable + 1)>
      building_flags;
    enums.add_holder<e_building_flag>("e_building_flag", building_flags);

    const std::vector<token> slots
      = {{"BUILDING_SLOT_SERVICE", BUILDING_SLOT_SERVICE}, {"BUILDING_SLOT_CARTPUSHER", BUILDING_SLOT_CARTPUSHER},
        {"BUILDING_SLOT_LABOR_SEEKER", BUILDING_SLOT_LABOR_SEEKER},
        {"BUILDING_SLOT_MARKET_BUYER", BUILDING_SLOT_MARKET_BUYER},
        {"BUILDING_SLOT_MARKET_BUYER_2", BUILDING_SLOT_MARKET_BUYER_2}, {"BUILDING_SLOT_HUNTER", BUILDING_SLOT_HUNTER},
        {"BUILDING_SLOT_JUGGLER", BUILDING_SLOT_JUGGLER}, {"BUILDING_SLOT_DRUNKARD", BUILDING_SLOT_DRUNKARD},
        {"BUILDING_SLOT_BOAT", BUILDING_SLOT_BOAT}, {"BUILDING_SLOT_IMMIGRANT", BUILDING_SLOT_IMMIGRANT},
        {"BUILDING_SLOT_CLAIM", BUILDING_SLOT_CLAIM}, {"BUILDING_SLOT_BALLISTA", BUILDING_SLOT_BALLISTA},
        {"BUILDING_SLOT_GOVERNOR", BUILDING_SLOT_GOVERNOR}, {"BUILDING_SLOT_MUSICIAN", BUILDING_SLOT_MUSICIAN},
        {"BUILDING_SLOT_DANCER", BUILDING_SLOT_DANCER}, {"BUILDING_SLOT_CARTPUSHER_2", BUILDING_SLOT_CARTPUSHER_2}};
    enums.add(typeid(e_building_slot), "e_building_slot", (int)sizeof(e_building_slot),
      std::is_signed_v<std::underlying_type_t<e_building_slot>>, slots);

    const std::vector<token> low_mood_reasons
      = {{"LOW_MOOD_NONE", LOW_MOOD_NONE}, {"LOW_MOOD_NO_FOOD", LOW_MOOD_NO_FOOD},
        {"LOW_MOOD_NO_JOBS", LOW_MOOD_NO_JOBS}, {"LOW_MOOD_HIGH_TAXES", LOW_MOOD_HIGH_TAXES},
        {"LOW_MOOD_LOW_WAGES", LOW_MOOD_LOW_WAGES}, {"LOW_MOOD_MANY_TENTS", LOW_MOOD_MANY_TENTS}};
    enums.add(typeid(e_low_mood_reason), "e_low_mood_reason", (int)sizeof(e_low_mood_reason),
      std::is_signed_v<std::underlying_type_t<e_low_mood_reason>>, low_mood_reasons);

    const std::vector<token> well_statuses
      = {{"WELL_NECESSARY", WELL_NECESSARY}, {"WELL_UNNECESSARY_FOUNTAIN", WELL_UNNECESSARY_FOUNTAIN},
        {"WELL_UNNECESSARY_NO_HOUSES", WELL_UNNECESSARY_NO_HOUSES}};
    enums.add(typeid(e_well_status), "e_well_status", (int)sizeof(e_well_status),
      std::is_signed_v<std::underlying_type_t<e_well_status>>, well_statuses);

    const std::vector<token> victory_states = {{"e_victory_state_lost", e_victory_state_lost},
      {"e_victory_state_none", e_victory_state_none}, {"e_victory_state_won", e_victory_state_won}};
    enums.add(typeid(e_victory_state), "e_victory_state", (int)sizeof(e_victory_state),
      std::is_signed_v<std::underlying_type_t<e_victory_state>>, victory_states);

    static const token_holder<e_building_state, BUILDING_STATE_UNUSED, BUILDING_STATE_COUNT> building_states;
    enums.add_holder<e_building_state>("e_building_state", building_states);

    const std::vector<token> grid_ids = {
#define AK_GRID_TOKEN(name, type) {#name, (int)e_grid_id::name},
      AK_GRID_LIST(AK_GRID_TOKEN)
#undef AK_GRID_TOKEN
    };
    enums.add(typeid(e_grid_id), "e_grid_id", (int)sizeof(e_grid_id),
      std::is_signed_v<std::underlying_type_t<e_grid_id>>, grid_ids);

    enums.add_walker_actions();
    enums.add_aliases(typeid(e_event_subtype),
      {{"city_fell_to_enemy", EVENT_SUBTYPE_CITY_FELL_TO_ENEMY},
        {"foreign_city_conquered", EVENT_SUBTYPE_FOREIGN_CITY_CONQUERED},
        {"new_trade_route", EVENT_SUBTYPE_NEW_TRADE_ROUTE}, {"lost_trade_route", EVENT_SUBTYPE_LOST_TRADE_ROUTE},
        {"generic_request", EVENT_SUBTYPE_GENERIC_REQUEST},
        {"city_asks_for_troops", EVENT_SUBTYPE_CITY_ASKS_FOR_TROOPS}, {"distant_battle", EVENT_SUBTYPE_DISTANT_BATTLE},
        {"festival", EVENT_SUBTYPE_REQ_FOR_FESTIVAL}, {"construction_project", EVENT_SUBTYPE_CONSTRUCTION_PROJECT}});
    enums.module = nullptr;
}

das::EnumerationPtr das_enum_for(const std::type_info& type) {
    const das_enums_t& enums = das_enums_t::instance();
    const auto it = enums.by_type.find(std::type_index(type));
    return it == enums.by_type.end() ? nullptr : it->second;
}

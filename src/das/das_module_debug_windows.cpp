#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "city/city_kingdome_relations.h"
#include "city/city_religion.h"
#include "das/das_types.h"
#include "empire/empire.h"
#include "empire/empire_traders.h"
#include "graphics/render_stats.h"
#include "scenario/scenario.h"
#include "scenario/scenario_event_manager.h"

#include <cstring>

struct kingdom_fields : city_kingdome_t {};
struct religion_fields : city_gods_t {};
struct trade_city_fields : empire_city {
    const char* type_name() const { return token::find_name(e_empire_city_tokens, type); }
};
struct empire_trader_fields : empire_trader {
    const char* state_name() const {
        static const token_holder<e_state, estate_moving_to_destination, estate_count> tokens;
        return token::find_name(tokens, state);
    }
};
struct scenario_event_fields : event_ph_t {
    const char* type_name() const { return token::find_name(e_event_type_tokens, type); }
    const char* state_name() const { return token::find_name(e_event_state_tokens, event_state); }
    const char* trigger_name() const { return token::find_name(e_event_trigger_type_tokens, event_trigger_type); }
};
using kingdom_invasion = decltype(city_kingdome_t::invasion);

MAKE_TYPE_FACTORY(vec2i, vec2i);
MAKE_TYPE_FACTORY(KingdomFields, kingdom_fields);
MAKE_TYPE_FACTORY(KingdomInvasion, kingdom_invasion);
MAKE_TYPE_FACTORY(ReligionFields, religion_fields);
MAKE_TYPE_FACTORY(TradeCityFields, trade_city_fields);
MAKE_TYPE_FACTORY(EmpireTraderFields, empire_trader_fields);
MAKE_TYPE_FACTORY(ScenarioEventFields, scenario_event_fields);
DAS_BASE_BIND_ENUM_FACTORY(e_event_type, "EventType")
DAS_BASE_BIND_ENUM_CAST(e_event_type, "EventType")

namespace {

    struct das_debug_window_bindings {
        static kingdom_fields& kingdom() { return static_cast<kingdom_fields&>(city_kingdome()); }
        static religion_fields& religion() { return static_cast<religion_fields&>(city_gods()); }
        static int32_t trade_cities_count() { return (int32_t)empire().get_cities().size(); }
        static trade_city_fields& trade_city(int32_t id) {
            return static_cast<trade_city_fields&>(empire().get_cities()[id]);
        }
        static empire_trader_fields& empire_trader(int32_t index) {
            return static_cast<empire_trader_fields&>(empire_traders().traders[index]);
        }
        static int32_t scenario_events_count() { return scenario().events.events_count(); }
        static scenario_event_fields& scenario_event(int32_t index) {
            return static_cast<scenario_event_fields&>(*scenario().events.at(index));
        }
        static void process_scenario_events() { scenario().events.process_events(); }

        static double frame_ms() { return render_stats::last_frame().frame_ms; }
        static double phase_ms(const char* name) {
            for (int phase = 0; phase < render_stats::phase_count; phase++) {
                if (!strcmp(render_stats::phase_name((render_stats::e_phase)phase), name ? name : "")) {
                    return render_stats::last_frame().phase_ms[phase];
                }
            }
            return 0.0;
        }
    };

} // namespace

namespace das {

#define DAS_WINDOW_FIELD(name)        addField<DAS_BIND_MANAGED_FIELD(name)>(#name, #name)
#define DAS_WINDOW_NUMBER(name, type) addField<type, offsetof(ManagedType, name)>(#name, #name)

    struct KingdomInvasionAnnotation : ManagedStructureAnnotation<kingdom_invasion, false, false> {
        KingdomInvasionAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("KingdomInvasion", ml) {
            DAS_WINDOW_FIELD(count);
            DAS_WINDOW_FIELD(size);
            DAS_WINDOW_FIELD(soldiers_killed);
            DAS_WINDOW_FIELD(warnings_given);
            DAS_WINDOW_FIELD(days_until_invasion);
            DAS_WINDOW_FIELD(duration_day_countdown);
            DAS_WINDOW_FIELD(retreat_message_shown);
            DAS_WINDOW_FIELD(favour_only);
            DAS_WINDOW_FIELD(cheated);
        }
    };

    struct KingdomFieldsAnnotation : ManagedStructureAnnotation<kingdom_fields, false, false> {
        KingdomFieldsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("KingdomFields", ml) {
            DAS_WINDOW_FIELD(rating);
            DAS_WINDOW_FIELD(rating_last_year);
            DAS_WINDOW_FIELD(rating_cap);
            DAS_WINDOW_FIELD(months_since_gift);
            DAS_WINDOW_FIELD(gift_overdose_penalty);
            DAS_WINDOW_FIELD(donate_amount);
            DAS_WINDOW_FIELD(personal_savings);
            DAS_WINDOW_FIELD(player_rank);
            DAS_WINDOW_FIELD(salary_rank);
            DAS_WINDOW_FIELD(salary_amount);
            DAS_WINDOW_FIELD(months_in_debt);
            DAS_WINDOW_FIELD(years_in_debt);
            DAS_WINDOW_FIELD(bailout_taken);
            DAS_WINDOW_FIELD(bailout_refused_message_shown);
            DAS_WINDOW_FIELD(kingdom_salary_penalty);
            DAS_WINDOW_FIELD(kingdom_milestone_penalty);
            DAS_WINDOW_FIELD(kingdom_ignored_request_penalty);
            DAS_WINDOW_FIELD(invasion);
        }
    };

    struct ReligionFieldsAnnotation : ManagedStructureAnnotation<religion_fields, false, false> {
        ReligionFieldsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("ReligionFields", ml) {
            DAS_WINDOW_NUMBER(least_happy_god, int32_t);
            DAS_WINDOW_FIELD(angry_message_delay);
            DAS_WINDOW_FIELD(bast_curse_active);
            DAS_WINDOW_FIELD(ra_150_export_profits_months_left);
            DAS_WINDOW_FIELD(ra_harshly_reduced_trading_months_left);
            DAS_WINDOW_FIELD(ra_no_traders_months_left);
            DAS_WINDOW_FIELD(ra_slightly_reduced_trading_months_left);
            DAS_WINDOW_FIELD(ra_slightly_increased_trading_months_left);
            DAS_WINDOW_FIELD(seth_crush_enemy_troops);
            DAS_WINDOW_FIELD(seth_protect_player_troops_months);
            DAS_WINDOW_FIELD(osiris_double_farm_yield_days);
            DAS_WINDOW_FIELD(osiris_double_farm_yield_used);
            DAS_WINDOW_FIELD(osiris_flood_will_destroy_active);
            DAS_WINDOW_FIELD(coverage);
            DAS_WINDOW_FIELD(coverage_common);
        }
    };

    struct TradeCityFieldsAnnotation : ManagedStructureAnnotation<trade_city_fields, false, false> {
        TradeCityFieldsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("TradeCityFields", ml) {
            addProperty<DAS_BIND_MANAGED_PROP(type_name)>("type_name", "type_name");
            DAS_WINDOW_FIELD(in_use);
            DAS_WINDOW_FIELD(lookup_id);
            DAS_WINDOW_FIELD(name_id);
            DAS_WINDOW_FIELD(route_id);
            DAS_WINDOW_FIELD(is_open);
            DAS_WINDOW_FIELD(cost_to_open);
            DAS_WINDOW_FIELD(ph_unk01);
            DAS_WINDOW_FIELD(trader_blocked);
            DAS_WINDOW_FIELD(trader_entry_delay);
            DAS_WINDOW_FIELD(empire_object_id);
            DAS_WINDOW_FIELD(is_sea_trade);
            DAS_WINDOW_FIELD(trader_figure_ids);
            DAS_WINDOW_FIELD(buys_resource);
            DAS_WINDOW_FIELD(sells_resource);
        }
    };

    struct EmpireTraderFieldsAnnotation : ManagedStructureAnnotation<empire_trader_fields, false, false> {
        EmpireTraderFieldsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("EmpireTraderFields", ml) {
            addProperty<DAS_BIND_MANAGED_PROP(state_name)>("state_name", "state_name");
            DAS_WINDOW_FIELD(id);
            DAS_WINDOW_FIELD(trade_route_id);
            DAS_WINDOW_FIELD(destination_city_id);
            DAS_WINDOW_FIELD(owner_figure_id);
            DAS_WINDOW_FIELD(current_position);
            DAS_WINDOW_FIELD(current_route_point);
            DAS_WINDOW_FIELD(movement_delay);
            DAS_WINDOW_FIELD(is_ship);
            DAS_WINDOW_FIELD(bought_amount);
            DAS_WINDOW_FIELD(bought_value);
            DAS_WINDOW_FIELD(sold_amount);
            DAS_WINDOW_FIELD(sold_value);
            DAS_WINDOW_FIELD(bought_resources);
            DAS_WINDOW_FIELD(sold_resources);
        }
    };

    struct ScenarioEventFieldsAnnotation : ManagedStructureAnnotation<scenario_event_fields, false, false> {
        ScenarioEventFieldsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("ScenarioEventFields", ml) {
            addProperty<DAS_BIND_MANAGED_PROP(type_name)>("type_name", "type_name");
            addProperty<DAS_BIND_MANAGED_PROP(state_name)>("state_name", "state_name");
            addProperty<DAS_BIND_MANAGED_PROP(trigger_name)>("trigger_name", "trigger_name");
            addField<DAS_BIND_MANAGED_FIELD(type)>("kind", "type");
            addField<DAS_BIND_MANAGED_FIELD(time.year)>("time_year", "time.year");
            addField<DAS_BIND_MANAGED_FIELD(time.month)>("time_month", "time.month");
            addField<DAS_BIND_MANAGED_FIELD(item.value)>("item_value", "item.value");
            addField<DAS_BIND_MANAGED_FIELD(item.f_fixed)>("item_fixed", "item.f_fixed");
            DAS_WINDOW_NUMBER(event_state, int8_t);
            DAS_WINDOW_NUMBER(event_trigger_type, int8_t);
            DAS_WINDOW_FIELD(event_id);
            DAS_WINDOW_FIELD(tag_id);
            DAS_WINDOW_FIELD(months_initial);
            DAS_WINDOW_FIELD(quest_months_left);
            DAS_WINDOW_FIELD(is_overdue);
            DAS_WINDOW_FIELD(is_active);
            DAS_WINDOW_FIELD(can_comply_dialog_shown);
            DAS_WINDOW_FIELD(phrase_var);
            DAS_WINDOW_FIELD(on_too_late_action);
            DAS_WINDOW_FIELD(on_defeat_action);
            DAS_WINDOW_FIELD(sender_faction);
        }
    };

#undef DAS_WINDOW_NUMBER
#undef DAS_WINDOW_FIELD

    template <typename FuncT, FuncT fn>
    static void add_window_state(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args = {}) {
        addExtern<FuncT, fn, SimNode_ExtFuncCallRef>(module, lib, name, SideEffects::accessExternal, name)->args(args);
    }

} // namespace das

void das_bind_debug_windows(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_debug_window_bindings;
    const auto read = SideEffects::accessExternal;

    module.addAnnotation(new KingdomInvasionAnnotation(lib));
    module.addAnnotation(new KingdomFieldsAnnotation(lib));
    module.addAnnotation(new ReligionFieldsAnnotation(lib));
    module.addAnnotation(new TradeCityFieldsAnnotation(lib));
    module.addAnnotation(new EmpireTraderFieldsAnnotation(lib));
    module.addAnnotation(new ScenarioEventFieldsAnnotation(lib));

    add_window_state<DAS_BIND_FUN(B::kingdom)>(module, lib, "kingdom_fields");
    add_window_state<DAS_BIND_FUN(B::religion)>(module, lib, "religion_fields");
    add_window_state<DAS_BIND_FUN(B::trade_city)>(module, lib, "trade_city_fields", {"id"});
    add_window_state<DAS_BIND_FUN(B::empire_trader)>(module, lib, "empire_trader_fields", {"index"});
    add_window_state<DAS_BIND_FUN(B::scenario_event)>(module, lib, "scenario_event_fields", {"index"});
    addExtern<DAS_BIND_FUN(B::trade_cities_count)>(module, lib, "trade_cities_count", read, "B::trade_cities_count");
    addExtern<DAS_BIND_FUN(B::scenario_events_count)>(module, lib, "scenario_events_count", read,
      "B::scenario_events_count");
    addExtern<DAS_BIND_FUN(B::process_scenario_events)>(module, lib, "process_scenario_events",
      SideEffects::modifyExternal, "B::process_scenario_events");
    addExtern<DAS_BIND_FUN(B::frame_ms)>(module, lib, "frame_ms", read, "B::frame_ms");
    addExtern<DAS_BIND_FUN(B::phase_ms)>(module, lib, "frame_phase_ms", read, "B::phase_ms")->args({"phase"});
}

#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building.h"
#include "building/building_industry.h"
#include "city/city_figures.h"
#include "city/city_kingdome_relations.h"
#include "city/city_religion.h"
#include "das/das_types.h"
#include "dev/debug.h"
#include "empire/empire.h"
#include "empire/empire_traders.h"
#include "figure/figure.h"
#include "figuretype/figure_kingdome_trader.h"
#include "graphics/render_stats.h"
#include "grid/figure.h"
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
struct figure_fields : figure {
    const char* config_name() const { return params().name; }
    const char* name_text() const { return name.c_str(); }
};
struct building_fields : building {
    const char* type_name() const { return token::find_name(e_building_type_tokens, type); }
    const char* state_name() const { return token::find_name(e_building_state_tokens, state); }
    uint16_t stored_amount_first() const { return stored_first().value; }
    uint16_t stored_amount_second() const { return stored_second().value; }
};
using industry_fields = building_industry::runtime_data_t;
using trade_caravan_fields = figure_trade_caravan::runtime_data_t;
using kingdom_invasion = decltype(city_kingdome_t::invasion);

MAKE_TYPE_FACTORY(vec2i, vec2i);
MAKE_TYPE_FACTORY(KingdomFields, kingdom_fields);
MAKE_TYPE_FACTORY(KingdomInvasion, kingdom_invasion);
MAKE_TYPE_FACTORY(ReligionFields, religion_fields);
MAKE_TYPE_FACTORY(TradeCityFields, trade_city_fields);
MAKE_TYPE_FACTORY(EmpireTraderFields, empire_trader_fields);
MAKE_TYPE_FACTORY(ScenarioEventFields, scenario_event_fields);
MAKE_TYPE_FACTORY(xstring, xstring);
MAKE_TYPE_FACTORY(FigureFields, figure_fields);
MAKE_TYPE_FACTORY(TradeCaravanFields, trade_caravan_fields);
MAKE_TYPE_FACTORY(BuildingFields, building_fields);
MAKE_TYPE_FACTORY(IndustryFields, industry_fields);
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

        static int32_t debug_figure() { return game_debug().figure_id; }
        static figure_fields& figure_record(int32_t id) { return static_cast<figure_fields&>(*figure_get(id)); }
        static vec2i& main_cached_pos(int32_t id) { return map_figure_draw_state(id).main_pos; }
        static vec2i& cart_cached_pos(int32_t id) { return map_figure_draw_state(id).cart_pos; }
        static trade_caravan_fields* caravan(const figure& f) {
            auto* caravan = const_cast<figure&>(f).dcast<figure_trade_caravan>();
            return caravan ? &caravan->runtime_data() : nullptr;
        }
        static char* terrain_names(int32_t terrain, das::Context* ctx, das::LineInfoArg* at) {
            const bstring256 names = get_terrain_type("", terrain);
            return names.empty() ? nullptr : ctx->allocateString(names.c_str(), (uint32_t)names.len(), at);
        }
        static building_fields& building_record(int32_t id) { return static_cast<building_fields&>(*building_get(id)); }
        static industry_fields* industry(const building& b) {
            auto* industry = const_cast<building&>(b).dcast_industry();
            return industry ? &industry->runtime_data() : nullptr;
        }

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

    struct FigureFieldsAnnotation : ManagedStructureAnnotation<figure_fields, false, false> {
        FigureFieldsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("FigureFields", ml) {
            addProperty<DAS_BIND_MANAGED_PROP(config_name)>("config_name", "config_name");
            addProperty<DAS_BIND_MANAGED_PROP(name_text)>("name_text", "name_text");
            addField<uint8_t, offsetof(ManagedType, runtime_data)>("runtime_byte", "runtime_data[0]");
            addField<DAS_BIND_MANAGED_FIELD(type)>("kind", "type");
            DAS_WINDOW_FIELD(animctx);
            DAS_WINDOW_NUMBER(resource_id, uint8_t);
            DAS_WINDOW_FIELD(id);
            DAS_WINDOW_FIELD(resource_amount_full);
            DAS_WINDOW_FIELD(home_building_id);
            DAS_WINDOW_FIELD(destination_building_id);
            DAS_WINDOW_FIELD(action_state);
            DAS_WINDOW_FIELD(wait_ticks);
            DAS_WINDOW_FIELD(terrain_type);
            DAS_WINDOW_FIELD(roam_length);
            DAS_WINDOW_FIELD(main_image_id);
            DAS_WINDOW_FIELD(cart_image_id);
            DAS_WINDOW_FIELD(use_cross_country);
            DAS_WINDOW_NUMBER(state, int32_t);
            DAS_WINDOW_FIELD(faction_id);
            DAS_WINDOW_FIELD(action_state_before_attack);
            DAS_WINDOW_FIELD(direction);
            DAS_WINDOW_FIELD(previous_tile_direction);
            DAS_WINDOW_FIELD(attack_direction);
            DAS_WINDOW_FIELD(tile);
            DAS_WINDOW_FIELD(previous_tile);
            DAS_WINDOW_FIELD(source_tile);
            DAS_WINDOW_FIELD(destination_tile);
            DAS_WINDOW_FIELD(missile_damage);
            DAS_WINDOW_FIELD(damage);
            DAS_WINDOW_FIELD(progress_inside_speed);
            DAS_WINDOW_FIELD(progress_inside);
            DAS_WINDOW_FIELD(progress_on_tile);
            DAS_WINDOW_FIELD(routing_path_id);
            DAS_WINDOW_FIELD(routing_path_current_tile);
            DAS_WINDOW_FIELD(routing_path_length);
            DAS_WINDOW_FIELD(in_building_wait_ticks);
            DAS_WINDOW_FIELD(outside_road_ticks);
            DAS_WINDOW_FIELD(max_roam_length);
            DAS_WINDOW_FIELD(roam_wander_freely);
            DAS_WINDOW_FIELD(roam_random_counter);
            DAS_WINDOW_FIELD(roam_turn_direction);
            DAS_WINDOW_FIELD(roam_ticks_until_next_turn);
            DAS_WINDOW_FIELD(cc_coords);
            DAS_WINDOW_FIELD(cc_destination);
            DAS_WINDOW_FIELD(cc_delta);
            DAS_WINDOW_FIELD(cc_delta_xy);
            DAS_WINDOW_FIELD(cc_direction);
            DAS_WINDOW_FIELD(speed_multiplier);
            DAS_WINDOW_FIELD(min_max_seen);
            DAS_WINDOW_FIELD(movement_ticks_watchdog);
            DAS_WINDOW_FIELD(leading_figure_id);
            DAS_WINDOW_FIELD(cart_offset);
            DAS_WINDOW_FIELD(terrain_usage);
            DAS_WINDOW_NUMBER(allow_move_type, int8_t);
            DAS_WINDOW_FIELD(height_adjusted_ticks);
            DAS_WINDOW_FIELD(current_height);
            DAS_WINDOW_FIELD(target_height);
            DAS_WINDOW_FIELD(collecting_item_id);
            DAS_WINDOW_FIELD(phrase_key);
            DAS_WINDOW_FIELD(phrase_sound);
            DAS_WINDOW_FIELD(formation_id);
            DAS_WINDOW_FIELD(index_in_formation);
            DAS_WINDOW_FIELD(formation_at_rest);
            DAS_WINDOW_FIELD(target_figure_id);
            DAS_WINDOW_FIELD(draw_mode);
        }
    };

    struct TradeCaravanFieldsAnnotation : ManagedStructureAnnotation<trade_caravan_fields, false, false> {
        TradeCaravanFieldsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("TradeCaravanFields", ml) {
            addField<DAS_BIND_MANAGED_FIELD(trader.handle)>("trader_id", "trader.handle");
            addField<DAS_BIND_MANAGED_FIELD(empire_city.handle)>("empire_city_id", "empire_city.handle");
        }
    };

    struct BuildingFieldsAnnotation : ManagedStructureAnnotation<building_fields, false, false> {
        BuildingFieldsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("BuildingFields", ml) {
            addProperty<DAS_BIND_MANAGED_PROP(type_name)>("type_name", "type_name");
            addProperty<DAS_BIND_MANAGED_PROP(state_name)>("state_name", "state_name");
            addProperty<DAS_BIND_MANAGED_PROP(stored_amount_first)>("stored_amount_first", "stored_amount_first");
            addProperty<DAS_BIND_MANAGED_PROP(stored_amount_second)>("stored_amount_second", "stored_amount_second");
            addField<uint8_t, offsetof(ManagedType, output.resource)>("output_first", "output.resource");
            addField<uint8_t, offsetof(ManagedType, output.resource_second)>("output_second", "output.resource_second");
            addField<DAS_BIND_MANAGED_FIELD(type)>("kind", "type");
            DAS_WINDOW_FIELD(anim);
            DAS_WINDOW_FIELD(progress);
            DAS_WINDOW_FIELD(progress_max);
            DAS_WINDOW_FIELD(id);
            DAS_WINDOW_NUMBER(state, uint8_t);
            DAS_WINDOW_FIELD(size);
            DAS_WINDOW_FIELD(tile);
            DAS_WINDOW_FIELD(road_network_id);
            DAS_WINDOW_FIELD(percentage_houses_covered);
            DAS_WINDOW_FIELD(distance_from_entry);
            DAS_WINDOW_FIELD(road_access);
            DAS_WINDOW_FIELD(figure_spawn_delay);
            DAS_WINDOW_FIELD(figure_roam_direction);
            DAS_WINDOW_FIELD(has_water_access);
            DAS_WINDOW_FIELD(has_open_water_access);
            DAS_WINDOW_FIELD(prev_part_building_id);
            DAS_WINDOW_FIELD(next_part_building_id);
            DAS_WINDOW_FIELD(num_workers);
            DAS_WINDOW_NUMBER(labor_category, int8_t);
            DAS_WINDOW_FIELD(output_resource_second_rate);
            DAS_WINDOW_FIELD(has_road_access);
            DAS_WINDOW_FIELD(disease_days);
            DAS_WINDOW_FIELD(common_health);
            DAS_WINDOW_FIELD(malaria_risk);
            DAS_WINDOW_FIELD(collapse_risk);
            DAS_WINDOW_FIELD(structure_damage);
            DAS_WINDOW_FIELD(fire_risk);
            DAS_WINDOW_FIELD(fire_duration);
            DAS_WINDOW_FIELD(health_proof);
            DAS_WINDOW_FIELD(fire_proof);
            DAS_WINDOW_FIELD(damage_proof);
            DAS_WINDOW_FIELD(formation_id);
            DAS_WINDOW_FIELD(has_plague);
            DAS_WINDOW_FIELD(current_desirability);
            DAS_WINDOW_FIELD(is_adjacent_to_water);
            DAS_WINDOW_FIELD(storage_id);
            DAS_WINDOW_FIELD(show_on_problem_overlay);
            DAS_WINDOW_FIELD(deben_storage);
            DAS_WINDOW_FIELD(tax_income_or_storage);
        }
    };

    struct IndustryFieldsAnnotation : ManagedStructureAnnotation<industry_fields, false, false> {
        IndustryFieldsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("IndustryFields", ml) {
            DAS_WINDOW_FIELD(spawned_worker_this_month);
            DAS_WINDOW_FIELD(max_gatheres);
            DAS_WINDOW_FIELD(produce_multiplier);
            DAS_WINDOW_NUMBER(processed_figure, uint16_t);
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
    module.addAnnotation(new FigureFieldsAnnotation(lib));
    module.addAnnotation(new TradeCaravanFieldsAnnotation(lib));
    module.addAnnotation(new BuildingFieldsAnnotation(lib));
    module.addAnnotation(new IndustryFieldsAnnotation(lib));

    add_window_state<DAS_BIND_FUN(B::kingdom)>(module, lib, "kingdom_fields");
    add_window_state<DAS_BIND_FUN(B::religion)>(module, lib, "religion_fields");
    add_window_state<DAS_BIND_FUN(B::trade_city)>(module, lib, "trade_city_fields", {"id"});
    add_window_state<DAS_BIND_FUN(B::empire_trader)>(module, lib, "empire_trader_fields", {"index"});
    add_window_state<DAS_BIND_FUN(B::scenario_event)>(module, lib, "scenario_event_fields", {"index"});
    add_window_state<DAS_BIND_FUN(B::figure_record)>(module, lib, "figure_fields", {"id"});
    add_window_state<DAS_BIND_FUN(B::main_cached_pos)>(module, lib, "main_cached_pos", {"id"});
    add_window_state<DAS_BIND_FUN(B::cart_cached_pos)>(module, lib, "cart_cached_pos", {"id"});
    add_window_state<DAS_BIND_FUN(B::building_record)>(module, lib, "building_fields", {"id"});
    addExtern<DAS_BIND_FUN(B::debug_figure)>(module, lib, "debug_figure", read, "B::debug_figure");
    addExtern<DAS_BIND_FUN(B::caravan)>(module, lib, "trade_caravan_fields", read, "B::caravan")->args({"f"});
    addExtern<DAS_BIND_FUN(B::industry)>(module, lib, "industry_fields", read, "B::industry")->args({"b"});
    addExtern<DAS_BIND_FUN(B::terrain_names)>(module, lib, "terrain_names", read, "B::terrain_names")
      ->args({"terrain", "context", "at"});
    addExtern<DAS_BIND_FUN(B::trade_cities_count)>(module, lib, "trade_cities_count", read, "B::trade_cities_count");
    addExtern<DAS_BIND_FUN(B::scenario_events_count)>(module, lib, "scenario_events_count", read,
      "B::scenario_events_count");
    addExtern<DAS_BIND_FUN(B::process_scenario_events)>(module, lib, "process_scenario_events",
      SideEffects::modifyExternal, "B::process_scenario_events");
    addExtern<DAS_BIND_FUN(B::frame_ms)>(module, lib, "frame_ms", read, "B::frame_ms");
    addExtern<DAS_BIND_FUN(B::phase_ms)>(module, lib, "frame_phase_ms", read, "B::phase_ms")->args({"phase"});
}

#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/construction/build_planner.h"
#include "building/monuments.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_festival.h"
#include "city/city_health.h"
#include "city/city_houses.h"
#include "city/city_kingdome_relations.h"
#include "city/city_local_cults.h"
#include "city/city_mission.h"
#include "city/city_religion.h"
#include "city/ratings.h"
#include "das/das_types.h"
#include "scenario/scenario.h"
#include "window/window_warnings.h"

#include <algorithm>
#include <string>
#include <type_traits>

using kingdom_gift = city_kingdome_t::gift_t;

MAKE_TYPE_FACTORY(Kingdom, city_kingdome_t);
MAKE_TYPE_FACTORY(KingdomGift, kingdom_gift);
MAKE_TYPE_FACTORY(Festival, city_festival_t);
MAKE_TYPE_FACTORY(Religion, city_gods_t);
MAKE_TYPE_FACTORY(CityMission, city_mission_t);
MAKE_TYPE_FACTORY(BuildPlanner, build_planner);

namespace {

    template <auto Field>
    struct das_state_field;

    template <typename S, typename V, V S::* Field>
    struct das_state_field<Field> {
        using value_t = std::conditional_t<std::is_same_v<V, bool>, bool, int32_t>;

        static value_t get(const S& state) { return (value_t)(state.*Field); }
        static void set(S& state, value_t value) { state.*Field = (V)value; }

        static void bind(das::Module& module, das::ModuleLibrary& lib, const std::string& name) {
            using namespace das;
            addExtern<DAS_BIND_FUN(get)>(module, lib, (".`" + name).c_str(), SideEffects::none, name.c_str())
              ->args({"state"});
            addExtern<DAS_BIND_FUN(set)>(module, lib, (".`" + name + "`clone").c_str(), SideEffects::modifyArgument,
              name.c_str())
              ->args({"state", "value"});
        }
    };

    struct das_government_bindings {
        static city_kingdome_t& kingdom() { return city_kingdome(); }
        static city_festival_t& festival() { return city_festival(); }
        static city_gods_t& religion() { return city_gods(); }
        static city_mission_t& mission() { return city_mission(); }
        static build_planner& planner() { return city_planner(); }

        static kingdom_gift& gift(city_kingdome_t& kingdom, int32_t size) {
            return kingdom.gifts[std::clamp<int32_t>(size, 0, (int32_t)kingdom.gifts.size() - 1)];
        }

        static void change_rating(city_kingdome_t& kingdom, int32_t delta) { kingdom.change(delta); }
        static void reduce_prosperity_after_bailout() { city_ratings().reduce_prosperity_after_bailout(); }

        static void plan_cult_festival(int32_t theme, int32_t cult) {
            city_local_cults().planned_theme = (uint8_t)theme;
            city_local_cults().planned_cult = (uint8_t)cult;
        }
        static int32_t planned_cult() { return city_local_cults().planned_cult; }
        static int32_t planned_cult_theme() { return city_local_cults().planned_theme; }
        static bool festival_square_built() {
            return city_buildings().at(city_building_get_festival_square_position())->is_valid();
        }
        static void god_festival_held(int32_t god) { city_gods().gods[god].months_since_festival = 0; }
        static void god_may_bless_again(int32_t god) { city_gods().gods[god].blessing_done = 0; }
        static void houses_change_happiness(int32_t amount) { city_houses().change_happiness(amount); }
        static void houses_limit_happiness(int32_t highest) { city_houses().set_max_happiness(highest); }
        static void change_city_health(int32_t amount) { city_health().change(amount); }

        static int32_t monument_goal(int32_t slot) {
            const auto& monuments = scenario().monuments;
            return slot == 0 ? monuments.first : slot == 1 ? monuments.second : slot == 2 ? monuments.third : 0;
        }
        static bool monument_carried_over(const building& b) {
            const building_monument* monument = const_cast<building&>(b).dcast_monument();
            return monument && monument->is_preexisting();
        }

        static void add_warning(const char* text) { warning_manager().show_once_in_interval(text ? text : ""); }

        static int32_t& planner_end_x(build_planner& planner) { return *planner.end.private_access(_X); }
    };

} // namespace

namespace das {

    struct KingdomAnnotation : ManagedStructureAnnotation<city_kingdome_t, false, false> {
        KingdomAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Kingdom", ml) {
            addField<DAS_BIND_MANAGED_FIELD(personal_savings)>("personal_savings", "personal_savings");
            addField<DAS_BIND_MANAGED_FIELD(donate_amount)>("donate_amount", "donate_amount");
            addField<DAS_BIND_MANAGED_FIELD(months_since_gift)>("months_since_gift", "months_since_gift");
            addField<DAS_BIND_MANAGED_FIELD(gift_overdose_penalty)>("gift_overdose_penalty", "gift_overdose_penalty");
            addField<DAS_BIND_MANAGED_FIELD(chosen_gift)>("chosen_gift", "chosen_gift");
            addField<DAS_BIND_MANAGED_FIELD(months_in_debt)>("months_in_debt", "months_in_debt");
        }
    };

    struct KingdomGiftAnnotation : ManagedStructureAnnotation<kingdom_gift, false, false> {
        KingdomGiftAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("KingdomGift", ml) {
            addField<DAS_BIND_MANAGED_FIELD(item)>("item", "item");
            addField<DAS_BIND_MANAGED_FIELD(cost)>("cost", "cost");
        }
    };

    struct FestivalAnnotation : ManagedStructureAnnotation<city_festival_t, false, false> {
        FestivalAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Festival", ml) {}
    };

    struct ReligionAnnotation : ManagedStructureAnnotation<city_gods_t, false, false> {
        ReligionAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Religion", ml) {}
    };

    struct CityMissionAnnotation : ManagedStructureAnnotation<city_mission_t, false, false> {
        CityMissionAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("CityMission", ml) {
            addField<DAS_BIND_MANAGED_FIELD(fired_message_shown)>("fired_message_shown", "fired_message_shown");
            addField<DAS_BIND_MANAGED_FIELD(victory_message_shown)>("victory_message_shown", "victory_message_shown");
        }
    };

    struct BuildPlannerAnnotation : ManagedStructureAnnotation<build_planner, false, false> {
        BuildPlannerAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("BuildPlanner", ml) {
            addField<DAS_BIND_MANAGED_FIELD(build_type)>("build_type", "build_type");
            addField<DAS_BIND_MANAGED_FIELD(in_progress)>("in_progress", "in_progress");
            addField<DAS_BIND_MANAGED_FIELD(draw_as_constructing)>("draw_as_constructing", "draw_as_constructing");
            addField<DAS_BIND_MANAGED_FIELD(absolute_orientation)>("absolute_orientation", "absolute_orientation");
            addField<DAS_BIND_MANAGED_FIELD(building_variant)>("building_variant", "building_variant");
            addField<DAS_BIND_MANAGED_FIELD(start)>("start", "start");
            addField<DAS_BIND_MANAGED_FIELD(end)>("end", "end");
            addField<DAS_BIND_MANAGED_FIELD(total_cost)>("total_cost", "total_cost");
            addField<DAS_BIND_MANAGED_FIELD(global_rotation)>("global_rotation", "global_rotation");
            addField<DAS_BIND_MANAGED_FIELD(relative_orientation)>("relative_orientation", "relative_orientation");
            addField<DAS_BIND_MANAGED_FIELD(road_orientation)>("road_orientation", "road_orientation");
        }
    };

    template <typename FuncT, FuncT fn>
    static void add_government_state(Module& module, ModuleLibrary& lib, const char* name) {
        addExtern<FuncT, fn, SimNode_ExtFuncCallRef>(module, lib, name, SideEffects::accessExternal, name);
    }

} // namespace das

#define DAS_STATE_FIELD(type, field) das_state_field<&type::field>::bind(module, lib, #field)

void das_bind_government(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_government_bindings;
    const auto read = SideEffects::accessExternal;
    const auto action = SideEffects::modifyExternal;

    module.addAnnotation(new KingdomGiftAnnotation(lib));
    module.addAnnotation(new KingdomAnnotation(lib));
    module.addAnnotation(new FestivalAnnotation(lib));
    module.addAnnotation(new ReligionAnnotation(lib));
    module.addAnnotation(new CityMissionAnnotation(lib));
    module.addAnnotation(new BuildPlannerAnnotation(lib));

    add_government_state<DAS_BIND_FUN(B::kingdom)>(module, lib, "kingdom");
    DAS_STATE_FIELD(city_kingdome_t, rating);
    DAS_STATE_FIELD(city_kingdome_t, rating_last_year);
    DAS_STATE_FIELD(city_kingdome_t, player_rank);
    DAS_STATE_FIELD(city_kingdome_t, kingdom_change);
    DAS_STATE_FIELD(city_kingdome_t, kingdom_salary_penalty);
    DAS_STATE_FIELD(city_kingdome_t, kingdom_milestone_penalty);
    DAS_STATE_FIELD(city_kingdome_t, kingdom_ignored_request_penalty);
    DAS_STATE_FIELD(city_kingdome_t, years_in_debt);
    DAS_STATE_FIELD(city_kingdome_t, bailout_taken);
    DAS_STATE_FIELD(city_kingdome_t, bailout_refused_message_shown);
    DAS_STATE_FIELD(city_kingdome_t, salary_rank);
    DAS_STATE_FIELD(city_kingdome_t, salary_amount);
    addExtern<DAS_BIND_FUN(B::gift), SimNode_ExtFuncCallRef>(module, lib, "gift", SideEffects::modifyArgument,
      "B::gift")
      ->args({"kingdom", "size"});
    addExtern<DAS_BIND_FUN(B::change_rating)>(module, lib, "change_rating", SideEffects::modifyArgument,
      "B::change_rating")
      ->args({"kingdom", "delta"});
    addExtern<DAS_BIND_FUN(B::reduce_prosperity_after_bailout)>(module, lib, "reduce_prosperity_after_bailout", action,
      "B::reduce_prosperity_after_bailout");

    add_government_state<DAS_BIND_FUN(B::festival)>(module, lib, "festival");
    DAS_STATE_FIELD(city_festival_t, planned_god);
    DAS_STATE_FIELD(city_festival_t, planned_size);
    DAS_STATE_FIELD(city_festival_t, months_till_next);
    DAS_STATE_FIELD(city_festival_t, chosen_god);
    DAS_STATE_FIELD(city_festival_t, chosen_size);
    DAS_STATE_FIELD(city_festival_t, months_since_festival);
    DAS_STATE_FIELD(city_festival_t, first_festival_effect_months);
    DAS_STATE_FIELD(city_festival_t, second_festival_effect_months);
    addExtern<DAS_BIND_FUN(B::plan_cult_festival)>(module, lib, "plan_cult_festival", action, "B::plan_cult_festival")
      ->args({"theme", "cult"});
    addExtern<DAS_BIND_FUN(B::planned_cult)>(module, lib, "planned_cult", read, "B::planned_cult");
    addExtern<DAS_BIND_FUN(B::planned_cult_theme)>(module, lib, "planned_cult_theme", read, "B::planned_cult_theme");
    addExtern<DAS_BIND_FUN(B::festival_square_built)>(module, lib, "festival_square_built", read,
      "B::festival_square_built");
    addExtern<DAS_BIND_FUN(B::god_festival_held)>(module, lib, "god_festival_held", action, "B::god_festival_held")
      ->args({"god"});
    addExtern<DAS_BIND_FUN(B::god_may_bless_again)>(module, lib, "god_may_bless_again", action,
      "B::god_may_bless_again")
      ->args({"god"});
    addExtern<DAS_BIND_FUN(B::houses_change_happiness)>(module, lib, "houses_change_happiness", action,
      "B::houses_change_happiness")
      ->args({"amount"});
    addExtern<DAS_BIND_FUN(B::houses_limit_happiness)>(module, lib, "houses_limit_happiness", action,
      "B::houses_limit_happiness")
      ->args({"highest"});
    addExtern<DAS_BIND_FUN(B::change_city_health)>(module, lib, "change_city_health", action, "B::change_city_health")
      ->args({"amount"});

    add_government_state<DAS_BIND_FUN(B::religion)>(module, lib, "religion");
    DAS_STATE_FIELD(city_gods_t, bast_curse_active);
    DAS_STATE_FIELD(city_gods_t, ra_150_export_profits_months_left);
    DAS_STATE_FIELD(city_gods_t, ra_harshly_reduced_trading_months_left);
    DAS_STATE_FIELD(city_gods_t, ra_no_traders_months_left);
    DAS_STATE_FIELD(city_gods_t, ra_slightly_reduced_trading_months_left);
    DAS_STATE_FIELD(city_gods_t, ra_slightly_increased_trading_months_left);
    DAS_STATE_FIELD(city_gods_t, seth_crush_enemy_troops);
    DAS_STATE_FIELD(city_gods_t, seth_protect_player_troops_months);
    DAS_STATE_FIELD(city_gods_t, osiris_double_farm_yield_days);
    DAS_STATE_FIELD(city_gods_t, osiris_double_farm_yield_used);
    DAS_STATE_FIELD(city_gods_t, osiris_flood_will_destroy_active);

    add_government_state<DAS_BIND_FUN(B::mission)>(module, lib, "city_mission");
    addExtern<DAS_BIND_FUN(B::monument_goal)>(module, lib, "monument_goal", read, "B::monument_goal")->args({"slot"});
    addExtern<DAS_BIND_FUN(B::monument_carried_over)>(module, lib, "monument_carried_over", read,
      "B::monument_carried_over")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::add_warning)>(module, lib, "add_warning", action, "B::add_warning")->args({"text"});

    add_government_state<DAS_BIND_FUN(B::planner)>(module, lib, "city_planner");
    addExtern<DAS_BIND_FUN(B::planner_end_x), SimNode_ExtFuncCallRef>(module, lib, ".`end_x",
      SideEffects::modifyArgument, "B::planner_end_x")
      ->args({"planner"});
}

#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "city/city.h"
#include "city/city_kingdome_relations.h"
#include "core/vfs/vfs.h"
#include "das/das_types.h"
#include "das/das_windows.h"
#include "game/mission.h"
#include "game/mission_card.h"
#include "graphics/elements/ui.h"
#include "io/gamestate/boilerplate.h"
#include "js/js_register.h"
#include "scenario/event_reasons.h"
#include "scenario/mission_script.h"
#include "scenario/scenario.h"
#include "scenario/scenario_event_manager.h"
#include "window/victory_video.h"

#include <vector>

MAKE_TYPE_FACTORY(Mission, scenario_data_t);
MAKE_TYPE_FACTORY(Window, ui::widget);
MAKE_TYPE_FACTORY(MissionCard, mission_card_t);
MAKE_TYPE_FACTORY(MissionBranch, mission_branch_t);
DAS_BASE_BIND_ENUM_FACTORY(e_campaign, "Campaign")
DAS_BASE_BIND_ENUM_CAST(e_campaign, "Campaign")
DAS_BASE_BIND_ENUM_FACTORY(e_event_type, "EventType")
DAS_BASE_BIND_ENUM_CAST(e_event_type, "EventType")
DAS_BASE_BIND_ENUM_FACTORY(e_event_subtype, "EventSubtype")
DAS_BASE_BIND_ENUM_CAST(e_event_subtype, "EventSubtype")
DAS_BASE_BIND_ENUM_FACTORY(e_event_invader, "EventInvader")
DAS_BASE_BIND_ENUM_CAST(e_event_invader, "EventInvader")
DAS_BASE_BIND_ENUM_FACTORY(e_event_action, "EventAction")
DAS_BASE_BIND_ENUM_CAST(e_event_action, "EventAction")
DAS_BASE_BIND_ENUM_FACTORY(e_phrase_message, "PhraseMessage")
DAS_BASE_BIND_ENUM_CAST(e_phrase_message, "PhraseMessage")

using win_criteria_set = scenario_data_t::win_criterias_t;

MAKE_TYPE_FACTORY(WinGoal, win_criteria_t);
MAKE_TYPE_FACTORY(WinYears, scenario_win_criteria_time_t);
MAKE_TYPE_FACTORY(WinCriteria, win_criteria_set);

namespace {

    struct das_mission_bindings {
        static const mission_card_t& card(int32_t id) { return mission_cards().get(id); }
        static bool exists(int32_t id) { return mission_script_t::exists(id); }
        static const mission_branch_t& branch(const mission_card_t& card, int32_t index) {
            static const mission_branch_t none;
            return index >= 0 && index < (int32_t)card.choice.size() ? card.choice[index] : none;
        }
        static int32_t branches(const mission_card_t& card) { return (int32_t)card.choice.size(); }

        static char* copy(const xstring& text, das::Context* ctx, das::LineInfoArg* at) {
            return text.empty() ? nullptr : ctx->allocateString(text.c_str(), (uint32_t)strlen(text.c_str()), at);
        }
        template <xstring mission_card_t::* Field>
        static char* card_text(const mission_card_t& card, das::Context* ctx, das::LineInfoArg* at) {
            return copy(card.*Field, ctx, at);
        }
        template <xstring scenario_data_t::* Field>
        static char* mission_text(const scenario_data_t& mission, das::Context* ctx, das::LineInfoArg* at) {
            return copy(mission.*Field, ctx, at);
        }
        static char* goal_hint(int32_t id, das::Context* ctx, das::LineInfoArg* at) {
            return copy(das_vm().has_mission(id) ? das_vm().mission_goal_tooltip(id)
                                                 : js_call_global_text("mission_goal_tooltip", id),
              ctx, at);
        }

        static das::int2 point(vec2i p) { return {p.x, p.y}; }
        static das::int2 choice_title(const mission_card_t& card) { return point(card.choice_title); }
        static das::int2 choice_image_pos(const mission_card_t& card) { return point(card.choice_image_pos); }
        static das::int2 branch_tooltip(const mission_branch_t& branch) { return point(branch.tooltip); }
        static das::int2 branch_pos(const mission_branch_t& branch) { return point(branch.pos); }
        static int32_t choice_background(const mission_card_t& card) { return card.choice_background.tid(); }
        static int32_t choice_image(const mission_card_t& card) { return card.choice_image.tid(); }
        static int32_t branch_image(const mission_branch_t& branch) { return branch.image.tid(); }

        static int32_t fork_host() { return mission_cards().fork_host; }
        static void set_fork_host(int32_t id) { mission_cards().fork_host = id; }

        static int32_t& starting_kingdom(scenario_data_t& mission) { return mission.settings.starting_kingdom; }

        static int32_t mission_goal(const char* name) {
            const auto& criteria = scenario().win_criteria;
            const xstring goal(name ? name : "");
            return goal == "culture"         ? criteria.culture.target()
                   : goal == "prosperity"    ? criteria.prosperity.target()
                   : goal == "monuments"     ? criteria.monuments.target()
                   : goal == "kingdom"       ? criteria.kingdom.target()
                   : goal == "population"    ? criteria.population.target()
                   : goal == "housing_count" ? criteria.housing_count.target()
                   : goal == "housing_level" ? criteria.housing_level.target()
                                             : 0;
        }
        static const win_criteria_set& win_criteria() { return scenario().win_criteria; }
        static bool goal_enabled(const win_criteria_t& goal) { return goal.enabled; }
        static bool years_enabled(const scenario_win_criteria_time_t& limit) { return limit.enabled; }
        static bool map_file_exists(const char* name) { return name && *name && vfs::file_exists(fullpath_maps(name)); }
        static int32_t map_width() { return scenario().map.width; }

        static std::vector<int> numbers(const das::TArray<int32_t>& list) {
            const auto* first = (const int32_t*)list.data;
            return {first, first + list.size};
        }
        static void add_campaign(e_campaign id, const das::TArray<int32_t>& scenarios, const char* hint) {
            missions().add_campaign(id, numbers(scenarios), hint ? hint : "");
        }
        static void add_custom_map(int32_t scenario_id, const char* filename) {
            missions().add_custom_map(scenario_id, filename ? filename : "");
        }
        template <typename Variant>
        static void add_event_follow_up(int32_t id, const char* hint, e_event_type type, Variant variant,
          e_phrase_message text) {
            event_reasons().add_follow_up(id, hint ? hint : "", {type, (int)variant}, text);
        }
        static void add_plain_follow_up(int32_t id, const char* hint, e_event_type type, e_phrase_message text) {
            add_event_follow_up(id, hint, type, 0, text);
        }
        template <typename Variant>
        static void add_event_reasons(const char* hint, e_event_type type, Variant variant, e_event_action action,
          e_phrase_message text, const das::TArray<int32_t>& choices) {
            event_reasons().add_outcome(hint ? hint : "", {type, (int)variant}, action, text, numbers(choices));
        }
        static void add_plain_reasons(const char* hint, e_event_type type, e_event_action action, e_phrase_message text,
          const das::TArray<int32_t>& choices) {
            add_event_reasons(hint, type, 0, action, text, choices);
        }

        static void keep_savings(int32_t amount) { city_kingdome().campaign_carry_personal_savings = amount; }

        static void play_victory_video(ui::widget& w, const char* path, const char* done) {
            const xstring on_done(done ? done : "");
            window_victory_video_show(path ? path : "", 400, 292, [&w, on_done] {
                if (w.script) {
                    das_windows().event(*w.script, w, on_done, {});
                }
            });
        }
    };

} // namespace

namespace das {

    struct MissionCardAnnotation : ManagedStructureAnnotation<mission_card_t, false, false> {
        MissionCardAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("MissionCard", ml) {
            addField<DAS_BIND_MANAGED_FIELD(found)>("found", "found");
            addField<DAS_BIND_MANAGED_FIELD(next_mission)>("next_mission", "next_mission");
        }
    };

    struct MissionBranchAnnotation : ManagedStructureAnnotation<mission_branch_t, false, false> {
        MissionBranchAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("MissionBranch", ml) {
            addField<DAS_BIND_MANAGED_FIELD(id)>("id", "id");
        }
    };

    struct WinGoalAnnotation : ManagedStructureAnnotation<win_criteria_t, false, false> {
        WinGoalAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("WinGoal", ml) {
            addField<DAS_BIND_MANAGED_FIELD(goal)>("goal", "goal");
            addProperty<DAS_BIND_MANAGED_PROP(target)>("target", "target");
        }
    };

    struct WinYearsAnnotation : ManagedStructureAnnotation<scenario_win_criteria_time_t, false, false> {
        WinYearsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("WinYears", ml) {
            addField<DAS_BIND_MANAGED_FIELD(years)>("years", "years");
        }
    };

    struct WinCriteriaAnnotation : ManagedStructureAnnotation<win_criteria_set, false, false> {
        WinCriteriaAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("WinCriteria", ml) {
            addField<DAS_BIND_MANAGED_FIELD(population)>("population", "population");
            addField<DAS_BIND_MANAGED_FIELD(culture)>("culture", "culture");
            addField<DAS_BIND_MANAGED_FIELD(prosperity)>("prosperity", "prosperity");
            addField<DAS_BIND_MANAGED_FIELD(monuments)>("monuments", "monuments");
            addField<DAS_BIND_MANAGED_FIELD(kingdom)>("kingdom", "kingdom");
            addField<DAS_BIND_MANAGED_FIELD(housing_count)>("housing_count", "housing_count");
            addField<DAS_BIND_MANAGED_FIELD(housing_level)>("housing_level", "housing_level");
            addField<DAS_BIND_MANAGED_FIELD(time_limit)>("time_limit", "time_limit");
            addField<DAS_BIND_MANAGED_FIELD(survival_time)>("survival_time", "survival_time");
            addField<DAS_BIND_MANAGED_FIELD(milestone25_year)>("milestone25_year", "milestone25_year");
            addField<DAS_BIND_MANAGED_FIELD(milestone50_year)>("milestone50_year", "milestone50_year");
            addField<DAS_BIND_MANAGED_FIELD(milestone75_year)>("milestone75_year", "milestone75_year");
        }
    };

    template <typename FuncT, FuncT fn>
    static void add_mission_call(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args, SideEffects effects = SideEffects::accessExternal) {
        addExtern<FuncT, fn>(module, lib, name, effects, name)->args(args);
    }

} // namespace das

void das_bind_missions(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_mission_bindings;
    const auto read = SideEffects::accessExternal;
    const auto action = SideEffects::worstDefault;

    module.addAnnotation(new MissionBranchAnnotation(lib));
    module.addAnnotation(new MissionCardAnnotation(lib));
    addExtern<DAS_BIND_FUN(B::exists)>(module, lib, "mission_exists", read, "B::exists")->args({"id"});
    addExtern<DAS_BIND_FUN(B::card), SimNode_ExtFuncCallRef>(module, lib, "mission_card", read, "B::card")
      ->args({"id"});
    addExtern<DAS_BIND_FUN(B::branch), SimNode_ExtFuncCallRef>(module, lib, "branch", read, "B::branch")
      ->args({"card", "index"});
    add_mission_call<DAS_BIND_FUN(B::branches)>(module, lib, ".`branches", {"card"});
    add_mission_call<DAS_BIND_FUN(B::card_text<&mission_card_t::briefing_speech>)>(module, lib, ".`briefing_speech",
      {"card", "context", "at"});
    add_mission_call<DAS_BIND_FUN(B::card_text<&mission_card_t::victory_speech>)>(module, lib, ".`victory_speech",
      {"card", "context", "at"});
    add_mission_call<DAS_BIND_FUN(B::card_text<&mission_card_t::selection_title>)>(module, lib, ".`selection_title",
      {"card", "context", "at"});
    add_mission_call<DAS_BIND_FUN(B::choice_title)>(module, lib, ".`choice_title", {"card"});
    add_mission_call<DAS_BIND_FUN(B::choice_background)>(module, lib, ".`choice_background", {"card"});
    add_mission_call<DAS_BIND_FUN(B::choice_image)>(module, lib, ".`choice_image", {"card"});
    add_mission_call<DAS_BIND_FUN(B::choice_image_pos)>(module, lib, ".`choice_image_pos", {"card"});
    add_mission_call<DAS_BIND_FUN(B::branch_tooltip)>(module, lib, ".`tooltip", {"branch"});
    add_mission_call<DAS_BIND_FUN(B::branch_pos)>(module, lib, ".`pos", {"branch"});
    add_mission_call<DAS_BIND_FUN(B::branch_image)>(module, lib, ".`image", {"branch"});
    add_mission_call<DAS_BIND_FUN(B::fork_host)>(module, lib, "mission_fork_host", {});
    add_mission_call<DAS_BIND_FUN(B::set_fork_host)>(module, lib, "set_mission_fork_host", {"id"}, action);

    add_mission_call<DAS_BIND_FUN(B::mission_text<&scenario_data_t::subtitle>)>(module, lib, ".`subtitle",
      {"mission", "context", "at"});
    add_mission_call<DAS_BIND_FUN(B::mission_text<&scenario_data_t::scenario_name>)>(module, lib, ".`map_file",
      {"mission", "context", "at"});
    addExtern<DAS_BIND_FUN(B::starting_kingdom), SimNode_ExtFuncCallRef>(module, lib, ".`starting_kingdom",
      SideEffects::modifyArgument, "B::starting_kingdom")
      ->args({"mission"});
    add_mission_call<DAS_BIND_FUN(B::goal_hint)>(module, lib, "mission_goal_hint", {"id", "context", "at"}, action);
    add_mission_call<DAS_BIND_FUN(B::mission_goal)>(module, lib, "mission_goal", {"name"});
    module.addAnnotation(new WinGoalAnnotation(lib));
    module.addAnnotation(new WinYearsAnnotation(lib));
    module.addAnnotation(new WinCriteriaAnnotation(lib));
    addExtern<DAS_BIND_FUN(B::win_criteria), SimNode_ExtFuncCallRef>(module, lib, "win_criteria", read,
      "B::win_criteria");
    add_mission_call<DAS_BIND_FUN(B::goal_enabled)>(module, lib, ".`enabled", {"goal"});
    add_mission_call<DAS_BIND_FUN(B::years_enabled)>(module, lib, ".`enabled", {"limit"});
    add_mission_call<DAS_BIND_FUN(B::map_file_exists)>(module, lib, "map_file_exists", {"name"});
    add_mission_call<DAS_BIND_FUN(B::map_width)>(module, lib, "mission_map_width", {});

    add_mission_call<DAS_BIND_FUN(B::add_campaign)>(module, lib, "add_campaign", {"id", "scenarios", "hint"}, action);
    add_mission_call<DAS_BIND_FUN(B::add_custom_map)>(module, lib, "add_custom_map", {"scenario_id", "filename"},
      action);
    add_mission_call<DAS_BIND_FUN(B::add_plain_follow_up)>(module, lib, "add_event_follow_up",
      {"id", "hint", "event", "text"}, action);
    add_mission_call<DAS_BIND_FUN(B::add_event_follow_up<e_event_subtype>)>(module, lib, "add_event_follow_up",
      {"id", "hint", "event", "subtype", "text"}, action);
    add_mission_call<DAS_BIND_FUN(B::add_event_follow_up<e_event_invader>)>(module, lib, "add_event_follow_up",
      {"id", "hint", "event", "invader", "text"}, action);
    add_mission_call<DAS_BIND_FUN(B::add_plain_reasons)>(module, lib, "add_event_reasons",
      {"hint", "event", "outcome", "text", "choices"}, action);
    add_mission_call<DAS_BIND_FUN(B::add_event_reasons<e_event_subtype>)>(module, lib, "add_event_reasons",
      {"hint", "event", "subtype", "outcome", "text", "choices"}, action);
    add_mission_call<DAS_BIND_FUN(B::add_event_reasons<e_event_invader>)>(module, lib, "add_event_reasons",
      {"hint", "event", "invader", "outcome", "text", "choices"}, action);
    add_mission_call<DAS_BIND_FUN(B::keep_savings)>(module, lib, "keep_savings_for_campaign", {"amount"}, action);
    add_mission_call<DAS_BIND_FUN(city_restore_campaign_player_name)>(module, lib, "restore_campaign_player_name", {},
      action);
    add_mission_call<DAS_BIND_FUN(B::play_victory_video)>(module, lib, "play_victory_video", {"w", "path", "done"},
      action);
}

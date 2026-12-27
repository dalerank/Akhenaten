#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "city/campaign_carry.h"
#include "city/city_kingdome_relations.h"
#include "city/city_message.h"
#include "das/das_types.h"
#include "das/das_vm.h"
#include "game/game_config.h"
#include "game/session.h"
#include "graphics/elements/ui.h"
#include "input/hotkey_bindings.h"
#include "input/input.h"
#include "input/keys.h"
#include "io/file_types.h"
#include "scenario/scenario.h"
#include "window/popup_dialog.h"

DAS_BASE_BIND_ENUM_FACTORY(e_hotkey_action, "HotkeyAction")
DAS_BASE_BIND_ENUM_CAST(e_hotkey_action, "HotkeyAction")
DAS_BASE_BIND_ENUM_FACTORY(e_scenario_mode, "ScenarioMode")
DAS_BASE_BIND_ENUM_CAST(e_scenario_mode, "ScenarioMode")

MAKE_TYPE_FACTORY(Mission, scenario_data_t);
MAKE_TYPE_FACTORY(UiElement, ui::element);

namespace {

    struct das_menu_bindings {
        static scenario_data_t& mission() { return scenario(); }
        static e_scenario_mode mission_mode(const scenario_data_t& m) { return m.scmode; }
        static void set_mission_mode(scenario_data_t& m, e_scenario_mode mode) { m.scmode = mode; }

        static void clear_campaign_carry() {
            city_kingdome().campaign_carry_personal_savings = 0;
            city_kingdome().personal_savings = 0;
            campaign_carry().clear();
        }

        static const char* option_text(const char* name, das::Context* context, das::LineInfoArg* at) {
            const game_features::game_feature* option = game_features::find(xstring(name ? name : ""));
            const xstring text = option ? option->to_string() : xstring();
            return text.empty() ? nullptr : context->allocateString(text.c_str(), (uint32_t)strlen(text.c_str()), at);
        }
        static void set_option_text(const char* name, const char* text) {
            if (game_features::game_feature* option = game_features::find(xstring(name ? name : ""))) {
                option->set(xstring(text ? text : ""));
            }
        }

        static das::int2 option_size(const char* name) {
            const game_features::game_feature* option = game_features::find(xstring(name ? name : ""));
            const vec2i size = option ? option->to_vec2i() : vec2i{0, 0};
            return {size.x, size.y};
        }

        static void select_city_message(int32_t index) { message_manager().current_message_id = (uint16_t)index; }

        static das::int4 hotkey_keys(e_hotkey_action action, bool defaults) {
            const hotkey_mapping* mapping
              = defaults ? hotkey_bindings().hotkey_default(action) : hotkey_bindings().hotkey_for_action(action);
            if (!mapping) {
                return {KEY_NONE, KEY_MOD_NONE, KEY_NONE, KEY_MOD_NONE};
            }
            return {(int)mapping->state.key, (int)mapping->state.modifiers, (int)mapping->alt.key,
              (int)mapping->alt.modifiers};
        }

        static int32_t scroll(const ui::element& e) { return e.value(); }
        static void set_max_scroll(ui::element& e, int32_t value) { e.max_value(value); }

        static bool released(input::mouse_button button) {
            return input::released(button) && !input::taken_by_ui(button);
        }
        static bool mouse_released() {
            return released(input::mouse_button::left) || released(input::mouse_button::right);
        }
        static void ask_yesno(const char* text, const char* answer) {
            popup_dialog::show_yesno(text, [on_yes = xstring(answer)](bool accepted) {
                if (accepted) {
                    das_vm().script_call(on_yes.c_str(), {});
                }
            });
        }
    };

} // namespace

namespace das {

    struct MissionAnnotation : ManagedStructureAnnotation<scenario_data_t, false, false> {
        static TypeDeclPtr type_bool(ModuleLibrary& ml) { return makeType<bool>(ml); }
        void add_env(const char* name, size_t offset, TypeDeclPtr type) {
            addFieldEx(name, std::string("env.") + name, offsetof(scenario_data_t, env) + offset, type);
        }

        MissionAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Mission", ml) {
            addField<DAS_BIND_MANAGED_FIELD(campaign_scenario_id)>("id", "campaign_scenario_id");
            addField<DAS_BIND_MANAGED_FIELD(campaign_mission_rank)>("rank", "campaign_mission_rank");
            addField<DAS_BIND_MANAGED_FIELD(player_rank)>("player_rank", "player_rank");
            addField<DAS_BIND_MANAGED_FIELD(has_won)>("has_won", "has_won");
            addField<DAS_BIND_MANAGED_FIELD(continue_months_left)>("continue_months_left", "continue_months_left");
            addField<DAS_BIND_MANAGED_FIELD(continue_months_chosen)>("continue_months_chosen",
              "continue_months_chosen");
            addProperty<DAS_BIND_MANAGED_PROP(rescue_loan)>("rescue_loan", "rescue_loan");
            add_env("has_animals", offsetof(scenario_data_t::env_t, has_animals), type_bool(ml));
            add_env("flotsam_enabled", offsetof(scenario_data_t::env_t, flotsam_enabled), type_bool(ml));
        }
    };

    template <typename FuncT, FuncT fn>
    static void add_menu_call(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args, SideEffects effects) {
        addExtern<FuncT, fn>(module, lib, name, effects, name)->args(args);
    }

} // namespace das

void das_bind_menus(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_menu_bindings;
    const auto read = SideEffects::accessExternal;
    const auto action = SideEffects::worstDefault;

    module.addAnnotation(new MissionAnnotation(lib));
    addExtern<DAS_BIND_FUN(B::mission), SimNode_ExtFuncCallRef>(module, lib, "mission", read, "B::mission");
    add_menu_call<DAS_BIND_FUN(B::mission_mode)>(module, lib, ".`mode", {"m"}, read);
    add_menu_call<DAS_BIND_FUN(B::set_mission_mode)>(module, lib, ".`mode`clone", {"m", "mode"},
      SideEffects::modifyArgument);
    add_menu_call<DAS_BIND_FUN(B::clear_campaign_carry)>(module, lib, "forget_previous_mission", {}, action);
    add_menu_call<DAS_BIND_FUN(B::option_text)>(module, lib, "game_option_text", {"name", "context", "at"}, read);
    add_menu_call<DAS_BIND_FUN(B::set_option_text)>(module, lib, "set_game_option_text", {"name", "text"}, action);
    addConstant(module, "FILE_SAVED_GAME", (int32_t)FILE_TYPE_SAVED_GAME);
    addConstant(module, "FILE_SCENARIO", (int32_t)FILE_TYPE_SCENARIO);
    addConstant(module, "SESSION_MISSION", (int32_t)e_session_mission);
    addConstant(module, "SESSION_SAVE", (int32_t)e_session_save);
    addConstant(module, "SESSION_CUSTOM_MAP", (int32_t)e_session_custom_map);
    addConstant(module, "KEY_ENTER", (int32_t)KEY_ENTER);
    addConstant(module, "KEY_ESCAPE", (int32_t)KEY_ESCAPE);
    add_menu_call<DAS_BIND_FUN(B::hotkey_keys)>(module, lib, "hotkey_keys", {"action", "defaults"}, read);
    add_menu_call<DAS_BIND_FUN(B::scroll)>(module, lib, ".`scroll", {"e"}, read);
    add_menu_call<DAS_BIND_FUN(B::set_max_scroll)>(module, lib, ".`max_scroll`clone", {"e", "value"},
      SideEffects::modifyArgument);
    add_menu_call<DAS_BIND_FUN(B::select_city_message)>(module, lib, "select_city_message", {"index"}, action);
    add_menu_call<DAS_BIND_FUN(B::option_size)>(module, lib, "game_option_size", {"name"}, read);
    add_menu_call<DAS_BIND_FUN(B::mouse_released)>(module, lib, "mouse_released", {}, read);
    add_menu_call<DAS_BIND_FUN(B::ask_yesno)>(module, lib, "ask_yesno", {"text", "answer"}, action);
}

#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/construction/build_planner.h"
#include "building/monuments.h"
#include "city/city_finance.h"
#include "city/city_message.h"
#include "city/city_resource.h"
#include "city/city_victory.h"
#include "city/city_warnings.h"
#include "core/console_io.h"
#include "das/das_types.h"
#include "figuretype/figure_locust.h"
#include "game/game_events.h"
#include "game/localization.h"
#include "scenario/scenario.h"
#include "window/autoconfig_window.h"
#include "window/intro_video.h"
#include "window/message_dialog.h"
#include "window/victory_video.h"

#include <cstring>
#include <iostream>

DAS_BASE_BIND_ENUM_FACTORY(e_victory_state, "VictoryState")
DAS_BASE_BIND_ENUM_CAST(e_victory_state, "VictoryState")

MAKE_TYPE_FACTORY(ConsoleArgs, console_args);
MAKE_TYPE_FACTORY(CityVictory, city_victory_t);

namespace {

    struct das_console_bindings {
        static int32_t args_int(console_args& args, int32_t def) {
            int value = 0;
            return args.next(value) ? value : def;
        }

        static char* args_text(console_args& args, const char* def, das::Context* ctx, das::LineInfoArg* at) {
            bstring256 token;
            if (!args.next(token)) {
                return (char*)def;
            }
            return ctx->allocateString(token.c_str(), strlen(token.c_str()), at);
        }

        static char* args_rest(console_args& args, das::Context* ctx, das::LineInfoArg* at) {
            pcstr rest = args.rest();
            char* result = ctx->allocateString(rest, strlen(rest), at);
            args.skip_rest();
            return result;
        }

        static void cheat_add_resource(e_resource resource, int32_t amount) {
            city_resource().add_items(resource, amount);
            city_resource().was_added_warning(resource);
        }

        static void monuments_clear() { map_monuments_clear(); }
        static void cheat_add_money(int32_t amount) { city_finance().cheat_add_money(amount); }
        static void start_locust_plague() { figure_locust::start_plague(); }
        static void popup_message(const char* id) { messages::popup(xstring(id ? id : ""), 0, 0); }
        static void show_warning(const char* text) { events::emit(event_construction_warning{text ? text : ""}); }
        static void show_window(const char* id) { events::emit(event_show_window{id ? id : ""}); }
        static void building_menu_update(const char* stage) {
            events::emit(event_building_menu_update{stage ? stage : ""});
        }

        static void create_good_request(int32_t tag, e_resource resource, int32_t amount, int32_t months_initial) {
            scenario().events.create_good_request(tag, resource, amount, months_initial);
        }

        static void show_city_message(const char* text_id, int32_t message_id, int32_t year, int32_t month,
          int32_t param1, int32_t param2) {
            const xstring id(text_id ? text_id : "");
            const lang_message& msg = localization().message(id);
            window_message_dialog_show_city_message(id, message_id, year, month, param1, param2, msg.advisor, true);
        }

        static void show_video_window(const char* path, int32_t width, int32_t height) {
            window_victory_video_show(path ? path : "", width, height, nullptr);
        }

        static void show_message_video(const char* path, const char* title) {
            window_message_dialog_show_with_video(path ? path : "", title ? title : "");
        }

        static void intro_video_show() { window_intro_video_show(); }

        static void debug_crash() {
            events::emit(event_city_warning{"Trying to crash the game"});
            const int* p = nullptr;
            std::cout << *p;
        }

        static city_victory_t& victory() { return city_victory(); }
        static e_victory_state victory_state(const city_victory_t& v) { return v.state; }
        static void victory_set_state(city_victory_t& v, e_victory_state value) { v.state = value; }
        static e_victory_state victory_determine_state(city_victory_t& v) { return v.determine_state(); }
    };

} // namespace

namespace das {

    struct ConsoleArgsAnnotation : ManagedStructureAnnotation<console_args, false, false> {
        ConsoleArgsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("ConsoleArgs", ml) {}
    };

    struct CityVictoryAnnotation : ManagedStructureAnnotation<city_victory_t, false, false> {
        CityVictoryAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("CityVictory", ml) {
            addField<DAS_BIND_MANAGED_FIELD(force_win)>("force_win", "force_win");
            addField<DAS_BIND_MANAGED_FIELD(force_lost)>("force_lost", "force_lost");
            addField<DAS_BIND_MANAGED_FIELD(lost_by_population)>("lost_by_population", "lost_by_population");
        }
    };

    struct ConsoleCommands : ModuleGroupUserData {
        ConsoleCommands() : ModuleGroupUserData("akhenaten_console") {}
        das_map<string, string> functions;

        static ConsoleCommands& of(ModuleGroup& group) {
            auto* commands = static_cast<ConsoleCommands*>(group.getUserData("akhenaten_console"));
            if (!commands) {
                commands = new ConsoleCommands();
                group.setUserData(commands);
            }
            return *commands;
        }
    };

    struct ConsoleCommandAnnotation : FunctionAnnotation {
        ConsoleCommandAnnotation() : FunctionAnnotation("console_command") {}

        bool apply(const FunctionPtr& func, ModuleGroup&, AnnotationArgumentList& args, string& err) override {
            if (!args.empty()) {
                err = "console_command takes no arguments, the command is named after the function";
                return false;
            }
            func->exports = true;
            return true;
        }

        bool finalize(const FunctionPtr& func, ModuleGroup& group, AnnotationArgumentList&,
          const AnnotationArgumentList&, string& err) override {
            if (func->isClassMethod || func->classParent || func->lambda || func->generator) {
                err = "console_command: " + func->name + " must be a top-level function";
                return false;
            }
            if (!is_command_signature(*func)) {
                err = "console_command: " + func->name + " must be (var args : ConsoleArgs) : void or () : void";
                return false;
            }
            const string name = (func->module ? func->module->name + "::" : string()) + func->name;
            auto it = ConsoleCommands::of(group).functions.emplace(func->name, name).first;
            if (it->second != name) {
                err = "console_command: " + func->name + " is already defined by " + it->second;
                return false;
            }
            return true;
        }

        bool apply(ExprBlock*, ModuleGroup&, AnnotationArgumentList&, string& err) override {
            err = "console_command is not supported for blocks";
            return false;
        }

        bool finalize(ExprBlock*, ModuleGroup&, AnnotationArgumentList&, const AnnotationArgumentList&,
          string&) override {
            return true;
        }

        static bool is_command_signature(const Function& func) {
            if (func.result && !func.result->isVoid()) {
                return false;
            }
            if (func.arguments.empty()) {
                return true;
            }
            if (func.arguments.size() != 1) {
                return false;
            }
            const TypeDeclPtr& type = func.arguments[0]->type;
            return type && type->baseType == Type::tHandle && !type->constant && type->annotation
                   && type->annotation->name == "ConsoleArgs";
        }
    };

} // namespace das

void das_bind_console(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using C = das_console_bindings;
    module.addAnnotation(new ConsoleArgsAnnotation(lib));
    module.addAnnotation(new CityVictoryAnnotation(lib));
    module.addAnnotation(new ConsoleCommandAnnotation());

    addExtern<DAS_BIND_FUN(C::args_int)>(module, lib, "int", SideEffects::modifyArgument, "C::args_int")
      ->args({"args", "default_value"});
    addExtern<DAS_BIND_FUN(C::args_text)>(module, lib, "text", SideEffects::modifyArgument, "C::args_text")
      ->args({"args", "default_value", "context", "at"});
    addExtern<DAS_BIND_FUN(C::args_rest)>(module, lib, "rest", SideEffects::modifyArgument, "C::args_rest")
      ->args({"args", "context", "at"});

    addExtern<DAS_BIND_FUN(C::cheat_add_resource)>(module, lib, "cheat_add_resource", SideEffects::modifyExternal,
      "C::cheat_add_resource")
      ->args({"resource", "amount"});
    addExtern<DAS_BIND_FUN(C::monuments_clear)>(module, lib, "map_monuments_clear", SideEffects::modifyExternal,
      "C::monuments_clear");
    addExtern<DAS_BIND_FUN(C::cheat_add_money)>(module, lib, "cheat_add_money", SideEffects::modifyExternal,
      "C::cheat_add_money")
      ->args({"amount"});
    addExtern<DAS_BIND_FUN(C::start_locust_plague)>(module, lib, "start_locust_plague", SideEffects::modifyExternal,
      "C::start_locust_plague");
    addExtern<DAS_BIND_FUN(C::popup_message)>(module, lib, "popup_message", SideEffects::modifyExternal,
      "C::popup_message")
      ->args({"id"});
    addExtern<DAS_BIND_FUN(C::show_warning)>(module, lib, "show_warning", SideEffects::modifyExternal,
      "C::show_warning")
      ->args({"text"});
    addExtern<DAS_BIND_FUN(C::show_window)>(module, lib, "show_window", SideEffects::modifyExternal, "C::show_window")
      ->args({"id"});
    addExtern<DAS_BIND_FUN(C::building_menu_update)>(module, lib, "building_menu_update", SideEffects::modifyExternal,
      "C::building_menu_update")
      ->args({"stage"});
    addExtern<DAS_BIND_FUN(C::create_good_request)>(module, lib, "create_good_request", SideEffects::modifyExternal,
      "C::create_good_request")
      ->args({"tag", "resource", "amount", "months_initial"});
    addExtern<DAS_BIND_FUN(C::show_city_message)>(module, lib, "show_city_message", SideEffects::modifyExternal,
      "C::show_city_message")
      ->args({"text_id", "message_id", "year", "month", "param1", "param2"});
    addExtern<DAS_BIND_FUN(C::show_video_window)>(module, lib, "show_video_window", SideEffects::modifyExternal,
      "C::show_video_window")
      ->args({"path", "width", "height"});
    addExtern<DAS_BIND_FUN(C::show_message_video)>(module, lib, "show_message_video", SideEffects::modifyExternal,
      "C::show_message_video")
      ->args({"path", "title"});
    addExtern<DAS_BIND_FUN(C::intro_video_show)>(module, lib, "intro_video_show", SideEffects::modifyExternal,
      "C::intro_video_show");
    addExtern<DAS_BIND_FUN(C::debug_crash)>(module, lib, "debug_crash", SideEffects::modifyExternal, "C::debug_crash");
    addExtern<DAS_BIND_FUN(C::victory), SimNode_ExtFuncCallRef>(module, lib, "city_victory",
      SideEffects::accessExternal, "C::victory");
    addExtern<DAS_BIND_FUN(C::victory_state)>(module, lib, ".`state", SideEffects::accessExternal, "C::victory_state")
      ->args({"v"});
    addExtern<DAS_BIND_FUN(C::victory_determine_state)>(module, lib, "determine_state",
      SideEffects::modifyArgumentAndExternal, "C::victory_determine_state")
      ->args({"v"});
    addExtern<DAS_BIND_FUN(C::victory_set_state)>(module, lib, ".`state`clone", SideEffects::modifyArgument,
      "C::victory_set_state")
      ->args({"v", "value"});
}

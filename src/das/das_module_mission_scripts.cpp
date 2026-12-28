#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/construction/build_planner.h"
#include "city/city_victory.h"
#include "core/log.h"
#include "das/das_types.h"
#include "game/game_events.h"
#include "graphics/imagepak_holder.h"
#include "scenario/event_reasons.h"
#include "scenario/mission_config.h"
#include "scenario/mission_timeline.h"
#include "scenario/scenario.h"

MAKE_TYPE_FACTORY(mission_config_t, mission_config_t);
MAKE_TYPE_FACTORY(mission_goal_t, mission_goal_t);
MAKE_TYPE_FACTORY(mission_event_t, mission_event_t);
MAKE_TYPE_FACTORY(mission_raid_t, mission_raid_t);
MAKE_TYPE_FACTORY(mission_raid_state_t, mission_raid_state_t);
MAKE_TYPE_FACTORY(mission_gate_t, mission_gate_t);
MAKE_TYPE_FACTORY(mission_timeline_t, mission_timeline_t);

DAS_BASE_BIND_ENUM_FACTORY(e_pack, "Pack")
DAS_BASE_BIND_ENUM_CAST(e_pack, "Pack")
DAS_BASE_BIND_ENUM_FACTORY(e_event_action, "EventAction")
DAS_BASE_BIND_ENUM_CAST(e_event_action, "EventAction")

namespace {

    struct das_mission_script_bindings {
        static constexpr pcstr raids_var = "raids";

        static mission_raid_states_t& states() {
            static mission_raid_states_t raids;
            return raids;
        }

        static xstring name_of(const char* name) { return name ? name : ""; }

        static void assign_goal(mission_goal_t& goal, int32_t value) { goal = {true, value}; }

        static mission_label_t* find_label(mission_config_t& config, const char* text) {
            for (mission_label_t& label : config.labels) {
                if (label.text == name_of(text)) {
                    return &label;
                }
            }
            logs::error("[das] the mission has no map label %s", text ? text : "");
            return nullptr;
        }
        static void move_label(mission_config_t& config, const char* text, das::int2 pos) {
            if (mission_label_t* label = find_label(config, text)) {
                label->pos = {pos.x, pos.y};
            }
        }
        static void remove_label(mission_config_t& config, const char* text) {
            if (mission_label_t* label = find_label(config, text)) {
                config.labels.erase(label);
            }
        }

        static bool flag(const char* name) { return scenario().vars.get_bool(name_of(name)); }
        static void set_flag(const char* name, bool value) { scenario().vars.set_bool(name_of(name), value); }
        static int32_t number(const char* name) { return scenario().vars.get_int(name_of(name)); }
        static void set_number(const char* name, int32_t value) { scenario().vars.set_int(name_of(name), value); }

        static void request_image_packs(const mission_timeline_t& timeline) {
            for (const e_pack pack : timeline.image_packs) {
                images().request(pack);
            }
        }
        static void apply_settings(const mission_timeline_t& timeline) { timeline.apply_settings(); }

        static void create_event(const mission_event_t& row, int32_t tag, bool chained) {
            row.create(tag, chained ? row.trigger : EVENT_TRIGGER_ONCE);
        }

        static void load_raids() { states().read(scenario().vars.get_string(raids_var)); }
        static void save_raids() { scenario().vars.set_string(raids_var, states().text()); }
        static bool is_armed(const mission_raid_t& raid) { return states().find(raid.key) != nullptr; }
        static mission_raid_state_t& raid_state(const mission_raid_t& raid) {
            static mission_raid_state_t none;
            mission_raid_state_t* state = states().find(raid.key);
            return state ? *state : none;
        }
        static void arm(const mission_raid_t& raid, int32_t date) { states().arm(raid, date); }
        static int32_t next_index(const mission_timeline_t& t, const mission_raid_t& raid) {
            return t.raid_index(raid.next);
        }
        static bool has_next(const mission_raid_t& raid) { return !raid.next.empty(); }
        static void chained_group(mission_timeline_t& t, const char* done) {
            t.chained_groups.push_back({name_of(done), (int)t.chained.size()});
        }
        static int32_t first_grouped(const mission_timeline_t& t) { return t.first_grouped(); }
        static das::int2 group_rows(const mission_timeline_t& t, int32_t group) {
            return das::int2(t.chained_groups[group].first, t.group_end(group));
        }
        static bool group_done(const mission_timeline_t& t, int32_t group) {
            return scenario().vars.get_bool(t.chained_groups[group].done);
        }
        static void mark_group(const mission_timeline_t& t, int32_t group) {
            scenario().vars.set_bool(t.chained_groups[group].done, true);
        }
        static int32_t raid_index(const mission_timeline_t& t, const char* key) { return t.raid_index(name_of(key)); }
        static int32_t own_index(const mission_timeline_t& t, const mission_raid_t& raid) {
            return t.raid_index(raid.key);
        }
        static bool starts_at(const mission_raid_t& raid, int32_t now) { return raid.starts_at(now); }
        static int32_t warn(const mission_raid_t& raid, const mission_raid_state_t& state, int32_t months_since) {
            return raid.warn(state, months_since);
        }
        static int32_t attack(const mission_timeline_t& t, const mission_raid_t& raid,
          const mission_raid_state_t& state) {
            return t.attack(raid, state);
        }
        static void set_request_cause(int32_t tag, e_event_action outcome) {
            if (const event_ph_t* event = event_manager_t::find_event_by_tag(tag)) {
                event_reasons().set_cause(*event, outcome);
            }
        }
        static void set_raid_cause(const mission_raid_t& raid) {
            event_reasons().set_cause(raid.event(raid_state(raid)), EVENT_ACTION_COMPLETED);
        }
        static void clear_cause() { event_reasons().clear_cause(); }
        static void show_start_message(const mission_timeline_t& timeline) { timeline.show_start_message(); }
        static bool is_due(const mission_event_t& row, int32_t year, int32_t month) { return row.is_due(year, month); }
        static void mark_done(const mission_event_t& row, int32_t year) { row.mark_done(year); }
        static void link(const mission_event_t& row, int32_t tag) { row.link(tag); }
        static void update_gate(const mission_gate_t& gate, int32_t now) { gate.update(now); }
        static void victory_reason(const char* name, bool met) { city_victory().set_script_goal(name_of(name), met); }
        static void use_building(e_building_type type) { events::emit(event_use_building{type, true}); }
    };

} // namespace

namespace das {

    struct MissionFactoryAnnotation : FunctionAnnotation {
        MissionFactoryAnnotation() : FunctionAnnotation("mission_factory") {}

        bool apply(const FunctionPtr& func, ModuleGroup&, AnnotationArgumentList&, string&) override {
            func->exports = true;
            return true;
        }
        bool finalize(const FunctionPtr&, ModuleGroup&, AnnotationArgumentList&, const AnnotationArgumentList&,
          string&) override {
            return true;
        }
        bool apply(ExprBlock*, ModuleGroup&, AnnotationArgumentList&, string& err) override {
            err = "mission_factory is not supported for blocks";
            return false;
        }
        bool finalize(ExprBlock*, ModuleGroup&, AnnotationArgumentList&, const AnnotationArgumentList&,
          string&) override {
            return true;
        }
    };

    struct MissionStructureAnnotation : StructureAnnotation {
        explicit MissionStructureAnnotation(const AnnotationPtr& factory_annotation)
          : StructureAnnotation("mission"), factory(factory_annotation) {}

        bool touch(const StructurePtr& st, ModuleGroup&, AnnotationArgumentList& args, string& err) override {
            const AnnotationArgument* id = args.find("id", Type::tInt);
            if (!id) {
                err = "mission: " + st->name + " needs id = <mission number>";
                return false;
            }
            const Structure::FieldDeclaration* field = st->findField("plan");
            if (!field || field->type->baseType != Type::tPointer) {
                err = "mission: " + st->name + " must derive from MissionBase";
                return false;
            }
            return add_factory(st, id->iValue, err);
        }

        bool look(const StructurePtr&, ModuleGroup&, AnnotationArgumentList&, string&) override { return true; }

    private:
        AnnotationPtr factory;

        bool add_factory(const StructurePtr& st, int id, string& err) const {
            const LineInfo at = st->at;
            FunctionPtr fn = new Function();
            fn->name = st->name + "`mission";
            fn->at = fn->atDecl = at;
            fn->exports = true;
            fn->result = new TypeDecl(Type::tPointer, at);
            fn->result->firstType = new TypeDecl(st, at);

            auto* make = new ExprMakeStruct(at);
            make->makeType = new TypeDecl(st, at);
            make->useInitializer = true;
            make->structs.push_back(new MakeStruct());

            auto* result = new ExprReturn(at, new ExprAscend(at, make));
            result->moveSemantics = true;
            auto* block = new ExprBlock();
            block->at = at;
            block->list.push_back(result);
            fn->body = block;

            auto* bind = new AnnotationDeclaration();
            bind->annotation = factory;
            bind->arguments.push_back(AnnotationArgument("id", id, at));
            bind->at = at;
            fn->annotations.push_back(bind);

            if (!st->module->addFunction(fn, true)) {
                err = "mission: " + fn->name + " is already defined";
                return false;
            }
            return true;
        }
    };

    template <typename FuncT, FuncT fn>
    static void add_mission_script_call(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args) {
        addExtern<FuncT, fn>(module, lib, name, SideEffects::modifyExternal, name)->args(args);
    }

} // namespace das

void das_bind_mission_scripts(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_mission_script_bindings;
    const auto read = SideEffects::accessExternal;
    const auto write = SideEffects::modifyExternal;

    auto* factory = new MissionFactoryAnnotation();
    module.addAnnotation(factory);
    module.addAnnotation(new MissionStructureAnnotation(factory));

    addExtern<DAS_BIND_FUN(B::assign_goal)>(module, lib, "=", SideEffects::modifyArgument, "B::assign_goal")
      ->args({"goal", "value"});
    addExtern<DAS_BIND_FUN(B::move_label)>(module, lib, "move_label", SideEffects::modifyArgument, "B::move_label")
      ->args({"m", "text", "pos"});
    addExtern<DAS_BIND_FUN(B::remove_label)>(module, lib, "remove_label", SideEffects::modifyArgument,
      "B::remove_label")
      ->args({"m", "text"});
    addExtern<DAS_BIND_FUN(B::flag)>(module, lib, "mission_flag", read, "B::flag")->args({"name"});
    addExtern<DAS_BIND_FUN(B::set_flag)>(module, lib, "set_mission_flag", write, "B::set_flag")
      ->args({"name", "value"});
    addExtern<DAS_BIND_FUN(B::number)>(module, lib, "mission_number", read, "B::number")->args({"name"});
    addExtern<DAS_BIND_FUN(B::set_number)>(module, lib, "set_mission_number", write, "B::set_number")
      ->args({"name", "value"});
    add_mission_script_call<DAS_BIND_FUN(B::request_image_packs)>(module, lib, "request_image_packs", {"timeline"});
    addExtern<DAS_BIND_FUN(B::apply_settings)>(module, lib, "apply_settings", write, "B::apply_settings")
      ->args({"timeline"});
    addExtern<DAS_BIND_FUN(B::create_event)>(module, lib, "create", write, "B::create_event")
      ->args({"row", "tag", "chained"});
    addExtern<DAS_BIND_FUN(B::load_raids)>(module, lib, "load_mission_raids", write, "B::load_raids");
    addExtern<DAS_BIND_FUN(B::save_raids)>(module, lib, "save_mission_raids", write, "B::save_raids");
    addExtern<DAS_BIND_FUN(B::raid_state), SimNode_ExtFuncCallRef>(module, lib, "mission_raid_state", write,
      "B::raid_state")
      ->args({"raid"});
    add_mission_script_call<DAS_BIND_FUN(B::is_armed)>(module, lib, "is_armed", {"raid"});
    add_mission_script_call<DAS_BIND_FUN(B::arm)>(module, lib, "arm", {"raid", "date"});
    add_mission_script_call<DAS_BIND_FUN(B::starts_at)>(module, lib, "starts_at", {"raid", "now"});
    add_mission_script_call<DAS_BIND_FUN(B::has_next)>(module, lib, "has_next", {"raid"});
    add_mission_script_call<DAS_BIND_FUN(B::next_index)>(module, lib, "next_index", {"timeline", "raid"});
    add_mission_script_call<DAS_BIND_FUN(B::raid_index)>(module, lib, "raid_index", {"timeline", "key"});
    add_mission_script_call<DAS_BIND_FUN(B::own_index)>(module, lib, "raid_index", {"timeline", "raid"});
    add_mission_script_call<DAS_BIND_FUN(B::show_start_message)>(module, lib, "show_start_message", {"timeline"});
    add_mission_script_call<DAS_BIND_FUN(B::chained_group)>(module, lib, "chained_group", {"timeline", "done"});
    add_mission_script_call<DAS_BIND_FUN(B::first_grouped)>(module, lib, "first_grouped", {"timeline"});
    add_mission_script_call<DAS_BIND_FUN(B::group_rows)>(module, lib, "group_rows", {"timeline", "group"});
    add_mission_script_call<DAS_BIND_FUN(B::group_done)>(module, lib, "group_done", {"timeline", "group"});
    add_mission_script_call<DAS_BIND_FUN(B::mark_group)>(module, lib, "mark_group", {"timeline", "group"});
    add_mission_script_call<DAS_BIND_FUN(B::is_due)>(module, lib, "is_due", {"row", "year", "month"});
    add_mission_script_call<DAS_BIND_FUN(B::mark_done)>(module, lib, "mark_done", {"row", "year"});
    add_mission_script_call<DAS_BIND_FUN(B::link)>(module, lib, "link", {"row", "tag"});
    add_mission_script_call<DAS_BIND_FUN(B::update_gate)>(module, lib, "update", {"gate", "now"});
    add_mission_script_call<DAS_BIND_FUN(B::use_building)>(module, lib, "use_building", {"type"});
    add_mission_script_call<DAS_BIND_FUN(B::victory_reason)>(module, lib, "victory_reason", {"name", "met"});
    add_mission_script_call<DAS_BIND_FUN(B::warn)>(module, lib, "warn", {"raid", "state", "months_since"});
    add_mission_script_call<DAS_BIND_FUN(B::attack)>(module, lib, "attack", {"timeline", "raid", "state"});
    addExtern<DAS_BIND_FUN(B::set_request_cause)>(module, lib, "set_event_cause", write, "B::set_request_cause")
      ->args({"tag", "outcome"});
    addExtern<DAS_BIND_FUN(B::set_raid_cause)>(module, lib, "set_event_cause", write, "B::set_raid_cause")
      ->args({"raid"});
    addExtern<DAS_BIND_FUN(B::clear_cause)>(module, lib, "clear_event_cause", write, "B::clear_cause");
}

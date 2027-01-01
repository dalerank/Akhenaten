#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building.h"
#include "city/city_figures.h"
#include "city/object_info.h"
#include "core/log.h"
#include "das/das_types.h"
#include "das/das_value.h"
#include "das/das_windows.h"
#include "graphics/elements/ui.h"
#include "graphics/elements/ui_params.h"
#include "graphics/image.h"
#include "core/script_native.h"
#include "window/building/common.h"
#include "window/window_info.h"

#include <cctype>
#include <cstring>
#include <string>

MAKE_TYPE_FACTORY(Window, ui::widget);
MAKE_TYPE_FACTORY(UiElement, ui::element);
MAKE_TYPE_FACTORY(WindowParams, ui::window_params);
MAKE_TYPE_FACTORY(ObjectInfo, object_info);
MAKE_TYPE_FACTORY(xstring, xstring);

DAS_BASE_BIND_ENUM_FACTORY(e_pack, "Pack")
DAS_BASE_BIND_ENUM_CAST(e_pack, "Pack")
DAS_BASE_BIND_ENUM_FACTORY(e_font, "Font")
DAS_BASE_BIND_ENUM_CAST(e_font, "Font")
DAS_BASE_BIND_ENUM_FACTORY(e_advisor, "Advisor")
DAS_BASE_BIND_ENUM_CAST(e_advisor, "Advisor")
DAS_BASE_BIND_ENUM_FACTORY(terrain_info_type, "TerrainInfoType")
DAS_BASE_BIND_ENUM_CAST(terrain_info_type, "TerrainInfoType")
DAS_BASE_BIND_ENUM_FACTORY(e_building_state, "BuildingState")
DAS_BASE_BIND_ENUM_CAST(e_building_state, "BuildingState")
DAS_BASE_BIND_ENUM_FACTORY(e_overlay, "Overlay")
DAS_BASE_BIND_ENUM_CAST(e_overlay, "Overlay")

namespace {

    struct das_param_writer {
        static const config_reflect::field_info* find(const config_reflect::struct_info& info, const char* name) {
            for (const config_reflect::field_info& field : info.fields) {
                if (!strcmp(field.name, name)) {
                    return &field;
                }
            }
            return nullptr;
        }

        static bool write_number(const config_reflect::field_info& field, char* to, int64_t value) {
            switch (field.size) {
            case 1:
                *(int8_t*)to = (int8_t)value;
                return true;
            case 2:
                *(int16_t*)to = (int16_t)value;
                return true;
            case 4:
                *(int32_t*)to = (int32_t)value;
                return true;
            }
            return false;
        }

        static bool write_integer(const config_reflect::field_info& field, char* to, int64_t value) {
            switch (field.kind) {
            case config_reflect::kind_int:
            case config_reflect::kind_uint:
                return write_number(field, to, value);
            case config_reflect::kind_float:
                *(float*)to = (float)value;
                return true;
            default:
                return false;
            }
        }

        static bool write_field(const config_reflect::field_info& field, char* to, const das::TypeInfo& type,
          const char* from) {
            using das::Type;
            switch (type.type) {
            case Type::tBool:
                if (field.kind != config_reflect::kind_bool) {
                    return false;
                }
                *(bool*)to = *(const bool*)from;
                return true;
            case Type::tInt:
            case Type::tEnumeration:
                return write_integer(field, to, *(const int32_t*)from);
            case Type::tUInt:
                return write_integer(field, to, *(const uint32_t*)from);
            case Type::tEnumeration8:
                return write_integer(field, to,
                  field.kind == config_reflect::kind_uint ? *(const uint8_t*)from : *(const int8_t*)from);
            case Type::tEnumeration16:
                return write_integer(field, to,
                  field.kind == config_reflect::kind_uint ? *(const uint16_t*)from : *(const int16_t*)from);
            case Type::tFloat:
                if (field.kind != config_reflect::kind_float) {
                    return false;
                }
                *(float*)to = *(const float*)from;
                return true;
            case Type::tString: {
                if (field.kind != config_reflect::kind_custom || *field.custom != typeid(xstring)) {
                    return false;
                }
                const char* text = *(const char* const*)from;
                *(xstring*)to = xstring(text ? text : "");
                return true;
            }
            case Type::tInt2:
                if (field.kind != config_reflect::kind_custom || *field.custom != typeid(vec2i)) {
                    return false;
                }
                *(vec2i*)to = {((const int32_t*)from)[0], ((const int32_t*)from)[1]};
                return true;
            case Type::tStructure:
                return field.kind == config_reflect::kind_struct
                       && write_struct(*field.nested, to, *type.structType, from, field.name);
            default:
                return false;
            }
        }

        static bool write_struct(const config_reflect::struct_info& info, char* to, const das::StructInfo& type,
          const char* from, const char* path) {
            bool ok = true;
            for (uint32_t i = 0; i < type.count; i++) {
                const das::VarInfo& var = *type.fields[i];
                const config_reflect::field_info* field = find(info, das_field_name::from_das(var.name));
                char* base = to;
                for (const char* group : {"callbacks", "list"}) {
                    const config_reflect::field_info* nested = field ? nullptr : find(info, group);
                    if (nested) {
                        field = find(*nested->nested, var.name);
                        base = to + nested->offset;
                    }
                }
                if (!field || !write_field(*field, base + field->offset, var, from + var.offset)) {
                    logs::error("[das] ui element %s: %s.%s cannot be set from the script", path, type.name, var.name);
                    ok = false;
                }
            }
            return ok;
        }
    };

    struct das_window_bindings {
        static vec4f params_add(das::Context&, das::SimNode_CallBase* call, vec4f* args) {
            ui::window_params& params = *das::cast<ui::window_params*>::to(args[0]);
            const char* name = das::cast<char*>::to(args[1]);
            const das::TypeInfo& type = *call->types[2];
            if (type.type != das::Type::tStructure) {
                logs::error("[das] ui element %s is not a structure", name ? name : "");
                return v_zero();
            }

            ui::element_params added;
            const char* data = das::cast<char*>::to(args[2]);
            das_param_writer::write_struct(*config_reflect::reflect<ui::element_params>::info<>(), (char*)&added,
              *type.structType, data, name ? name : "");
            added.name = name ? name : "";
            if (added.parent.empty()) {
                added.parent = params.default_parent;
            }
            params.add(added);
            return v_zero();
        }

        static void params_related_building(ui::window_params& p, e_building_type type) {
            p.related_buildings.push_back(type);
        }
        static void params_related_figure(ui::window_params& p, e_figure_type type) {
            p.related_figures.push_back(type);
        }
        static void params_related_terrain(ui::window_params& p, terrain_info_type type) {
            p.related_terrain.push_back(type);
        }
        static void params_open_sound(ui::window_params& p, const char* sound) {
            p.open_sounds.push_back(xstring(sound ? sound : ""));
        }
        static void params_clear_related(ui::window_params& p) {
            p.related_buildings.clear();
            p.related_figures.clear();
            p.related_terrain.clear();
        }

        static ui::element& window_element(ui::widget& w, const char* id) { return w[xstring(id ? id : "")]; }
        static bool window_has(const ui::widget& w, const char* id) { return w.contains(xstring(id ? id : "")); }
        static das::int2 window_pos(const ui::widget& w) { return {w.pos.x, w.pos.y}; }
        static void window_set_pos(ui::widget& w, das::int2 pos) { w.pos = {pos.x, pos.y}; }
        static void window_send_after_frame(const ui::widget& w, const char* event) {
            das_windows().send_after_frame(w.section_name, event);
        }

        static char* text_copy(pcstr text, das::Context* ctx, das::LineInfoArg* at) {
            return text && *text ? ctx->allocateString(text, (uint32_t)strlen(text), at) : nullptr;
        }

        static char* element_id(const ui::element& e, das::Context* ctx, das::LineInfoArg* at) {
            return text_copy(e.id.c_str(), ctx, at);
        }
        static char* element_text(const ui::element& e, das::Context* ctx, das::LineInfoArg* at) {
            return text_copy(e.text().c_str(), ctx, at);
        }
        static void element_set_text(ui::element& e, const char* text) { e.text(text ? text : ""); }
        static bool element_enabled(const ui::element& e) { return e.enabled; }
        static void element_set_enabled(ui::element& e, bool value) { e.set_enabled(value); }
        static bool element_readonly(const ui::element& e) { return e.readonly; }
        static void element_set_readonly(ui::element& e, bool value) { e.readonly = value; }
        static int32_t element_darkened(const ui::element& e) { return e.darkened; }
        static void element_set_darkened(ui::element& e, int32_t value) { e.darkened = (uint8_t)value; }
        static bool element_selected(const ui::element& e) { return e.selected(); }
        static void element_set_selected(ui::element& e, bool value) { e.select(value); }
        static bool element_hovered(const ui::element& e) { return e.hovered(); }
        static das::int2 element_pos(const ui::element& e) { return {e.pos.x, e.pos.y}; }
        static void element_set_pos(ui::element& e, das::int2 pos) { e.pos = {pos.x, pos.y}; }
        static das::int2 element_size(const ui::element& e) {
            const vec2i size = e.pxsize();
            return {size.x, size.y};
        }
        static void element_set_size(ui::element& e, das::int2 size) { e.set_pxsize({size.x, size.y}); }
        static das::int2 element_screen_pos(const ui::element& e) {
            const vec2i pos = e.screen_pos();
            return {pos.x, pos.y};
        }
        static int32_t element_text_height(const ui::element& e) { return e.text_height(); }
        static e_font element_font(const ui::element& e) { return e.font(); }
        static void element_set_font(ui::element& e, e_font font) { e.font(font); }
        static uint32_t element_text_color(const ui::element& e) { return e.text_color(); }
        static void element_set_text_color(ui::element& e, uint32_t color) { e.text_color(color); }
        static void element_set_tooltip(ui::element& e, const char* text) { e.tooltip(xstring(text ? text : "")); }
        static void element_set_resource(ui::element& e, e_resource resource) { e.image((int)resource); }
        static int32_t element_image(const ui::element& e) { return e.image().tid(); }
        static void element_set_image(ui::element& e, int32_t id) {
            if (const image_t* img = image_get(id)) {
                e.image(img->desc());
            }
        }
        static int32_t element_texture_id(ui::element& e) {
            const ui::eimage_button* button = e.dcast_image_button();
            return button ? button->texture_id : -1;
        }
        static void element_set_texture_id(ui::element& e, int32_t id) {
            if (ui::eimage_button* button = e.dcast_image_button()) {
                button->texture_id = id;
            }
        }
        static char* element_value(const ui::element& e, das::Context* ctx, das::LineInfoArg* at) {
            return text_copy(e.get_value(), ctx, at);
        }
        static void element_set_value(ui::element& e, const char* value) { e.set_value(value ? value : ""); }

        static building& get_building(int32_t id) { return *building_get(id); }
        static figure& building_get_figure(const building& b, e_building_slot slot) {
            return *const_cast<building&>(b).get_figure(slot);
        }
        static int32_t building_text_id(const building& b) { return b.params().meta.text_id; }
        static e_building_state building_state(const building& b) { return b.state; }
        static e_overlay building_overlay(const building& b) { return b.get_overlay(); }
        static e_resource building_output(const building& b) { return b.output.resource; }
        static e_advisor building_info_advisor(const building& b, int32_t slot) {
            const auto& advisors = b.params().info_advisors;
            return slot >= 0 && slot < (int)advisors.size() ? (e_advisor)advisors[slot] : ADVISOR_NONE;
        }
        static int32_t image_id(e_pack pack, int32_t id, int32_t offset) {
            return image_desc{(int16_t)pack, (int16_t)id, (int16_t)offset}.tid();
        }
        static int32_t image_id_by_path(const char* path) {
            image_desc desc;
            desc.path = path ? path : "";
            return desc.tid();
        }
        static das::int2 image_size(int32_t image) {
            const image_t* img = image_get(image);
            return img ? das::int2(img->width, img->height) : das::int2(0, 0);
        }

        static void* window_object(const char* name, const char* type, das::Context* ctx) {
            return das_windows().object(xstring(name ? name : ""), type ? type : "", *ctx);
        }

        static object_info& get_object_info() { return common_info_window::get_object_info(); }
        static char* object_info_help_link(const object_info& info, das::Context* ctx, das::LineInfoArg* at) {
            return text_copy(info.help_link.c_str(), ctx, at);
        }
        static void object_info_set_help_link(object_info& info, const char* link) {
            info.help_link = link ? link : "";
        }
        static int32_t object_info_open_sound_count(const object_info& info) {
            return info.ui ? (int32_t)info.ui->open_sounds.size() : 0;
        }
        static char* object_info_open_sound(const object_info& info, int32_t index, das::Context* ctx,
          das::LineInfoArg* at) {
            return index >= 0 && index < object_info_open_sound_count(info)
                     ? text_copy(info.ui->open_sounds[index].c_str(), ctx, at)
                     : nullptr;
        }
        static void object_info_play_sound(object_info& info, const char* path) {
            window_building_play_sound(&info, path ? path : "");
        }
        static int32_t object_info_bid(const object_info& info) { return info.bid; }
        static building& object_info_building(const object_info& info) { return *building_get(info.bid); }
        static figure& object_info_figure(const object_info& info) { return *figure_get(info.figure_get_id()); }
        static das::int2 object_info_offset(const object_info& c) { return {c.offset.x, c.offset.y}; }
    };

} // namespace

namespace das {

    struct WindowAnnotation : ManagedStructureAnnotation<ui::widget, false, false> {
        WindowAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Window", ml) {}
    };

    struct UiElementAnnotation : ManagedStructureAnnotation<ui::element, false, false> {
        UiElementAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("UiElement", ml) {}
    };

    struct WindowParamsAnnotation : ManagedStructureAnnotation<ui::window_params, false, false> {
        WindowParamsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("WindowParams", ml) {
            addFieldEx("pos", "pos", offsetof(ui::window_params, pos), makeType<int2>(ml));
            addField<DAS_BIND_MANAGED_FIELD(default_font)>("default_font", "default_font");
            addField<DAS_BIND_MANAGED_FIELD(help_id)>("help_id", "help_id");
            addField<DAS_BIND_MANAGED_FIELD(allow_rmb_goback)>("allow_rmb_goback", "allow_rmb_goback");
            addField<DAS_BIND_MANAGED_FIELD(draw_underlying)>("draw_underlying", "draw_underlying");
            addField<DAS_BIND_MANAGED_FIELD(defer_relayout)>("defer_relayout", "defer_relayout");
            addField<DAS_BIND_MANAGED_FIELD(sim_time_runs)>("sim_time_runs", "sim_time_runs");
            addField<DAS_BIND_MANAGED_FIELD(stack_root)>("stack_root", "stack_root");
            addField<DAS_BIND_MANAGED_FIELD(stack_group)>("stack_group", "stack_group");
            addField<DAS_BIND_MANAGED_FIELD(advisor)>("advisor", "advisor");
            addField<DAS_BIND_MANAGED_FIELD(first_advisor)>("first_advisor", "first_advisor");
            addField<DAS_BIND_MANAGED_FIELD(second_advisor)>("second_advisor", "second_advisor");
            addField<DAS_BIND_MANAGED_FIELD(third_advisor)>("third_advisor", "third_advisor");
            addField<DAS_BIND_MANAGED_FIELD(check_fn)>("check_fn", "check_fn");
            addField<DAS_BIND_MANAGED_FIELD(default_parent)>("default_parent", "default_parent");
        }
    };

    struct ObjectInfoAnnotation : ManagedStructureAnnotation<object_info, false, false> {
        ObjectInfoAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("ObjectInfo", ml) {
            addField<DAS_BIND_MANAGED_FIELD(grid_offset)>("grid_offset", "grid_offset");
            addField<DAS_BIND_MANAGED_FIELD(help_id)>("help_id", "help_id");
            addField<DAS_BIND_MANAGED_FIELD(group_id)>("group_id", "group_id");
            addField<DAS_BIND_MANAGED_FIELD(can_play_sound)>("can_play_sound", "can_play_sound");
            addField<DAS_BIND_MANAGED_FIELD(terrain_type)>("terrain_type", "terrain_type");
            addField<DAS_BIND_MANAGED_FIELD(go_to_advisor_first)>("go_to_advisor_first", "go_to_advisor_first");
            addField<DAS_BIND_MANAGED_FIELD(go_to_advisor_left_a)>("go_to_advisor_left_a", "go_to_advisor_left_a");
            addField<DAS_BIND_MANAGED_FIELD(go_to_advisor_left_b)>("go_to_advisor_left_b", "go_to_advisor_left_b");
            addField<DAS_BIND_MANAGED_FIELD(figure_selected_index)>("figure_selected_index", "figure_selected_index");
        }
    };

    struct WindowFactoryAnnotation : FunctionAnnotation {
        WindowFactoryAnnotation() : FunctionAnnotation("window_factory") {}

        bool apply(const FunctionPtr& func, ModuleGroup&, AnnotationArgumentList&, string&) override {
            func->exports = true;
            return true;
        }
        bool finalize(const FunctionPtr&, ModuleGroup&, AnnotationArgumentList&, const AnnotationArgumentList&,
          string&) override {
            return true;
        }
        bool apply(ExprBlock*, ModuleGroup&, AnnotationArgumentList&, string& err) override {
            err = "window_factory is not supported for blocks";
            return false;
        }
        bool finalize(ExprBlock*, ModuleGroup&, AnnotationArgumentList&, const AnnotationArgumentList&,
          string&) override {
            return true;
        }
    };

    struct WindowStructureAnnotation : StructureAnnotation {
        explicit WindowStructureAnnotation(const AnnotationPtr& factory_annotation)
          : StructureAnnotation("window"), factory(factory_annotation) {}

        bool touch(const StructurePtr& st, ModuleGroup&, AnnotationArgumentList& args, string& err) override {
            const AnnotationArgument* kind = args.find("kind", Type::tString);
            if (!kind) {
                err = "window: " + st->name + " needs kind=<window kind>";
                return false;
            }
            const Structure::FieldDeclaration* field = st->findField("w");
            if (!field || !is_window_pointer(field->type)) {
                err = "window: " + st->name + " must derive from WindowBase";
                return false;
            }
            const AnnotationArgument* name = args.find("name", Type::tString);
            return add_factory(st, *field, kind->sValue, name ? name->sValue : snake_case(st->name), err);
        }

        bool look(const StructurePtr&, ModuleGroup&, AnnotationArgumentList&, string&) override { return true; }

    private:
        AnnotationPtr factory;

        static bool is_window_pointer(const TypeDeclPtr& type) {
            return type && type->baseType == Type::tPointer && type->firstType
                   && type->firstType->baseType == Type::tHandle && type->firstType->annotation
                   && type->firstType->annotation->name == "Window";
        }

        static string snake_case(const string& name) {
            string result;
            for (size_t i = 0; i < name.size(); i++) {
                const unsigned char c = (unsigned char)name[i];
                if (isupper(c) && i > 0) {
                    result += '_';
                }
                result += (char)tolower(c);
            }
            return result;
        }

        bool add_factory(const StructurePtr& st, const Structure::FieldDeclaration& field, const string& kind,
          const string& name, string& err) const {
            const LineInfo at = st->at;
            FunctionPtr fn = new Function();
            fn->name = st->name + "`window";
            fn->at = fn->atDecl = at;
            fn->exports = true;
            fn->result = new TypeDecl(Type::tPointer, at);
            fn->result->firstType = new TypeDecl(st, at);

            auto* w = new Variable();
            w->name = "w";
            w->at = at;
            w->type = new TypeDecl(*field.type);
            w->type->at = at;
            fn->arguments.push_back(w);

            auto* fields = new MakeStruct();
            fields->push_back(new MakeFieldDecl(at, "w", new ExprVar(at, "w"), false, false));
            auto* make = new ExprMakeStruct(at);
            make->makeType = new TypeDecl(st, at);
            make->useInitializer = true;
            make->structs.push_back(fields);

            auto* result = new ExprReturn(at, new ExprAscend(at, make));
            result->moveSemantics = true;
            auto* block = new ExprBlock();
            block->at = at;
            block->list.push_back(result);
            fn->body = block;

            auto* bind = new AnnotationDeclaration();
            bind->annotation = factory;
            bind->arguments.push_back(AnnotationArgument("kind", kind, at));
            bind->arguments.push_back(AnnotationArgument("name", name, at));
            bind->at = at;
            fn->annotations.push_back(bind);

            if (!st->module->addFunction(fn, true)) {
                err = "window: " + fn->name + " is already defined";
                return false;
            }
            return true;
        }
    };

} // namespace das

const das::Function* das_window_method(const das::Structure& st, const das::Structure::FieldDeclaration& field) {
    if (!field.classMethod) {
        return nullptr;
    }
    das::Expression* init = field.init;
    if (init && init->rtti_isCast()) {
        init = static_cast<das::ExprCast*>(init)->subexpr;
    }
    if (init && init->rtti_isAddr() && static_cast<das::ExprAddr*>(init)->func) {
        return static_cast<das::ExprAddr*>(init)->func;
    }
    return st.findMethodFunction(field.name);
}

void das_bind_windows(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_window_bindings;
    const auto read = SideEffects::accessExternal;
    const auto write = SideEffects::modifyArgument;

    module.addAnnotation(new WindowAnnotation(lib));
    module.addAnnotation(new UiElementAnnotation(lib));
    module.addAnnotation(new WindowParamsAnnotation(lib));
    module.addAnnotation(new ObjectInfoAnnotation(lib));
    auto* factory = new WindowFactoryAnnotation();
    module.addAnnotation(factory);
    module.addAnnotation(new WindowStructureAnnotation(factory));

    addInterop<B::params_add, void, ui::window_params&, const char*, vec4f>(module, lib, "add", write, "B::params_add")
      ->args({"p", "name", "element"});
    addExtern<DAS_BIND_FUN(B::params_related_building)>(module, lib, "add_related", write, "B::params_related_building")
      ->args({"p", "related"});
    addExtern<DAS_BIND_FUN(B::params_related_figure)>(module, lib, "add_related", write, "B::params_related_figure")
      ->args({"p", "related"});
    addExtern<DAS_BIND_FUN(B::params_related_terrain)>(module, lib, "add_related", write, "B::params_related_terrain")
      ->args({"p", "related"});
    addExtern<DAS_BIND_FUN(B::params_clear_related)>(module, lib, "clear_related", write, "B::params_clear_related")
      ->args({"p"});
    addExtern<DAS_BIND_FUN(B::params_open_sound)>(module, lib, "add_open_sound", write, "B::params_open_sound")
      ->args({"p", "sound"});

    addExtern<DAS_BIND_FUN(B::window_element), SimNode_ExtFuncCallRef>(module, lib, ".", SideEffects::modifyExternal,
      "B::window_element")
      ->args({"w", "id"});
    addExtern<DAS_BIND_FUN(B::window_element), SimNode_ExtFuncCallRef>(module, lib, "element",
      SideEffects::modifyExternal, "B::window_element")
      ->args({"w", "id"});
    addExtern<DAS_BIND_FUN(B::window_has)>(module, lib, "has", read, "B::window_has")->args({"w", "id"});
    addExtern<DAS_BIND_FUN(B::window_pos)>(module, lib, ".`pos", read, "B::window_pos")->args({"w"});
    addExtern<DAS_BIND_FUN(B::window_set_pos)>(module, lib, ".`pos`clone", write, "B::window_set_pos")
      ->args({"w", "value"});

    addExtern<DAS_BIND_FUN(B::window_send_after_frame)>(module, lib, "send_after_frame", SideEffects::modifyExternal,
      "B::window_send_after_frame")
      ->args({"w", "event"});

    addExtern<DAS_BIND_FUN(B::window_object)>(module, lib, "window_object", SideEffects::modifyExternal,
      "B::window_object")
      ->args({"name", "type", "context"});

    addExtern<DAS_BIND_FUN(B::element_id)>(module, lib, ".`id", read, "B::element_id")->args({"e", "context", "at"});
    addExtern<DAS_BIND_FUN(B::element_text)>(module, lib, ".`text", read, "B::element_text")
      ->args({"e", "context", "at"});
    addExtern<DAS_BIND_FUN(B::element_set_text)>(module, lib, ".`text`clone", write, "B::element_set_text")
      ->args({"e", "value"});
    addExtern<DAS_BIND_FUN(B::element_enabled)>(module, lib, ".`enabled", read, "B::element_enabled")->args({"e"});
    addExtern<DAS_BIND_FUN(B::element_set_enabled)>(module, lib, ".`enabled`clone", write, "B::element_set_enabled")
      ->args({"e", "value"});
    addExtern<DAS_BIND_FUN(B::element_readonly)>(module, lib, ".`readonly", read, "B::element_readonly")->args({"e"});
    addExtern<DAS_BIND_FUN(B::element_set_readonly)>(module, lib, ".`readonly`clone", write, "B::element_set_readonly")
      ->args({"e", "value"});
    addExtern<DAS_BIND_FUN(B::element_darkened)>(module, lib, ".`darkened", read, "B::element_darkened")->args({"e"});
    addExtern<DAS_BIND_FUN(B::element_set_darkened)>(module, lib, ".`darkened`clone", write, "B::element_set_darkened")
      ->args({"e", "value"});
    addExtern<DAS_BIND_FUN(B::element_selected)>(module, lib, ".`selected", read, "B::element_selected")->args({"e"});
    addExtern<DAS_BIND_FUN(B::element_set_selected)>(module, lib, ".`selected`clone", write, "B::element_set_selected")
      ->args({"e", "value"});
    addExtern<DAS_BIND_FUN(B::element_hovered)>(module, lib, ".`hovered", read, "B::element_hovered")->args({"e"});
    addExtern<DAS_BIND_FUN(B::element_pos)>(module, lib, ".`pos", read, "B::element_pos")->args({"e"});
    addExtern<DAS_BIND_FUN(B::element_set_pos)>(module, lib, ".`pos`clone", write, "B::element_set_pos")
      ->args({"e", "value"});
    addExtern<DAS_BIND_FUN(B::element_size)>(module, lib, ".`size", read, "B::element_size")->args({"e"});
    addExtern<DAS_BIND_FUN(B::element_set_size)>(module, lib, ".`size`clone", write, "B::element_set_size")
      ->args({"e", "value"});
    addExtern<DAS_BIND_FUN(B::element_screen_pos)>(module, lib, ".`screen_pos", read, "B::element_screen_pos")
      ->args({"e"});
    addExtern<DAS_BIND_FUN(B::element_text_height)>(module, lib, ".`text_height", read, "B::element_text_height")
      ->args({"e"});
    addExtern<DAS_BIND_FUN(B::element_font)>(module, lib, ".`font", read, "B::element_font")->args({"e"});
    addExtern<DAS_BIND_FUN(B::element_set_font)>(module, lib, ".`font`clone", write, "B::element_set_font")
      ->args({"e", "value"});
    addExtern<DAS_BIND_FUN(B::element_text_color)>(module, lib, ".`text_color", read, "B::element_text_color")
      ->args({"e"});
    addExtern<DAS_BIND_FUN(B::element_set_text_color)>(module, lib, ".`text_color`clone", write,
      "B::element_set_text_color")
      ->args({"e", "value"});
    addExtern<DAS_BIND_FUN(B::element_set_tooltip)>(module, lib, ".`tooltip`clone", write, "B::element_set_tooltip")
      ->args({"e", "value"});
    addExtern<DAS_BIND_FUN(B::element_image)>(module, lib, ".`image", read, "B::element_image")->args({"e"});
    addExtern<DAS_BIND_FUN(B::element_set_image)>(module, lib, ".`image`clone", write, "B::element_set_image")
      ->args({"e", "value"});
    addExtern<DAS_BIND_FUN(B::element_set_resource)>(module, lib, ".`resource`clone", write, "B::element_set_resource")
      ->args({"e", "value"});
    addExtern<DAS_BIND_FUN(B::element_texture_id)>(module, lib, ".`texture_id", write, "B::element_texture_id")
      ->args({"e"});
    addExtern<DAS_BIND_FUN(B::element_set_texture_id)>(module, lib, ".`texture_id`clone", write,
      "B::element_set_texture_id")
      ->args({"e", "value"});
    addExtern<DAS_BIND_FUN(B::element_value)>(module, lib, ".`value", read, "B::element_value")
      ->args({"e", "context", "at"});
    addExtern<DAS_BIND_FUN(B::element_set_value)>(module, lib, ".`value`clone", write, "B::element_set_value")
      ->args({"e", "value"});

    addExtern<DAS_BIND_FUN(B::get_building), SimNode_ExtFuncCallRef>(module, lib, "get_building", read,
      "B::get_building")
      ->args({"id"});
    addExtern<DAS_BIND_FUN(B::building_get_figure), SimNode_ExtFuncCallRef>(module, lib, "get_figure", read,
      "B::building_get_figure")
      ->args({"b", "slot"});
    addExtern<DAS_BIND_FUN(B::building_text_id)>(module, lib, ".`meta_text_id", read, "B::building_text_id")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_state)>(module, lib, ".`state", read, "B::building_state")->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_overlay)>(module, lib, ".`overlay", read, "B::building_overlay")->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_output)>(module, lib, ".`output_resource", read, "B::building_output")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_info_advisor)>(module, lib, "info_advisor", read, "B::building_info_advisor")
      ->args({"b", "slot"});
    addExtern<DAS_BIND_FUN(B::image_id_by_path)>(module, lib, "image_id", read, "B::image_id_by_path")->args({"path"});
    addExtern<DAS_BIND_FUN(B::image_id)>(module, lib, "image_id", read, "B::image_id")->args({"pack", "id", "offset"});
    addExtern<DAS_BIND_FUN(B::image_size)>(module, lib, "image_size", read, "B::image_size")->args({"image"});
    addExtern<DAS_BIND_FUN(B::object_info_bid)>(module, lib, ".`bid", read, "B::object_info_bid")->args({"info"});
    addExtern<DAS_BIND_FUN(B::object_info_building), SimNode_ExtFuncCallRef>(module, lib, ".`building", read,
      "B::object_info_building")
      ->args({"info"});
    addExtern<DAS_BIND_FUN(B::object_info_figure), SimNode_ExtFuncCallRef>(module, lib, ".`figure", read,
      "B::object_info_figure")
      ->args({"info"});
    addExtern<DAS_BIND_FUN(B::object_info_help_link)>(module, lib, ".`help_link", read, "B::object_info_help_link")
      ->args({"info", "context", "at"});
    addExtern<DAS_BIND_FUN(B::object_info_set_help_link)>(module, lib, ".`help_link`clone", write,
      "B::object_info_set_help_link")
      ->args({"info", "value"});
    addExtern<DAS_BIND_FUN(B::object_info_open_sound_count)>(module, lib, ".`open_sound_count", read,
      "B::object_info_open_sound_count")
      ->args({"info"});
    addExtern<DAS_BIND_FUN(B::object_info_open_sound)>(module, lib, "open_sound", read, "B::object_info_open_sound")
      ->args({"info", "index", "context", "at"});
    addExtern<DAS_BIND_FUN(B::object_info_play_sound)>(module, lib, "play_sound",
      SideEffects::modifyArgumentAndExternal, "B::object_info_play_sound")
      ->args({"info", "path"});
    addExtern<DAS_BIND_FUN(B::object_info_offset)>(module, lib, ".`offset", read, "B::object_info_offset")
      ->args({"info"});
    addExtern<DAS_BIND_FUN(B::get_object_info), SimNode_ExtFuncCallRef>(module, lib, "object_info", read,
      "B::get_object_info");
}

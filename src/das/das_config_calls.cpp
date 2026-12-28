#include "das/das_config_calls.h"

#include "daScript/ast/ast_interop.h"

#include "building/building_static_params.h"
#include "core/log.h"
#include "das/das_types.h"
#include "das/das_value.h"

#include <algorithm>
#include <cstring>

using namespace config_reflect;

namespace das {

    struct SimNode_ConfigCall : SimNode_ExtFuncCallBase {
        SimNode_ConfigCall(const LineInfo& at, const char* name, const das_config_call* c)
          : SimNode_ExtFuncCallBase(at, name), call(c) {}

        DAS_EVAL_ABI vec4f eval(Context& context) override {
            DAS_PROFILE_NODE
            vec4f* args = (vec4f*)(alloca(nArguments * sizeof(vec4f)));
            evalArgs(context, args);
            return context.stopFlags ? v_zero() : call->run(*call, args);
        }

        const das_config_call* call;
    };

    struct ConfigCallFunction : BuiltInFunction {
        ConfigCallFunction(const string& name, const das_config_call& c, const vector<TypeDeclPtr>& types)
          : BuiltInFunction(name.c_str(), "das_config_call::run"), call(c) {
            callBased = true;
            constructExternal(types);
        }

        SimNode* makeSimNode(Context& context, const vector<ExpressionPtr>&) override {
            return context.code->makeNode<SimNode_ConfigCall>(at, context.code->allocateName(name), &call);
        }

        das_config_call call;
    };

} // namespace das

das::TypeDeclPtr das_config_call::handle(das::TypeAnnotation* type, bool constant) {
    auto* decl = new das::TypeDecl(das::Type::tHandle, das::LineInfo());
    decl->annotation = type;
    decl->constant = constant;
    return decl;
}

das::TypeDeclPtr das_config_call::value_type(const field_info& field) {
    das::TypeDeclPtr type = nullptr;
    if (field.kind == kind_bool) {
        type = new das::TypeDecl(das::Type::tBool, das::LineInfo());
    } else if (field.kind == kind_float) {
        type = new das::TypeDecl(field.size == 8 ? das::Type::tDouble : das::Type::tFloat, das::LineInfo());
    } else if (field.kind == kind_int || field.kind == kind_uint) {
        const das::EnumerationPtr en = das_enum_for(*field.custom);
        type = en ? en->makeEnumType()
                  : new das::TypeDecl(field.size == 8 ? das::Type::tInt64 : das::Type::tInt, das::LineInfo());
    } else if (field.kind == kind_custom && *field.custom == typeid(xstring)) {
        type = new das::TypeDecl(das::Type::tString, das::LineInfo());
    } else if (field.kind == kind_custom && (*field.custom == typeid(vec2i) || *field.custom == typeid(tile2i))) {
        type = new das::TypeDecl(das::Type::tInt2, das::LineInfo());
    } else if (field.container && !field.container->item.container
               && (field.container->shape == shape_list || field.container->shape == shape_array)) {
        if (const das::TypeDeclPtr item = item_type(field.container->item)) {
            type = new das::TypeDecl(das::Type::tArray, das::LineInfo());
            type->firstType = item;
            item->constant = false;
        }
    }
    if (type) {
        type->constant = true;
    }
    return type;
}

das::TypeDeclPtr das_config_call::item_type(const field_info& item) {
    constexpr size_t max_tuple_fields = 3;
    if (item.kind != kind_struct) {
        return value_type(item);
    }
    if (item.nested->fields.size() > max_tuple_fields) {
        return nullptr;
    }
    das::TypeDeclPtr tuple = new das::TypeDecl(das::Type::tTuple, das::LineInfo());
    for (const field_info& field : item.nested->fields) {
        const das::TypeDeclPtr value = field.container ? nullptr : value_type(field);
        if (!value) {
            return nullptr;
        }
        value->constant = false;
        tuple->argTypes.push_back(value);
    }
    return tuple;
}

das::ExpressionPtr das_config_call::value_init(const field_info& field, const void* value,
  const das::TypeDeclPtr& type) {
    if (field.container) {
        auto* empty = new das::ExprMakeStruct();
        empty->makeType = new das::TypeDecl(*type);
        empty->makeType->constant = false;
        empty->useInitializer = true;
        empty->alwaysUseInitializer = true;
        return empty;
    }
    if (field.kind == kind_bool) {
        return new das::ExprConstBool(*(const bool*)value);
    }
    if (field.kind == kind_float) {
        return field.size == 8 ? (das::ExpressionPtr) new das::ExprConstDouble(*(const double*)value)
                               : (das::ExpressionPtr) new das::ExprConstFloat(*(const float*)value);
    }
    if (field.kind == kind_custom) {
        if (*field.custom == typeid(xstring)) {
            const xstring& text = *(const xstring*)value;
            return new das::ExprConstString(das::string(text.empty() ? "" : text.c_str()));
        }
        if (*field.custom == typeid(tile2i)) {
            const tile2i& tile = *(const tile2i*)value;
            return new das::ExprConstInt2(das::int2(tile.x(), tile.y()));
        }
        const vec2i& point = *(const vec2i*)value;
        return new das::ExprConstInt2(das::int2(point.x, point.y));
    }

    int64_t number = 0;
    memcpy(&number, value, field.size);
    if (field.kind == kind_int && field.size < 8) {
        const int shift = 64 - 8 * (int)field.size;
        number = (int64_t)((uint64_t)number << shift) >> shift;
    }
    if (type->enumType) {
        const das::string name = type->enumType->find(number, "");
        return name.empty() ? nullptr : (das::ExpressionPtr) new das::ExprConstEnumeration(name, type);
    }
    return field.size == 8 ? (das::ExpressionPtr) new das::ExprConstInt64(number)
                           : (das::ExpressionPtr) new das::ExprConstInt((int32_t)number);
}

void das_config_call::store(const field_info& field, void* to, const void* from, uint32_t from_size) {
    switch (field.kind) {
    case kind_bool:
        *(bool*)to = *(const uint8_t*)from != 0;
        return;
    case kind_float:
        memcpy(to, from, field.size);
        return;
    case kind_int:
    case kind_uint:
        if (from_size == 4 && field.size < 4) {
            const int32_t value = *(const int32_t*)from;
            const int bits = 8 * (int)field.size;
            const int32_t low = field.kind == kind_int ? -(1 << (bits - 1)) : 0;
            if (value < low || value > low + (1 << bits) - 1) {
                logs::error("[das] config value %d does not fit %s (%d bits)", value, field.name, bits);
            }
        }
        memcpy(to, from, field.size);
        return;
    case kind_struct:
        return;
    case kind_custom:
        break;
    }

    if (*field.custom == typeid(xstring)) {
        const char* text = *(const char* const*)from;
        *(xstring*)to = (text && *text) ? xstring(text) : xstring();
    } else if (*field.custom == typeid(vec2i)) {
        const auto& point = *(const das::int2*)from;
        *(vec2i*)to = {point.x, point.y};
    } else if (*field.custom == typeid(tile2i)) {
        const auto& point = *(const das::int2*)from;
        *(tile2i*)to = tile2i(point.x, point.y);
    } else if (field.container) {
        store_list(*field.container, to, **(const das::Array* const*)from);
    }
}

void das_config_call::store_list(const container_info& list, void* to, const das::Array& from) {
    const das::TypeDeclPtr type = item_type(list.item);
    const uint32_t stride = (uint32_t)type->getSizeOf();
    if (from.size > list.capacity) {
        logs::error("[das] config list takes %d values, not %d", (int)list.capacity, (int)from.size);
    }
    list.clear(to);
    for (uint32_t i = 0; i < std::min<uint32_t>((uint32_t)from.size, list.capacity); i++) {
        void* item = list.shape == shape_array ? list.at(to, i) : list.add(to, "");
        const char* value = from.data + (size_t)i * stride;
        if (list.item.kind != kind_struct) {
            store(list.item, item, value, stride);
            continue;
        }
        for (size_t f = 0; f < type->argTypes.size(); f++) {
            const field_info& field = list.item.nested->fields[f];
            store(field, (uint8_t*)item + field.offset, value + type->getTupleFieldOffset((int)f),
              (uint32_t)type->argTypes[f]->getSizeOf());
        }
    }
}

void das_config_call::bind(das::Module& module, const das::string& name, const das::TypeDeclPtr& result,
  std::vector<arg_t> args, das::SideEffects side_effects) const {
    das::vector<das::TypeDeclPtr> types{result};
    for (const arg_t& arg : args) {
        types.push_back(arg.type);
    }
    auto* function = new das::ConfigCallFunction(name, *this, types);
    for (size_t i = 0; i < args.size(); i++) {
        function->arguments[i]->name = args[i].name;
        function->arguments[i]->init = args[i].init;
    }
    das::defaultTempFn()(function);
    das::addExternFunc(module, function, false, side_effects);
}

bool das_config_call::plain_numbers(const config_reflect::struct_info& info) {
    return std::all_of(info.fields.begin(), info.fields.end(), [](const field_info& field) {
        return field.kind == kind_bool || field.kind == kind_int || field.kind == kind_uint || field.kind == kind_float;
    });
}

void das_config_call::add_fields(std::vector<arg_t>& args, const config_reflect::struct_info& info, size_t offset) {
    for (field_info field : info.fields) {
        if (args.size() == DAS_MAX_FUNCTION_ARGUMENTS) {
            return;
        }
        field.offset += offset;
        if (const das::TypeDeclPtr type = value_type(field)) {
            const das::string name = das_field_name::to_das(field.name);
            const bool taken
              = std::any_of(args.begin(), args.end(), [&](const arg_t& arg) { return arg.name == name; });
            if (!taken) {
                fields.push_back(field);
                args.push_back({name, type, value_init(field, (const uint8_t*)list->defaults + field.offset, type)});
            }
        } else if (field.kind == kind_struct && plain_numbers(*field.nested)) {
            add_fields(args, *field.nested, field.offset);
        }
    }
}

void das_config_call::bind_list(das::Module& module, das::TypeAnnotation* type, const container_info& list,
  const das::TypeDeclPtr& row, bool own_functions) {
    const auto modify = das::SideEffects::modifyArgument;
    const auto read = das::SideEffects::accessExternal;
    const auto void_type = [] { return new das::TypeDecl(das::Type::tVoid, das::LineInfo()); };
    const auto int_type = [] {
        auto* decl = new das::TypeDecl(das::Type::tInt, das::LineInfo());
        decl->constant = true;
        return decl;
    };
    const auto row_ref = [&](bool constant) {
        das::TypeDeclPtr ref = new das::TypeDecl(*row);
        ref->ref = true;
        ref->constant = constant;
        return ref;
    };

    das_config_call call;
    call.list = &list;
    call.run = &run_length;
    call.bind(module, "length", new das::TypeDecl(das::Type::tInt, das::LineInfo()), {{"list", handle(type, true)}},
      read);

    if (list.item.kind == kind_struct) {
        call.run = list.shape == shape_map     ? &run_add_key
                   : list.shape == shape_array ? &run_put
                   : list.shape == shape_keyed ? &run_add_keyed
                                               : &run_add;
        std::vector<arg_t> args{{"list", handle(type, false)}};
        if (list.shape == shape_map) {
            auto* key = new das::TypeDecl(das::Type::tString, das::LineInfo());
            key->constant = true;
            args.push_back({"key", key});
        } else if (list.shape == shape_array) {
            args.push_back({"index", int_type()});
        }
        if (!own_functions) {
            call.add_fields(args, *list.item.nested, 0);
            call.bind(module, list.shape == shape_array ? "put" : "add", row_ref(false), args, modify);
        }
        if (list.shape != shape_map) {
            call.run = &run_row;
            for (const bool constant : {false, true}) {
                const das::TypeDeclPtr self = handle(type, constant);
                self->explicitConst = true;
                call.bind(module, "[]", row_ref(constant), {{"list", self}, {"index", int_type()}}, read);
            }
        }
    }
    if (const das::TypeDeclPtr value = item_type(list.item);
      value && (list.shape == shape_list || list.shape == shape_array)) {
        field_info whole = list.item;
        whole.kind = kind_custom;
        whole.container = &list;
        whole.custom = &typeid(container_info);
        call.run = &run_set;
        for (const char* name : {"set", "="}) {
            call.bind(module, name, void_type(), {{"list", handle(type, false)}, {"values", value_type(whole)}},
              modify);
        }
        if (list.shape == shape_list && list.item.kind != kind_struct) {
            call.run = &run_push;
            call.bind(module, "push", void_type(), {{"list", handle(type, false)}, {"value", value}}, modify);
        }
    }
}

void das_config_call::bind_row_function(das::Module& module, const das_row_list& list,
  const das_row_function& function) {
    das_config_call call;
    call.run = &run_row_function;
    call.list = list.rows;
    call.row_list = list;
    call.row_function = function;

    std::vector<arg_t> args{{"rows", handle(list.owner, false)}};
    if (list.place) {
        das::TypeDeclPtr index = new das::TypeDecl(das::Type::tInt, das::LineInfo());
        index->constant = true;
        args.push_back({"index", index});
    }
    const std::vector<field_info>& row_fields = list.rows->item.nested->fields;
    const auto add = [&](pcstr name, bool required) {
        const auto field = std::find_if(row_fields.begin(), row_fields.end(),
          [&](const field_info& f) { return !strcmp(f.name, name); });
        if (field == row_fields.end()) {
            return;
        }
        const das::TypeDeclPtr type = value_type(*field);
        const auto* value = (const uint8_t*)list.rows->defaults + field->offset;
        call.fields.push_back(*field);
        args.push_back({das_field_name::to_das(name), type, required ? nullptr : value_init(*field, value, type)});
    };
    for (const pcstr name : function.required) {
        add(name, true);
    }
    for (const pcstr name : function.optional) {
        add(name, false);
    }
    call.bind(module, function.name, new das::TypeDecl(das::Type::tVoid, das::LineInfo()), args,
      das::SideEffects::modifyArgument);
}

void das_config_call::bind_params(das::Module& module, const das::string& name, const das::TypeDeclPtr& base,
  das::TypeAnnotation* type, const struct_info* params, void* fallback) {
    das_config_call call;
    call.run = &run_params;
    call.params = params;
    call.params_fallback = fallback;
    for (const bool constant : {false, true}) {
        const das::TypeDeclPtr self = new das::TypeDecl(*base);
        self->constant = constant;
        self->explicitConst = true;
        const das::TypeDeclPtr result = handle(type, constant);
        result->ref = true;
        for (const das::string& function : {name, ".`" + name}) {
            call.bind(module, function, new das::TypeDecl(*result), {{"p", new das::TypeDecl(*self)}},
              constant ? das::SideEffects::accessExternal : das::SideEffects::modifyArgument);
        }
    }
}

void* das_config_call::full_row(void* container) const {
    logs::error("[das] config list %s is full (%d)", list->item.custom->name(), (int)list->capacity);
    return list->at(container, list->capacity - 1);
}

vec4f das_config_call::store_row(void* row, const vec4f* values) const {
    for (size_t i = 0; i < fields.size(); i++) {
        store(fields[i], (uint8_t*)row + fields[i].offset, &values[i], fields[i].size == 8 ? 8 : 4);
    }
    return das::cast<void*>::from(row);
}

vec4f das_config_call::run_add(const das_config_call& call, vec4f* args) {
    void* container = das::cast<void*>::to(args[0]);
    void* row = call.list->add(container, "");
    return call.store_row(row ? row : call.full_row(container), args + 1);
}

vec4f das_config_call::run_row_function(const das_config_call& call, vec4f* args) {
    void* owner = das::cast<void*>::to(args[0]);
    void* rows = (uint8_t*)owner + call.row_list.offset;
    const vec4f* values = args + 1;
    void* row = nullptr;
    if (call.row_list.place) {
        row = call.row_list.place(owner, das::cast<int32_t>::to(*values++));
        if (!row) {
            return v_zero();
        }
    } else {
        row = call.list->add(rows, "");
        row = row ? row : call.full_row(rows);
    }
    call.store_row(row, values);
    if (call.row_function.finish) {
        call.row_function.finish(call.row_function, row);
    }
    return v_zero();
}

vec4f das_config_call::run_add_key(const das_config_call& call, vec4f* args) {
    const char* key = das::cast<char*>::to(args[1]);
    return call.store_row(call.list->add(das::cast<void*>::to(args[0]), key ? key : ""), args + 2);
}

vec4f das_config_call::run_add_keyed(const das_config_call& call, vec4f* args) {
    struct row_values {
        const das_config_call& call;
        const vec4f* values;
    } row{call, args + 1};
    void* container = das::cast<void*>::to(args[0]);
    void* item = call.list->place(container, &row, [](void* context, void* to) {
        const row_values& from = *(const row_values*)context;
        from.call.store_row(to, from.values);
    });
    if (!item) {
        logs::error("[das] config table of %s has no slot for the row", call.list->item.custom->name());
        item = call.list->at(container, call.list->capacity - 1);
    }
    return das::cast<void*>::from(item);
}

vec4f das_config_call::run_put(const das_config_call& call, vec4f* args) {
    void* container = das::cast<void*>::to(args[0]);
    const int index = das::cast<int32_t>::to(args[1]);
    const bool valid = index >= 0 && index < (int)call.list->capacity;
    return call.store_row(valid ? call.list->at(container, index) : call.full_row(container), args + 2);
}

vec4f das_config_call::run_push(const das_config_call& call, vec4f* args) {
    void* container = das::cast<void*>::to(args[0]);
    void* item = call.list->add(container, "");
    store(call.list->item, item ? item : call.full_row(container), &args[1], call.list->item.size == 8 ? 8 : 4);
    return v_zero();
}

vec4f das_config_call::run_set(const das_config_call& call, vec4f* args) {
    store_list(*call.list, das::cast<void*>::to(args[0]), *das::cast<das::Array*>::to(args[1]));
    return v_zero();
}

vec4f das_config_call::run_row(const das_config_call& call, vec4f* args) {
    void* container = das::cast<void*>::to(args[0]);
    const int index = das::cast<int32_t>::to(args[1]);
    if (index >= 0 && index < (int)call.list->count(container)) {
        return das::cast<void*>::from(call.list->at(container, index));
    }
    logs::error("[das] no row %d in the config list %s", index, call.list->item.custom->name());
    return das::cast<void*>::from((void*)call.list->defaults);
}

vec4f das_config_call::run_length(const das_config_call& call, vec4f* args) {
    return das::cast<int32_t>::from((int32_t)call.list->count(das::cast<void*>::to(args[0])));
}

vec4f das_config_call::run_params(const das_config_call& call, vec4f* args) {
    const auto* base = das::cast<building_static_params*>::to(args[0]);
    const building_config_model& model = building_static_params::config_model(base->type);
    if (model.own_params == call.params) {
        return das::cast<void*>::from((void*)model.values);
    }
    logs::error("[das] %s has no %s", base->name, call.params->name);
    return das::cast<void*>::from(call.params_fallback);
}

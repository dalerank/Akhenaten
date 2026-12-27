#pragma once

#include "daScript/daScript.h"

#include "core/archive.h"

#include <vector>

struct das_config_call {
    using run_fn = vec4f(const das_config_call& call, vec4f* args);

    struct arg_t {
        das::string name;
        das::TypeDeclPtr type = nullptr;
        das::ExpressionPtr init = nullptr;
    };

    run_fn* run = nullptr;
    const config_reflect::container_info* list = nullptr;
    std::vector<config_reflect::field_info> fields;
    const config_reflect::struct_info* params = nullptr;
    void* params_fallback = nullptr;

    static void bind_list(das::Module& module, das::TypeAnnotation* type, const config_reflect::container_info& list,
      const das::TypeDeclPtr& row);
    static void bind_params(das::Module& module, const das::string& name, const das::TypeDeclPtr& base,
      das::TypeAnnotation* type, const config_reflect::struct_info* params, void* fallback);

private:
    static das::TypeDeclPtr handle(das::TypeAnnotation* type, bool constant);
    static das::TypeDeclPtr value_type(const config_reflect::field_info& field);
    static das::TypeDeclPtr item_type(const config_reflect::field_info& item);
    static das::ExpressionPtr value_init(const config_reflect::field_info& field, const void* value,
      const das::TypeDeclPtr& type);
    static void store(const config_reflect::field_info& field, void* to, const void* from, uint32_t from_size);
    static void store_list(const config_reflect::container_info& list, void* to, const das::Array& from);

    void bind(das::Module& module, const das::string& name, const das::TypeDeclPtr& result, std::vector<arg_t> args,
      das::SideEffects side_effects) const;
    static bool plain_numbers(const config_reflect::struct_info& info);
    void add_fields(std::vector<arg_t>& args, const config_reflect::struct_info& info, size_t offset);
    void* full_row(void* container) const;
    vec4f store_row(void* row, const vec4f* values) const;

    static vec4f run_add(const das_config_call& call, vec4f* args);
    static vec4f run_add_key(const das_config_call& call, vec4f* args);
    static vec4f run_add_keyed(const das_config_call& call, vec4f* args);
    static vec4f run_put(const das_config_call& call, vec4f* args);
    static vec4f run_push(const das_config_call& call, vec4f* args);
    static vec4f run_set(const das_config_call& call, vec4f* args);
    static vec4f run_row(const das_config_call& call, vec4f* args);
    static vec4f run_length(const das_config_call& call, vec4f* args);
    static vec4f run_params(const das_config_call& call, vec4f* args);
};

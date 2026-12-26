#pragma once

#include "daScript/daScript.h"

#include "core/variant.h"
#include "js/script_native.h"

#include <cstring>

struct das_value_type {
    das::Type type = das::Type::tVoid;
    bool is_unsigned = false;

    static das_value_type of(const das::TypeDecl* decl);
    static das::TypeDeclPtr declare(const script_type& type);

    bool supported() const;
    bvariant read(vec4f value) const;
    vec4f write(das::Context& ctx, const bvariant& value) const;
};

struct das_field_name {
    static constexpr pcstr reserved = "type";
    static constexpr pcstr replacement = "kind";

    static pcstr to_das(pcstr name) { return strcmp(name, reserved) ? name : replacement; }
    static pcstr from_das(pcstr name) { return strcmp(name, replacement) ? name : reserved; }
};

const script_event* das_find_script_event(pcstr name);
das::string das_script_events_source();

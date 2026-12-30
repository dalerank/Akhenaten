#pragma once

#include "daScript/daScript.h"

#include "core/variant.h"
#include "core/script_native.h"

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
    struct reserved_word {
        pcstr name;
        pcstr das_name;
    };
    static constexpr reserved_word reserved[] = {{"type", "kind"}, {"variant", "variation"}};

    static pcstr to_das(pcstr name) {
        for (const reserved_word& word : reserved) {
            if (!strcmp(name, word.name)) {
                return word.das_name;
            }
        }
        return name;
    }
    static pcstr from_das(pcstr name) {
        for (const reserved_word& word : reserved) {
            if (!strcmp(name, word.das_name)) {
                return word.name;
            }
        }
        return name;
    }
};

inline pcstr das_native_name(pcstr native) {
    while (*native == '_') {
        native++;
    }
    return native;
}

void das_struct_values(const das::StructInfo& type, const char* data, bvariant_map& values,
  const script_event* event = nullptr);
const script_event* das_find_script_event(pcstr name);
das::string das_script_events_source(pcstr module_name);

#pragma once

#include "core/macro_paste.h"
#include "core/variant.h"

namespace script_struct {
    template <typename T>
    inline void write(bvariant_map& map, const T& value);
}

#define ANK_SCRIPT_STRUCT_FIELD(v1) map[#v1] = bvariant(value.v1);

#define ANK_REGISTER_STRUCT_WRITER(Type, ...)                                                       \
    namespace script_struct {                                                                       \
        template <>                                                                                 \
        inline void write<Type>(bvariant_map & map, const Type& value) {                            \
            ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_PASTE(ANK_SCRIPT_STRUCT_FIELD, __VA_ARGS__)) \
        }                                                                                           \
    }

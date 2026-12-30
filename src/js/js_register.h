#pragma once

#include "core/archive.h"
#include "core/bstring.h"
#include "core/core.h"
#include "core/hvector.h"
#include "core/typename.h"
#include "core/variant.h"
#include "core/xstring.h"
#include "js/js_struct.h"

#include <algorithm>
#include <cstring>

#define ANK_CONFIG_ENUM(enumt)                                                                   \
    enumt;                                                                                       \
    void register_enum_##enumt(config::type_enum);                                               \
    namespace config {                                                                           \
        int ANK_CONFIG_PULL_VAR_NAME(register_enum_##enumt) = 1;                                 \
    }                                                                                            \
    static config::EnumIterator ANK_CONFIG_CC1(config_handler, __LINE__)(register_enum_##enumt); \
    void register_enum_##enumt(config::type_enum e) {                                            \
        e.add(enumt);                                                                            \
    }

#define REPLICATE_STATIC_PARAMS_FROM_CONFIG(class_name)         \
    class_name::model_type model_##class_name;                  \
    ANK_DECLARE_CONFIG_ITERATOR(config_load_model##class_name); \
    void config_load_model##class_name() {                      \
        class_name::model_type::static_params_load();           \
        call_init_if_exists(model_##class_name);                \
    }

#pragma once

#include "core/archive.h"
#include "core/bstring.h"
#include "core/core.h"
#include "core/hvector.h"
#include "core/point.h"
#include "core/profiler.h"
#include "core/svector.h"
#include "core/typename.h"
#include "core/variant.h"
#include "core/vec2i.h"
#include "grid/grid.h"
#include "js/js_register.h"
#include "js/js_struct.h"
#include "js/script_native.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <optional>
#include <string>
#include <type_traits>
#include <utility>
#include <vector>

// Test-binding files (src/js/test/) define this to true before any include: their natives exist only for tests.
#ifndef ANK_TEST_NATIVES
#define ANK_TEST_NATIVES false
#endif

#define ANK_FUNCTION_NAMED(fname, func)                                                                         \
    static const script_native_entry<&func, ANK_TEST_NATIVES> ANK_CONFIG_CC1(script_native_, __LINE__)(#fname);

#define ANK_FUNCTION(func)   ANK_FUNCTION_NAMED(func, func)
#define ANK_FUNCTION_1(func) ANK_FUNCTION_NAMED(func, func)
#define ANK_FUNCTION_2(func) ANK_FUNCTION_NAMED(func, func)
#define ANK_FUNCTION_3(func) ANK_FUNCTION_NAMED(func, func)
#define ANK_FUNCTION_4(func) ANK_FUNCTION_NAMED(func, func)
#define ANK_FUNCTION_5(func) ANK_FUNCTION_NAMED(func, func)
#define ANK_FUNCTION_6(func) ANK_FUNCTION_NAMED(func, func)
#define ANK_FUNCTION_7(func) ANK_FUNCTION_NAMED(func, func)

#define ANK_SCRIPT_OBJECT_FIELD(v1) script_add_field(fields, #v1, &object.v1);

/** Fields of a C++ object scripts read and write in place, as obj_field() / set_obj_field(). */
#define ANK_GLOBAL_OBJECT(ContainerExpr, name, ...)                                                \
    static const script_object script_object_##name(#name, [](std::vector<script_field>& fields) { \
        auto& object = ContainerExpr;                                                              \
        ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_PASTE(ANK_SCRIPT_OBJECT_FIELD, __VA_ARGS__))    \
    });

/** A native that takes one record: func({a = 1, b = 2}). The body follows the macro. */
#define ANK_FUNCTION_UNIFIED(func)                                                           \
    func(const bvariant_map&);                                                               \
    static const script_record_native ANK_CONFIG_CC1(script_record_native_, __LINE__)(#func, \
      &script_record_native::call<&func>);                                                   \
    decltype(func(std::declval<const bvariant_map&>())) func

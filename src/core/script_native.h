#pragma once

#include "core/macro_paste.h"
#include "core/point.h"
#include "core/variant.h"
#include "core/vec2i.h"
#include "core/xstring.h"

#include <optional>
#include <string>
#include <type_traits>
#include <typeinfo>
#include <utility>
#include <vector>

enum e_script_type : uint8_t {
    script_type_unsupported,
    script_type_void,
    script_type_bool,
    script_type_int,
    script_type_uint,
    script_type_float,
    script_type_string,
    script_type_vec2i,
    script_type_tile,
    script_type_any,
};

struct script_type {
    e_script_type kind;
    const std::type_info* type;

    template <typename T>
    static constexpr e_script_type kind_of() {
        using value_t = std::decay_t<T>;
        if constexpr (std::is_void_v<value_t>) {
            return script_type_void;
        } else if constexpr (std::is_same_v<value_t, bool>) {
            return script_type_bool;
        } else if constexpr (std::is_enum_v<value_t>) {
            return script_type_int;
        } else if constexpr (std::is_integral_v<value_t>) {
            return std::is_signed_v<value_t> ? script_type_int : script_type_uint;
        } else if constexpr (std::is_floating_point_v<value_t>) {
            return script_type_float;
        } else if constexpr (std::is_same_v<value_t, pcstr> || std::is_same_v<value_t, xstring>) {
            return script_type_string;
        } else if constexpr (std::is_same_v<value_t, vec2i>) {
            return script_type_vec2i;
        } else if constexpr (std::is_same_v<value_t, tile2i>) {
            return script_type_tile;
        } else if constexpr (std::is_same_v<value_t, bvariant> || std::is_same_v<value_t, std::optional<bvariant>>) {
            return script_type_any;
        } else {
            return script_type_unsupported;
        }
    }

    template <typename T>
    static script_type of() {
        return {kind_of<T>(), &typeid(std::decay_t<T>)};
    }

    template <typename T>
    static std::decay_t<T> read(const bvariant& v) {
        using value_t = std::decay_t<T>;
        constexpr e_script_type kind = kind_of<T>();
        if constexpr (kind == script_type_bool) {
            return v.as_bool();
        } else if constexpr (kind == script_type_int) {
            return (value_t)v.as_int32();
        } else if constexpr (kind == script_type_uint) {
            return (value_t)v.as_uint32();
        } else if constexpr (kind == script_type_float) {
            return (value_t)v.as_float();
        } else if constexpr (std::is_same_v<value_t, pcstr>) {
            return v.as_str().empty() ? "" : v.as_str().c_str();
        } else if constexpr (std::is_same_v<value_t, xstring>) {
            return v.as_str();
        } else if constexpr (kind == script_type_vec2i) {
            return v.as_vec2i();
        } else if constexpr (kind == script_type_any) {
            return v;
        } else {
            return v.is_vec2i() ? tile2i(v.as_vec2i().x, v.as_vec2i().y) : v.as_tile2i();
        }
    }

    template <typename T>
    static bvariant write(const T& v) {
        constexpr e_script_type kind = kind_of<T>();
        if constexpr (kind == script_type_int) {
            return bvariant((int32_t)v);
        } else if constexpr (kind == script_type_uint) {
            return bvariant((uint32_t)v);
        } else if constexpr (kind == script_type_float) {
            return bvariant((float)v);
        } else if constexpr (std::is_same_v<T, pcstr>) {
            return bvariant(xstring(v ? v : ""));
        } else if constexpr (std::is_same_v<T, std::optional<bvariant>>) {
            return v.value_or(bvariant());
        } else {
            return bvariant(v);
        }
    }
};

struct script_native {
    using invoke_t = bvariant (*)(const bvariant* args);

    pcstr name;
    invoke_t invoke;
    script_type result;
    std::vector<script_type> args;
    const script_native* next;

    static inline const script_native* tail = nullptr;
    static inline const script_native* test_tail = nullptr;
};

template <typename F>
struct script_signature {
    static constexpr bool supported = false;
};

template <typename R, typename... Args>
struct script_signature<R (*)(Args...)> {
    static constexpr bool supported = script_type::kind_of<R>() != script_type_unsupported
                                      && ((script_type::kind_of<Args>() != script_type_unsupported) && ...);
    static constexpr bool typed
      = script_type::kind_of<R>() != script_type_any && ((script_type::kind_of<Args>() != script_type_any) && ...);

    static script_type result() { return script_type::of<R>(); }
    static std::vector<script_type> args() { return {script_type::of<Args>()...}; }

    template <auto Func>
    static bvariant invoke(const bvariant* values) {
        return invoke_impl<Func>(values, std::index_sequence_for<Args...>{});
    }

private:
    template <auto Func, size_t... I>
    static bvariant invoke_impl([[maybe_unused]] const bvariant* values, std::index_sequence<I...>) {
        if constexpr (std::is_void_v<R>) {
            Func(script_type::read<Args>(values[I])...);
            return {};
        } else {
            return script_type::write<std::decay_t<R>>(Func(script_type::read<Args>(values[I])...));
        }
    }
};

template <auto Func, bool Test>
struct script_native_entry {
    explicit script_native_entry(pcstr name) {
        using signature = script_signature<std::decay_t<decltype(Func)>>;
        static_assert(signature::supported, "a script native takes and returns only the types of script_type");
        const script_native*& list = signature::typed && !Test ? script_native::tail : script_native::test_tail;
        static const script_native native{
          name, &signature::template invoke<Func>, signature::result(), signature::args(), list};
        list = &native;
    }
};

struct script_record_native {
    using invoke_t = bvariant (*)(const bvariant_map& record);

    pcstr name;
    invoke_t invoke;
    const script_record_native* next;

    static inline const script_record_native* tail = nullptr;

    script_record_native(pcstr native_name, invoke_t fn) : name(native_name), invoke(fn), next(tail) { tail = this; }

    template <auto Func>
    static bvariant call(const bvariant_map& record) {
        if constexpr (std::is_void_v<decltype(Func(record))>) {
            Func(record);
            return {};
        } else {
            return script_type::write(Func(record));
        }
    }
};

struct script_field {
    std::string name;
    script_type type;
    void* address;
    bvariant (*read)(const void* address);
    void (*write)(void* address, const bvariant& value);
};

template <typename T>
void script_add_field(std::vector<script_field>& fields, const std::string& name, T* address) {
    constexpr e_script_type kind = script_type::kind_of<T>();
    if constexpr (kind != script_type_unsupported && kind != script_type_any && !std::is_same_v<T, pcstr>) {
        fields.push_back(
          {name, script_type::of<T>(), address, [](const void* from) { return script_type::write<T>(*(const T*)from); },
            [](void* to, const bvariant& value) { *(T*)to = script_type::read<T>(value); }});
    }
}

struct script_object {
    using fields_t = void (*)(std::vector<script_field>& fields);

    pcstr name;
    fields_t add_fields;
    const script_object* next;

    static inline const script_object* tail = nullptr;

    script_object(pcstr object_name, fields_t fn) : name(object_name), add_fields(fn), next(tail) { tail = this; }
};

struct script_event_field {
    pcstr name;
    script_type type;
};

struct script_event {
    using emit_t = void (*)(const bvariant_map& args);

    pcstr name;
    emit_t emit;
    std::vector<script_event_field> fields;
    const script_event* next;

    static inline const script_event* tail = nullptr;

    script_event(pcstr event_name, emit_t emit_fn, std::vector<script_event_field> event_fields)
      : name(event_name), emit(emit_fn), fields(std::move(event_fields)), next(tail) {
        tail = this;
    }
};

// Test-binding files (src/das/test/) define this to true before any include: their natives exist only for tests.
#ifndef ANK_TEST_NATIVES
#define ANK_TEST_NATIVES false
#endif

#define ANK_FUNCTION(func)                                                                                     \
    static const script_native_entry<&func, ANK_TEST_NATIVES> ANK_CONFIG_CC1(script_native_, __LINE__)(#func);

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

#pragma once

#include "core/hvector.h"
#include "core/macro_paste.h"
#include "core/stable_array.h"
#include "core/svector.h"
#include "core/xstring.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <type_traits>
#include <typeinfo>
#include <unordered_map>
#include <vector>

namespace config_reflect {
    enum e_kind : uint8_t { kind_int, kind_uint, kind_float, kind_bool, kind_struct, kind_custom };

    struct struct_info;
    struct container_info;

    struct field_info {
        pcstr name;
        uint32_t offset;
        e_kind kind;
        uint32_t size;
        const struct_info* nested;
        const std::type_info* custom;
        const container_info* container;
    };

    enum e_shape : uint8_t { shape_list, shape_array, shape_map, shape_keyed };

    struct container_info {
        using visit_fn = void(void* context, pcstr key, const void* item);
        using fill_fn = void(void* context, void* row);

        e_shape shape;
        uint32_t size;
        uint32_t align;
        uint32_t capacity;
        field_info item;
        const void* defaults;
        size_t (*count)(const void* container);
        void* (*at)(void* container, size_t index);
        void* (*add)(void* container, pcstr key);
        const void* (*find)(const void* container, pcstr key);
        void (*clear)(void* container);
        void (*each)(const void* container, void* context, visit_fn* visit);
        void* (*place)(void* container, void* context, fill_fn* fill);
    };

    struct struct_info {
        pcstr name;
        uint32_t size;
        uint32_t align;
        std::vector<field_info> fields;
    };

    template <typename T>
    struct reflect {
        static constexpr bool defined = false;
        template <typename R = T>
        static const struct_info* info() {
            return nullptr;
        }
    };

    template <typename F>
    const container_info* container_of();

    template <typename F>
    field_info describe(pcstr name, uint32_t offset) {
        field_info result{name, offset, kind_custom, uint32_t(sizeof(F)), nullptr, &typeid(F), nullptr};
        if constexpr (std::is_same_v<F, bool>) {
            result.kind = kind_bool;
        } else if constexpr (std::is_enum_v<F>) {
            result.kind = std::is_signed_v<std::underlying_type_t<F>> ? kind_int : kind_uint;
        } else if constexpr (std::is_integral_v<F>) {
            result.kind = std::is_signed_v<F> ? kind_int : kind_uint;
        } else if constexpr (std::is_floating_point_v<F>) {
            result.kind = kind_float;
        } else if constexpr (reflect<F>::defined) {
            result.kind = kind_struct;
            result.nested = reflect<F>::template info<>();
        } else {
            result.container = container_of<F>();
        }
        return result;
    }

    template <typename S, typename B, typename F>
    field_info field(pcstr name, F B::* member) {
        alignas(S) static unsigned char storage[sizeof(S)];
        S* object = reinterpret_cast<S*>(storage);
        const auto* address = reinterpret_cast<const unsigned char*>(&(static_cast<B*>(object)->*member));
        return describe<F>(name, uint32_t(address - storage));
    }

    template <typename C, typename T>
    struct container_base {
        using item_t = T;

        static const void* defaults() {
            static const T value = T();
            return &value;
        }
        static size_t count(const void* c) { return ((const C*)c)->size(); }
        static void* at(void* c, size_t index) { return &(*(C*)c)[index]; }
        static const void* find(const void*, pcstr) { return nullptr; }
        static void each(const void* c, void* context, container_info::visit_fn* visit) {
            for (const T& item : *(const C*)c) {
                visit(context, nullptr, &item);
            }
        }
        static void* place(void*, void*, container_info::fill_fn*) { return nullptr; }
    };

    template <typename C, typename T, size_t N>
    struct list_ops : container_base<C, T> {
        static constexpr e_shape shape = shape_list;
        static constexpr size_t capacity = N;

        static void* add(void* c, pcstr) {
            C& list = *(C*)c;
            return list.size() < N ? &list.emplace_back() : nullptr;
        }
        static void clear(void* c) { ((C*)c)->clear(); }
    };

    template <typename F>
    struct container_ops;

    template <typename T, size_t N>
    struct container_ops<svector<T, N>> : list_ops<svector<T, N>, T, N> {};

    template <typename T, size_t N, bool W>
    struct container_ops<hvector<T, N, W>> : list_ops<hvector<T, N, W>, T, N> {};

    template <typename T, size_t N>
    struct container_ops<std::array<T, N>> : container_base<std::array<T, N>, T> {
        static constexpr e_shape shape = shape_array;
        static constexpr size_t capacity = N;

        static void* add(void*, pcstr) { return nullptr; }
        static void clear(void* c) { *(std::array<T, N>*)c = std::array<T, N>(); }
    };

    template <typename T>
    struct container_ops<stable_array<T>> : container_base<stable_array<T>, T> {
        static constexpr e_shape shape = shape_keyed;
        static constexpr size_t capacity = stable_array_max_elements<T>::max_elements;

        static void* add(void*, pcstr) { return nullptr; }
        static void clear(void* c) { ((stable_array<T>*)c)->fill(T()); }
        static void* place(void* c, void* context, container_info::fill_fn* fill) {
            T row = T();
            fill(context, &row);
            const size_t slot = std::hash<T>()(row);
            if (slot >= capacity) {
                return nullptr;
            }
            T& item = (*(stable_array<T>*)c)[slot];
            item = row;
            return &item;
        }
    };

    template <typename T>
    struct container_ops<std::unordered_map<xstring, T>> : container_base<std::unordered_map<xstring, T>, T> {
        using map_t = std::unordered_map<xstring, T>;
        static constexpr e_shape shape = shape_map;
        static constexpr size_t capacity = 0;

        static void* at(void*, size_t) { return nullptr; }
        static void* add(void* c, pcstr key) {
            T& item = (*(map_t*)c)[xstring(key)];
            item = T();
            item.key = xstring(key);
            return &item;
        }
        static const void* find(const void* c, pcstr key) {
            const auto it = ((const map_t*)c)->find(xstring(key));
            return it == ((const map_t*)c)->end() ? nullptr : &it->second;
        }
        static void clear(void* c) { ((map_t*)c)->clear(); }
        static void each(const void* c, void* context, container_info::visit_fn* visit) {
            for (const auto& [key, item] : *(const map_t*)c) {
                visit(context, key.c_str(), &item);
            }
        }
    };

    template <typename F, typename = void>
    struct is_container : std::false_type {};

    template <typename F>
    struct is_container<F, std::void_t<typename container_ops<F>::item_t>> : std::true_type {};

    template <typename F>
    const container_info* container_of() {
        if constexpr (is_container<F>::value) {
            using ops = container_ops<F>;
            static const container_info info{ops::shape, uint32_t(sizeof(F)), uint32_t(alignof(F)),
              uint32_t(ops::capacity), describe<typename ops::item_t>("", 0), ops::defaults(), &ops::count, &ops::at,
              &ops::add, &ops::find, &ops::clear, &ops::each, &ops::place};
            return &info;
        } else {
            return nullptr;
        }
    }
} // namespace config_reflect

#define ANK_REFLECT_FIELD(v1) result.fields.push_back(::config_reflect::field<reflected_t>(#v1, &reflected_t::v1));

#define ANK_CONFIG_STRUCT(Type, ...)                                                                   \
    namespace config_reflect {                                                                         \
        template <>                                                                                    \
        struct reflect<Type> {                                                                         \
            static constexpr bool defined = true;                                                      \
            template <typename R = Type>                                                               \
            static const struct_info* info() {                                                         \
                using reflected_t = R;                                                                 \
                static const struct_info table = [] {                                                  \
                    struct_info result{#Type, uint32_t(sizeof(R)), uint32_t(alignof(R)), {}};          \
                    ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_PASTE(ANK_REFLECT_FIELD, __VA_ARGS__)); \
                    return result;                                                                     \
                }();                                                                                   \
                return &table;                                                                         \
            }                                                                                          \
        };                                                                                             \
    }

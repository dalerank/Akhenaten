#pragma once

#include "core/core.h"
#include "core/typename.h"
#include "core/xstring.h"

#include <string_view>
#include <type_traits>
#include <typeinfo>
#include <utility>

struct token;

namespace config {

    struct ConfigTag {};
    using config_iterator_function_cb = void();
    using ArchiveIterator = FuncLinkedList<config_iterator_function_cb*, ConfigTag>;

    struct type_enum {
        void (*sink)(int id, pcstr name) = nullptr;
        void (*table)(const std::type_info& type, std::string_view cpp_name, int size, bool is_signed,
          const token* values, int count, const token& end)
          = nullptr;

        template <typename T>
        void add(const T& tokens) const {
            if (sink) {
                for (const auto& value : tokens.values) {
                    sink(value.id, value.name);
                }
                sink(tokens.end_token().id, tokens.end_token().name);
            }
            if (table) {
                using enum_t = typename T::value_type;
                table(typeid(enum_t), type_name<enum_t>(), (int)sizeof(enum_t),
                  std::is_signed_v<std::underlying_type_t<enum_t>>, tokens.values.data(), (int)T::N,
                  tokens.end_token());
            }
        }
    };
    using config_iterator_enum_function_cb = void(type_enum);
    using EnumIterator = FuncLinkedList<config_iterator_enum_function_cb*, ConfigTag>;

} // end namespace config

template <typename, typename = void>
struct class_has_init_function : std::false_type {};
template <typename T>
struct class_has_init_function<T, std::void_t<decltype(std::declval<T&>().archive_init())>> : std::true_type {};
template <typename T>
constexpr bool class_has_init_function_v = class_has_init_function<T>::value;

template <typename Type>
inline void call_init_if_exists(Type& value) {
    if constexpr (class_has_init_function_v<Type>) {
        value.archive_init();
    }
}

#define ANK_DECLARE_CONFIG_ITERATOR(func)                                         \
    void func();                                                                  \
    namespace config {                                                            \
        int ANK_CONFIG_PULL_VAR_NAME(func) = 1;                                   \
    }                                                                             \
    static config::ArchiveIterator ANK_CONFIG_CC1(config_handler, __LINE__)(func)

#define ANK_REGISTER_CONFIG_ITERATOR(func)                                         \
    func();                                                                        \
    namespace config {                                                             \
        int ANK_CONFIG_PULL_VAR_NAME(func) = 1;                                    \
    }                                                                              \
    static config::ArchiveIterator ANK_CONFIG_CC1(config_handler, __LINE__)(func); \
    void func()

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

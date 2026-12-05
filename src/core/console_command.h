#pragma once

#include "core/console_io.h"

#include <cstdint>

struct console_command {
    console_command(pcstr name, console_command_fn f);
};

struct console_var_int {
    int value;
    console_var_int(pcstr name, int init);
    int operator()() const { return value; }
};

struct console_ref_int16 {
    int16_t* value;
    console_ref_int16(pcstr name, int16_t& v);
    int operator()() const { return *value; }
};

struct console_ref_uint8 {
    uint8_t* value;
    console_ref_uint8(pcstr name, uint8_t& v);
    int operator()() const { return *value; }
};

struct console_ref_int32 {
    int* value;
    console_ref_int32(pcstr name, int& v);
    int operator()() const { return *value; }
};

struct console_ref_float {
    float* value;
    console_ref_float(pcstr name, float& v);
    float operator()() const { return *value; }
};

struct console_var_bool {
    bool value;
    console_var_bool(pcstr name, bool init);
    bool operator()() const { return value; }
    bool operator!() const { return !value; }
};

struct console_ref_bool {
    bool* value;
    console_ref_bool(pcstr name, bool& var);
    bool operator()() const { return *value; }
};

#define declare_console_command(a, ...) \
    namespace console {                 \
        bool cmd_##a;                   \
    };                                  \
    console_command a(#a, __VA_ARGS__);
#define declare_console_command_p(a)                             \
    namespace console {                                          \
        bool cmd_##a;                                            \
    };                                                           \
    void cmd_##a##_impl(console_args&, console_output&);         \
    console_command a(#a, cmd_##a##_impl);                       \
    void cmd_##a##_impl(console_args& args, console_output& out)
#define declare_console_var_int(a, v) \
    namespace console {               \
        bool var_##a;                 \
    };                                \
    console_var_int a(#a, v);
#define declare_console_ref_int16(a, v) \
    namespace console {                 \
        bool var_##a;                   \
    };                                  \
    console_ref_int16 a(#a, v);
#define declare_console_ref_uint8(a, v) \
    namespace console {                 \
        bool var_##a;                   \
    };                                  \
    console_ref_uint8 a(#a, v);
#define declare_console_ref_int32(a, v) \
    namespace console {                 \
        bool var_##a;                   \
    };                                  \
    console_ref_int32 a(#a, v);
#define declare_console_ref_float(a, v) \
    namespace console {                 \
        bool var_##a;                   \
    };                                  \
    console_ref_float a(#a, v);
#define declare_console_var_bool(a, v) \
    namespace console {                \
        bool var_##a;                  \
    };                                 \
    console_var_bool a(#a, v);
#define declare_console_ref_bool(a, v) \
    namespace console {                \
        bool var_##a;                  \
    };                                 \
    console_ref_bool a(#a, v);

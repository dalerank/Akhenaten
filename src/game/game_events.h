#pragma once 

#include "core/eventbus.h"
#include "core/xstring.h"
#include "core/config_registry.h"
#include "game/game_events_history.h"

#include <type_traits>

struct event_sound_effect {
    int effect;
    pcstr source_file = __builtin_FILE();
    int source_line = __builtin_LINE();
};

// Plays a music/ambient track by its key in app/music.das.
struct event_sound_track {
    xstring track;
    pcstr source_file = __builtin_FILE();
    int source_line = __builtin_LINE();
};

struct event_sound_speech {
    xstring path;
    pcstr source_file = __builtin_FILE();
    int source_line = __builtin_LINE();
};

struct event_sound_figure {
    int figure_id;
    int group;
    int variant;
    pcstr source_file = __builtin_FILE();
    int source_line = __builtin_LINE();
};

struct event_music_update {
    bool force;
};

struct event_screen_resized {
    int width;
    int height;
};

struct event_game_mission_pre_load {};
struct event_game_scripts_was_reloaded {};
struct event_game_exit_requested { int reserved = 0; };
struct event_update_game_tick_timer { uint8_t reserved = 0; };
struct event_sim_time_runs {
    bool runs;
};
struct event_debug_properties_draw_mission_info {
    uint8_t reserved = 0;
};
struct event_report_bug_result { int ok; xstring url; xstring error; };

extern events::typed_queue g_city_events;
extern events::typed_queue g_permanent_events;

namespace events {
    template <typename T, typename = void>
    struct is_immediate : std::false_type {};

    template <typename T>
    struct is_immediate<T, std::enable_if_t<T::immediate>> : std::true_type {};

    template <typename T>
    inline void emit_now(const T& event, pcstr source_file = __builtin_FILE(), int source_line = __builtin_LINE()) {
        g_city_events.directDispatch(event, event);
        g_permanent_events.directDispatch(event, event);
        events_history::log_event(source_file, source_line, event);
    }

    template<typename T>
    inline void emit_at(pcstr source_file, int source_line, const T &event) {
        if constexpr (is_immediate<T>::value) {
            emit_now(event, source_file, source_line);
            return;
        }
        g_city_events.enqueue(event);
        g_permanent_events.enqueue(event);
        events_history::log_event(source_file, source_line, event);
    }

    // __builtin_FILE/LINE as defaults capture the call site (MSVC 2019.8+ / GCC / Clang).
    template<typename T>
    inline void emit(const T &event,
                     pcstr source_file = __builtin_FILE(),
                     int source_line = __builtin_LINE()) {
        emit_at(source_file, source_line, event);
    }

    template<typename T>
    inline void emit_if(const bool expr, const T &event,
                        pcstr source_file = __builtin_FILE(),
                        int source_line = __builtin_LINE()) {
        if (!expr) {
            return;
        }

        emit_at(source_file, source_line, event);
    }

    template<typename T>
    inline void subscribe(T subscriber) {
        if (g_city_events.contains(subscriber)) {
            return;
        }

        g_city_events.subscribe(subscriber);
    }

    template<typename T>
    inline void subscribe_permanent(T subscriber) {
        if (g_permanent_events.contains(subscriber)) {
            return;
        }

        g_permanent_events.subscribe(subscriber);
    }

    template<typename T>
    inline void subscribe_if(bool expr, T subscriber) {
        if (expr) {
            g_city_events.subscribe(subscriber);
        }
    }

    template<typename T>
    inline void unsubscribe(T subscriber) {
        bool removed = g_city_events.unsubscribe(subscriber);
        removed |= g_permanent_events.unsubscribe(subscriber);
        assert(removed && "Event subscriber not found! This is a bug.");
    }

    inline void process() {
        g_city_events.process();
        g_permanent_events.process();
    }

    struct session_subscriber {
        explicit session_subscriber(void (*subscribe)());
    };

    void start_session();
} // namespace events

#define ANK_PERMANENT_CALLBACK_IMPL(event, a, unique_id)                                                                               \
    tmp_register_permanent_callback_ ##event ##unique_id();                                                                            \
    ANK_DECLARE_CONFIG_ITERATOR(register_permanent_callback_ ##event ##unique_id);                                                     \
    void permanent_callback_ ##event ##unique_id(event a);                                                                             \
    void register_permanent_callback_ ##event ##unique_id() { events::subscribe_permanent(permanent_callback_ ##event ##unique_id ); } \
    void permanent_callback_ ##event ##unique_id(event a)

#define ANK_PERMANENT_CALLBACK_HELPER0(event, a, unique_id) ANK_PERMANENT_CALLBACK_IMPL(event, a, unique_id)
#define ANK_PERMANENT_CALLBACK_HELPER1(event, a, unique_id) ANK_PERMANENT_CALLBACK_HELPER0(event, a, ANK_CONFIG_CC1(unique_id, __COUNTER__))

#define ANK_PERMANENT_CALLBACK(event, a) ANK_PERMANENT_CALLBACK_HELPER1(event, a, __LINE__)

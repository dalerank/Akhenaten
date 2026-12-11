#pragma once

#include "graphics/elements/tooltip.h"
#include "core/xfunction.h"

#include <array>

struct window_type {
    xstring id;
    xfunction <void(int)> draw_background;
    xfunction <void(int)> draw_foreground;
    xfunction<void()> handle_input;
    xfunction<void(tooltip_context*)> draw_tooltip;
    bool sim_time_runs = false;
    bool stack_root = false;
    bool city_sounds = false;
    xstring stack_group;
};

constexpr int window_stack_capacity = 6;

struct windows_manager_t {
    using window_stack = std::array<window_type, window_stack_capacity>;

    window_stack stack;
    int depth = 0;
    window_stack shown;
    int shown_depth = 0;
    window_type* current_window = nullptr;
    int underlying_windows_redrawing = 0;
    int busy = 0;
    bool switch_pending = false;
    bool restore_pending = false;

    struct busy_scope {
        busy_scope();
        ~busy_scope();
    };

    void show(const window_type& window);
    void replace_top(const window_type& window);
    void go_back();
    void request_switch(bool restore);
    void switch_shown();
    void drop_above_root();

    void update_input_after();
    void handle_input();
    void handle_tooltip();
    bool window_is(xstring id);
    xstring shown_id_at_depth(int depth_below_top) const;
};

extern windows_manager_t g_window_manager;

void window_draw();

void window_draw_underlying_window(int);

void window_show(const window_type* window);

void window_replace_top(const window_type* window);

xstring window_get_id(void);

// Window `depth` steps below the top of the queue (0 = top); empty past the queue.
xstring window_get_id_at_depth(int depth);

void window_go_back(void);

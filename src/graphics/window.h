#pragma once

#include "graphics/elements/tooltip.h"
#include "input/hotkey.h"
#include "input/mouse.h"
#include "core/xfunction.h"

#include <array>

struct window_type {
    xstring id;
    xfunction <void(int)> draw_background;
    xfunction <void(int)> draw_foreground;
    xfunction <void(const mouse*, const hotkeys*)> handle_input;
    xfunction<void(tooltip_context*)> draw_tooltip;
    bool sim_time_runs = false;
    bool stack_root = false;
    bool city_sounds = false;
};

constexpr int window_stack_capacity = 6;

struct windows_manager_t {
    std::array<window_type, window_stack_capacity> window_queue;
    int queue_index;
    int depth;
    window_type *current_window;
    int underlying_windows_redrawing;

    int index_at_depth(int depth_below_top) const;
    void update_input_after();
    void handle_input(const mouse *m, const hotkeys *h);
    void handle_tooltip(const mouse *m);
    bool window_is(xstring id);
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

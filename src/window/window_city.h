#pragma once

#include "window/autoconfig_window.h"

struct tooltip_context;

struct window_city : public autoconfig_window_t<window_city> {
    window_city();

    virtual int handle_mouse() override;
    virtual int get_tooltip_text() override { return 0; }
    virtual void draw_foreground(UiFlags flags) override;
    void draw_background(int flags) override;
    void draw_tooltip(tooltip_context* c) override;
    void archive_load(archive arch) override;
    void set_stack_flags();

    void init_city();
    void handle_input();

    static window_city &instance();
    static void show();
    void draw_paused_panel();
    void draw_all();
};

extern bool city_has_loaded;

bool window_is_city_view();
bool is_in_construction_buttons_region(vec2i pt);

void window_city_draw_all();
void window_city_draw_panels();
void window_city_draw();
void window_city_draw_time_left_panel();
void window_city_show();

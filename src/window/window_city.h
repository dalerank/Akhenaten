#pragma once

#include "window/autoconfig_window.h"

struct tooltip_context;

struct window_city : public autoconfig_window_t<window_city> {
    window_city();

    virtual void draw_foreground(UiFlags flags) override;
    void draw_background(int flags) override;
    void draw_tooltip(tooltip_context* c) override;
    void setup(const ui::window_params& p) override;
    void set_stack_flags();

    void init_city();
    void handle_input() override;

    static window_city &instance();
    static void show();
    void draw_paused_panel();
    void draw_all();

private:
    static void button_cancel_construction();
    static void button_confirm_construction();
    static int construction_button_at(vec2i pt);
    static void draw_construction_buttons();
    static bool handle_construction_buttons();
};

extern bool city_has_loaded;

bool window_is_city_view();
bool is_in_construction_buttons_region(vec2i pt);

void window_city_draw_all();
void window_city_draw_panels();
void window_city_draw();
void window_city_draw_time_left_panel();
void window_city_show();

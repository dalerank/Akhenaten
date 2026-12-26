#pragma once

#include "window/autoconfig_window.h"
#include "core/speed.h"

namespace ui {

    struct slide_params {
        int deceleration_offset_x = 0;
        int acceleration_millis = 0;
        int speed_x = 0;
    };

    struct sidebar_layout {
        image_desc extra_block;
        image_desc relief_block;
        int extra_block_x = 0;
        int width = 0;
        slide_params slide;
    };

struct slide_driver {
    enum e_slide_mode {
        e_slide_none = 0,
        e_slide_collapse = 1,
        e_slide_expand = 2,
    };

    e_slide_mode slide_mode = e_slide_none;
    speed_type slide_speed;
    int position = 0;

    void start(e_slide_mode mode, const slide_params& params);
    void update(int& x_offset, const sidebar_layout& layout, std::function<void()> callback);
};

struct sidebar_window_expanded_t : public autoconfig_window {
    int focus_tooltip_text_id;
    int x_offset;

    slide_driver slider;

    // dynamic
    int opened_menu;
    vec2i extra_block_size;

    void draw_background(int flags) override {}
    virtual void ui_draw_foreground(UiFlags flags) override;
    virtual void ui_draw_extra(UiFlags flags);
    virtual void ui_draw_relief(UiFlags flags);
    virtual xstring section() const override { return "sidebar_window_expanded"; }

    virtual void setup(const ui::window_params& p) override;
    virtual void init() override;

    void subscribe_events();

    void expand();
    void collapse();

    sidebar_window_expanded_t() : autoconfig_window("sidebar_window_expanded") {}
};

struct sidebar_window_collapsed_t : public autoconfig_window {
    int focus_tooltip_text_id;
    int x_offset;

    slide_driver slider;

    // dynamic
    vec2i extra_block_size;

    void draw_background(int flags) override {}
    virtual void ui_draw_foreground(UiFlags flags) override;
    virtual xstring section() const override { return "sidebar_window_collapsed"; }

    virtual void setup(const ui::window_params& p) override;
    virtual void init() override;

    sidebar_window_collapsed_t() : autoconfig_window("sidebar_window_collapsed") {}

    void refresh_build_menu_buttons();
    void expand();
    void collapse();
};

} // namespace ui

void widget_sidebar_city_init();
int widget_sidebar_city_offset_x();
int widget_sidebar_city_offset_max();
int widget_sidebar_city_collapsed_max();
int widget_sidebar_city_expanded_max();
int widget_sidebar_set_type(int id);
void widget_sidebar_expanded_collapse();

void widget_sidebar_city_draw_foreground();
void widget_sidebar_city_draw_foreground_military();

int widget_sidebar_city_handle_mouse();
int widget_sidebar_city_handle_mouse_build_menu();

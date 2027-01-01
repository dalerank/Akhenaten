#pragma once

#include "core/point.h"
#include "city/city.h"
#include "core/variant.h"
#include "city/object_info.h"
#include "graphics/elements/ui.h"

#include <memory>
#include <vector>

struct tooltip_context;

struct event_show_tile_info { tile2i tile; bool avoid_mouse; pcstr source_location; };
struct event_update_tile_info { bool avoid_mouse; };

struct common_info_window : public ui::widget {
    virtual xstring section() const override { return {}; }
    virtual xstring get_section() const override {
        const xstring s = section();
        return !s.empty() ? s : section_name;
    }
    virtual bool check(object_info& c) { return false; }
    virtual vec2i bgsize() const;
    virtual void window_info_background(object_info& c);
    virtual void window_info_foreground(object_info& c);
    virtual int window_info_handle_mouse(object_info& c) { return 0; }
    virtual textid get_tooltip(object_info &c) { return {0, 0}; }
    virtual void setup(const ui::window_params& p) override;
    virtual void init(object_info &c);
    virtual void update(object_info &c) {}
    static object_info& get_object_info();

    void draw_tooltip(tooltip_context *c);

    svector<xstring, 8> open_sounds;

    static void register_handlers();
};

struct figure_info_window;
struct building_info_window;
struct window_base;

struct info_windows_t {
    using handlers_t = std::vector<common_info_window*>;

    handlers_t building_handlers;
    handlers_t batalion_handlers;
    handlers_t figure_handlers;
    handlers_t terrain_handlers;
    object_info object;
    std::unique_ptr<figure_info_window> figure_common;
    std::unique_ptr<building_info_window> building_common;
    std::unique_ptr<common_info_window> empty;
    std::unique_ptr<window_base> window;

    info_windows_t();
    ~info_windows_t();

    void register_handler(handlers_t& handlers, common_info_window* handler);
    void register_building(common_info_window* handler);
    void register_batalion(common_info_window* handler);
    void register_figure(common_info_window* handler);
    void register_terrain(common_info_window* handler);
    void unregister(common_info_window* handler);

    void load_configs();
    void find_handler(object_info& context);
    void update(bool avoid_mouse);
    void init(tile2i tile, bool avoid_mouse, bool with_sound = true);
    void show(tile2i tile, bool avoid_mouse, bool with_sound = true);
};

info_windows_t& info_windows();
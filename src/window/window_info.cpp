#include "window_info.h"
#include "game/game_events.h"

#include "building/building.h"
#include "building/building_pyramid_entry_tile.h"
#include "city/city.h"
#include "city/city_figures.h"
#include "city/city_fog_of_war.h"
#include "city/city_resource.h"
#include "overlays/city_overlay.h"
#include "core/calc.h"
#include "das/das_vm.h"
#include "figure/figure.h"
#include "graphics/font.h"
#include "graphics/image.h"
#include "grid/tile_pixels.h"
#include "graphics/screen.h"
#include "graphics/text.h"
#include "graphics/view/view.h"
#include "graphics/view/lookup.h"
#include "graphics/window.h"
#include "grid/canals.h"
#include "grid/building.h"
#include "grid/figure.h"
#include "grid/grid.h"
#include "grid/image.h"
#include "core/point.h"
#include "grid/property.h"
#include "grid/road_access.h"
#include "grid/sprite.h"
#include "grid/terrain.h"
#include "game/animation_timers.h"
#include "input/input.h"
#include "window/window_advisors.h"
#include "window/autoconfig_window.h"
#include "graphics/elements/ui_event.h"
#include "graphics/elements/ui_params.h"
#include "window/building/common.h"
#include "window/building/figures.h"
#include "window/window_building_info.h"
#include "window/window_figure_info.h"
#include "window/window_city.h"
#include "widget/widget_sidebar.h"
#include "game/localization.h"
#include "core/log.h"
#include "core/xvalue.h"
#include "core/config_reflect.h"
#include "core/config_registry.h"
#include "graphics/elements/tooltip.h"

#include <algorithm>
#include <functional>
#include <utility>
#include <mutex>

struct empty_info_window : public common_info_window {
    virtual void window_info_background(object_info &c) override {
        //outer_panel_draw(c.offset, c.bgsize.x, c.bgsize.y);
        ui::text_centered_abs(ui::str(70, 0), {c.offset.x, c.offset.y + 10}, 16 * c.bgsize.x,
          FONT_LARGE_BLACK_ON_LIGHT);
    }
};

struct window_building_info : window_base {
    window_building_info() { id = "window_building_info"; }

    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
    void draw_tooltip(tooltip_context* c) override;
};

info_windows_t::info_windows_t()
  : empty(std::make_unique<empty_info_window>()), window(std::make_unique<window_building_info>()) {
}

info_windows_t::~info_windows_t() = default;

info_windows_t& info_windows() {
    return xvalue<info_windows_t>::ref();
}

void ANK_REGISTER_CONFIG_ITERATOR(config_load_info_window) {
    info_windows().load_configs();
}

void info_windows_t::load_configs() {
    if (!figure_common) {
        figure_common = std::make_unique<figure_info_window>();
        building_common = std::make_unique<building_info_window>();
    }

    building_common->load("building_info_window");
    empty->load("empty_info_window");
    figure_common->load("figure_info_window");

    for (handlers_t* handlers : {&building_handlers, &batalion_handlers, &figure_handlers, &terrain_handlers}) {
        for (auto &handler : *handlers) {
            const xstring section = handler->section();
            if (!section.empty()) {
                handler->load(section);
            }
        }
    }

    if (object.ui && window_manager().window_is("window_building_info")) {
        show(tile2i(object.grid_offset), true, object.terrain_type == terrain_info_none);
    }
}

struct info_window_rules_t {
    svector<e_figure_type, 16> hidden_figures;
};
ANK_CONFIG_STRUCT(info_window_rules_t, hidden_figures)

info_window_rules_t DAS_CONFIG_TABLE(info_window_rules);

void object_info::fill_figures_info(tile2i center) {
    figure_selected_index = 0;
    figure_ids.clear();
    vec2i center_pos = camera().lookup_tile_to_pixel(center) + vec2i{HALF_TILE_WIDTH_PIXELS, HALF_TILE_HEIGHT_PIXELS};

    grid_tiles tiles = map_grid_get_tiles(center.shifted(-1, -1), center.shifted(1, 1));
    svector<figure*, 32> possible_figures;
    for (const auto& tile : tiles) {
        int figure_id = map_figure_id_get(tile);
        while (figure_id > 0 && !possible_figures.full()) {
            figure* f = ::figure_get(figure_id);
            const auto& hidden = info_window_rules.hidden_figures;
            const bool valid_figure = std::find(hidden.begin(), hidden.end(), f->type) == hidden.end();
            const bool is_alive = f->state != FIGURE_STATE_DEAD && f->action_state != FIGURE_ACTION_149_CORPSE;
            const bool in_radius = center_pos.dist(map_figure_draw_state(f->id).main_pos) < figure_search_radius;
            if (is_alive && valid_figure && in_radius && city_fog_of_war().figure_seen(*f)) {
                possible_figures.push_back(f);
            }
            figure_id = (figure_id != f->next_figure) ? f->next_figure : 0;
        }

        if (possible_figures.full()) {
            break;
        }
    }

    std::sort(possible_figures.begin(), possible_figures.end(), [&](const figure* lhs, const figure* rhs) {
        float lhsa_sq = center_pos.dist_sq(map_figure_draw_state(lhs->id).main_pos);
        float rhsa_sq = center_pos.dist_sq(map_figure_draw_state(rhs->id).main_pos);
        return lhsa_sq < rhsa_sq;
    });

    for (int i = 0, size = std::min<int>(figure_ids.capacity(), static_cast<int>(possible_figures.size())); i < size;
      ++i) {
        figure_ids.push_back(possible_figures[i]->id);
    }
}

void object_info::reset(tile2i tile) {
    grid_offset = tile.grid_offset();
    can_play_sound = true;
    go_to_advisor_first = ADVISOR_NONE;
    go_to_advisor_left_a = ADVISOR_NONE;
    go_to_advisor_left_b = ADVISOR_NONE;
    bid = pyramid_entry_tiles().monument_at(map_building_at(tile));
    terrain_type = terrain_info_none;
    help_id = 0;
    help_link = {};
}

figure *object_info::figure_get() {
    int figure_id = figure_ids[figure_selected_index];
    return ::figure_get(figure_id);
}

building *object_info::building_get() {
    return ::building_get(bid);
}

void info_windows_t::find_handler(object_info& context) {
    context.ui = nullptr;
    auto find_in = [&context](const handlers_t& handlers) {
        if (context.ui) {
            return;
        }

        for (auto &handler : handlers) {
            if (handler->check(context)) {
                context.ui = handler;
                break;
            }
        }
    };

    if (!context.figure_ids.empty()) {
        find_in(batalion_handlers);
    }

    if (!context.ui && !context.figure_ids.empty()) {
        find_in(figure_handlers);
        if (!context.ui) {
            context.ui = figure_common.get();
        }
    }
    find_in(building_handlers);

    int building_id = pyramid_entry_tiles().monument_at(map_building_at(context.grid_offset));
    if (!context.ui && building_id) {
        context.ui = building_common.get();
        context.bid = building_id;
    }

    if (!context.ui) {
        const bvariant kind = das_vm().script_call("terrain_info_kind",
          {bvariant(tile2i(context.grid_offset)), bvariant(context.bid != 0)});
        context.terrain_type = (terrain_info_type)kind.int32_or_def(terrain_info_empty);
        find_in(terrain_handlers);
    }

    if (!context.ui) {
        context.ui = empty.get();
    }
}

void info_windows_t::update(bool avoid_mouse) {
    auto& context = object;

    find_handler(context);
    context.ui->init(context);
    context.ui->update(context);

    // dialog size
    context.bgsize = context.ui->bgsize();

    if (avoid_mouse) {
        return;
    }

    // dialog placement
    context.offset = window_building_set_possible_position(input::mouse_pos(), context.bgsize);
}

void info_windows_t::init(tile2i tile, bool avoid_mouse, bool with_sound) {
    object.reset(tile);
    object.can_play_sound = with_sound;
    object.fill_figures_info(tile);

    city_resource().determine_available();

    update(avoid_mouse);
}

void info_windows_t::show(tile2i tile, bool avoid_mouse, bool with_sound) {
    init(tile, avoid_mouse, with_sound);
    window_manager().show(window->stack_ref());
}

void window_building_info::draw_background(int) {
    auto& context = info_windows().object;

    animation_timers().enabled = false;
    window_city_draw_panels();
    window_city::instance().draw_top_menu();
    window_city_draw();
    widget_sidebar_city_draw_foreground();
    context.ui->window_info_background(context);
}

void window_building_info::draw_foreground(int) {
    auto& context = info_windows().object;
    auto& ui = *context.ui;

    ui.begin_widget(context.offset);
    ui.window_info_foreground(context);
    ui.end_widget();
}

void window_building_info::handle_input() {
    auto& context = info_windows().object;
    auto& ui = *context.ui;

    bool button_id = context.ui->window_info_handle_mouse(context);

    if (!button_id) {
        ui.begin_widget(context.offset);
        button_id = ui::handle_input();
        ui.end_widget();
    }

    if (!button_id && input_go_back_requested()) {
        context.reset(tile2i::invalid);
        window_city_show();
    }
}

void window_building_info::draw_tooltip(tooltip_context* c) {
    auto& context = info_windows().object;
    if (context.ui) {
        context.ui->draw_tooltip(c);
    }
}

void info_windows_t::register_handler(handlers_t& handlers, common_info_window* handler) {
    if (std::find(handlers.begin(), handlers.end(), handler) == handlers.end()) {
        handlers.push_back(handler);
    }
}

void info_windows_t::register_building(common_info_window* handler) {
    register_handler(building_handlers, handler);
}

void info_windows_t::register_batalion(common_info_window* handler) {
    register_handler(batalion_handlers, handler);
}

void info_windows_t::register_figure(common_info_window* handler) {
    register_handler(figure_handlers, handler);
}

void info_windows_t::register_terrain(common_info_window* handler) {
    register_handler(terrain_handlers, handler);
}

void info_windows_t::unregister(common_info_window* handler) {
    for (handlers_t* handlers : {&building_handlers, &batalion_handlers, &figure_handlers, &terrain_handlers}) {
        handlers->erase(std::remove(handlers->begin(), handlers->end(), handler), handlers->end());
    }
}

vec2i common_info_window::bgsize() const {
    vec2i bgsize = ui["background"].pxsize() / 16;
    return bgsize;
}

void common_info_window::window_info_background(object_info &c) {
    ui.event(window_info{c.offset}, __func__);
}

void common_info_window::window_info_foreground(object_info &c) {
    ui.draw();
}

void common_info_window::register_handlers() {
    events::subscribe([](event_show_tile_info ev) { info_windows().show(ev.tile, ev.avoid_mouse); });

    events::subscribe([](event_update_tile_info ev) { info_windows().update(true); });
}
static events::session_subscriber g_info_window_session(&common_info_window::register_handlers);

object_info &common_info_window::get_object_info() {
    return info_windows().object;
}

void common_info_window::setup(const ui::window_params& p) {
    widget::setup(p);
    open_sounds = p.open_sounds;
}

void common_info_window::init(object_info &c) {
}

void common_info_window::draw_tooltip(tooltip_context *c) {
    textid tx = get_tooltip(info_windows().object);
    pcstr tooltip = tx.valid() ? (pcstr)localization().get_string(tx) : nullptr;
    if (tooltip && *tooltip) {
        c->text = tooltip;
        return;
    }
    // Element tooltips (e.g. workers_img) set via ui::set_tooltip during draw.
    const tooltip_context& uitooltip = ui::get_tooltip();
    if (!!uitooltip.text) {
        c->text = uitooltip.text;
    }
}

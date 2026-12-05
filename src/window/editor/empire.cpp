#include "empire.h"

#include "empire/empire.h"
#include "empire/empire_city.h"
#include "empire/empire_map.h"
#include "empire/empire_object.h"
#include "empire/trade_route.h"
#include "empire/type.h"
#include "graphics/image.h"
#include "graphics/graphics.h"
#include "graphics/elements/arrow_button.h"
#include "graphics/elements/ui.h"
#include "graphics/elements/generic_button.h"
#include "graphics/elements/lang_text.h"
#include "graphics/image_groups.h"
#include "graphics/screen.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "input/input.h"
#include "input/scroll.h"
#include "scenario/editor.h"
#include "scenario/empire.h"
#include "window/editor/allowed_buildings.h"
#include "window/editor/window_editor.h"
#include "game/game_events.h"
#include "graphics/render_device.h"

const static int EMPIRE_WIDTH = 1200 + 32;
const static int EMPIRE_HEIGHT = 1600 + 136 + 20;

static void button_change_empire(int is_up, int param2);
static void button_ok(int param1, int param2);

static arrow_button arrow_buttons_empire[] = {
    {8, 48, 17, 24, button_change_empire, 1, 0}, {32, 48, 15, 24, button_change_empire, 0, 0}
};
static generic_button generic_button_ok[] = {
    {84, 48, 100, 24, button_ok, button_none, 0, 0}
};

struct window_empire_t {
    vec2i p_min;
    vec2i p_max;
    vec2i draw_offset;
    int focus_button_id;
    int is_scrolling;
    int finished_scroll;
    int show_battle_objects;
};

window_empire_t g_window_empire;

static void init() {
    auto &data = g_window_empire;
    data.focus_button_id = 0;

    events::subscribe([] (event_editor_toggle_battle_info ev) {
        auto &data = g_window_empire;
        data.show_battle_objects = !data.show_battle_objects;
    });
}

static int map_viewport_width() {
    auto &data = g_window_empire;
    return (data.p_max - data.p_min).x - 32;
}

static int map_viewport_height() {
    auto &data = g_window_empire;
    return (data.p_max - data.p_min).y - 136;
}

static vec2i map_viewport_psize() {
    auto &data = g_window_empire;
    return (data.p_max - data.p_min);
}

static void draw_paneling() {
    auto& data = g_window_empire;
    int image_base = image_id_from_group(GROUP_EDITOR_EMPIRE_PANELS);
    // bottom panel background
    ui::push(ui::cmd_t::clip_set, ui::opt::Pos{data.p_min}, ui::opt::Size{map_viewport_psize()});
    for (int x = data.p_min.x; x < data.p_max.x; x += 70) {
        ui::eimage(image_base + 3, vec2i{x, data.p_max.y - 120});
        ui::eimage(image_base + 3, vec2i{x, data.p_max.y - 80});
        ui::eimage(image_base + 3, vec2i{x, data.p_max.y - 40});
    }

    // horizontal bar borders
    for (int x = data.p_min.x; x < data.p_max.x; x += 86) {
        ui::eimage(image_base + 1, vec2i{x, data.p_min.y});
        ui::eimage(image_base + 1, vec2i{x, data.p_max.y - 120});
        ui::eimage(image_base + 1, vec2i{x, data.p_max.y - 16});
    }

    // vertical bar borders
    for (int y = data.p_min.y + 16; y < data.p_max.y; y += 86) {
        ui::eimage(image_base, vec2i{data.p_min.x, y});
        ui::eimage(image_base, vec2i{data.p_max.x - 16, y});
    }

    // crossbars
    ui::eimage(image_base + 2, vec2i{data.p_min.x, data.p_min.x});
    ui::eimage(image_base + 2, vec2i{data.p_min.x, data.p_max.x - 120});
    ui::eimage(image_base + 2, vec2i{data.p_min.x, data.p_max.x - 16});
    ui::eimage(image_base + 2, vec2i{data.p_max.x - 16, data.p_min.y});
    ui::eimage(image_base + 2, vec2i{data.p_max.x - 16, data.p_max.y - 120});
    ui::eimage(image_base + 2, vec2i{data.p_max.x - 16, data.p_max.y - 16});

    ui::push(ui::cmd_t::clip_reset);
}

static void draw_background(int) {
    auto &data = g_window_empire;

    int s_width = screen_width();
    int s_height = screen_height();
    data.p_min.x = s_width <= EMPIRE_WIDTH ? 0 : (s_width - EMPIRE_WIDTH) / 2;
    data.p_max.x = s_width <= EMPIRE_WIDTH ? s_width : data.p_min.x + EMPIRE_WIDTH;
    data.p_min.y = s_height <= EMPIRE_HEIGHT ? 0 : (s_height - EMPIRE_HEIGHT) / 2;
    data.p_max.y = s_height <= EMPIRE_HEIGHT ? s_height : data.p_min.y + EMPIRE_HEIGHT;

    if (data.p_min.x || data.p_min.y) {
        g_render.clear_screen();
    }

    draw_paneling();
}

static void draw_shadowed_number(int value, int x, int y, color color) {
    return;
    //    text_draw_number_colored(value, '@', " ", x + 1, y - 1, FONT_SMALL_PLAIN, COLOR_BLACK);
    //    text_draw_number_colored(value, '@', " ", x, y, FONT_SMALL_PLAIN, color);
}

static void draw_empire_object(int object_index, const empire_object &obj) {
    auto& data = g_window_empire;
    vec2i pos = obj.pos;
    int image_id = obj.image_id;

    if (!data.show_battle_objects
        && (obj.type == EMPIRE_OBJECT_BATTLE_ICON || obj.type == EMPIRE_OBJECT_KINGDOME_ARMY || obj.type == EMPIRE_OBJECT_ENEMY_ARMY)) {
        return;
    }

    if (obj.type == EMPIRE_OBJECT_CITY) {
        int city_id = empire().get_city_for_object(object_index);
        const empire_city* city = empire().city(city_id);
        const int typed_id = city ? empire_city_images.image_id(city->type, false) : 0;
        if (typed_id > 0) {
            image_id = typed_id;
        } else if (city && (city->type == EMPIRE_CITY_EGYPTIAN || city->type == EMPIRE_CITY_FOREIGN)) {
            image_id = image_id_from_group(GROUP_EDITOR_EMPIRE_FOREIGN_CITY);
        }
    } else if (obj.type == EMPIRE_OBJECT_BATTLE_ICON) {
        draw_shadowed_number(obj.invasion_path_id, data.draw_offset.x + pos.x - 9, data.draw_offset.y + pos.y - 9, COLOR_WHITE);
        draw_shadowed_number(obj.invasion_years, data.draw_offset.x + pos.x + 15, data.draw_offset.y + pos.y - 9, COLOR_FONT_RED);
    } else if (obj.type == EMPIRE_OBJECT_KINGDOME_ARMY || obj.type == EMPIRE_OBJECT_ENEMY_ARMY) {
        draw_shadowed_number(obj.distant_battle_travel_months, data.draw_offset.x + pos.x + 7, data.draw_offset.y + pos.y - 9, obj.type == EMPIRE_OBJECT_KINGDOME_ARMY ? COLOR_WHITE : COLOR_FONT_RED);
    }
    ui::eimage(image_id, vec2i{data.draw_offset.x + pos.x, data.draw_offset.y + pos.y});
    const image_t* img = image_get(image_id);
    if (img && img->animation.speed_id) {
        int new_animation = empire().update_animation(object_index, obj, image_id);
        ui::eimage(image_id + new_animation, data.draw_offset + pos + img->animation.sprite_offset);
    }
}

static void window_editor_draw_map() {
    auto& data = g_window_empire;
    int viewport_width = map_viewport_width();
    int viewport_height = map_viewport_height();
    ui::push(ui::cmd_t::clip_set, ui::opt::Pos{vec2i{data.p_min.x + 16, data.p_min.y + 16}},
      ui::opt::Size{vec2i{viewport_width, viewport_height}});

    empire_map().set_viewport(vec2i(viewport_width, viewport_height));

    data.draw_offset.x = data.p_min.x + 16;
    data.draw_offset.y = data.p_min.y + 16;
    data.draw_offset = empire_map().adjust_scroll(data.draw_offset);
    ui::eimage(image_id_from_group(GROUP_EDITOR_EMPIRE_MAP), data.draw_offset);

    empire().foreach_object([](int object_index, const empire_object& obj) { draw_empire_object(object_index, obj); });

    ui::push(ui::cmd_t::clip_reset);
}

static void push_inset_rect(vec2i start, vec2i size) {
    const vec2i end = start + size - vec2i{1, 1};
    ui::push(ui::cmd_t::line, ui::opt::Pos{start}, ui::opt::Size{vec2i{end.x, start.y}},
      ui::opt::TextColor{COLOR_INSET_DARK});
    ui::push(ui::cmd_t::line, ui::opt::Pos{vec2i{end.x, start.y}}, ui::opt::Size{end},
      ui::opt::TextColor{COLOR_INSET_LIGHT});
    ui::push(ui::cmd_t::line, ui::opt::Pos{vec2i{start.x, end.y}}, ui::opt::Size{end},
      ui::opt::TextColor{COLOR_INSET_LIGHT});
    ui::push(ui::cmd_t::line, ui::opt::Pos{start}, ui::opt::Size{vec2i{start.x, end.y}},
      ui::opt::TextColor{COLOR_INSET_DARK});
}

static void draw_resource(int resource, int trade_max, int x_offset, int y_offset) {
    push_inset_rect(vec2i{x_offset, y_offset}, vec2i{26, 26});
    int image_id = resource + image_id_from_group(GROUP_EDITOR_EMPIRE_RESOURCES);
    int resource_offset = resource_image_offset(resource, RESOURCE_IMAGE_ICON);
    ui::eimage(image_id + resource_offset, vec2i{x_offset + 1, y_offset + 1});
    switch (trade_max) {
    case 15:
        ui::eimage(image_id_from_group(GROUP_EDITOR_TRADE_AMOUNT), vec2i{x_offset + 21, y_offset - 1});
        break;
    case 25:
        ui::eimage(image_id_from_group(GROUP_EDITOR_TRADE_AMOUNT) + 1, vec2i{x_offset + 17, y_offset - 1});
        break;
    case 40:
        ui::eimage(image_id_from_group(GROUP_EDITOR_TRADE_AMOUNT) + 2, vec2i{x_offset + 13, y_offset - 1});
        break;
    }
}

static void draw_city_info(const empire_city* city) {
    auto &data = g_window_empire;
    int x_offset = data.p_min.x + 28;
    int y_offset = data.p_max.y - 85;

    int width = ui::text(ui::str(21, city->name_id), {x_offset, y_offset}, FONT_NORMAL_WHITE_ON_DARK);

    switch (city->type) {
    case EMPIRE_CITY_OURS:
    case EMPIRE_CITY_FOREIGN_TRADING:
        ui::label(47, 12, {x_offset + 20 + width, y_offset}, FONT_NORMAL_BLACK_ON_DARK);
        break;

    case EMPIRE_CITY_EGYPTIAN_TRADING:
    case EMPIRE_CITY_EGYPTIAN:
    case EMPIRE_CITY_FOREIGN:
        ui::label(47, 0, {x_offset + 20 + width, y_offset}, FONT_NORMAL_BLACK_ON_DARK);
        break;

    case EMPIRE_CITY_PHARAOH_TRADING: {
        width += ui::text(ui::str(47, 1), {x_offset + 20 + width, y_offset}, FONT_NORMAL_BLACK_ON_DARK);
        int resource_x_offset = x_offset + 30 + width;
        for (e_resource r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
            if (empire().city_sells_resource(city->empire_object_id, r, false)) {
                draw_resource(r, 0, resource_x_offset, y_offset - 9);
                resource_x_offset += 32;
            }
        }
        break;
    }
    case EMPIRE_CITY_PHARAOH: {
        width += ui::text(ui::str(47, 5), {x_offset + 20 + width, y_offset}, FONT_NORMAL_BLACK_ON_DARK);
        int resource_x_offset = x_offset + 30 + width;
        for (const auto &r: resource_list::all) {
            if (empire().city_sells_resource(city->empire_object_id, r.type, false)) {
                int limit = city->get_route().limit(r.type);
                draw_resource(r.type, limit, resource_x_offset, y_offset - 9);
                resource_x_offset += 32;
            }
        }
        resource_x_offset += 50;
        resource_x_offset += ui::text(ui::str(47, 4), {resource_x_offset, y_offset}, FONT_NORMAL_BLACK_ON_DARK);
        resource_x_offset += 10;
        for (const auto &r: resource_list::all) {
            if (empire().city_buys_resource(city->empire_object_id, r.type, false)) {
                int limit = city->get_route().limit(r.type);
                draw_resource(r.type, limit, resource_x_offset, y_offset - 9);
                resource_x_offset += 32;
            }
        }
        break;
    }
    }
}

static void draw_panel_buttons(const empire_city* city) {
    auto &data = g_window_empire;
    arrow_buttons_draw(/*{data.p_min.x + 20, data.p_max.y - 100},*/ arrow_buttons_empire, 2);

    if (city)
        draw_city_info(city);
    else {
        ui::label(150, scenario_empire_id(), {data.p_min.x, data.p_max.y - 85}, FONT_NORMAL_BLACK_ON_DARK,
          UiFlags_AlignCentered, data.p_max.x - data.p_min.x);
    }
    ui::label(151, scenario_empire_id(), {data.p_min.x + 220, data.p_max.y - 45}, FONT_NORMAL_BLACK_ON_DARK);

    ui::button_border({data.p_min.x + 104, data.p_max.y - 52}, {100, 24}, data.focus_button_id == 1 ? 1 : 0);
    ui::label(44, 7, {data.p_min.x + 104, data.p_max.y - 45}, FONT_NORMAL_BLACK_ON_DARK, UiFlags_AlignCentered, 100);
}

static void draw_foreground(int) {
    editor_check_zoo_resources();
    window_editor_draw_map();

    const empire_city* city = nullptr;
    int selected_object = empire_map().selected_object();
    if (selected_object) {
        const empire_object* object = empire().get_object(selected_object - 1);
        if (object && object->type == EMPIRE_OBJECT_CITY) {
            city = empire().city(empire().get_city_for_object(selected_object - 1));
        }
    }
    draw_panel_buttons(city);
}

static int is_outside_map(int x, int y) {
    auto &data = g_window_empire;
    return (x < data.p_min.x + 16 || x >= data.p_max.x - 16 || y < data.p_min.y + 16 || y >= data.p_max.y - 120);
}

static void determine_selected_object(const mouse* m) {
    auto &data = g_window_empire;
    if (!m->left.went_up || data.finished_scroll || is_outside_map(m->x, m->y)) {
        data.finished_scroll = 0;
        return;
    }
    empire_map().select_object(vec2i{m->x - data.p_min.x - 16, m->y - data.p_min.y - 16});
}

static void handle_input(const mouse* m, const hotkeys* h) {
    auto &data = g_window_empire;
    vec2i position = scroll_state().get_delta(m, scroll_t::type::empire);
    if (position.x || position.y) {
        empire_map().scroll_map(position);
    }

    if (m->is_touch) {
        const touch_t* t = touch_input().earliest();
        if (!is_outside_map(t->current_point.x, t->current_point.y)) {
            if (t->has_started) {
                data.is_scrolling = 1;
                scroll_state().drag_start(scroll_t::drag_source::touch);
            }
        }
        if (t->has_ended) {
            data.is_scrolling = 0;
            data.finished_scroll = !t->was_click();
            scroll_state().drag_end();
        }
    }
    data.focus_button_id = 0;
    if (!arrow_buttons_handle_mouse(m, /*{data.p_min.x + 20, data.p_max.y - 100},*/ arrow_buttons_empire, 2, 0)) {
        if (!generic_buttons_handle_mouse(m, {data.p_min.x + 20, data.p_max.y - 100}, generic_button_ok, 1, &data.focus_button_id, nullptr)) {
            determine_selected_object(m);
            if (!empire_map().selected_object() && input_go_back_requested(m, h)) {
                window_editor_map_show();
            }
        }
    }
}

static void button_change_empire(int is_down, int param2) {
    scenario_editor().change_empire(is_down ? -1 : 1);
    empire_load_editor(scenario_empire_id(), map_viewport_width(), map_viewport_height());
}

static void button_ok(int param1, int param2) {
    window_editor_map_show();
}

void window_editor_empire_show(void) {
    static window_type window = {
        "window_editor_empire",
        draw_background,
        draw_foreground,
        handle_input
    };
    init();
    window_show(&window);
}

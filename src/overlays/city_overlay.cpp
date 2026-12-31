#include "city_overlay.h"
#include "city_overlay_health.h"
#include "game/game_events.h"
#include "core/xvalue.h"

#include "grid/building.h"
#include "grid/terrain.h"
#include "grid/property.h"
#include "grid/image.h"
#include "core/direction.h"
#include "widget/city/tile_draw.h"
#include "graphics/render_queue.h"
#include "figure/figure.h"
#include "graphics/image.h"
#include "widget/widget_city.h"
#include "city/city_buildings.h"
#include "io/gamefiles/lang.h"
#include "graphics/elements/lang_text.h"
#include "game/game_config.h"

#include "city/city.h"
#include "das/das_vm.h"
#include "game/localization.h"
#include "graphics/elements/ui.h"
#include "graphics/screen.h"
#include "core/script_native.h"

#include <algorithm>

const e_overlay_tokens_t ANK_CONFIG_ENUM(e_overlay_tokens);
const e_column_type_tokens_t ANK_CONFIG_ENUM(e_column_type_tokens);

overlay_list &city_overlay::overlays() {
    static overlay_list impl;
    return impl;
} ;

void ANK_REGISTER_CONFIG_ITERATOR(config_load_city_overlays) {
    static std::vector<std::unique_ptr<city_overlay>> created;

    for (int i = OVERLAY_NONE + 1; i < OVERLAY_SIZE; i++) {
        const e_overlay id = (e_overlay)i;
        if (!das_vm().has_overlay_config(id)) {
            continue;
        }

        if (!city_overlay::get(id)) {
            created.push_back(city_overlay::create(id));
        }
        city_overlay::get(id)->load_config();
    }
}

std::unique_ptr<city_overlay> city_overlay::create(e_overlay e) {
    switch (e) {
    case OVERLAY_HEALTH:
        return std::make_unique<city_overlay_health>();
    case OVERLAY_DISEASE:
        return std::make_unique<city_overlay_disease>();
    case OVERLAY_MALARIA:
        return std::make_unique<city_overlay_malaria>();
    case OVERLAY_MALARIA_RISK:
        return std::make_unique<city_overlay_malaria_risk>();
    default:
        return std::make_unique<city_overlay>(e);
    }
}

void city_overlay::load_config() {
    static_cast<city_overlay_params&>(*this) = {};
    das_vm().overlay_config(id, *this);
}

city_overlay* city_overlay::get(e_overlay ov) {
    if (ov < 0 || ov >= OVERLAY_SIZE) {
        return nullptr;
    }
    return overlays()[ov];
}

bool city_overlay::is_drawable_farm_corner(tile2i tile) const {
    if (!map_property_is_draw_tile(tile)) {
        return false;
    }

    int map_orientation = camera().orientation;
    int xy = map_property_multi_tile_xy(tile);
    if (map_orientation == DIR_0_TOP_RIGHT && xy == EDGE_X0Y2) {
        return true;
    } else if (map_orientation == DIR_2_BOTTOM_RIGHT && xy == EDGE_X0Y0) {
        return true;
    } else if (map_orientation == DIR_4_BOTTOM_LEFT && xy == EDGE_X2Y0) {
        return true;
    } else if (map_orientation == DIR_6_TOP_LEFT && xy == EDGE_X2Y2) {
        return true;
    }

    return false;
}

bool city_overlay::is_drawable_building_corner(tile2i tile, tile2i main, int size) const {
    if (!map_property_is_draw_tile(tile)) {
        return false;
    }

    int map_orientation = camera().orientation;
    tile2i offset_main;
    int offset = size - 1;
    if (map_orientation == DIR_0_TOP_RIGHT) {
        offset_main = tile.shifted(0, -offset);
    } else if (map_orientation == DIR_2_BOTTOM_RIGHT) {
        offset_main = tile;
    } else if (map_orientation == DIR_4_BOTTOM_LEFT) {
        offset_main = tile.shifted(-offset, 0);
    } else if (map_orientation == DIR_6_TOP_LEFT) {
        offset_main = tile.shifted(-offset, -offset);
    }

    return (offset_main == main);
}

xstring city_overlay::title() const {
    if (!title_text.empty()) {
        return localization().xtext_from_key(title_text);
    }

    return localization().get_string(14, id);
}

int city_overlay::get_column_height(const building *b) const {
    if (!b) {
        return COLUMN_TYPE_NONE;
    }

    city_overlay_view view(*b);
    return das_vm().overlay_call(DAS_OVERLAY_COLUMN_HEIGHT, id, view).value_or(COLUMN_TYPE_NONE);
}

e_column_color city_overlay::get_column_color(const building *b) const {
    if (!b) {
        return COLUMN_COLOR_NONE;
    }

    city_overlay_view view(*b);
    return (e_column_color)das_vm().overlay_call(DAS_OVERLAY_COLUMN_COLOR, id, view).value_or(COLUMN_COLOR_NONE);
}

void city_overlay::draw_overlay_column(e_column_color color, vec2i pixel, int height, int column_style, painter &ctx) const {
    if (color == COLUMN_COLOR_NONE) {
        switch (column_style) {
        case COLUMN_TYPE_RISK:
            if (height < 5) {
                color = COLUMN_COLOR_PLAIN;
            } else if (height < 7) {
                color = COLUMN_COLOR_YELLOW;
            } else if (height < 9) {
                color = COLUMN_COLOR_ORANGE;
            } else {
                color = COLUMN_COLOR_RED;
            }
            break;

        case COLUMN_TYPE_POSITIVE:
            color = COLUMN_COLOR_PLAIN;
            break;

        case COLUMN_TYPE_WATER_ACCESS:
            color = COLUMN_COLOR_BLUE;
            break;
        }
    }

    int image_id = column_anim.first_img() + color;

    height = std::min(height, 10);
    int capital_height = image_get(image_id)->height;
    // base
    auto& command = render_queue().push_sub(ctx, render_command_t::ert_generic);
    command.image_id = image_id + 2;
    command.pixel = pixel + vec2i{ 9, -8 };
    command.set_location(SOURCE_LOCATION);

    if (height) {
        // column
        for (int i = 1; i < height; i++) {
            auto& command = render_queue().push_sub(ctx, render_command_t::ert_generic);
            command.image_id = image_id + 1;
            command.pixel = pixel + vec2i{ 17, -8 - 10 * i + 13 };
            command.set_location(SOURCE_LOCATION);
        }
        // capital
        auto& command = render_queue().push_sub(ctx, render_command_t::ert_generic);
        command.image_id = image_id;
        command.pixel = pixel + vec2i{ 5, -8 - capital_height - 10 * (height - 1) + 13 };
        command.set_location(SOURCE_LOCATION);
    }
}

bool city_overlay::is_drawable_farmhouse(tile2i tile, int map_orientation) const {
    if (!map_property_is_draw_tile(tile))
        return false;

    int xy = map_property_multi_tile_xy(tile);
    if (map_orientation == DIR_0_TOP_RIGHT && xy == EDGE_X0Y1)
        return true;

    if (map_orientation == DIR_2_BOTTOM_RIGHT && xy == EDGE_X0Y0)
        return true;

    if (map_orientation == DIR_4_BOTTOM_LEFT && xy == EDGE_X1Y0)
        return true;

    if (map_orientation == DIR_2_BOTTOM_RIGHT && xy == EDGE_X1Y1)
        return true;

    return false;
}

void city_overlay::draw_flattened_footprint_building(const building* b, vec2i pos, int image_offset, color color_mask, painter &ctx) const {
    draw_flattened_footprint_anysize(pos, b->size, b->size, image_offset, color_mask, ctx);
}

void city_overlay::draw_flattened_footprint_anysize(vec2i pos, int size_x, int size_y, int image_offset, color color_mask, painter &ctx) const {
    int image_base = image_id_from_group(GROUP_TERRAIN_OVERLAY_FLAT) + image_offset;

    for (int xx = 0; xx < size_x; xx++) {
        for (int yy = 0; yy < size_y; yy++) {
            vec2i tp = pos + vec2i{(30 * xx) + (30 * yy), (15 * xx) - (15 * yy)};

            // tile shape -- image offset
            // (0 = top corner, 1 = left edge, 2 = right edge, 3 = any other case)
            int shape_offset = 3;
            if (xx == 0) {
                shape_offset = 1;
                if (yy == size_y - 1)
                    shape_offset = 0;
            } else if (yy == size_y - 1) {
                shape_offset = 2;
            }

            auto& command = render_queue().push(ctx, render_command_t::ert_drawtile);
            command.image_id = image_base + shape_offset;
            command.pixel = tp;
            command.mask = color_mask;
            command.set_location(SOURCE_LOCATION);
        }
    }
}

void city_overlay::draw_building_footprint(painter &ctx, vec2i pos, tile2i tile, int image_offset) const {
    int building_id = map_building_at(tile);
    if (!building_id) {
        return;
    }

    building* b = building_get(building_id);
    if (show_building(b)) {
        color color_mask = color_mask_building_def(b);
        if (b->is_farm()) {
            if (is_drawable_farmhouse(tile, camera().orientation)) {
                auto& command = render_queue().push(ctx, render_command_t::ert_drawtile);
                command.image_id = map_image_at(tile);
                command.pixel = pos;
                command.mask = color_mask;
                command.set_location(SOURCE_LOCATION);
            } else if (map_property_is_draw_tile(tile)) {
                auto& command = render_queue().push(ctx, render_command_t::ert_drawtile);
                command.image_id = map_image_at(tile);
                command.pixel = pos;
                command.mask = color_mask;
                command.set_location(SOURCE_LOCATION);
            }
        } else {
            auto& command = render_queue().push(ctx, render_command_t::ert_drawtile);
            command.image_id = map_image_at(tile);
            command.pixel = pos;
            command.mask = color_mask;
            command.set_location(SOURCE_LOCATION);
        }
    } else {
        bool draw = true;
        if (b->size == 3 && b->is_farm()) {
            draw = is_drawable_farm_corner(tile);
        } else if (building_type_any_of(*b, { BUILDING_STORAGE_YARD, BUILDING_STORAGE_ROOM,
                                            BUILDING_BOOTH, BUILDING_BANDSTAND, BUILDING_PAVILLION, BUILDING_FESTIVAL_SQUARE })) {
            building *main = b->main();
            draw = is_drawable_building_corner(tile, main->tile, main->size);
            if (draw) {
                draw_flattened_footprint_anysize(pos, main->size, main->size, image_offset, 0, ctx);
            }
            draw = false;
        }

        if (draw) {
            draw_flattened_footprint_building(b, pos, image_offset, COLOR_MASK_NONE, ctx);
        }
    }
}

city_overlay::city_overlay(e_overlay t) : id(t) {
    overlays()[id] = this;
}

bool city_overlay::show_figure(const figure *f) const {
    const bool default_show = std::find(walkers.begin(), walkers.end(), f->type) != walkers.end();
    city_overlay_view view(*f);
    return das_vm().overlay_call(DAS_OVERLAY_SHOW_FIGURE, id, view).value_or(default_show) != 0;
}

void city_overlay::get_tooltip_for_building(tooltip_context* c, const building* b, xstring& tooltip) {
    if (!b) {
        return;
    }

    city_overlay_view view(*b);
    view.pixel = c->mpos;
    if (das_vm().overlay_call(DAS_OVERLAY_BUILDING_TOOLTIP, id, view)) {
        tooltip = view.text();
        view.draw_rows();
    }
}

void city_overlay::get_tooltip(tooltip_context *c, tile2i tile, xstring &tooltip) {
    if (!tile.valid()) {
        return;
    }

    city_overlay_view view(tile);
    view.pixel = c->mpos;
    if (das_vm().overlay_call(DAS_OVERLAY_TILE_TOOLTIP, id, view)) {
        tooltip = view.text();
    }
}

xstring city_overlay_view::text() const {
    return tooltip.empty() ? xstring() : localization().xtext_from_key(tooltip);
}

void city_overlay_view::draw_rows() const {
    if (rows.empty()) {
        return;
    }

    constexpr int width = 220;
    constexpr int line_height = 14;
    constexpr int label_x = 5;
    constexpr int value_x = 140;
    const int height = (int)rows.size() * line_height + 10;

    vec2i pos;
    pos.x = (pixel.x < width + 20) ? pixel.x + 20 : pixel.x - width - 20;
    if (pixel.y < 200) {
        pos.y = pixel.y + 10;
    } else if (pixel.y + height - 32 > screen_height()) {
        pos.y = screen_height() - height;
    } else {
        pos.y = pixel.y - 32;
    }

    ui::begin_widget(pos);
    ui::fill_rect({0, 0}, {width, height}, COLOR_TOOLTIP_FILL);
    ui::border({0, 0}, {width, height}, COLOR_TOOLTIP_BORDER);

    int y = 5;
    for (const row_t& row : rows) {
        const bstring256 value("\t", row.value.c_str());
        ui::label_colored(row.label.c_str(), {label_x, y}, FONT_SMALL_SHADED, COLOR_TOOLTIP_TEXT);
        ui::label_colored(value.c_str(), {value_x, y}, FONT_SMALL_SHADED, COLOR_TOOLTIP_TEXT);
        y += line_height;
    }

    ui::end_widget();
}

void city_overlay::draw_custom_top(vec2i pixel, tile2i tile, painter& ctx) const {
    if (!map_property_is_draw_tile(tile)) {
        return;
    }

    const int bid = map_building_at(tile);
    if (!bid) {
        return;
    }

    city_overlay::draw_building_top(pixel, tile, ctx);

    city_overlay_view view(*building_get(bid));
    view.tile = tile;
    view.pixel = pixel;
    das_vm().overlay_call(DAS_OVERLAY_DRAW_CUSTOM_TOP, id, view);
}

bool city_overlay::show_building(const building *b) const {
    if (gray_buildings && !!game_features::gameui_overlay_show_gray_buildings) {
        return true;
    }

    const bool default_show = std::find(buildings.begin(), buildings.end(), b->type) != buildings.end();
    city_overlay_view view(*b);
    return das_vm().overlay_call(DAS_OVERLAY_SHOW_BUILDING, id, view).value_or(default_show) != 0;
}

color city_overlay::color_mask_building_def(const building *b) const {
    if (!game_features::gameui_overlay_show_gray_buildings) {
        return COLOR_MASK_NONE;
    }

    return color_mask_building(b);
}

color city_overlay::color_mask_building(const building *b) const {
    if (!b) {
        return COLOR_MASK_NONE;
    }

    city_overlay_view view(*b);
    return (color)das_vm().overlay_call(DAS_OVERLAY_BUILDING_MASK, id, view).value_or(COLOR_MASK_NONE);
}

void city_overlay::draw_overlay_building_column(building* b, vec2i pixel, tile2i tile, painter &ctx) const {
    int column_height = get_column_height(b);
    if (column_height == COLUMN_TYPE_NONE) {
        return;
    }

    bool draw = true;
    if (b->is_farm()) {
        draw = is_drawable_farm_corner(tile);
    }

    if (draw) {
        e_column_color column_color = get_column_color(b);
        draw_overlay_column(column_color, pixel, column_height, column_type, ctx);
    }
}

void city_overlay::draw_building_top(vec2i pixel, tile2i tile, painter &ctx) const {
    building* b = city_buildings().at(tile);

    if (show_building(b)) {
        color color_mask = color_mask_building_def(b);
        map_render_set(tile, RENDER_TALL_TILE);
        screen_city().draw_isometric_nonterrain_height(pixel, tile, color_mask, ctx);
        return;
    }

    draw_overlay_building_column(b, pixel, tile, ctx);
}
city_view_overlay& view_overlay() {
    return xvalue<city_view_overlay>::ref();
}

void city_view_overlay::reset() {
    current = OVERLAY_NONE;
    previous = OVERLAY_NONE;
}

void city_view_overlay::toggle() {
    std::swap(previous, current);
    map_clear_highlights();
}

void city_view_overlay::set(e_overlay overlay) {
    if (overlay == OVERLAY_NONE) {
        previous = current;
    } else {
        previous = OVERLAY_NONE;
    }
    current = overlay;
    map_clear_highlights();
}

void ANK_PERMANENT_CALLBACK(event_game_mission_pre_load, ev) {
    view_overlay().reset();
}

e_overlay __city_get_current_overlay() {
    return view_overlay().current;
}
ANK_FUNCTION(__city_get_current_overlay)

void __city_set_current_overlay(e_overlay overlay) {
    view_overlay().set(overlay);
}
ANK_FUNCTION(__city_set_current_overlay)

pcstr __city_get_overlay_title(int overlay) {
    static xstring storage;
    const city_overlay* o = city_overlay::get((e_overlay)overlay);
    storage = o ? o->title() : xstring("unknown");
    return storage.c_str();
}
ANK_FUNCTION(__city_get_overlay_title)

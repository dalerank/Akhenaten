#include "city_overlay_criminal.h"

#include "building/building_house.h"
#include "figure/figure.h"
#include "grid/property.h"
#include "grid/building.h"
#include "grid/terrain.h"
#include "grid/image.h"
#include "city/map_crime.h"
#include "grid/random.h"
#include "graphics/color.h"
#include "graphics/graphics.h"
#include "graphics/image.h"
#include "game/game_config.h"
#include "city/city_buildings.h"

static int terrain_on_crime_overlay(void) {
    return TERRAIN_TREE | TERRAIN_ROCK | TERRAIN_WATER | TERRAIN_SHRUB | TERRAIN_GARDEN | TERRAIN_ROAD
        | TERRAIN_ELEVATION | TERRAIN_ACCESS_RAMP | TERRAIN_RUBBLE;
}

static int has_deleted_building(int grid_offset) {
    if (!game_features::gameui_visual_feedback_on_delete)
        return 0;

    building* b = city_buildings().at(grid_offset);
    b = b->main();
    return b->id && (b->is_deleted || map_property_is_deleted(b->tile));
}

static int get_crime_image_offset(int crime_level) {
    if (crime_level < -20)
        return 9;
    else if (crime_level < -10)
        return 8;
    else if (crime_level < 0)
        return 7;
    else if (crime_level < 10)
        return 6;
    else if (crime_level < 20)
        return 5;
    else if (crime_level < 40)
        return 4;
    else if (crime_level < 50)
        return 3;
    else if (crime_level < 70)
        return 2;
    else if (crime_level < 80)
        return 1;
    else
        return 0;
}

city_overlay_crime g_city_overlay_crime;

bool city_overlay_crime::show_figure(const figure *f) const {
    return city_overlay::show_figure(f);
}

int city_overlay_crime::get_column_height(const building* b) const {
    return COLUMN_TYPE_NONE;
}

bool city_overlay_crime::draw_custom_footprint(vec2i pixel, tile2i point, painter &ctx) const {
    int grid_offset = point.grid_offset();
    int crime_level = crime().get(grid_offset);

    color color_mask = map_property_is_deleted(grid_offset) ? COLOR_MASK_RED : 0;
    if (map_terrain_is(grid_offset, terrain_on_crime_overlay()) && !map_terrain_is(grid_offset, TERRAIN_BUILDING)) {
        // display normal tile
        if (map_property_is_draw_tile(grid_offset)) {
            auto& command = ImageDraw::create_command(ctx, render_command_t::ert_drawtile);
            command.image_id = map_image_at(grid_offset);
            command.pixel = pixel;
            command.mask = color_mask;
            command.location = SOURCE_LOCATION;
        }

    } else if (map_terrain_is(grid_offset, TERRAIN_CANAL | TERRAIN_WALL)) {
        // display empty land/groundwater

        auto& command = ImageDraw::create_command(ctx, render_command_t::ert_drawtile);
        command.image_id = image_id_from_group(GROUP_TERRAIN_EMPTY_LAND) + (map_random_get(grid_offset) & 7);
        command.pixel = pixel;
        command.mask = color_mask;
        command.location = SOURCE_LOCATION;

    } else if (map_terrain_is(grid_offset, TERRAIN_BUILDING) || crime_level != 0) {
        if (has_deleted_building(grid_offset)) {
            color_mask = COLOR_MASK_RED;
        }

        int offset = get_crime_image_offset(crime_level);
        int img_id = image_id_from_group(GROUP_TERRAIN_DESIRABILITY);

        auto& command = ImageDraw::create_command(ctx, render_command_t::ert_drawtile_full);
        command.image_id = img_id + offset;
        command.pixel = pixel;
        command.mask = color_mask;
        command.location = SOURCE_LOCATION;
    } else {
        int img_id = map_image_at(grid_offset);

        auto& command = ImageDraw::create_command(ctx, render_command_t::ert_drawtile_full);
        command.image_id = img_id;
        command.pixel = pixel;
        command.mask = color_mask;
        command.location = SOURCE_LOCATION;
    }

    return true;
}

bool city_overlay_crime::show_building(const building *b) const {
    return false;
}

city_overlay_criminal g_city_overlay_criminal;

bool city_overlay_criminal::show_figure(const figure *f) const {
    return false;
}

int city_overlay_criminal::get_column_height(const building* b) const {
    auto house = ((building*)b)->dcast_house();
    if (!house) {
        return COLUMN_TYPE_NONE;
    }

    if (house->house_population() > 0) {
        int crime = house->runtime_data().criminal_active;
        return crime / 10;
    }
    return COLUMN_TYPE_NONE;
}

void city_overlay_criminal::draw_custom_top(vec2i pixel, tile2i point, painter &ctx) const {
    city_overlay::draw_custom_top(pixel, point, ctx);
}

bool city_overlay_criminal::show_building(const building *b) const {
    return false;
}

#include "app/app.h"
#include "dev/debug.h"

#include "city/city_architect_coverage.h"

static void draw_architect_coverage_tile(vec2i pixel, tile2i point, painter& ctx) {
    const int value = city_architect_coverage().value(point);
    if (value <= 0) {
        return;
    }

    const int covered_from = city_architect_coverage().config().covered_from;
    const color value_color = value >= covered_from ? COLOR_LIGHT_GREEN : COLOR_LIGHT_RED;
    char str[64];
    debug_text(ctx, str, pixel.x + 15, pixel.y + 10, 0, "", value, value_color);
}

void ANK_REGISTER_APPLICATION_MODULE(register_architect_coverage_debug) {
    game_debug().add_tile_render_handler("architect_coverage", draw_architect_coverage_tile);
}

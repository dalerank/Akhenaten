#include "no_resource_ui.h"

#include "graphics/color.h"
#include "graphics/graphics.h"
#include "graphics/render_device.h"
#include "graphics/screen.h"
#include "graphics/painter.h"
void ui::no_resource::graphics_draw_background(painter& ctx, int image_id, float scale, vec2i offset, bool fit) {
    (void)image_id;
    (void)scale;
    (void)offset;
    (void)fit;
    // Solid backdrop when Pharaoh menu textures are unavailable (same warm tone family as UI chrome).
    ctx.fill_rect(vec2i{0, 0}, vec2i{screen_width(), screen_height()}, COLOR_SIDEBAR);
}

void ui::no_resource::button_border_fill(vec2i pos, vec2i size, bool hovered) {
    const color fill = hovered ? COLOR_LIGHT_BLUE : 0xff505050;
    g_render.fill_rect(pos, size, fill);
    g_render.draw_rect(pos, size, COLOR_WHITE);
}

void ui::no_resource::large_label_fill(vec2i pos, int width_blocks, int type) {
    const vec2i size{width_blocks * 16, 25};
    button_border_fill(pos, size, type != 0);
}
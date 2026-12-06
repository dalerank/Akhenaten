#include "graphics/graphics.h"
#include "graphics/image.h"
#include "graphics/painter.h"

#include "graphics/render_device.h"
#include "graphics/screen.h"

#include <algorithm>

void graphics_draw_line(vec2i start, vec2i end, color color) {
    g_render.draw_line(start, end, color);
}
void graphics_draw_vertical_line(vec2i start, int ny, color color) {
    g_render.draw_line(start, vec2i{start.x, start.y + ny}, color);
}
void graphics_draw_horizontal_line(vec2i start, int nx, color color) {
    g_render.draw_line(start, vec2i{start.x + nx, start.y}, color);
}
void graphics_draw_pixel(vec2i pixel, color color) {
    g_render.draw_pixel(pixel, color);
}
void graphics_draw_rect(vec2i start, vec2i size, color color) {
    g_render.draw_rect(start, size, color);
}
void graphics_fill_rect(vec2i start, vec2i size, color color) {
    g_render.fill_rect(start, size, color);
}

void graphics_shade_rect(vec2i start, vec2i size, int darkness) {
    color alpha = (darkness << COLOR_BITSHIFT_ALPHA);
    g_render.fill_rect(start, size, alpha);
}

void ui::textured::graphics_draw_background(painter& ctx, int image_id, float scale, vec2i offset, bool fit) {
    const image_t* img = image_get(image_id);
    if (!img || img->width <= 0 || img->height <= 0) {
        return;
    }

    float fit_scale = scale;
    if (fit && img->width >= 500 && img->height >= 350) {
        float fit_x = (float)screen_width() / (float)img->width;
        float fit_y = (float)screen_height() / (float)img->height;
        fit_scale = std::max(fit_x, fit_y) * scale;
    }

    const int scaled_w = (int)(img->width * fit_scale);
    const int scaled_h = (int)(img->height * fit_scale);
    const int x = (screen_width() - scaled_w) / 2;
    const int y = (screen_height() - scaled_h) / 2;
    ctx.draw_image(img, vec2i{x, y} + offset, COLOR_MASK_NONE, fit_scale);
}

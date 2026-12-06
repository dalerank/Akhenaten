#include "graphics/elements/background.h"

#include "graphics/image.h"
#include "graphics/painter.h"
#include "graphics/screen.h"

#include <algorithm>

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

#include "app/app.h"

#include "game/game_config.h"
#include "graphics/color.h"
#include "graphics/elements/ui.h"
#include "graphics/screen.h"
#include "graphics/text.h"
#include "graphics/window.h"

struct fps_hud_module_t {
    int frame_count = 0;
    int last_fps = 0;
    uint32_t last_update_time = 0;

    void count_frame(uint32_t now);
    void draw(hud_end_context_t* ctx);
};

void fps_hud_module_t::count_frame(uint32_t now) {
    frame_count++;
    if (now - last_update_time > 1000) {
        last_fps = frame_count;
        last_update_time = now;
        frame_count = 0;
    }
}

void fps_hud_module_t::draw(hud_end_context_t* ctx) {
    count_frame(ctx->time_after_draw);

    const bool main_windows
      = (g_window_manager.window_is("window_city") || g_window_manager.window_is("window_city_military")
         || g_window_manager.window_is("window_city_warship") || g_window_manager.window_is("window_sliding_sidebar"));

    if (!game_features::gameui_draw_fps || !main_windows) {
        return;
    }

    const int y_offset = screen_height() - 24;
    const int y_offset_text = y_offset + 5;

    ui::number_abs(last_fps, 'f', "", {5, y_offset_text}, FONT_NORMAL_WHITE_ON_DARK, COLOR_FONT_RED);
    ui::number_abs(ctx->time_between_run_and_draw - ctx->time_before_run, 'g', "", {40, y_offset_text},
      FONT_NORMAL_WHITE_ON_DARK, COLOR_FONT_RED);
    ui::number_abs(ctx->time_after_draw - ctx->time_between_run_and_draw, 'd', "", {70, y_offset_text},
      FONT_NORMAL_WHITE_ON_DARK, COLOR_FONT_RED);
}

void ANK_REGISTER_APPLICATION_MODULE(register_fps_hud_module) {
    static fps_hud_module_t module;
    g_app.register_hud_end_handler([&](void* ctx) { module.draw((hud_end_context_t*)ctx); });
}

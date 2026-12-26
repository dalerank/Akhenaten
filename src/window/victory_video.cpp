#include "victory_video.h"
#include "input/input.h"

#include "graphics/image.h"
#include "graphics/elements/ui.h"
#include "graphics/screen.h"
#include "graphics/video.h"
#include "graphics/render_device.h"
#include "graphics/window.h"
#include "core/profiler.h"

#include <functional>

struct window_victory_video : window_base {
    window_victory_video() { id = "window_victory_video"; }

    int width;
    int height;
    std::function<void()> callback;

    int init(const char* filename, int video_width, int video_height, std::function<void()> on_done);
    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
};

static window_victory_video g_window_victory_video;

int window_victory_video::init(const char* filename, int video_width, int video_height, std::function<void()> on_done) {
    if (video_start(filename)) {
        width = video_width;
        height = video_height;
        callback = std::move(on_done);
        video_init();
        return 1;
    }
    return 0;
}

void window_victory_video::draw_background(int) {
    g_render.clear_screen();
}

void window_victory_video::draw_foreground(int) {
    ui::draw::video(vec2i{(screen_width() - width) / 2, (screen_height() - height) / 2});
}

void window_victory_video::handle_input() {
    if (input::released(input::mouse_button::left) || input::released(input::mouse_button::right)
        || video_is_finished()) {
        video_stop();
        if (callback) {
            callback();
        }
    }
}

void window_victory_video_show(const char* filename, int width, int height, std::function<void()> callback) {
    if (g_window_victory_video.init(filename, width, height, callback)) {
        window_manager().show(g_window_victory_video.stack_ref());
    } else if (callback) {
        callback();
    }
}

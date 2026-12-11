#include "intro_video.h"
#include "input/hotkey.h"
#include "input/input.h"
#include "sound/sound_music.h"

#include "core/log.h"
#include "core/vfs/vfs.h"
#include "graphics/elements/ui.h"
#include "graphics/screen.h"
#include "graphics/video.h"
#include "graphics/window.h"
#include "js/js_game.h"
#include "graphics/render_device.h"
#include "sound/sound.h"
#include "window/autoconfig_window.h"

struct intro_video_data_t {
    int width;
    int height;
    int video_started;

    void reset() { *this = {}; }
};

static intro_video_data_t g_intro_video_data;

// Original/Steam use BINKS/; some GOG layouts ship the same files under Video/.
static const char* PH_INTRO_CANDIDATES[] = {
    "BINKS/high/Intro_big.bik",
    "BINKS/High/Intro_big.bik",
    "Binks/High/Intro_big.bik",
    "Video/High/Intro_big.bik",
    "BINKS/low/intro.bik",
    "Video/Low/intro.bik",
};

static int start_intro_video(void) {
    auto& data = g_intro_video_data;
    const int candidates = (int)(sizeof(PH_INTRO_CANDIDATES) / sizeof(PH_INTRO_CANDIDATES[0]));
    for (int i = 0; i < candidates; i++) {
        const char* path = PH_INTRO_CANDIDATES[i];
        if (!vfs::file_exists(path)) {
            continue;
        }
        if (video_start(path)) {
            video_size(&data.width, &data.height);
            video_init();
            data.video_started = 1;
            logs::info("Intro video: playing %s", path);
            return 1;
        }
        logs::info("Intro video: could not open %s", path);
    }

    bstring1024 candidates_log;
    for (int i = 0; i < candidates; i++) {
        if (i > 0) candidates_log.append("\n");
        candidates_log.append(PH_INTRO_CANDIDATES[i]);
    }
    logs::error("Intro video: none of the candidate paths exist:\n%s", candidates_log.c_str());
    return 0;
}

static int init(void) {
    auto& data = g_intro_video_data;
    data.reset();
    return 1;
}

static void show_logo(void) {
    sound_music().play_intro();
    autoconfig_window::show("window_logo");
}

static int ensure_video_started(void) {
    auto& data = g_intro_video_data;
    if (data.video_started) {
        return 1;
    }

    if (start_intro_video()) {
        return 1;
    }

    show_logo();
    return 0;
}

static void draw_background(int) {
    g_render.clear_screen();
}

static void draw_foreground(int) {
    if (ensure_video_started()) {
        ui::draw::video(vec2i{0, 0}, vec2i{screen_width(), screen_height()});
    }
}

static void handle_input() {
    auto& data = g_intro_video_data;
    if (!data.video_started && !ensure_video_started()) {
        return;
    }

    if (input::released(input::mouse_button::left) || input::released(input::mouse_button::right) || video_is_finished()
        || hotkey_state().enter_pressed) {
        sound_music().stop();
        video_stop();
        data.video_started = 0;
        show_logo();
    }
}

void window_intro_video_show(void) {
    if (init()) {
        window_type window = {
            "window_intro_video",
            draw_background,
            draw_foreground,
            handle_input
        };
        window_show(&window);
    }
}

void __window_intro_video_show() {
    window_intro_video_show();
}
ANK_FUNCTION(__window_intro_video_show)

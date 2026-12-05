#include "screen.h"

#include "graphics/image.h"
#include "core/xvalue.h"
#include "game/game_config.h"
#include "game/game_events.h"
#include "graphics/view/view.h"
#include "graphics/render_device.h"
#include "graphics/graphics.h"
#include "window.h"

screen_t& screen_state() {
    return xvalue<screen_t>::ref();
}

bool screen_t::is_fullscreen(bool check_cli) const {
    return game_features::gameopt_fullscreen.to_bool() && (check_cli ? cli_fullscreen : true);
}

void screen_t::set_fullscreen(bool v) {
    game_features::gameopt_fullscreen.set(v);
}

void screen_t::set_resolution(int w, int h) {
    width = w;
    height = h;
    dialog_offset.x = (width - 640) / 2;
    dialog_offset.y = (height - 480) / 2;

    g_render.clear_screen();
    g_render.set_clip_rectangle({ 0, 0 }, width, height);

    camera().set_screen_size(width, height);
    events::emit(event_screen_resized{width, height});
}
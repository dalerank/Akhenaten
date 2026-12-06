#include "screen.h"

#include "core/xvalue.h"
#include "game/game_events.h"
#include "graphics/view/view.h"
#include "graphics/render_device.h"

screen_t& screen_state() {
    return xvalue<screen_t>::ref();
}

void screen_t::set_resolution(int w, int h) {
    width = w;
    height = h;
    dialog_offset = {(width - dialog_base_width) / 2, (height - dialog_base_height) / 2};

    g_render.clear_screen();
    g_render.set_clip_rectangle({ 0, 0 }, width, height);

    camera().set_screen_size(width, height);
    events::emit(event_screen_resized{width, height});
}
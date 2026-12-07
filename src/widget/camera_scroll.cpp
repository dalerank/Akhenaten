#include "widget/camera_scroll.h"

#include "graphics/view/view.h"
#include "input/scroll.h"
#include "input/touch.h"
#include "sound/sound_city.h"

static int sign(int v) {
    return (v > 0) - (v < 0);
}

static vec2i tile_step_delta(vec2i step) {
    const vec2i pos = camera().camera_position;
    const vec2i target = viewport_t::snap_to_tile(pos, {sign(step.x), sign(step.y)});
    return {target.x != pos.x ? target.x - pos.x : step.x, target.y != pos.y ? target.y - pos.y : step.y};
}

void camera_scroll_update(const mouse* m) {
    const scroll_intent intent = scroll_state().intent(m, scroll_t::type::city);
    if (!intent.delta.x && !intent.delta.y) {
        return;
    }

    const vec2i delta = intent.tile_step ? tile_step_delta(intent.delta) : intent.delta;
    const screen_tile before = camera().tile_internal;
    camera().scroll(delta.x, delta.y);
    if (camera().tile_internal != before) {
        sound_city().decay_views();
    }
}

void camera_scroll_touch(const touch_t* t, bool placing, bool capture_input) {
    if (placing) {
        if (t->has_started) {
            scroll_state().set_custom_margins(camera().offset, camera().size_pixels);
        }
        if (t->has_ended) {
            scroll_state().restore_margins();
        }
        return;
    }
    scroll_state().restore_margins();

    if (!capture_input) {
        return;
    }

    if (t->has_started || touch_input().latest()->was_click()) {
        scroll_state().drag_start(scroll_t::drag_source::touch);
        return;
    }

    if (t->not_click() && t->has_ended) {
        scroll_state().drag_end();
    }
}

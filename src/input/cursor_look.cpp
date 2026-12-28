#include "cursor_look.h"

#include "core/log.h"
#include "core/xvalue.h"
#include "das/das_vm.h"
#include "input/input.h"

cursor_looks_t& cursor_looks() {
    return xvalue<cursor_looks_t>::ref();
}

static das_table_reset reset_cursor_looks([] { cursor_looks().clear(); });

int cursor_look_t::frame_at(time_millis shown_ms) const {
    const time_millis first = frame_ms + rest_ms;
    const time_millis at = shown_ms % (frames * frame_ms + rest_ms);
    return at < first ? 0 : 1 + (int)((at - first) / frame_ms);
}

void cursor_looks_t::clear() {
    rows = {};
    ++changes;
}

void cursor_looks_t::add(e_cursor_look look, const xstring& hint, const cursor_look_t& row) {
    const bool on_grid = row.hotspot.x >= 0 && row.hotspot.y >= 0 && row.hotspot.x < cursor_look_t::GRID
                         && row.hotspot.y < cursor_look_t::GRID;
    if (look >= CURSOR_LOOK_MAX || row.row < 0 || !on_grid || row.frames < 1 || row.frames > cursor_look_t::MAX_FRAMES
        || row.frame_ms < 1 || row.rest_ms < 0) {
        logs::warn(
          "cursors: look %d \"%s\" is ignored: the hotspot is on a grid of %d, it has 1..%d frames of 1 ms or more",
          (int)look, hint.c_str(), cursor_look_t::GRID, cursor_look_t::MAX_FRAMES);
        return;
    }
    rows[look] = row;
}

void cursor_looks_t::show(e_cursor_look look) {
    const time_millis now = time_get_millis();
    if (look != shown) {
        shown = look;
        shown_since = now;
    }
    const cursor_look_t& row = rows[look];
    if (!row.frames) {
        return;
    }
    const bool pressed = input::down(input::mouse_button::left);
    mouse_set_cursor_look(look, row, pressed ? row.pressed_frame() : row.frame_at(now - shown_since));
}

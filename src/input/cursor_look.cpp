#include "cursor_look.h"

#include "building/construction/build_planner.h"
#include "building/building_static_params.h"
#include "city/city_figures.h"
#include "city/city_finance.h"
#include "city/city_fog_of_war.h"
#include "core/log.h"
#include "core/xvalue.h"
#include "das/das_vm.h"
#include "figure/figure.h"
#include "graphics/elements/ui.h"
#include "grid/bridge.h"
#include "grid/building.h"
#include "grid/terrain.h"
#include "input/input.h"
#include "input/scroll.h"
#include "overlays/city_overlay.h"
#include "widget/widget_city.h"
#include "window/window_city_mode.h"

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
    tools.fill(CURSOR_LOOK_BUILD);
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

void cursor_looks_t::add_tool(e_cursor_look look, e_building_type building) {
    tools[building] = look;
}

e_cursor_look cursor_looks_t::pick(bool in_city) const {
    scroll_t& scroll = scroll_state();
    const e_direction edge = scroll.take_edge_direction();
    if (scroll.is_dragging()) {
        return CURSOR_LOOK_PAN;
    }
    if (edge != DIR_8_NONE) {
        return (e_cursor_look)(CURSOR_LOOK_SCROLL_N + edge);
    }
    if (ui::cursor_look() != CURSOR_LOOK_ARROW) {
        return ui::cursor_look();
    }
    if (!ui::world_has_mouse()) {
        return CURSOR_LOOK_ARROW;
    }
    const tile2i tile = screen_city().current_tile;
    const city_mode_t mode = city_mode_active();
    if (mode.mode != CITY_MODE_NORMAL) {
        return pick_order(mode, tile);
    }
    if (!in_city) {
        return CURSOR_LOOK_ARROW;
    }
    if (!city_planner().in_progress && city_mode_at(tile).mode != CITY_MODE_NORMAL) {
        return CURSOR_LOOK_TROOPS;
    }
    if (city_planner().construction_active()) {
        return pick_tool();
    }
    return view_overlay().get() ? CURSOR_LOOK_OVERLAY : CURSOR_LOOK_ARROW;
}

e_cursor_look cursor_looks_t::pick_order(const city_mode_t& mode, tile2i tile) const {
    const e_cursor_look usual = mode.mode == CITY_MODE_LEGION           ? CURSOR_LOOK_MARCH
                                : mode.pick == TRANSPORT_PICK_FORMATION ? CURSOR_LOOK_BLOCKED
                                : mode.pick == TRANSPORT_PICK_LANDING   ? CURSOR_LOOK_LAND
                                                                        : CURSOR_LOOK_SAIL;
    if (tile.valid() && !city_fog_of_war().is_explored(tile)) {
        return usual;
    }
    const city_order_t order = city_mode_order_at(tile);
    switch (order.kind) {
    case CITY_ORDER_ATTACK:
        return city_fog_of_war().figure_seen(*figure_get(order.target_id)) ? CURSOR_LOOK_ATTACK : usual;
    case CITY_ORDER_MARCH:
    case CITY_ORDER_RETURN:
        return CURSOR_LOOK_MARCH;
    case CITY_ORDER_SAIL:
        return CURSOR_LOOK_SAIL;
    case CITY_ORDER_MOOR:
        return CURSOR_LOOK_MOOR;
    case CITY_ORDER_EMBARK:
        return CURSOR_LOOK_EMBARK;
    case CITY_ORDER_LAND:
        return CURSOR_LOOK_LAND;
    default:
        return CURSOR_LOOK_BLOCKED;
    }
}

e_cursor_look cursor_looks_t::pick_tool() const {
    build_planner& planner = city_planner();
    const tile2i tile = screen_city().current_tile;
    const bool dragging = planner.in_progress && planner.draggable();
    bool blocked = !tile.valid();
    if (planner.build_type == BUILDING_CLEAR_LAND) {
        const int never_cleared = TERRAIN_ROCK | TERRAIN_ELEVATION | TERRAIN_DUNE | TERRAIN_WATER | TERRAIN_DEEPWATER;
        blocked = blocked
                  || (!dragging && city_fog_of_war().is_explored(tile) && map_terrain_is(tile, never_cleared)
                      && !map_building_at(tile) && !map_is_bridge(tile));
    } else if (city_finance().is_out_of_money()) {
        return CURSOR_LOOK_NO_MONEY;
    } else if (dragging) {
        const int unit_cost = building_static_params::get(planner.build_type).get_cost();
        blocked = blocked || (planner.total_cost == 0 && unit_cost > 0);
    } else {
        blocked = blocked || planner.can_be_placed() != CAN_PLACE;
    }
    return blocked ? CURSOR_LOOK_BLOCKED : tools[planner.build_type];
}

void cursor_looks_t::show(e_cursor_look look) {
    if (input::is_touch()) {
        return;
    }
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

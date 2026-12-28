#include "window_city.h"
#include "window_city_military.h"
#include "window_city_mode.h"
#include "js/js_register.h"
#include "core/point.h"
#include "figure/formation.h"
#include "figure/figure.h"
#include "city/object_info.h"
#include "window/window_info.h"
#include "city/city_warnings.h"
#include "game/game_events.h"
#include "grid/figure.h"
#include "grid/routing/routing_grids.h"
#include "scenario/invasion_auto_resolve.h"
#include "sound/sound_speech.h"

static e_formation_layout legion_order_layout(const formation* m, e_hotkey_action action) {
    const bool charioteer = m->figure_type == FIGURE_FCHARIOTEER;
    const bool alternate = m->layout == FORMATION_DOUBLE_LINE_2 || m->layout == FORMATION_SINGLE_LINE_2;
    switch (action) {
    case HOTKEY_LEGION_CHARGE:
        return charioteer ? FORMATION_COLUMN : FORMATION_LAYOUT_COUNT;
    case HOTKEY_LEGION_HOLD_LOOSE:
        if (charioteer) {
            return FORMATION_LAYOUT_COUNT;
        }
        return alternate ? FORMATION_SINGLE_LINE_2 : FORMATION_SINGLE_LINE_1;
    case HOTKEY_LEGION_HOLD_TIGHT:
        return alternate ? FORMATION_DOUBLE_LINE_2 : FORMATION_DOUBLE_LINE_1;
    case HOTKEY_LEGION_ENGAGE:
        return FORMATION_CHARGE;
    case HOTKEY_LEGION_MOP_UP:
        return FORMATION_MOP_UP;
    case HOTKEY_LEGION_TOGGLE_LAYOUT:
        switch (m->layout) {
        case FORMATION_DOUBLE_LINE_1:
            return FORMATION_DOUBLE_LINE_2;
        case FORMATION_DOUBLE_LINE_2:
            return FORMATION_DOUBLE_LINE_1;
        case FORMATION_SINGLE_LINE_1:
            return FORMATION_SINGLE_LINE_2;
        case FORMATION_SINGLE_LINE_2:
            return FORMATION_SINGLE_LINE_1;
        default:
            return FORMATION_LAYOUT_COUNT;
        }
    default:
        return FORMATION_LAYOUT_COUNT;
    }
}

void window_city_military_order(e_hotkey_action action, bool from_info) {
    int formation_id = city_mode_selected().target_id;
    if (from_info) {
        figure* f = common_info_window::get_object_info().figure_get();
        formation_id = f ? f->formation_id : 0;
    }
    if (formation_id <= 0) {
        return;
    }

    formation* m = formations().get(formation_id);
    if (!m || !m->in_use || !m->own_batalion || !m->num_figures || m->in_distant_battle || m->request_event_id >= 0) {
        return;
    }

    if (action == HOTKEY_LEGION_RETURN_TO_FORT) {
        if (!m->is_at_fort) {
            events::emit(event_player_formation_return_home{formation_id});
            window_city_show();
        }
        return;
    }

    const e_formation_layout layout = legion_order_layout(m, action);
    if (layout == FORMATION_LAYOUT_COUNT) {
        return;
    }

    events::emit(event_player_formation_change_layout{formation_id, layout});
    if (!from_info) {
        return;
    }
    if (layout == FORMATION_MOP_UP) {
        window_city_show();
    } else {
        window_city_mode_show({CITY_MODE_LEGION, formation_id});
    }
}

city_order_t window_city_military_order_at(int formation_id, tile2i tile) {
    const formation* m = formations().get(formation_id);
    if (formation_id <= 0 || !tile.valid() || m->in_distant_battle || m->cursed_by_seth) {
        return {};
    }
    if (formation_id == formations().batalion_at_building(tile.grid_offset())) {
        return {CITY_ORDER_RETURN, formation_id, tile};
    }
    const bool reachable = grids().get(e_grid_id::routing_land_citizen).get(tile.grid_offset()) >= CITIZEN_0_ROAD;
    if (!reachable || invasion_auto_resolve_target_blocked(tile)) {
        return {};
    }
    const int enemy_id = map_figure_foreach_until(tile, TEST_SEARCH_ENEMY);
    return {enemy_id > 0 ? CITY_ORDER_ATTACK : CITY_ORDER_MARCH, enemy_id, tile};
}

bool window_city_military_click(int legion_formation_id, tile2i tile) {
    if (!tile.valid()) {
        return true;
    }

    formation* m = formations().get(legion_formation_id);
    if (m->in_distant_battle || m->cursed_by_seth) {
        return false;
    }

    if (window_city_military_order_at(legion_formation_id, tile).kind == CITY_ORDER_RETURN) {
        events::emit(event_player_formation_return_home{legion_formation_id});
    } else if (invasion_auto_resolve_target_blocked(tile)) {
        // March onto a frozen pending wave  blocked; reposition elsewhere OK.
        events::emit(event_city_warning{"#warning_auto_resolve_orders_blocked"});
    } else {
        events::emit(event_player_formation_move_to{legion_formation_id, tile});
        sound_speech().play_file("Wavs/WEAPON.WAV");
    }

    return true;
}

int window_city_military_at(tile2i tile) {
    int formation_id = formations().batalion_at(tile);
    if (formation_id <= 0) {
        // Search surrounding tiles (2-tile radius) where standard bearer / flag stands
        for (int dy = -2; dy <= 2; dy++) {
            for (int dx = -2; dx <= 2; dx++) {
                int fid = formations().batalion_at(tile.shifted(dx, dy));
                if (fid > 0) {
                    formation_id = fid;
                    break;
                }
            }
            if (formation_id > 0)
                break;
        }
    }

    if (formation_id <= 0) {
        formation_id = formations().batalion_at_building(tile.grid_offset());
    }

    return formation_id > 0 && !formations().get(formation_id)->in_distant_battle ? formation_id : 0;
}

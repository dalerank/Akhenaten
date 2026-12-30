#include "figuretype/figure_plagued_citizen.h"

#include "building/building.h"
#include "city/city_figures.h"
#include "figure/figure.h"
#include "game/game_config.h"
#include "grid/figure.h"
#include "grid/grid.h"
#include "core/config_registry.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_plagued_citizen);

void figure_plagued_citizen::figure_dying_action() {
    if (!!game_features::gameplay_change_plagued_citizen_remake) {
        figure_impl::figure_dying_action();
    }
}

int figure_plagued_citizen::create_at_house(building& house) {
    return das_vm().script_call("create_plagued_citizen", {bvariant((int32_t)house.id)}).as_int32();
}

bool figure_plagued_citizen::cure_on_meeting(figure& f, figure& opponent) {
    figure* carrier = nullptr;
    figure* healer = nullptr;
    if (opponent.type == FIGURE_PLAGUED_CITIZEN) {
        carrier = &opponent;
        healer = &f;
    } else if (f.type == FIGURE_PLAGUED_CITIZEN) {
        carrier = &f;
        healer = &opponent;
    }
    if (!healer || (healer->type != FIGURE_HERBALIST && healer->type != FIGURE_PRIEST)) {
        return false;
    }
    return das_vm()
      .script_call("cure_carrier", {bvariant((int32_t)carrier->id), bvariant((int32_t)healer->id)})
      .as_bool();
}

int figure_plagued_citizen::cure_nearby(tile2i tile, int radius) {
    if (!game_features::gameplay_change_plagued_citizen_remake) {
        return 0;
    }

    int cured = 0;
    grid_area area = map_grid_get_area(tile, 1, radius);
    map_grid_area_foreach(area, [&](tile2i t) {
        int fid = map_figure_id_get(t);
        while (fid > 0) {
            figure* f = figure_get(fid);
            int next = f->next_figure;
            if (f->type == FIGURE_PLAGUED_CITIZEN && f->is_alive()) {
                f->poof();
                cured++;
            }
            fid = next;
        }
    });
    return cured;
}

#include "figure_animal.h"

#include "core/random.h"
#include "core/profiler.h"
#include "figure/formation.h"
#include "grid/terrain.h"

bool figure_herd_roost(figure* f, int step, int bias, int max_dist, int terrain_mask) {
    OZZY_PROFILER_FUNCTION();
    if (!f->formation_id) {
        return false;
    }

    formation* m = formations().get(f->formation_id);
    if (m->home.x() <= 0 || m->home.y() <= 0) {
        m->home = f->tile;
    }
    tile2i dest = random_around_point(m->home, f->tile, step, bias, max_dist);

    if (!map_terrain_is(dest.grid_offset(), terrain_mask)) { // todo: fix gardens
        f->destination_tile = dest;
        return true;

    } else {
        f->destination_tile.set(0, 0);
        return false;
    }
}

bool figure_animal::is_downed(const figure& f) {
    return !f.is_alive() || f.action_state == ACTION_12_HERD_HUNTED || f.action_state == FIGURE_ACTION_149_CORPSE;
}

void figure_animal::herd_moved() {
    base.advance_action(14);
}

void figure_animal::herd_rest() {
    base.advance_action(196);
}

void figure_animal::herd_scare() {
    // no-op: ACTION_16 means different things per animal (e.g. hippo chase)
}

void figure_animal::moveto(tile2i tile) {
    base.advance_action(16);
}

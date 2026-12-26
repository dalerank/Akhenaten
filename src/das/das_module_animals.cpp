#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "city/city_figures.h"
#include "das/das_types.h"
#include "figure/figure.h"
#include "grid/figure.h"
#include "grid/grid.h"
#include "grid/ring.h"
#include "grid/terrain.h"

namespace {

    struct das_animal_bindings {
        static bool tile_is_surrounded_by(const tile2i& tile, int32_t terrain) {
            for (int y = tile.y() - 1; y <= tile.y() + 1; y++) {
                for (int x = tile.x() - 1; x <= tile.x() + 1; x++) {
                    const tile2i t(x, y);
                    if (!t.valid() || !map_grid_is_inside(t, 1) || !map_terrain_is(t, terrain)) {
                        return false;
                    }
                }
            }
            return true;
        }

        static bool has_figure_except(const tile2i& tile, e_figure_type skip_type) {
            if (!tile.valid() || !map_grid_is_inside(tile, 1)) {
                return false;
            }
            int id = map_figure_id_get(tile);
            for (int steps = 0; id > 0 && steps < MAX_FIGURES; ++steps) {
                const figure* f = figure_get(id);
                if (f->type != skip_type) {
                    return true;
                }
                id = f->next_figure;
            }
            return false;
        }

        static int32_t ring_next_figure(const tile2i& center, int32_t from, int32_t end, e_figure_type skip_type) {
            for (int index = from; index < end; ++index) {
                const ring_tile* spot = map_ring_tile(index);
                if (has_figure_except(tile2i(center.x() + spot->x, center.y() + spot->y), skip_type)) {
                    return index;
                }
            }
            return end;
        }
    };

} // namespace

void das_bind_animals(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_animal_bindings;
    const auto read = SideEffects::accessExternal;

    addConstant(module, "MOVE_TERRAIN", (int32_t)EMOVE_TERRAIN);
    addConstant(module, "TERRAIN_IMPASSABLE_ANTELOPE", (int32_t)TERRAIN_IMPASSABLE_ANTELOPE);
    addConstant(module, "TERRAIN_IMPASSABLE_HYENA", (int32_t)TERRAIN_IMPASSABLE_HYENA);

    addExtern<DAS_BIND_FUN(B::tile_is_surrounded_by)>(module, lib, "is_surrounded_by", read, "B::tile_is_surrounded_by")
      ->args({"tile", "terrain"});
    addExtern<DAS_BIND_FUN(B::ring_next_figure)>(module, lib, "map_ring_next_figure", read, "B::ring_next_figure")
      ->args({"center", "from", "end", "skip_type"});
}

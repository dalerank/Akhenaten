#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "city/city_figures.h"
#include "figure/figure.h"
#include "grid/figure.h"
#include "grid/grid.h"
#include "grid/terrain.h"
#include "io/gamestate/boilerplate.h"
#include "scenario/scenario.h"

#include <array>

struct das_figure_view {
    int32_t id = 0;

    const figure& record() const { return *figure_get(id); }
    das::int2 tile() const { return das::int2(record().tile.x(), record().tile.y()); }
    int32_t type() const { return (int32_t)record().type; }
    bool alive() const { return record().is_alive(); }
    int32_t damage() const { return (int32_t)record().damage; }
    int32_t next_on_tile() const { return (int32_t)record().next_figure; }
};

MAKE_TYPE_FACTORY(Figure, figure);
MAKE_TYPE_FACTORY(FigureView, das_figure_view);

namespace {

    struct das_city_bindings {
        static const das_figure_view* figure_view(int32_t id) {
            static const std::array<das_figure_view, MAX_FIGURES> views = [] {
                std::array<das_figure_view, MAX_FIGURES> result{};
                for (int i = 0; i < MAX_FIGURES; i++) {
                    result[i].id = i;
                }
                return result;
            }();
            return (id > 0 && id < MAX_FIGURES) ? &views[id] : nullptr;
        }

        static int32_t map_figure_at(das::int2 t) {
            const tile2i tile(t.x, t.y);
            if (!tile.valid() || !map_grid_is_inside(tile, 1)) {
                return 0;
            }
            return map_figure_id_get(tile);
        }

        static void figure_move(figure& f, das::int2 t) {
            const tile2i tile(t.x, t.y);
            if (!tile.valid() || !map_grid_is_inside(tile, 1)) {
                return;
            }
            f.map_figure_remove();
            f.previous_tile = f.tile;
            f.tile = tile;
            f.cc_coords.x = 15 * tile.x();
            f.cc_coords.y = 15 * tile.y();
            f.map_figure_add();
        }

        static int32_t figure_type(const figure& f) { return (int32_t)f.type; }

        static das::int2 figure_tile(const figure& f) { return das::int2(f.tile.x(), f.tile.y()); }

        static das::int2 figure_destination(const figure& f) {
            return das::int2(f.destination_tile.x(), f.destination_tile.y());
        }

        static void figure_set_destination(figure& f, das::int2 t) { f.destination_tile = tile2i(t.x, t.y); }

        static int32_t figure_spawn(int32_t type, das::int2 t) {
            if (type <= FIGURE_NONE || type >= FIGURE_MAX) {
                return 0;
            }
            const tile2i tile(t.x, t.y);
            if (!tile.valid() || !map_grid_is_inside(tile, 1)) {
                return 0;
            }
            figure* f = figure_create((e_figure_type)type, tile, DIR_0_TOP_RIGHT);
            return (f && f->id > 0 && f->is_alive()) ? f->id : 0;
        }

        static int32_t map_terrain(das::int2 t) {
            const tile2i tile(t.x, t.y);
            if (!tile.valid() || !map_grid_is_inside(tile, 1)) {
                return 0;
            }
            return map_terrain_get(tile);
        }

        static figure* figure_at(int32_t id) {
            if (id <= 0 || id >= MAX_FIGURES) {
                return nullptr;
            }
            figure* f = figure_get(id);
            return f->is_alive() ? f : nullptr;
        }

        static das::int2 map_size() { return das::int2(scenario().map.width, scenario().map.height); }

        static bool load_map(const char* path) { return path && GamestateIO::load_map(path, false, true); }
    };

} // namespace

namespace das {

    struct FigureAnnotation : ManagedStructureAnnotation<figure, false, false> {
        FigureAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Figure", ml) {
            addField<DAS_BIND_MANAGED_FIELD(id)>("id", "id");
            addField<DAS_BIND_MANAGED_FIELD(wait_ticks)>("wait_ticks", "wait_ticks");
            addField<DAS_BIND_MANAGED_FIELD(action_state)>("action_state", "action_state");
        }
    };

    struct FigureViewAnnotation : ManagedStructureAnnotation<das_figure_view, false, false> {
        FigureViewAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("FigureView", ml) {
            addField<DAS_BIND_MANAGED_FIELD(id)>("id", "id");
            addProperty<DAS_BIND_MANAGED_PROP(tile)>("tile", "tile");
            addProperty<DAS_BIND_MANAGED_PROP(type)>("figure_type", "type");
            addProperty<DAS_BIND_MANAGED_PROP(alive)>("alive", "alive");
            addProperty<DAS_BIND_MANAGED_PROP(damage)>("damage", "damage");
            addProperty<DAS_BIND_MANAGED_PROP(next_on_tile)>("next_on_tile", "next_on_tile");
        }
    };

} // namespace das

class Module_Akhenaten : public das::Module {
public:
    Module_Akhenaten() : Module("akhenaten") {
        using namespace das;
        ModuleLibrary lib(this);
        lib.addBuiltInModule();

        addAnnotation(new FigureAnnotation(lib));
        addAnnotation(new FigureViewAnnotation(lib));

        addConstant(*this, "FIGURE_HIPPO", (int32_t)FIGURE_HIPPO);
        addConstant(*this, "MAX_FIGURES", (int32_t)MAX_FIGURES);
        addConstant(*this, "TERRAIN_WATER", (int32_t)TERRAIN_WATER);
        addConstant(*this, "TERRAIN_DIKE", (int32_t)TERRAIN_DIKE);

        addExtern<DAS_BIND_FUN(das_city_bindings::figure_type)>(*this, lib, "figure_type", SideEffects::none,
          "das_city_bindings::figure_type")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_tile)>(*this, lib, "figure_tile", SideEffects::none,
          "das_city_bindings::figure_tile")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_destination)>(*this, lib, "figure_destination",
          SideEffects::none, "das_city_bindings::figure_destination")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_set_destination)>(*this, lib, "figure_set_destination",
          SideEffects::modifyArgument, "das_city_bindings::figure_set_destination")
          ->args({"f", "tile"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_spawn)>(*this, lib, "figure_spawn",
          SideEffects::modifyExternal, "das_city_bindings::figure_spawn")
          ->args({"type", "tile"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_at)>(*this, lib, "figure_at", SideEffects::accessExternal,
          "das_city_bindings::figure_at")
          ->args({"id"});
        addExtern<DAS_BIND_FUN(das_city_bindings::map_terrain)>(*this, lib, "map_terrain", SideEffects::accessExternal,
          "das_city_bindings::map_terrain")
          ->args({"tile"});
        addExtern<DAS_BIND_FUN(das_city_bindings::map_size)>(*this, lib, "map_size", SideEffects::accessExternal,
          "das_city_bindings::map_size");
        addExtern<DAS_BIND_FUN(das_city_bindings::load_map)>(*this, lib, "load_map", SideEffects::modifyExternal,
          "das_city_bindings::load_map")
          ->args({"path"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_view)>(*this, lib, "figure_view", SideEffects::accessExternal,
          "das_city_bindings::figure_view")
          ->args({"id"});
        addExtern<DAS_BIND_FUN(das_city_bindings::map_figure_at)>(*this, lib, "map_figure_at",
          SideEffects::accessExternal, "das_city_bindings::map_figure_at")
          ->args({"tile"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_move)>(*this, lib, "figure_move", SideEffects::modifyArgument,
          "das_city_bindings::figure_move")
          ->args({"f", "tile"});
    }
};

REGISTER_MODULE(Module_Akhenaten);

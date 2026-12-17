#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "city/city_figures.h"
#include "core/random.h"
#include "core/system_time.h"
#include "das/das_types.h"
#include "figure/formation.h"
#include "figure/formation_layout.h"
#include "grid/figure.h"
#include "grid/grid.h"
#include "grid/ring.h"
#include "grid/terrain.h"
#include "io/gamestate/boilerplate.h"
#include "scenario/scenario.h"

#include <array>

struct das_figure_view {
    int32_t id = 0;

    const figure& record() const { return *figure_get(id); }
    das::int2 tile() const { return das::int2(record().tile.x(), record().tile.y()); }
    int32_t type() const { return (int32_t)record().type; }
    int32_t category() const { return (int32_t)record().category(); }
    int32_t action_state() const { return (int32_t)record().action_state; }
    bool alive() const { return record().is_alive(); }
    int32_t damage() const { return (int32_t)record().damage; }
    int32_t next_on_tile() const { return (int32_t)record().next_figure; }
};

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

        static das::int2 to_int2(tile2i tile) { return das::int2(tile.x(), tile.y()); }

        static void figure_route_remove(figure& f) { f.route_remove(); }
        static void figure_move_ticks(figure& f, int32_t ticks) { f.move_ticks(ticks); }
        static void figure_advance_action(figure& f, int32_t action) { f.advance_action((short)action); }
        static void figure_set_move_type(figure& f, int32_t type) { f.allow_move_type = (e_move_type)type; }
        static void figure_set_flag(figure& f, int32_t flag, bool value) { f.set_flag((e_figure_flag)flag, value); }
        static bool figure_in_attack(const figure& f) { return f.in_attack(); }
        static void figure_fight(figure& f) { f.figure_combat_handle_attack(); }
        static void figure_poof(figure& f) { f.poof(); }
        static void figure_play_attack_sound(figure& f) { f.play_attack_sound(); }
        static void figure_play_die_sound(figure& f) { f.play_die_sound(); }
        static bool figure_is_scared(const figure& f) { return f.is_scared(); }
        static void figure_default_image(figure& f) { f.dcast()->figure_impl::main_image_update(); }
        static void figure_default_animation(figure& f) { f.dcast()->figure_impl::update_animation(); }
        static void figure_set_animation_frame(figure& f, int32_t frame) { f.animctx.frame = (uint16_t)frame; }

        static void figure_set_animation(figure& f, const char* key) {
            f.dcast()->image_set_animation(xstring(key ? key : ""));
        }

        static int32_t figure_first_image(figure& f, const char* key) {
            return f.dcast()->anim(xstring(key ? key : "")).first_img();
        }

        static void* figure_runtime_data(figure& f) { return f.runtime_data; }

        static das::int2 herd_destination(const figure& f) {
            const formation* herd = formations().get(f.formation_id);
            return to_int2(herd ? herd->destination : tile2i::invalid);
        }

        static das::int2 herd_home(const figure& f) {
            const formation* herd = formations().get(f.formation_id);
            return to_int2(herd ? herd->home : tile2i::invalid);
        }

        static das::int2 herd_layout_offset(int32_t index) {
            return to_int2(formation_layout_position(FORMATION_HERD, index));
        }

        static void city_add_animal() { city_figures().add_animal(); }

        static void random_reseed_from_clock() { anti_scum_reseed_from_clock(time_get_millis()); }
        static int32_t random_byte() { return ::random_byte(); }

        static bool tile_valid(das::int2 t) { return tile2i(t.x, t.y).valid(); }

        static bool map_is_inside(das::int2 t) {
            const tile2i tile(t.x, t.y);
            return tile.valid() && map_grid_is_inside(tile, 1);
        }

        static das::int2 map_neighbour(das::int2 t, int32_t direction) {
            const tile2i tile(t.x, t.y);
            return to_int2(tile2i(tile.grid_offset() + map_grid_direction_delta(direction)));
        }

        static das::int2 map_ring_offset(int32_t index) {
            const ring_tile* tile = map_ring_tile(index);
            return das::int2(tile->x, tile->y);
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
            addField<DAS_BIND_MANAGED_FIELD(main_image_id)>("main_image_id", "main_image_id");
            addField<DAS_BIND_MANAGED_FIELD(direction)>("direction", "direction");
            addField<DAS_BIND_MANAGED_FIELD(previous_tile_direction)>("previous_tile_direction",
              "previous_tile_direction");
            addField<DAS_BIND_MANAGED_FIELD(speed_multiplier)>("speed_multiplier", "speed_multiplier");
            addField<DAS_BIND_MANAGED_FIELD(index_in_formation)>("index_in_formation", "index_in_formation");
            addField<DAS_BIND_MANAGED_FIELD(target_figure_id)>("target_figure_id", "target_figure_id");
            addField<DAS_BIND_MANAGED_FIELD(opponent_id)>("opponent_id", "opponent_id");
            addField<DAS_BIND_MANAGED_FIELD(use_cross_country)>("use_cross_country", "use_cross_country");
            addField<DAS_BIND_MANAGED_FIELD(roam_wander_freely)>("roam_wander_freely", "roam_wander_freely");
            addField<DAS_BIND_MANAGED_FIELD(terrain_usage)>("terrain_usage", "terrain_usage");
        }
    };

    struct FigureViewAnnotation : ManagedStructureAnnotation<das_figure_view, false, false> {
        FigureViewAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("FigureView", ml) {
            addField<DAS_BIND_MANAGED_FIELD(id)>("id", "id");
            addProperty<DAS_BIND_MANAGED_PROP(tile)>("tile", "tile");
            addProperty<DAS_BIND_MANAGED_PROP(type)>("figure_type", "type");
            addProperty<DAS_BIND_MANAGED_PROP(category)>("category", "category");
            addProperty<DAS_BIND_MANAGED_PROP(action_state)>("action_state", "action_state");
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

        for (int type = FIGURE_NONE; type < FIGURE_MAX; type++) {
            if (pcstr name = e_figure_type_tokens.name((e_figure_type)type); name && *name) {
                addConstant(*this, name, (int32_t)type);
            }
        }
        addConstant(*this, "FIGURE_DATA_SIZE", (int32_t)sizeof(figure::runtime_data));
        addConstant(*this, "FIGURE_CATEGORY_INACTIVE", (int32_t)figure_category_inactive);
        addConstant(*this, "FIGURE_FLAG_IN_ATTACK", (int32_t)e_figure_flag_inattack);
        addConstant(*this, "FIGURE_FLAG_INVISIBLE", (int32_t)e_figure_flag_invisible);
        addConstant(*this, "FIGURE_FLAG_SCARED", (int32_t)e_figure_flag_scared);
        addConstant(*this, "ACTION_CORPSE", (int32_t)FIGURE_ACTION_149_CORPSE);
        addConstant(*this, "ACTION_HUNTED", (int32_t)ACTION_12_HERD_HUNTED);
        addConstant(*this, "MOVE_AMPHIBIAN", (int32_t)EMOVE_AMPHIBIAN);
        addConstant(*this, "DIR_NONE", (int32_t)DIR_FIGURE_NONE);
        addConstant(*this, "DIR_REROUTE", (int32_t)DIR_FIGURE_REROUTE);
        addConstant(*this, "DIR_CAN_NOT_REACH", (int32_t)DIR_FIGURE_CAN_NOT_REACH);
        addConstant(*this, "HERD_LAYOUT_SPOTS", (int32_t)FORMATION_LAYOUT_SPOTS);
        addConstant(*this, "TERRAIN_USAGE_AMPHIBIA", (int32_t)TERRAIN_USAGE_AMPHIBIA);
        addConstant(*this, "TERRAIN_USAGE_ANIMAL", (int32_t)TERRAIN_USAGE_ANIMAL);
        addConstant(*this, "MAX_FIGURES", (int32_t)MAX_FIGURES);
        addConstant(*this, "TERRAIN_WATER", (int32_t)TERRAIN_WATER);
        addConstant(*this, "TERRAIN_DIKE", (int32_t)TERRAIN_DIKE);
        addConstant(*this, "TERRAIN_IMPASSABLE_HIPPO", (int32_t)TERRAIN_IMPASSABLE_HIPPO);
        addConstant(*this, "TERRAIN_IMPASSABLE_OSTRICH", (int32_t)TERRAIN_IMPASSABLE_OSTRICH);

        addExtern<DAS_BIND_FUN(das_city_bindings::figure_type)>(*this, lib, ".`figure_type",
          SideEffects::accessExternal, "das_city_bindings::figure_type")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_tile)>(*this, lib, ".`tile", SideEffects::accessExternal,
          "das_city_bindings::figure_tile")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_destination)>(*this, lib, ".`destination",
          SideEffects::accessExternal, "das_city_bindings::figure_destination")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_set_destination)>(*this, lib, "set_destination",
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
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_move)>(*this, lib, "set_tile", SideEffects::modifyArgument,
          "das_city_bindings::figure_move")
          ->args({"f", "tile"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_route_remove)>(*this, lib, "route_remove",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_route_remove")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_move_ticks)>(*this, lib, "move_ticks",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_move_ticks")
          ->args({"f", "ticks"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_advance_action)>(*this, lib, "advance_action",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_advance_action")
          ->args({"f", "action"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_set_move_type)>(*this, lib, "set_move_type",
          SideEffects::modifyArgument, "das_city_bindings::figure_set_move_type")
          ->args({"f", "type"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_set_flag)>(*this, lib, "set_flag", SideEffects::modifyArgument,
          "das_city_bindings::figure_set_flag")
          ->args({"f", "flag", "value"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_in_attack)>(*this, lib, ".`in_attack",
          SideEffects::accessExternal, "das_city_bindings::figure_in_attack")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_is_scared)>(*this, lib, ".`is_scared",
          SideEffects::accessExternal, "das_city_bindings::figure_is_scared")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_fight)>(*this, lib, "fight",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_fight")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_poof)>(*this, lib, "poof",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_poof")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_play_attack_sound)>(*this, lib, "play_attack_sound",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_play_attack_sound")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_play_die_sound)>(*this, lib, "play_die_sound",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_play_die_sound")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_default_image)>(*this, lib, "set_default_image",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_default_image")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_default_animation)>(*this, lib, "set_default_animation",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_default_animation")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_set_animation_frame)>(*this, lib, "set_animation_frame",
          SideEffects::modifyArgument, "das_city_bindings::figure_set_animation_frame")
          ->args({"f", "frame"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_set_animation)>(*this, lib, "set_animation",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_set_animation")
          ->args({"f", "key"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_first_image)>(*this, lib, "first_image",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_first_image")
          ->args({"f", "key"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_runtime_data)>(*this, lib, "runtime_data",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_runtime_data")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::herd_destination)>(*this, lib, ".`herd_destination",
          SideEffects::accessExternal, "das_city_bindings::herd_destination")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::herd_home)>(*this, lib, ".`herd_home", SideEffects::accessExternal,
          "das_city_bindings::herd_home")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::herd_layout_offset)>(*this, lib, "herd_layout_offset",
          SideEffects::accessExternal, "das_city_bindings::herd_layout_offset")
          ->args({"index"});
        addExtern<DAS_BIND_FUN(das_city_bindings::city_add_animal)>(*this, lib, "city_add_animal",
          SideEffects::modifyExternal, "das_city_bindings::city_add_animal");
        addExtern<DAS_BIND_FUN(::random_generate_next)>(*this, lib, "random_next", SideEffects::modifyExternal,
          "::random_generate_next");
        addExtern<DAS_BIND_FUN(das_city_bindings::random_byte)>(*this, lib, "random_byte", SideEffects::accessExternal,
          "das_city_bindings::random_byte");
        addExtern<DAS_BIND_FUN(das_city_bindings::random_reseed_from_clock)>(*this, lib, "random_reseed_from_clock",
          SideEffects::modifyExternal, "das_city_bindings::random_reseed_from_clock");
        addExtern<DAS_BIND_FUN(das_city_bindings::tile_valid)>(*this, lib, "tile_valid", SideEffects::accessExternal,
          "das_city_bindings::tile_valid")
          ->args({"tile"});
        addExtern<DAS_BIND_FUN(das_city_bindings::map_is_inside)>(*this, lib, "map_is_inside",
          SideEffects::accessExternal, "das_city_bindings::map_is_inside")
          ->args({"tile"});
        addExtern<DAS_BIND_FUN(das_city_bindings::map_neighbour)>(*this, lib, "map_neighbour",
          SideEffects::accessExternal, "das_city_bindings::map_neighbour")
          ->args({"tile", "direction"});
        addExtern<DAS_BIND_FUN(::map_ring_start)>(*this, lib, "map_ring_start", SideEffects::accessExternal,
          "::map_ring_start")
          ->args({"size", "distance"});
        addExtern<DAS_BIND_FUN(::map_ring_end)>(*this, lib, "map_ring_end", SideEffects::accessExternal,
          "::map_ring_end")
          ->args({"size", "distance"});
        addExtern<DAS_BIND_FUN(das_city_bindings::map_ring_offset)>(*this, lib, "map_ring_offset",
          SideEffects::accessExternal, "das_city_bindings::map_ring_offset")
          ->args({"index"});
    }
};

REGISTER_MODULE(Module_Akhenaten);

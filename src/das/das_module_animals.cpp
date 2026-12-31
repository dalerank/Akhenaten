#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include <algorithm>
#include <cmath>

#include "city/city_figures.h"
#include "core/random.h"
#include "das/das_types.h"
#include "figure/formation.h"
#include "figure/formation_layout.h"
#include "figuretype/figure_animal.h"
#include "grid/building.h"
#include "grid/figure.h"
#include "grid/grid.h"
#include "grid/ring.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"

namespace {

    struct das_animal_bindings {
        static tile2i tile_copy(const tile2i& tile) { return tile2i(tile.x(), tile.y()); }

        static tile2i formation_tile(const formation& m) { return tile_copy(m.tile); }
        static tile2i formation_home(const formation& m) { return tile_copy(m.home); }
        static void formation_set_home(formation& m, const tile2i& tile) { m.home = tile; }
        static tile2i formation_destination(const formation& m) { return tile_copy(m.destination); }
        static void formation_set_destination(formation& m, const tile2i& tile) { m.destination = tile; }
        static int32_t formation_advance_ticks(const formation& m) { return m.enemy_state.duration_advance; }
        static void formation_set_advance_ticks(formation& m, int32_t value) { m.enemy_state.duration_advance = value; }

        static tile2i formation_free_spot_near(const formation& m, const tile2i& target) {
            const auto spot = m.free_spot_near(target);
            return spot.valid ? tile_copy(spot.tile) : tile2i();
        }

        static formation* figure_herd(const figure& f) { return formations().get(f.formation_id); }

        static das::int2 formation_layout_offset(int32_t layout, int32_t index) {
            const tile2i offset = formation_layout_position(layout, index);
            return das::int2(offset.x(), offset.y());
        }

        static figure* figure_add(e_figure_type type, const tile2i& tile, int32_t direction) {
            return figure_create(type, tile, direction);
        }

        static bool figure_has_animation(figure& f, const char* key) {
            return f.dcast()->anim().data.count(xstring(key ? key : "")) > 0;
        }

        static int32_t figure_animation_frames(figure& f, const char* key) {
            return f.dcast()->anim(xstring(key ? key : "")).max_frames;
        }

        static int32_t figure_animation_ticks(figure& f, const char* key) {
            const animation_t& anim = f.dcast()->anim(xstring(key ? key : ""));
            return anim.max_frames * anim.duration;
        }

        static int32_t figure_image_direction(figure& f) { return f.figure_image_direction(); }

        static bool figure_do_goto(figure& f, const tile2i& tile, int32_t terrain_usage, int32_t next_action,
          int32_t fail_action) {
            return f.do_goto(tile, terrain_usage, (short)next_action, (short)fail_action);
        }

        static void figure_kill(figure& f) { f.kill(); }

        static void figure_attack(figure& f, int32_t target_id) {
            figure* target = figure_get(target_id);
            if (figure_impl* impl = target ? target->dcast() : nullptr) {
                impl->on_attacked(&f);
            }
        }

        static void set_targeted_by(int32_t id, int32_t hunter_id) {
            if (id > 0 && id < MAX_FIGURES) {
                figure_get(id)->targeted_by_figure_id = (short)hunter_id;
            }
        }

        static int32_t next_figure(int32_t id) {
            for (int next = std::max(id, 0) + 1; next < MAX_FIGURES; ++next) {
                if (figure_get(next)->is_valid()) {
                    return next;
                }
            }
            return 0;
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

        static int32_t square_start(int32_t ring) { return 4 * ring * ring; }

        static int square_ring(int index) { return (int)std::sqrt((float)std::max(index, 0)) / 2; }

        static das::int2 square_ring_offset(int ring, int spot) {
            const int size = ring * 2 + 1;
            const int step = spot % size;
            switch (spot / size) {
            case 0:
                return das::int2(step - ring, -ring);
            case 1:
                return das::int2(ring, step - ring);
            case 2:
                return das::int2(ring - step, ring);
            default:
                return das::int2(-ring, ring - step);
            }
        }

        static das::int2 square_offset(int32_t index) {
            const int ring = square_ring(index);
            return square_ring_offset(ring, std::max(index, 0) - square_start(ring));
        }

        static int32_t square_next_figure(const tile2i& center, int32_t from, int32_t end, e_figure_type skip_type) {
            int ring = square_ring(from);
            for (int index = std::max(from, 0); index < end; ++index) {
                if (index >= square_start(ring + 1)) {
                    ++ring;
                }
                const das::int2 spot = square_ring_offset(ring, index - square_start(ring));
                if (has_figure_except(tile2i(center.x() + spot.x, center.y() + spot.y), skip_type)) {
                    return index;
                }
            }
            return end;
        }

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

        static int32_t tile_building_id(const tile2i& tile) { return map_building_at(tile); }

        static bool animal_can_travel(const tile2i& from, const tile2i& to) {
            return routing().animal_can_travel(from, to);
        }

        static int32_t random_short() { return ::random_short(); }
        static int32_t random_crt() { return anti_scum_random_15bit(); }

        static tile2i random_around_point(const tile2i& center, const tile2i& from, int32_t step, int32_t bias,
          int32_t max_distance) {
            return ::random_around_point(center, from, step, bias, max_distance);
        }
    };

} // namespace

namespace das {

    struct FormationAnnotation : ManagedStructureAnnotation<formation, false, false> {
        FormationAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Formation", ml) {
            addField<DAS_BIND_MANAGED_FIELD(id)>("id", "id");
            addField<DAS_BIND_MANAGED_FIELD(in_use)>("in_use", "in_use");
            addField<DAS_BIND_MANAGED_FIELD(figure_type)>("figure_type", "figure_type");
            addField<DAS_BIND_MANAGED_FIELD(num_figures)>("num_figures", "num_figures");
            addField<DAS_BIND_MANAGED_FIELD(max_figures)>("max_figures", "max_figures");
            addField<DAS_BIND_MANAGED_FIELD(herd_spawn_delay)>("herd_spawn_delay", "herd_spawn_delay");
            addField<DAS_BIND_MANAGED_FIELD(herd_direction)>("herd_direction", "herd_direction");
            addField<DAS_BIND_MANAGED_FIELD(batalion_id)>("batalion_id", "batalion_id");
            addField<DAS_BIND_MANAGED_FIELD(morale)>("morale", "morale");
            addField<DAS_BIND_MANAGED_FIELD(experience)>("experience", "experience");
            addField<DAS_BIND_MANAGED_FIELD(total_damage)>("total_damage", "total_damage");
            addField<DAS_BIND_MANAGED_FIELD(max_total_damage)>("max_total_damage", "max_total_damage");
            addField<DAS_BIND_MANAGED_FIELD(cursed_by_seth)>("cursed_by_seth", "cursed_by_seth");
            addField<DAS_BIND_MANAGED_FIELD(own_batalion)>("own_batalion", "own_batalion");
            addField<DAS_BIND_MANAGED_FIELD(in_distant_battle)>("in_distant_battle", "in_distant_battle");
            addField<DAS_BIND_MANAGED_FIELD(ship_figure_id)>("ship_figure_id", "ship_figure_id");
            addField<DAS_BIND_MANAGED_FIELD(batalion_recruit_type)>("recruit_type", "batalion_recruit_type");
            addField<DAS_BIND_MANAGED_FIELD(building_id)>("building_id", "building_id");
            addField<DAS_BIND_MANAGED_FIELD(faction_id)>("faction_id", "faction_id");
            addField<DAS_BIND_MANAGED_FIELD(is_at_fort)>("is_at_fort", "is_at_fort");
            addField<DAS_BIND_MANAGED_FIELD(is_halted)>("is_halted", "is_halted");
            addField<DAS_BIND_MANAGED_FIELD(standard_figure_id)>("standard_figure_id", "standard_figure_id");
            addField<DAS_BIND_MANAGED_FIELD(is_herd)>("is_herd", "is_herd");
            addField<DAS_BIND_MANAGED_FIELD(reseach_radius)>("reseach_radius", "reseach_radius");
            addField<DAS_BIND_MANAGED_FIELD(orientation)>("orientation", "orientation");
            addField<DAS_BIND_MANAGED_FIELD(ticks_without_target)>("ticks_without_target", "ticks_without_target");
            addField<DAS_BIND_MANAGED_FIELD(destination_building_id)>("destination_building_id",
              "destination_building_id");
            addField<DAS_BIND_MANAGED_FIELD(empire_service)>("empire_service", "empire_service");
            addField<DAS_BIND_MANAGED_FIELD(request_event_id)>("request_event_id", "request_event_id");
            addField<DAS_BIND_MANAGED_FIELD(missile_attack_timeout)>("missile_attack_timeout",
              "missile_attack_timeout");
            addField<DAS_BIND_MANAGED_FIELD(missile_attack_formation_id)>("missile_attack_formation_id",
              "missile_attack_formation_id");
            addField<DAS_BIND_MANAGED_FIELD(enemy_type)>("enemy_type", "enemy_type");
            addField<DAS_BIND_MANAGED_FIELD(enemy_batalion_index)>("enemy_batalion_index", "enemy_batalion_index");
        }
    };

} // namespace das

void das_bind_animals(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_animal_bindings;
    const auto pure = SideEffects::none;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    const auto change_external = SideEffects::modifyExternal;
    module.addAnnotation(new FormationAnnotation(lib));

    addConstant(module, "MOVE_TERRAIN", (int32_t)EMOVE_TERRAIN);
    addConstant(module, "DIR_TOP_RIGHT", (int32_t)DIR_0_TOP_RIGHT);
    addConstant(module, "FORMATION_HERD", (int32_t)FORMATION_HERD);
    addConstant(module, "FORMATION_TORTOISE", (int32_t)FORMATION_TORTOISE);
    addConstant(module, "TERRAIN_IMPASSABLE_ANTELOPE", (int32_t)TERRAIN_IMPASSABLE_ANTELOPE);
    addConstant(module, "TERRAIN_IMPASSABLE_HYENA", (int32_t)TERRAIN_IMPASSABLE_HYENA);

    addExtern<DAS_BIND_FUN(B::formation_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, ".`tile", read,
      "B::formation_tile")
      ->args({"m"});
    addExtern<DAS_BIND_FUN(B::formation_home), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, ".`home", read,
      "B::formation_home")
      ->args({"m"});
    addExtern<DAS_BIND_FUN(B::formation_set_home)>(module, lib, ".`home`clone", SideEffects::modifyArgument,
      "B::formation_set_home")
      ->args({"m", "tile"});
    addExtern<DAS_BIND_FUN(B::formation_destination), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, ".`destination",
      read, "B::formation_destination")
      ->args({"m"});
    addExtern<DAS_BIND_FUN(B::formation_set_destination)>(module, lib, ".`destination`clone",
      SideEffects::modifyArgument, "B::formation_set_destination")
      ->args({"m", "tile"});
    addExtern<DAS_BIND_FUN(B::formation_advance_ticks)>(module, lib, ".`advance_ticks", read,
      "B::formation_advance_ticks")
      ->args({"m"});
    addExtern<DAS_BIND_FUN(B::formation_set_advance_ticks)>(module, lib, ".`advance_ticks`clone",
      SideEffects::modifyArgument, "B::formation_set_advance_ticks")
      ->args({"m", "value"});
    addExtern<DAS_BIND_FUN(B::formation_free_spot_near), SimNode_ExtFuncCallAndCopyOrMove>(module, lib,
      "free_spot_near", change_external, "B::formation_free_spot_near")
      ->args({"m", "target"});
    addExtern<DAS_BIND_FUN(B::figure_herd)>(module, lib, ".`herd", read, "B::figure_herd")->args({"f"});
    addExtern<DAS_BIND_FUN(B::formation_layout_offset)>(module, lib, "formation_layout_offset", read,
      "B::formation_layout_offset")
      ->args({"layout", "index"});

    addExtern<DAS_BIND_FUN(B::figure_add)>(module, lib, "figure_create", change_external, "B::figure_add")
      ->args({"type", "tile", "direction"});
    addExtern<DAS_BIND_FUN(B::figure_has_animation)>(module, lib, "has_animation", read, "B::figure_has_animation")
      ->args({"f", "key"});
    addExtern<DAS_BIND_FUN(B::figure_animation_frames)>(module, lib, "animation_frames", read,
      "B::figure_animation_frames")
      ->args({"f", "key"});
    addExtern<DAS_BIND_FUN(B::figure_animation_ticks)>(module, lib, "animation_ticks", read,
      "B::figure_animation_ticks")
      ->args({"f", "key"});
    addExtern<DAS_BIND_FUN(B::figure_image_direction)>(module, lib, ".`image_direction", read,
      "B::figure_image_direction")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_do_goto)>(module, lib, "do_goto", change, "B::figure_do_goto")
      ->args({"f", "tile", "terrain_usage", "next_action", "fail_action"});
    addExtern<DAS_BIND_FUN(B::figure_kill)>(module, lib, "kill", change, "B::figure_kill")->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_attack)>(module, lib, "attack", change, "B::figure_attack")
      ->args({"f", "target_id"});
    addExtern<DAS_BIND_FUN(B::set_targeted_by)>(module, lib, "set_targeted_by", change_external, "B::set_targeted_by")
      ->args({"id", "hunter_id"});

    addExtern<DAS_BIND_FUN(B::next_figure)>(module, lib, "next_figure", read, "B::next_figure")->args({"id"});
    addExtern<DAS_BIND_FUN(B::ring_next_figure)>(module, lib, "map_ring_next_figure", read, "B::ring_next_figure")
      ->args({"center", "from", "end", "skip_type"});
    addExtern<DAS_BIND_FUN(B::square_start)>(module, lib, "map_square_start", read, "B::square_start")->args({"ring"});
    addExtern<DAS_BIND_FUN(B::square_offset)>(module, lib, "map_square_offset", read, "B::square_offset")
      ->args({"index"});
    addExtern<DAS_BIND_FUN(B::square_next_figure)>(module, lib, "map_square_next_figure", read, "B::square_next_figure")
      ->args({"center", "from", "end", "skip_type"});

    addExtern<DAS_BIND_FUN(B::tile_is_surrounded_by)>(module, lib, "is_surrounded_by", read, "B::tile_is_surrounded_by")
      ->args({"tile", "terrain"});
    addExtern<DAS_BIND_FUN(B::tile_building_id)>(module, lib, "building_id", read, "B::tile_building_id")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::animal_can_travel)>(module, lib, "animal_can_travel", change_external,
      "B::animal_can_travel")
      ->args({"from", "to"});
    addExtern<DAS_BIND_FUN(B::random_short)>(module, lib, "random_short", read, "B::random_short");
    addExtern<DAS_BIND_FUN(random_hash)>(module, lib, "random_hash", SideEffects::none, "random_hash")
      ->args({"a", "b", "c"});
    addExtern<DAS_BIND_FUN(B::random_crt)>(module, lib, "random_crt", change_external, "B::random_crt");
    addExtern<DAS_BIND_FUN(B::random_around_point), SimNode_ExtFuncCallAndCopyOrMove>(module, lib,
      "random_around_point", change_external, "B::random_around_point")
      ->args({"center", "from", "step", "bias", "max_distance"});
}

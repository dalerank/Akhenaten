#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_ferry.h"
#include "building/monument_pyramid_figure.h"
#include "city/city_figures.h"
#include "das/das_types.h"
#include "figure/figure.h"
#include "grid/grid.h"
#include "grid/terrain.h"

#include <algorithm>

namespace {

    struct das_ferry_bindings {
        static building_ferry* ferry_of(const building& b) { return const_cast<building&>(b).dcast_ferry(); }

        static building* partner(const building& b) {
            building_ferry* ferry = ferry_of(b);
            return ferry ? ferry->partner() : nullptr;
        }

        static tile2i dock_tile(const building& b) {
            const building_ferry* ferry = ferry_of(b);
            return ferry ? ferry->dock_tile() : tile2i::invalid;
        }

        static int32_t queue_size(const building& b) {
            const building_ferry* ferry = ferry_of(b);
            return ferry ? ferry->queue_size() : 0;
        }

        static int32_t queue_pop(building& b) {
            building_ferry* ferry = ferry_of(b);
            return ferry ? ferry->queue_pop() : 0;
        }

        static void queue_reset(building& b) {
            if (building_ferry* ferry = ferry_of(b)) {
                ferry->queue_reset();
            }
        }

        static int32_t linked_ferry(const building& b) {
            const building_ferry* ferry = ferry_of(b);
            return ferry ? ferry->linked_building_id() : building_ferry::FERRY_LINK_NONE;
        }

        static void set_linked_ferry(building& b, int32_t id) {
            if (building_ferry* ferry = ferry_of(b)) {
                ferry->set_linked_building_id(id);
            }
        }

        static int32_t raw_terrain(const tile2i& tile) {
            const int offset = tile.grid_offset();
            return map_grid_is_valid_offset(offset) ? map_terrain_get(offset) : 0;
        }

        static bool dying(const figure& f) { return f.state == FIGURE_STATE_DYING; }
        static int32_t leading_figure(const figure& f) { return f.leading_figure_id; }

        static int32_t sled_train_leader(const figure& f) {
            int position = 0;
            return pyramid_figure_find_train_leader(f.id, &position);
        }

        static int32_t next_follower(int32_t id) {
            for (int next = std::max(id, 0) + 1; next < MAX_FIGURES; ++next) {
                const figure* f = figure_get(next);
                if (!f->is_alive()) {
                    continue;
                }
                if (f->type == FIGURE_TRADE_CARAVAN_DONKEY || f->type == FIGURE_DELIVERY_BOY || f->type == FIGURE_SLED
                    || f->type == FIGURE_SLED_PULLER) {
                    return next;
                }
            }
            return 0;
        }

        static int32_t ferry_wait_action(figure& f) { return f.dcast()->ferry_wait_action(); }
        static int32_t ferry_ride_action(figure& f) { return f.dcast()->ferry_ride_action(); }
        static int32_t action_before_attack(const figure& f) { return f.action_state_before_attack; }
        static void set_cart_image(figure& f, int32_t image) { f.cart_image_id = (uint16_t)image; }
        static void leave_map(figure& f) { f.map_figure_remove(); }

        static void enter_map(figure& f) { f.map_figure_add(); }

        static void place_off_map(figure& f, const tile2i& tile) {
            f.tile = tile;
            f.previous_tile = tile;
        }

        static void clear_animation_base(figure& f) { f.animctx.base = 0; }

        static void set_directed_image(figure& f, int32_t direction) {
            f.main_image_id
              = f.animctx.start_frame() + f.figure_image_normalize_direction(direction) + 8 * f.animctx.current_frame();
        }
    };

} // namespace

void das_bind_ferries(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_ferry_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    const auto modify = SideEffects::modifyArgument;

    addExtern<DAS_BIND_FUN(B::partner)>(module, lib, "ferry_partner", change, "B::partner")->args({"b"});
    addExtern<DAS_BIND_FUN(B::dock_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "ferry_dock_tile", read,
      "B::dock_tile")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::queue_size)>(module, lib, ".`queue_size", read, "B::queue_size")->args({"b"});
    addExtern<DAS_BIND_FUN(B::queue_pop)>(module, lib, "queue_pop", change, "B::queue_pop")->args({"b"});
    addExtern<DAS_BIND_FUN(B::queue_reset)>(module, lib, "queue_reset", change, "B::queue_reset")->args({"b"});
    addExtern<DAS_BIND_FUN(B::linked_ferry)>(module, lib, ".`linked_ferry", read, "B::linked_ferry")->args({"b"});
    addExtern<DAS_BIND_FUN(B::set_linked_ferry)>(module, lib, ".`linked_ferry`clone", change, "B::set_linked_ferry")
      ->args({"b", "id"});
    addExtern<DAS_BIND_FUN(B::raw_terrain)>(module, lib, ".`raw_terrain", read, "B::raw_terrain")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::dying)>(module, lib, ".`dying", read, "B::dying")->args({"f"});
    addExtern<DAS_BIND_FUN(B::leading_figure)>(module, lib, ".`leading_figure", read, "B::leading_figure")->args({"f"});
    addExtern<DAS_BIND_FUN(B::sled_train_leader)>(module, lib, "sled_train_leader", read, "B::sled_train_leader")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::next_follower)>(module, lib, "next_follower", read, "B::next_follower")->args({"id"});
    addExtern<DAS_BIND_FUN(B::ferry_wait_action)>(module, lib, ".`ferry_wait_action", read, "B::ferry_wait_action")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::ferry_ride_action)>(module, lib, ".`ferry_ride_action", read, "B::ferry_ride_action")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::action_before_attack)>(module, lib, ".`action_before_attack", read,
      "B::action_before_attack")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::set_cart_image)>(module, lib, "set_cart_image", modify, "B::set_cart_image")
      ->args({"f", "image"});
    addExtern<DAS_BIND_FUN(B::leave_map)>(module, lib, "leave_map", change, "B::leave_map")->args({"f"});
    addExtern<DAS_BIND_FUN(B::enter_map)>(module, lib, "enter_map", change, "B::enter_map")->args({"f"});
    addExtern<DAS_BIND_FUN(B::place_off_map)>(module, lib, "place_off_map", modify, "B::place_off_map")
      ->args({"f", "tile"});
    addExtern<DAS_BIND_FUN(B::clear_animation_base)>(module, lib, "clear_animation_base", modify,
      "B::clear_animation_base")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::set_directed_image)>(module, lib, "set_directed_image", modify, "B::set_directed_image")
      ->args({"f", "direction"});
    addConstant(module, "MOVE_WATER", (int32_t)EMOVE_WATER);
    addConstant(module, "FERRY_LINK_UNKNOWN", (int32_t)building_ferry::FERRY_LINK_UNKNOWN);
    addConstant(module, "FERRY_LINK_NONE", (int32_t)building_ferry::FERRY_LINK_NONE);
}

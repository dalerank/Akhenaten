#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_ferry.h"
#include "building/construction/build_planner.h"
#include "building/monument_pyramid_figure.h"
#include "building/planner_preview.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "das/das_types.h"
#include "figure/figure.h"
#include "figure/route.h"
#include "grid/grid.h"
#include "grid/routing/routing.h"
#include "grid/sprite.h"
#include "grid/terrain.h"
#include "grid/water.h"

#include <algorithm>
#include <array>

MAKE_TYPE_FACTORY(PlannerPreview, das_planner_preview);
DAS_BASE_BIND_ENUM_FACTORY(e_ferry_placement, "FerryPlacement")
DAS_BASE_BIND_ENUM_CAST(e_ferry_placement, "FerryPlacement")

namespace {

    struct das_ferry_bindings {
        using path_t = std::array<uint8_t, 500>;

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

        static int32_t sprite_animation(const tile2i& tile) {
            const int offset = tile.grid_offset();
            return map_grid_is_valid_offset(offset) ? map_sprite_animation_at(offset) : 0;
        }

        static int32_t route_max_length() { return building_ferry::current_params().route_max_length; }
        static int32_t route_half_width() { return building_ferry::current_params().route_fan_half_width; }

        static int32_t next_landing(int32_t id) {
            for (int next = std::max(id, 0) + 1; next < (int)MAX_BUILDINGS; ++next) {
                if (building_get(next)->type == BUILDING_FERRY) {
                    return next;
                }
            }
            return 0;
        }

        static tile2i water_beside(const tile2i& tile, int32_t size) {
            tile2i water;
            return map_water_tile_next_to(tile, size, water) ? water : tile2i::invalid;
        }

        static void measure_water_from(const tile2i& tile) { routing().calculate_distances_water_boat(tile); }

        static bool water_path_to(const tile2i& tile) {
            path_t path;
            return map_routing_get_path_on_water(path.data(), tile, false) > 0;
        }

        static int32_t shore_facing(const tile2i& tile, int32_t size) {
            const shore_orientation shore = map_shore_determine_orientation(tile, size, false);
            return shore.match ? shore.orientation_absolute : -1;
        }

        static tile2i shore_tile(const building& b, int32_t index) {
            const int orientation = const_cast<building&>(b).dcast()->get_orientation();
            const water_access_tiles access = map_water_get_access_points(b, orientation, 1);
            return index == 0 ? access.point_a : access.point_b;
        }

        static void clear_lanes() {
            foreach_river_tile([](int offset) {
                if (map_terrain_is(offset, TERRAIN_WATER) && map_terrain_is(offset, TERRAIN_FERRY_ROUTE)
                    && !map_terrain_is(offset, TERRAIN_BUILDING)) {
                    map_terrain_remove(offset, TERRAIN_FERRY_ROUTE);
                }
            });
        }

        static void mark_lane(const tile2i& from, const tile2i& to) {
            path_t path;
            routing().calculate_distances_water_boat(from);
            const int length = map_routing_get_path_on_water(path.data(), to, false, 4);
            map_terrain_add(from.grid_offset(), TERRAIN_FERRY_ROUTE);
            map_terrain_add(to.grid_offset(), TERRAIN_FERRY_ROUTE);
            tile2i step = from;
            int offset = from.grid_offset();
            for (int i = 0; i < length; ++i) {
                map_terrain_add(offset, TERRAIN_FERRY_ROUTE);
                map_routing_adjust_tile_in_direction(path[i], step, offset);
            }
        }

        static void update_citizen_routing() { routing().update_land_citizen(); }

        static e_ferry_placement placement(const das_planner_preview& p) { return p.planner.ferry_placement; }
        static void set_placement(das_planner_preview& p, e_ferry_placement value) {
            p.planner.ferry_placement = value;
        }

        static building* first_landing(const das_planner_preview& p) {
            building* first = building_get(p.planner.ferry_first);
            return first && first->is_valid() && first->dcast_ferry() ? first : nullptr;
        }

        static void set_first_landing(das_planner_preview& p, const building& b) { p.planner.ferry_first = b.id; }

        static building* place_building(das_planner_preview& p) {
            return building_planer_renderer::get(p.planner.build_type)
              .place_building(p.planner, p.tile, p.planner.absolute_orientation, p.variant);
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
    const auto write = SideEffects::modifyExternal;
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
    addExtern<DAS_BIND_FUN(B::sprite_animation)>(module, lib, ".`sprite_animation", read, "B::sprite_animation")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::route_max_length)>(module, lib, "ferry_route_max_length", read, "B::route_max_length");
    addExtern<DAS_BIND_FUN(B::route_half_width)>(module, lib, "ferry_route_half_width", read, "B::route_half_width");
    addExtern<DAS_BIND_FUN(B::next_landing)>(module, lib, "next_ferry_landing", read, "B::next_landing")->args({"id"});
    addExtern<DAS_BIND_FUN(B::water_beside), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "water_beside", read,
      "B::water_beside")
      ->args({"tile", "size"});
    addExtern<DAS_BIND_FUN(B::measure_water_from)>(module, lib, "measure_water_from", write, "B::measure_water_from")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::water_path_to)>(module, lib, "water_path_to", read, "B::water_path_to")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::shore_facing)>(module, lib, "shore_facing", read, "B::shore_facing")
      ->args({"tile", "size"});
    addExtern<DAS_BIND_FUN(B::shore_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "ferry_shore_tile", read,
      "B::shore_tile")
      ->args({"b", "index"});
    addExtern<DAS_BIND_FUN(B::clear_lanes)>(module, lib, "clear_ferry_lanes", write, "B::clear_lanes");
    addExtern<DAS_BIND_FUN(B::mark_lane)>(module, lib, "mark_ferry_lane", write, "B::mark_lane")->args({"from", "to"});
    addExtern<DAS_BIND_FUN(B::update_citizen_routing)>(module, lib, "update_citizen_routing", write,
      "B::update_citizen_routing");
    addExtern<DAS_BIND_FUN(B::placement)>(module, lib, ".`ferry_placement", read, "B::placement")->args({"p"});
    addExtern<DAS_BIND_FUN(B::set_placement)>(module, lib, ".`ferry_placement`clone", change, "B::set_placement")
      ->args({"p", "value"});
    addExtern<DAS_BIND_FUN(B::first_landing)>(module, lib, ".`first_landing", read, "B::first_landing")->args({"p"});
    addExtern<DAS_BIND_FUN(B::set_first_landing)>(module, lib, ".`first_landing`clone", change, "B::set_first_landing")
      ->args({"p", "b"});
    addExtern<DAS_BIND_FUN(B::place_building)>(module, lib, "place_building", change, "B::place_building")->args({"p"});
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
    addConstant(module, "FERRY_LINK_PENDING", (int32_t)building_ferry::FERRY_LINK_PENDING);
}

#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_bazaar.h"
#include "building/building_ferry.h"
#include "building/building_house.h"
#include "building/building_impl.h"
#include "city/city_figures.h"
#include "city/city_health.h"
#include "city/city_recorded_paths.h"
#include "das/das_types.h"
#include "figure/figure.h"
#include "figure/service.h"
#include "figure/visited_houses.h"
#include "grid/road_access.h"
#include "grid/terrain.h"
#include "scenario/scenario.h"

DAS_BASE_BIND_ENUM_FACTORY(e_house_coverage, "HouseCoverage")
DAS_BASE_BIND_ENUM_CAST(e_house_coverage, "HouseCoverage")

namespace {

    struct das_service_bindings {
        static building* home(figure& f) { return f.home(); }
        static building* target_building(figure& f) { return f.destination(); }

        static bool lives_at_home(figure& f) {
            const building* home = f.home();
            return home->is_valid() && home->has_figure(BUILDING_SLOT_SERVICE, f.id);
        }

        static void base_roaming(figure& f) { f.dcast()->figure_impl::figure_roaming_action(); }

        static bool roam(figure& f, e_terrain_usage terrain, int32_t next_action) {
            return f.do_roam(terrain, (short)next_action);
        }

        static bool return_home(figure& f, e_terrain_usage terrain, int32_t next_action) {
            return f.do_returnhome(terrain, (short)next_action);
        }

        static bool enter_home(figure& f) { return f.do_enterbuilding(true, f.home()); }
        static bool walk_to_destination(figure& f) { return f.do_gotobuilding(f.destination()); }
        static void roam_ticks(figure& f, int32_t ticks) { f.roam_ticks(ticks); }

        static void set_cross_country_destination(figure& f, const tile2i& tile) {
            f.set_cross_country_destination(tile);
        }

        static bool move_cross_country(figure& f, int32_t ticks) { return f.move_ticks_cross_country(ticks); }
        static void set_destination_building(figure& f, int32_t id) { f.set_destination((building_id)id); }

        static void hand_path_to(figure& f, building& target) {
            if (target.params().flags.keeps_visitor_paths) {
                recorded_paths().handoff_to_building(f, target.main()->id);
            }
        }

        static void hand_path_to_home(figure& f) { hand_path_to(f, *f.home()); }

        template <typename... Args>
        static void show_path(int path, das::Context* context, das::LineInfoArg* at, const das::Block& block,
          Args... args) {
            hvector<tile2i, RECORDED_PATH_MAX_TILES> tiles;
            for (uint16_t offset : recorded_paths().tiles(path)) {
                tiles.push_back(tile2i((int)offset));
            }
            das::Array rows;
            das::array_mark_locked(rows, tiles.data(), tiles.size());
            vec4f values[] = {das::cast<Args>::from(args)..., das::cast<das::Array*>::from(&rows)};
            context->invoke(block, values, nullptr, at);
        }

        using path_tiles = das::TTemporary<const das::TArray<tile2i>>;

        static void each_recorded_path(const building& b,
          const das::TBlock<void, int32_t, e_figure_type, path_tiles>& block, das::Context* context,
          das::LineInfoArg* at) {
            for (int place = 0; place < BUILDING_RECORDED_PATHS; place++) {
                if (const int path = recorded_paths().building_path_at(b.main()->id, place)) {
                    show_path(path, context, at, block, place, (e_figure_type)recorded_paths().figure_type(path));
                }
            }
        }

        static bool is_part_of(const building& part, const building& b) {
            return part.is_valid() && part.main()->id == b.main()->id;
        }

        static void each_visitor_trail(const building& b, const das::TBlock<void, e_figure_type, path_tiles>& block,
          das::Context* context, das::LineInfoArg* at) {
            for (figure* f : map_figures()) {
                if (f->trail_path_id > 0 && !f->is_dead()
                    && (is_part_of(*f->destination(), b) || is_part_of(*f->home(), b))) {
                    show_path(f->trail_path_id, context, at, block, f->type);
                }
            }
        }

        static tile2i closest_road(const building& b, int32_t radius) {
            const tile2i road = map_closest_road_within_radius(b.tile, b.size, radius);
            return tile2i(road.x(), road.y());
        }

        static bool is_queued_for_ferry(const figure& f) { return figure_is_queued_for_ferry(f.id); }

        static void building_set_common_health(building& b, int32_t value) { b.common_health = (uint8_t)value; }
        static void building_set_malaria_risk(building& b, int32_t value) { b.malaria_risk = (uint8_t)value; }

        static int32_t market_stock(building& b) {
            auto* bazaar = b.dcast_bazaar();
            return bazaar ? bazaar->max_food_stock() + bazaar->max_goods_stock() : 0;
        }

        static bool tile_adjacent_to_water(const tile2i& tile, int32_t size) {
            return map_terrain_is_adjacent_to_water(tile, size);
        }

        static int32_t house_coverage(building& b, e_house_coverage coverage) {
            auto* house = b.dcast_house();
            return house ? house->coverage(coverage) : 0;
        }

        static void set_house_coverage(building& b, e_house_coverage coverage, int32_t value) {
            if (auto* house = b.dcast_house()) {
                house->coverage(coverage) = (uint8_t)value;
            }
        }

        static int32_t cover_inhabited_houses(const figure& f, e_house_coverage coverage) {
            int houses = 0;
            figure_provide_service(f.tile, nullptr, [&](building* b, figure*) {
                auto* house = b->dcast_house();
                if (house && house->house_population() > 0) {
                    house->coverage(coverage) = MAX_COVERAGE;
                    houses++;
                }
            });
            return houses;
        }

        static int32_t count_inhabited_houses(const figure& f, bool skip_nobles) {
            int houses = 0;
            figure_provide_service(f.tile, nullptr, [&](building* b, figure*) {
                const auto* house = b->dcast_house();
                if (house && house->house_population() > 0 && !(skip_nobles && house->is_nobles())) {
                    houses++;
                }
            });
            return houses;
        }

        static int32_t cover_all_houses(const figure& f, e_house_coverage coverage) {
            return figure_provide_service(f.tile, nullptr, [&](building* b, figure*) {
                if (auto* house = b->dcast_house()) {
                    house->coverage(coverage) = MAX_COVERAGE;
                }
            });
        }

        static int32_t each_building_near(const figure& f, const das::TBlock<void, building&>& block,
          das::Context* context, das::LineInfoArg* at) {
            return figure_provide_service(f.tile, nullptr,
              [&](building* b, figure*) { das::das_invoke<void>::invoke<building&>(context, at, block, *b); });
        }

        static int32_t each_inhabited_house_near(const figure& f, const das::TBlock<void, building&>& block,
          das::Context* context, das::LineInfoArg* at) {
            int houses = 0;
            figure_provide_service(f.tile, nullptr, [&](building* b, figure*) {
                const auto* house = b->dcast_house();
                if (house && house->house_population() > 0) {
                    das::das_invoke<void>::invoke<building&>(context, at, block, *b);
                    houses++;
                }
            });
            return houses;
        }

        static bool visit_house(const figure& f, const building& house) {
            return visited_houses().visit(f.id, house.id);
        }

        static void forget_houses(const figure& f) { visited_houses().forget(f.id); }

        static int32_t reduce_crime(const figure& f, int32_t reduction) {
            return figure_provide_crime_coverage(f.tile, reduction);
        }

        static int32_t lower_disease_risk_nearby(const figure& f, int32_t amount) {
            return figure_provide_service(f.tile, nullptr,
              [&](building* b, figure*) { city_health_t::lower_disease_risk(*b, amount); });
        }

        static int32_t lower_malaria_risk_nearby(const figure& f, int32_t amount) {
            return figure_provide_service(f.tile, nullptr,
              [&](building* b, figure*) { city_health_t::lower_malaria_risk(*b, amount); });
        }

        static void cure_plague(building& b) {
            if (b.has_plague) {
                b.has_plague = false;
                b.disease_days = 0;
            }
        }

        static bool blood_river_active() { return scenario().events.blood_river_sweep_active(); }
    };

} // namespace

void das_bind_services(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_service_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;

    addConstant(module, "FULL_COVERAGE", (int32_t)MAX_COVERAGE);

    addExtern<DAS_BIND_FUN(B::home)>(module, lib, ".`home", read, "B::home")->args({"f"});
    addExtern<DAS_BIND_FUN(B::target_building)>(module, lib, ".`target_building", read, "B::target_building")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::lives_at_home)>(module, lib, ".`lives_at_home", read, "B::lives_at_home")->args({"f"});
    addExtern<DAS_BIND_FUN(B::base_roaming)>(module, lib, "base_roaming", change, "B::base_roaming")->args({"f"});
    addExtern<DAS_BIND_FUN(B::roam)>(module, lib, "roam", change, "B::roam")->args({"f", "terrain", "next_action"});
    addExtern<DAS_BIND_FUN(B::return_home)>(module, lib, "return_home", change, "B::return_home")
      ->args({"f", "terrain", "next_action"});
    addExtern<DAS_BIND_FUN(B::enter_home)>(module, lib, "enter_home", change, "B::enter_home")->args({"f"});
    addExtern<DAS_BIND_FUN(B::walk_to_destination)>(module, lib, "walk_to_destination", change,
      "B::walk_to_destination")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::roam_ticks)>(module, lib, "roam_ticks", change, "B::roam_ticks")->args({"f", "ticks"});
    addExtern<DAS_BIND_FUN(B::set_cross_country_destination)>(module, lib, "set_cross_country_destination", change,
      "B::set_cross_country_destination")
      ->args({"f", "tile"});
    addExtern<DAS_BIND_FUN(B::move_cross_country)>(module, lib, "move_cross_country", change, "B::move_cross_country")
      ->args({"f", "ticks"});
    addExtern<DAS_BIND_FUN(B::set_destination_building)>(module, lib, "set_destination_building", change,
      "B::set_destination_building")
      ->args({"f", "id"});
    addExtern<DAS_BIND_FUN(B::hand_path_to)>(module, lib, "hand_path_to", change, "B::hand_path_to")->args({"f", "b"});
    addExtern<DAS_BIND_FUN(B::hand_path_to_home)>(module, lib, "hand_path_to_home", change, "B::hand_path_to_home")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::each_recorded_path)>(module, lib, "each_recorded_path", change, "B::each_recorded_path")
      ->args({"b", "block", "context", "at"});
    addExtern<DAS_BIND_FUN(B::each_visitor_trail)>(module, lib, "each_visitor_trail", change, "B::each_visitor_trail")
      ->args({"b", "block", "context", "at"});
    addExtern<DAS_BIND_FUN(B::closest_road), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, "closest_road", read,
      "B::closest_road")
      ->args({"b", "radius"});
    addExtern<DAS_BIND_FUN(B::is_queued_for_ferry)>(module, lib, ".`is_queued_for_ferry", read,
      "B::is_queued_for_ferry")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::building_set_common_health)>(module, lib, ".`common_health`clone",
      SideEffects::modifyArgument, "B::building_set_common_health")
      ->args({"b", "value"});
    addExtern<DAS_BIND_FUN(B::building_set_malaria_risk)>(module, lib, ".`malaria_risk`clone",
      SideEffects::modifyArgument, "B::building_set_malaria_risk")
      ->args({"b", "value"});
    addExtern<DAS_BIND_FUN(B::market_stock)>(module, lib, ".`market_stock", read, "B::market_stock")->args({"b"});
    addExtern<DAS_BIND_FUN(B::tile_adjacent_to_water)>(module, lib, "adjacent_to_water", read,
      "B::tile_adjacent_to_water")
      ->args({"tile", "size"});

    addExtern<DAS_BIND_FUN(B::house_coverage)>(module, lib, "house_coverage", read, "B::house_coverage")
      ->args({"b", "coverage"});
    addExtern<DAS_BIND_FUN(B::set_house_coverage)>(module, lib, "set_house_coverage", SideEffects::modifyArgument,
      "B::set_house_coverage")
      ->args({"b", "coverage", "value"});
    addExtern<DAS_BIND_FUN(B::cover_inhabited_houses)>(module, lib, "cover_inhabited_houses", change,
      "B::cover_inhabited_houses")
      ->args({"f", "coverage"});
    addExtern<DAS_BIND_FUN(B::count_inhabited_houses)>(module, lib, "count_inhabited_houses", read,
      "B::count_inhabited_houses")
      ->args({"f", "skip_nobles"});
    addExtern<DAS_BIND_FUN(B::cover_all_houses)>(module, lib, "cover_all_houses", change, "B::cover_all_houses")
      ->args({"f", "coverage"});
    addExtern<DAS_BIND_FUN(B::each_building_near)>(module, lib, "each_building_near", change, "B::each_building_near")
      ->args({"f", "block", "context", "at"});
    addExtern<DAS_BIND_FUN(B::each_inhabited_house_near)>(module, lib, "each_inhabited_house_near", change,
      "B::each_inhabited_house_near")
      ->args({"f", "block", "context", "at"});
    addExtern<DAS_BIND_FUN(B::visit_house)>(module, lib, "visit_house", change, "B::visit_house")->args({"f", "house"});
    addExtern<DAS_BIND_FUN(B::forget_houses)>(module, lib, "forget_houses", change, "B::forget_houses")->args({"f"});
    addExtern<DAS_BIND_FUN(B::reduce_crime)>(module, lib, "reduce_crime", change, "B::reduce_crime")
      ->args({"f", "reduction"});
    addExtern<DAS_BIND_FUN(B::lower_disease_risk_nearby)>(module, lib, "lower_disease_risk_nearby", change,
      "B::lower_disease_risk_nearby")
      ->args({"f", "amount"});
    addExtern<DAS_BIND_FUN(B::lower_malaria_risk_nearby)>(module, lib, "lower_malaria_risk_nearby", change,
      "B::lower_malaria_risk_nearby")
      ->args({"f", "amount"});
    addExtern<DAS_BIND_FUN(B::cure_plague)>(module, lib, "cure_plague", SideEffects::modifyArgument, "B::cure_plague")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::blood_river_active)>(module, lib, "blood_river_active", read, "B::blood_river_active");
}

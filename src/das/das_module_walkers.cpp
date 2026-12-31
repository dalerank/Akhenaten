#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_dock.h"
#include "building/building_storage.h"
#include "building/monument_pyramid_figure.h"
#include "city/city_figures.h"
#include "core/calc.h"
#include "das/das_types.h"
#include "empire/empire.h"
#include "figure/figure.h"
#include "figure/figure_names.h"
#include "figuretype/figure_kingdome_trader.h"
#include "figuretype/figure_priest.h"
#include "figuretype/figure_trader_ship.h"
#include "grid/terrain.h"

namespace {

    struct das_walker_bindings {
        static bool figure_plays_animation(const figure& f, const char* key) {
            return f.animctx.key == xstring(key ? key : "");
        }

        static int32_t figure_haul_distance(const figure& f) {
            return calc_maximum_distance(f.destination_tile, f.source_tile);
        }

        static int32_t figure_home_dock_ships(figure& f) {
            building* home = f.home();
            const building_dock* dock = home && home->is_placed() ? home->dcast_dock() : nullptr;
            return dock ? dock->runtime_data().num_ships : 0;
        }

        static int32_t figure_home_god(figure& f) {
            const figure_priest* priest = f.dcast()->dcast_priest();
            const figure_priest::god_params* params = priest ? priest->god() : nullptr;
            return params ? params->god : -1;
        }

        static void figure_follow_train(figure& f, bool is_sled) { pyramid_figure_train_follow(f.id, is_sled); }
        static void figure_drop_sled_train(figure& f) { pyramid_figure_engine().drop_train(f.id); }

        static bool figure_has_enemy_near(const figure& f, int32_t distance) {
            for (const figure* other : map_figures()) {
                if (other->is_alive() && other->is_enemy() && calc_maximum_distance(f.tile, other->tile) <= distance) {
                    return true;
                }
            }
            return false;
        }

        static bool figure_has_traded(figure& f) {
            empire_trader_handle trader = trader_of(f);
            return trader.valid() && trader.has_traded();
        }

        static bool figure_can_buy_at_destination(figure& f) {
            figure_trade_caravan* caravan = f.dcast<figure_trade_caravan>();
            return caravan && caravan->can_buy(caravan->destination(), caravan->empire_city());
        }

        static trader_bag_t city_trader_bag(figure& f, int32_t bought, int32_t capacity) {
            return {{}, bought, f.get_carrying_amount(), capacity};
        }

        static bool can_buy_from_city(figure& f, int32_t bought, int32_t capacity) {
            return city_trader_bag(f, bought, capacity).can_buy(f.destination(), {empire().ourcity().name_id});
        }

        static void buy_from_city(figure& f) {
            empire_trader_handle session;
            session.record_bought_resource(
              session.get_buy_resource(f.destination(), {empire().ourcity().name_id}, UNITS_PER_LOAD));
        }

        static bool head_to_city_yard(figure& f, int32_t bought, int32_t capacity) {
            tile2i yard;
            const int id
              = city_trader_bag(f, bought, capacity).closest_storageyard(yard, {empire().ourcity().name_id}, -1, yard);
            if (!id) {
                return false;
            }
            f.set_destination(id);
            f.destination_tile = yard;
            return true;
        }

        static bool figure_can_sell_at_destination(figure& f) {
            figure_trade_caravan* caravan = f.dcast<figure_trade_caravan>();
            return caravan && caravan->can_sell(caravan->destination(), caravan->empire_city());
        }

        static void figure_name_starts(const das::TArray<char*>& parts) {
            figure_name_generator().starts = das_strings<bstring32>(parts);
        }

        static void figure_name_middles(const das::TArray<char*>& parts) {
            figure_name_generator().middles = das_strings<bstring32>(parts);
        }

        static void figure_name_endings(const das::TArray<char*>& parts) {
            figure_name_generator().endings = das_strings<bstring32>(parts);
        }

        static void figures_without_name(const das::TArray<e_figure_type>& types) {
            for (uint32_t i = 0; i < types.size; i++) {
                figure_name_generator().nameless.set(((const e_figure_type*)types.data)[i]);
            }
        }

    private:
        static empire_trader_handle trader_of(figure& f) {
            if (const figure_trade_caravan* caravan = f.dcast<figure_trade_caravan>()) {
                return caravan->empire_trader();
            }
            const figure_trade_ship* ship = f.dcast<figure_trade_ship>();
            return ship ? ship->empire_trader() : empire_trader_handle{};
        }
    };

} // namespace

void das_bind_walkers(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_walker_bindings;
    const auto read = SideEffects::accessExternal;
    const auto action = SideEffects::modifyExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    addExtern<DAS_BIND_FUN(B::figure_plays_animation)>(module, lib, "plays_animation", read,
      "B::figure_plays_animation")
      ->args({"f", "key"});
    addExtern<DAS_BIND_FUN(B::figure_haul_distance)>(module, lib, ".`haul_distance", read, "B::figure_haul_distance")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_home_dock_ships)>(module, lib, ".`home_dock_ships", read,
      "B::figure_home_dock_ships")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_home_god)>(module, lib, ".`home_god", read, "B::figure_home_god")->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_follow_train)>(module, lib, "follow_train", change, "B::figure_follow_train")
      ->args({"f", "is_sled"});
    addExtern<DAS_BIND_FUN(B::figure_drop_sled_train)>(module, lib, "drop_sled_train", change,
      "B::figure_drop_sled_train")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_has_enemy_near)>(module, lib, "has_enemy_near", read, "B::figure_has_enemy_near")
      ->args({"f", "distance"});
    addExtern<DAS_BIND_FUN(B::figure_has_traded)>(module, lib, ".`has_traded", read, "B::figure_has_traded")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::can_buy_from_city)>(module, lib, "can_buy_from_city", read, "B::can_buy_from_city")
      ->args({"f", "bought", "capacity"});
    addExtern<DAS_BIND_FUN(B::buy_from_city)>(module, lib, "buy_from_city", change, "B::buy_from_city")->args({"f"});
    addExtern<DAS_BIND_FUN(B::head_to_city_yard)>(module, lib, "head_to_city_yard", change, "B::head_to_city_yard")
      ->args({"f", "bought", "capacity"});
    addExtern<DAS_BIND_FUN(B::figure_can_buy_at_destination)>(module, lib, ".`can_buy_at_destination", read,
      "B::figure_can_buy_at_destination")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_can_sell_at_destination)>(module, lib, ".`can_sell_at_destination", read,
      "B::figure_can_sell_at_destination")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_name_starts)>(module, lib, "figure_name_starts", action, "B::figure_name_starts")
      ->args({"parts"});
    addExtern<DAS_BIND_FUN(B::figure_name_middles)>(module, lib, "figure_name_middles", action,
      "B::figure_name_middles")
      ->args({"parts"});
    addExtern<DAS_BIND_FUN(B::figure_name_endings)>(module, lib, "figure_name_endings", action,
      "B::figure_name_endings")
      ->args({"parts"});
    addExtern<DAS_BIND_FUN(B::figures_without_name)>(module, lib, "figures_without_name", action,
      "B::figures_without_name")
      ->args({"types"});

    addConstant(module, "TERRAIN_ROCK", (int32_t)TERRAIN_ROCK);
    addConstant(module, "TERRAIN_SHRUB", (int32_t)TERRAIN_SHRUB);
    addConstant(module, "TERRAIN_ELEVATION", (int32_t)TERRAIN_ELEVATION);
    addConstant(module, "TERRAIN_RUBBLE", (int32_t)TERRAIN_RUBBLE);
    addConstant(module, "TERRAIN_WALL", (int32_t)TERRAIN_WALL);
    addConstant(module, "TERRAIN_GATEHOUSE", (int32_t)TERRAIN_GATEHOUSE);
    addConstant(module, "TERRAIN_MARSHLAND", (int32_t)TERRAIN_MARSHLAND);
    addConstant(module, "TERRAIN_ORE", (int32_t)TERRAIN_ORE);
    addConstant(module, "TERRAIN_UNK_02", (int32_t)TERRAIN_UNK_02);
    addConstant(module, "TERRAIN_DUNE", (int32_t)TERRAIN_DUNE);
    addConstant(module, "TERRAIN_DEEPWATER", (int32_t)TERRAIN_DEEPWATER);
    addConstant(module, "TERRAIN_ROCK_NEAR_MONUMENT", (int32_t)TERRAIN_ROCK_NEAR_MONUMENT);
}

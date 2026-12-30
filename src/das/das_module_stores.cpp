#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_bazaar.h"
#include "building/building_food_mill.h"
#include "building/building_granary.h"
#include "building/building_house.h"
#include "building/building_storage_yard.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "city/city_industry.h"
#include "city/city_recorded_paths.h"
#include "city/city_resource.h"
#include "das/das_types.h"
#include "figure/figure.h"
#include "figure/formation.h"
#include "game/resource.h"
#include "grid/terrain.h"

#include <iterator>

namespace {

    struct das_store_bindings {
        static int32_t leading_figure_id(const figure& f) { return f.leading_figure_id; }
        static void set_leading_figure_id(figure& f, int32_t id) { f.leading_figure_id = (short)id; }
        static int32_t collecting_item_id(const figure& f) { return f.collecting_item_id; }
        static void set_collecting_item_id(figure& f, int32_t id) { f.collecting_item_id = (uint8_t)id; }
        static int32_t cart_image_id(const figure& f) { return f.cart_image_id; }
        static void set_cart_image_id(figure& f, int32_t image) { f.cart_image_id = (uint16_t)image; }
        static bool is_visible(const figure& f) { return f.is_visible(); }
        static void follow_leader(figure& f, int32_t ticks) { f.follow_ticks(ticks); }
        static void start_follower_runaway(figure& f) { f.dcast()->start_follower_runaway(); }
        static void follower_runaway_tick(figure& f) { f.dcast()->do_follower_runaway_tick(); }

        static int32_t load(const figure& f) { return f.resource_amount_full; }
        static e_resource collecting_item(const figure& f) { return (e_resource)f.collecting_item_id; }
        static void set_collecting_item(figure& f, e_resource resource) { f.collecting_item_id = resource; }
        static int32_t collecting_item_max(const figure& f) { return f.collecting_item_max; }
        static void set_collecting_item_max(figure& f, int32_t amount) { f.collecting_item_max = (uint16_t)amount; }
        static void set_use_cart(figure& f, bool value) { f.use_cart = value; }
        static void set_inside_speed(figure& f, int32_t speed) { f.progress_inside_speed = (uint8_t)speed; }

        static bool keeps_visitor_paths(const building& b) { return b.params().flags.keeps_visitor_paths; }

        static void hand_path_over(figure& f, building& target) {
            if (!f.trail_path_id) {
                return;
            }
            const building& home = *f.home()->main();
            const building& store = *target.main();
            if (keeps_visitor_paths(store)) {
                const int copy = keeps_visitor_paths(home) ? recorded_paths().duplicate(f.trail_path_id) : 0;
                if (copy) {
                    recorded_paths().building_push(home.id, copy);
                }
                recorded_paths().handoff_to_building(f, store.id);
            } else if (keeps_visitor_paths(home)) {
                recorded_paths().handoff_to_building(f, home.id);
            }
        }

        static void record_new_path(figure& f) {
            if (!f.trail_path_id) {
                recorded_paths().figure_acquire(f);
            }
        }

        static bool is_ferry_lane(const tile2i& tile) {
            return map_terrain_is(tile, TERRAIN_FERRY_ROUTE) || map_terrain_is_near_ferry_route(tile.grid_offset(), 1);
        }

        static bool needs_big_cart(e_resource resource) { return resource_is_big_cart(resource); }

        static bool is_store(building& b) { return b.dcast_storage() != nullptr; }

        static int32_t stock(building& b, e_resource resource) {
            const building_storage* store = b.dcast_storage();
            return store ? store->amount(resource) : 0;
        }

        static int32_t store_room(building& b) {
            const building_storage* store = b.dcast_storage();
            return store ? store->freespace() : 0;
        }

        static int32_t store_total(building& b) {
            const building_storage* store = b.dcast_storage();
            return store ? store->total_stored() : 0;
        }

        static int32_t food_variety(building& b) {
            const building_food_mill* mill = b.dcast_food_mill();
            return mill ? mill->food_variety() : 0;
        }

        static int32_t accepting_amount(building& b, e_resource resource) {
            building_storage* store = b.dcast_storage();
            return store ? store->accepting_amount(resource) : 0;
        }

        static bool is_getting(building& b, e_resource resource) {
            building_storage* store = b.dcast_storage();
            return store && store->is_getting(resource);
        }

        static bool is_ordered_to_get(building& b, e_resource resource) {
            building_storage* store = b.dcast_storage();
            return store && store->is_gettable(resource);
        }

        static bool is_emptying(building& b, e_resource resource) {
            building_storage* store = b.dcast_storage();
            return store && store->is_emptying(resource);
        }

        static e_resource goods_in_room(const building& b) {
            const resource_value& goods = b.stored_first();
            return goods.value > 0 ? goods.type : RESOURCE_NONE;
        }

        static int32_t load_in_room(const building& b) { return b.stored_first().value; }
        static bool is_stockpiled(e_resource resource) { return !!city_resource().is_stockpiled(resource); }
        static int32_t goods_to_get(e_resource resource) { return city_resource().gettable(resource); }
        static bool city_has_legions() { return formations().num_batalions > 0; }
        static building* first_building(e_building_type type) { return city_buildings().first(type); }

        static int32_t need_resource_amount(const building& b, e_resource resource) {
            return resource != RESOURCE_NONE ? b.need_resource_amount(resource) : 0;
        }

        static bool workshops_need(e_resource resource, int32_t amount) {
            if (resource == RESOURCE_NONE) {
                return false;
            }
            bool needed = false;
            buildings_valid_do([&](building& b) {
                needed
                  = needed
                    || (b.takes_input() && b.need_resource(resource) && b.need_resource_amount(resource) >= amount);
            });
            return needed;
        }

        static int32_t put_stock(building& b, e_resource resource, int32_t amount, bool force) {
            building_storage* store = b.dcast_storage();
            return store ? store->add_resource(resource, amount, force) : -1;
        }

        static int32_t take_stock(building& b, e_resource resource, int32_t amount) {
            building_storage* store = b.dcast_storage();
            return store ? store->remove_resource(resource, amount) : amount;
        }

        static bool receive_delivery(building& b, e_resource resource, int32_t amount, const figure& carrier) {
            return b.dcast()->add_resource(resource, amount, carrier.id);
        }

        static void add_raw_material(building& b, e_resource resource, int32_t amount) {
            building_workshop_add_raw_material(&b, amount, resource);
        }

        static bool touches_network(const building& b, int32_t network) {
            return building_granary_touches_network(b, network);
        }

        static int32_t nearest_consumer(e_building_type type, e_resource resource, const tile2i& from, int32_t network,
          int32_t entry_distance) {
            return building_get_asker_for_resource(from, type, resource, network, entry_distance).building_id;
        }

        static int32_t nearest_workshop(e_resource resource, const tile2i& from, int32_t network,
          int32_t entry_distance, bool with_room) {
            tile2i road;
            return with_room
                     ? building_get_workshop_for_raw_material_with_room(from, resource, entry_distance, network, road)
                     : building_get_workshop_for_raw_material(from, resource, entry_distance, network, road);
        }

        static int32_t nearest_granary(e_resource resource, const tile2i& from, int32_t network, int32_t entry_distance,
          bool even_stockpiled, int32_t& understaffed) {
            tile2i road;
            return building_granary_for_storing(from, resource, entry_distance, network, even_stockpiled, &understaffed,
              &road);
        }

        static int32_t nearest_reluctant_granary(e_resource resource, const tile2i& from, int32_t network,
          int32_t entry_distance) {
            tile2i road;
            return building_getting_granary_for_storing(from, resource, entry_distance, network, &road);
        }

        static int32_t nearest_yard_room(e_resource resource, const tile2i& from, int32_t network,
          int32_t entry_distance, int32_t& understaffed) {
            tile2i road;
            return building_storage_yard_for_storing(from, resource, entry_distance, network, &understaffed, road);
        }

        static int32_t bazaar_second_trader_id(building& b) {
            building_bazaar* bazaar = b.dcast_bazaar();
            return bazaar ? bazaar->second_trader_id() : 0;
        }
        static void set_bazaar_second_trader_id(building& b, int32_t id) {
            if (building_bazaar* bazaar = b.dcast_bazaar()) {
                bazaar->runtime_data().second_trader_id = (int16_t)id;
            }
        }
        static int32_t next_bazaar_turn() { return ++city_figures().bazaar_figure_pass_index; }
        static int16_t* demand_of(const building& b, int32_t slot) {
            building_bazaar* bazaar = const_cast<building&>(b).dcast_bazaar();
            const bool known = bazaar && slot >= INVENTORY_MIN_GOOD && slot < INVENTORY_MAX_GOOD;
            return known ? &bazaar->runtime_data().good_demands[slot - INVENTORY_MIN_GOOD] : nullptr;
        }
        static int32_t bazaar_demand(const building& b, int32_t slot) {
            const int16_t* demand = demand_of(b, slot);
            return demand ? *demand : 0;
        }
        static void set_bazaar_demand(building& b, int32_t slot, int32_t days) {
            if (int16_t* demand = demand_of(b, slot)) {
                *demand = (int16_t)days;
            }
        }
        static void set_bazaar_fetch_slot(building& b, int32_t slot) {
            if (building_bazaar* bazaar = b.dcast_bazaar()) {
                bazaar->runtime_data().fetch_inventory_id = (int16_t)slot;
            }
        }
        static bool serves_bazaars(const building& b) {
            building_storage* store = const_cast<building&>(b).dcast_storage();
            return store && store->get_permission(BUILDING_STORAGE_PERMISSION_MARKET);
        }

        static void give_to_house(building& b, building& target, int32_t slot, int32_t amount) {
            building_bazaar* bazaar = b.dcast_bazaar();
            building_house* house = target.dcast_house();
            if (!bazaar || !house || amount <= 0 || slot < 0 || slot >= INVENTORY_MAX) {
                return;
            }
            uint16_t& stock = bazaar->runtime_data().inventory[slot].value;
            auto& d = house->runtime_data();
            const uint16_t given = (uint16_t)std::min<int32_t>(amount, stock);
            stock -= given;
            (slot < INVENTORY_MAX_FOOD ? d.foods : d.inventory)[slot] += given;
        }

        static void add_market_goods(building& b, int32_t item, int32_t amount) {
            auto* bazaar = b.dcast_bazaar();
            if (bazaar && item >= 0 && item < (int32_t)std::size(bazaar->runtime_data().inventory)) {
                bazaar->runtime_data().inventory[item].value += amount;
            }
        }
    };

} // namespace

void das_bind_stores(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_store_bindings;
    const auto read = SideEffects::accessExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;
    const auto modify = SideEffects::modifyArgument;

    addExtern<DAS_BIND_FUN(B::leading_figure_id)>(module, lib, ".`leading_figure_id", read, "B::leading_figure_id")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::set_leading_figure_id)>(module, lib, ".`leading_figure_id`clone", modify,
      "B::set_leading_figure_id")
      ->args({"f", "id"});
    addExtern<DAS_BIND_FUN(B::collecting_item_id)>(module, lib, ".`collecting_item_id", read, "B::collecting_item_id")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::set_collecting_item_id)>(module, lib, ".`collecting_item_id`clone", modify,
      "B::set_collecting_item_id")
      ->args({"f", "id"});
    addExtern<DAS_BIND_FUN(B::cart_image_id)>(module, lib, ".`cart_image_id", read, "B::cart_image_id")->args({"f"});
    addExtern<DAS_BIND_FUN(B::set_cart_image_id)>(module, lib, ".`cart_image_id`clone", modify, "B::set_cart_image_id")
      ->args({"f", "image"});
    addExtern<DAS_BIND_FUN(B::is_visible)>(module, lib, ".`is_visible", read, "B::is_visible")->args({"f"});
    addExtern<DAS_BIND_FUN(B::follow_leader)>(module, lib, "follow_leader", change, "B::follow_leader")
      ->args({"f", "ticks"});
    addExtern<DAS_BIND_FUN(B::start_follower_runaway)>(module, lib, "start_follower_runaway", change,
      "B::start_follower_runaway")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::follower_runaway_tick)>(module, lib, "follower_runaway_tick", change,
      "B::follower_runaway_tick")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::load)>(module, lib, ".`load", read, "B::load")->args({"f"});
    addExtern<DAS_BIND_FUN(B::collecting_item)>(module, lib, ".`collecting_item", read, "B::collecting_item")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::set_collecting_item)>(module, lib, ".`collecting_item`clone", modify,
      "B::set_collecting_item")
      ->args({"f", "resource"});
    addExtern<DAS_BIND_FUN(B::collecting_item_max)>(module, lib, ".`collecting_item_max", read,
      "B::collecting_item_max")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::set_collecting_item_max)>(module, lib, ".`collecting_item_max`clone", modify,
      "B::set_collecting_item_max")
      ->args({"f", "amount"});
    addExtern<DAS_BIND_FUN(B::set_use_cart)>(module, lib, ".`use_cart`clone", modify, "B::set_use_cart")
      ->args({"f", "value"});
    addExtern<DAS_BIND_FUN(B::set_inside_speed)>(module, lib, "set_inside_speed", modify, "B::set_inside_speed")
      ->args({"f", "speed"});
    addExtern<DAS_BIND_FUN(B::hand_path_over)>(module, lib, "hand_path_over", change, "B::hand_path_over")
      ->args({"f", "b"});
    addExtern<DAS_BIND_FUN(B::record_new_path)>(module, lib, "record_new_path", change, "B::record_new_path")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::is_ferry_lane)>(module, lib, ".`is_ferry_lane", read, "B::is_ferry_lane")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::needs_big_cart)>(module, lib, ".`needs_big_cart", read, "B::needs_big_cart")
      ->args({"resource"});
    addExtern<DAS_BIND_FUN(B::is_store)>(module, lib, ".`is_store", read, "B::is_store")->args({"b"});
    addExtern<DAS_BIND_FUN(B::stock)>(module, lib, "stock", read, "B::stock")->args({"b", "resource"});
    addExtern<DAS_BIND_FUN(B::store_room)>(module, lib, ".`store_room", read, "B::store_room")->args({"b"});
    addExtern<DAS_BIND_FUN(B::store_total)>(module, lib, ".`store_total", read, "B::store_total")->args({"b"});
    addExtern<DAS_BIND_FUN(B::food_variety)>(module, lib, ".`food_variety", read, "B::food_variety")->args({"b"});
    addExtern<DAS_BIND_FUN(B::accepting_amount)>(module, lib, "accepting_amount", read, "B::accepting_amount")
      ->args({"b", "resource"});
    addExtern<DAS_BIND_FUN(B::is_getting)>(module, lib, "is_getting", read, "B::is_getting")->args({"b", "resource"});
    addExtern<DAS_BIND_FUN(B::is_ordered_to_get)>(module, lib, "is_ordered_to_get", read, "B::is_ordered_to_get")
      ->args({"b", "resource"});
    addExtern<DAS_BIND_FUN(B::is_emptying)>(module, lib, "is_emptying", read, "B::is_emptying")
      ->args({"b", "resource"});
    addExtern<DAS_BIND_FUN(B::goods_in_room)>(module, lib, ".`goods_in_room", read, "B::goods_in_room")->args({"b"});
    addExtern<DAS_BIND_FUN(B::load_in_room)>(module, lib, ".`load_in_room", read, "B::load_in_room")->args({"b"});
    addExtern<DAS_BIND_FUN(B::is_stockpiled)>(module, lib, ".`is_stockpiled", read, "B::is_stockpiled")
      ->args({"resource"});
    addExtern<DAS_BIND_FUN(B::goods_to_get)>(module, lib, "goods_to_get", read, "B::goods_to_get")->args({"resource"});
    addExtern<DAS_BIND_FUN(B::city_has_legions)>(module, lib, "city_has_legions", read, "B::city_has_legions");
    addExtern<DAS_BIND_FUN(B::first_building)>(module, lib, "first_building", read, "B::first_building")
      ->args({"type"});
    addExtern<DAS_BIND_FUN(B::need_resource_amount)>(module, lib, "need_resource_amount", read,
      "B::need_resource_amount")
      ->args({"b", "resource"});
    addExtern<DAS_BIND_FUN(B::workshops_need)>(module, lib, "workshops_need", read, "B::workshops_need")
      ->args({"resource", "amount"});
    addExtern<DAS_BIND_FUN(B::put_stock)>(module, lib, "put_stock", change, "B::put_stock")
      ->args({"b", "resource", "amount", "force"})
      ->arg_init(3, new ExprConstBool(false));
    addExtern<DAS_BIND_FUN(B::take_stock)>(module, lib, "take_stock", change, "B::take_stock")
      ->args({"b", "resource", "amount"});
    addExtern<DAS_BIND_FUN(B::receive_delivery)>(module, lib, "receive_delivery", change, "B::receive_delivery")
      ->args({"b", "resource", "amount", "carrier"});
    addExtern<DAS_BIND_FUN(B::add_raw_material)>(module, lib, "add_raw_material", change, "B::add_raw_material")
      ->args({"b", "resource", "amount"});
    addExtern<DAS_BIND_FUN(B::touches_network)>(module, lib, "touches_network", read, "B::touches_network")
      ->args({"b", "network"});
    addExtern<DAS_BIND_FUN(B::nearest_consumer)>(module, lib, "nearest_consumer", read, "B::nearest_consumer")
      ->args({"type", "resource", "from", "network", "entry_distance"});
    addExtern<DAS_BIND_FUN(B::nearest_workshop)>(module, lib, "nearest_workshop", read, "B::nearest_workshop")
      ->args({"resource", "from", "network", "entry_distance", "with_room"});
    addExtern<DAS_BIND_FUN(B::nearest_granary)>(module, lib, "nearest_granary", change, "B::nearest_granary")
      ->args({"resource", "from", "network", "entry_distance", "even_stockpiled", "understaffed"});
    addExtern<DAS_BIND_FUN(B::nearest_reluctant_granary)>(module, lib, "nearest_reluctant_granary", read,
      "B::nearest_reluctant_granary")
      ->args({"resource", "from", "network", "entry_distance"});
    addExtern<DAS_BIND_FUN(B::nearest_yard_room)>(module, lib, "nearest_yard_room", change, "B::nearest_yard_room")
      ->args({"resource", "from", "network", "entry_distance", "understaffed"});
    addExtern<DAS_BIND_FUN(B::bazaar_second_trader_id)>(module, lib, ".`bazaar_second_trader_id", read,
      "B::bazaar_second_trader_id")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::set_bazaar_second_trader_id)>(module, lib, ".`bazaar_second_trader_id`clone", change,
      "B::set_bazaar_second_trader_id")
      ->args({"b", "id"});
    addExtern<DAS_BIND_FUN(B::next_bazaar_turn)>(module, lib, "next_bazaar_turn", SideEffects::modifyExternal,
      "B::next_bazaar_turn");
    addExtern<DAS_BIND_FUN(B::bazaar_demand)>(module, lib, "bazaar_demand", read, "B::bazaar_demand")
      ->args({"b", "slot"});
    addExtern<DAS_BIND_FUN(B::set_bazaar_demand)>(module, lib, "set_bazaar_demand", change, "B::set_bazaar_demand")
      ->args({"b", "slot", "days"});
    addExtern<DAS_BIND_FUN(B::set_bazaar_fetch_slot)>(module, lib, ".`bazaar_fetch_slot`clone", change,
      "B::set_bazaar_fetch_slot")
      ->args({"b", "slot"});
    addExtern<DAS_BIND_FUN(B::serves_bazaars)>(module, lib, ".`serves_bazaars", read, "B::serves_bazaars")->args({"b"});
    addExtern<DAS_BIND_FUN(B::give_to_house)>(module, lib, "give_to_house", change, "B::give_to_house")
      ->args({"b", "house", "slot", "amount"});
    addExtern<DAS_BIND_FUN(B::add_market_goods)>(module, lib, "add_market_goods", change, "B::add_market_goods")
      ->args({"b", "item", "amount"});
}

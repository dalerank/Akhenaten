#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_bazaar.h"
#include "das/das_types.h"
#include "figure/figure.h"

#include <iterator>

namespace {

    struct das_store_bindings {
        static int32_t leading_figure_id(const figure& f) { return f.leading_figure_id; }
        static void set_leading_figure_id(figure& f, int32_t id) { f.leading_figure_id = (short)id; }
        static int32_t collecting_item_id(const figure& f) { return f.collecting_item_id; }
        static int32_t cart_image_id(const figure& f) { return f.cart_image_id; }
        static void set_cart_image_id(figure& f, int32_t image) { f.cart_image_id = (uint16_t)image; }
        static bool is_visible(const figure& f) { return f.is_visible(); }
        static void follow_leader(figure& f, int32_t ticks) { f.follow_ticks(ticks); }
        static void start_follower_runaway(figure& f) { f.dcast()->start_follower_runaway(); }
        static void follower_runaway_tick(figure& f) { f.dcast()->do_follower_runaway_tick(); }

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
    addExtern<DAS_BIND_FUN(B::add_market_goods)>(module, lib, "add_market_goods", change, "B::add_market_goods")
      ->args({"b", "item", "amount"});
}

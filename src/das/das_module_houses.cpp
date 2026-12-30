#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_house.h"
#include "building/building_temple_complex.h"
#include "city/city_resource.h"
#include "city/city_temple_complexes.h"
#include "das/das_types.h"
#include "game/difficulty.h"
#include "scenario/scenario.h"

MAKE_TYPE_FACTORY(model_house, model_house);

namespace {

    struct das_house_bindings {
        static building_house& house(const building& b) { return *const_cast<building&>(b).dcast_house(); }

        static const model_house& model(const building& b) { return house(b).model(); }
        static int32_t num_foods(const building& b) { return house(b).runtime_data().num_foods; }
        static void set_num_foods(building& b, int32_t value) { house(b).runtime_data().num_foods = (uint8_t)value; }

        static int32_t highest_population(const building& b) { return house(b).runtime_data().highest_population; }

        static bool is_food_slot(int32_t slot) { return slot >= 0 && slot < INVENTORY_MAX_FOOD; }

        static int32_t food(const building& b, int32_t slot) {
            return is_food_slot(slot) ? house(b).runtime_data().foods[slot] : 0;
        }

        static void set_food(building& b, int32_t slot, int32_t amount) {
            if (is_food_slot(slot)) {
                house(b).runtime_data().foods[slot] = (uint16_t)std::max(amount, 0);
            }
        }

        static void set_good(building& b, int32_t slot, int32_t amount) {
            if (slot >= 0 && slot < INVENTORY_MAX_GOOD - INVENTORY_MIN_GOOD) {
                house(b).runtime_data().inventory[INVENTORY_MIN_GOOD + slot] = (uint16_t)std::max(amount, 0);
            }
        }

        static e_resource allowed_food(int32_t slot) {
            return is_food_slot(slot) ? city_resource().allowed_foods(slot) : RESOURCE_NONE;
        }

        static void note_consumed(e_resource resource, int32_t amount) {
            city_resource().note_consumed(resource, amount);
        }

        static bool kingdom_supplies_grain() { return scenario().kingdom_supplies_grain; }
        static int32_t adjust_food_consumption(int32_t pct) { return difficulty().adjust_food_consumption(pct); }

        static int32_t bast_food_consumption_pct() {
            if (city_temple_complexes().id(BUILDING_TEMPLE_COMPLEX_BAST) <= 0) {
                return 100;
            }
            const int pct = building_temple_complex_bast::current_params().food_consumption_pct;
            return pct > 0 ? pct : 100;
        }
    };

} // namespace

void das_bind_houses(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_house_bindings;
    const auto read = SideEffects::accessExternal;
    addExtern<DAS_BIND_FUN(B::model), SimNode_ExtFuncCallRef>(module, lib, "house_model", read, "B::model")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::num_foods)>(module, lib, ".`house_num_foods", read, "B::num_foods")->args({"b"});
    addExtern<DAS_BIND_FUN(B::set_num_foods)>(module, lib, ".`house_num_foods`clone", SideEffects::modifyArgument,
      "B::set_num_foods")
      ->args({"b", "value"});
    addExtern<DAS_BIND_FUN(B::highest_population)>(module, lib, ".`house_highest_population", read,
      "B::highest_population")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::food)>(module, lib, "house_food", read, "B::food")->args({"b", "slot"});
    addExtern<DAS_BIND_FUN(B::set_food)>(module, lib, "set_house_food", SideEffects::modifyArgument, "B::set_food")
      ->args({"b", "slot", "amount"});
    addExtern<DAS_BIND_FUN(B::set_good)>(module, lib, "set_house_good", SideEffects::modifyArgument, "B::set_good")
      ->args({"b", "slot", "amount"});
    addExtern<DAS_BIND_FUN(B::allowed_food)>(module, lib, "allowed_food", read, "B::allowed_food")->args({"slot"});
    addExtern<DAS_BIND_FUN(B::note_consumed)>(module, lib, "note_consumed", SideEffects::modifyExternal,
      "B::note_consumed")
      ->args({"resource", "amount"});
    addExtern<DAS_BIND_FUN(B::kingdom_supplies_grain)>(module, lib, "kingdom_supplies_grain", read,
      "B::kingdom_supplies_grain");
    addExtern<DAS_BIND_FUN(B::adjust_food_consumption)>(module, lib, "adjust_food_consumption", read,
      "B::adjust_food_consumption")
      ->args({"pct"});
    addExtern<DAS_BIND_FUN(B::bast_food_consumption_pct)>(module, lib, "bast_food_consumption_pct", read,
      "B::bast_food_consumption_pct");
}

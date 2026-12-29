#include "js/test/js_test_common.h"

#include "city/city.h"
#include "city/city_food_supply.h"
#include "core/xstring.h"
#include "window/advisor/advisor_comments.h"

void __test_advisor_state_set(pcstr name, int value) {
    advisor_city_state_override(xstring(name), value);
}
ANK_FUNCTION_2(__test_advisor_state_set)

void __test_advisor_state_clear() {
    advisor_city_state_clear_override();
}
ANK_FUNCTION(__test_advisor_state_clear)

int __test_food_supply_percentage_of(int floodplain, int meadow, int ranch, int hunting, int fishing, int imports,
  int consumption) {
    food_supply_sources s;
    s.floodplain_produce = floodplain;
    s.meadow_produce = meadow;
    s.ranch_food = ranch;
    s.hunting_food = hunting;
    s.fishing_food = fishing;
    s.import_food = imports;
    s.consumption_percentage = consumption;
    return food_supply_percentage(s, city_food_supply_rules);
}
ANK_FUNCTION_7(__test_food_supply_percentage_of)

int __test_food_supply_farm_produce(int fertility, int laborers, bool blessed) {
    return food_supply_farm_expected_produce(fertility, laborers, blessed, city_food_supply_rules);
}
ANK_FUNCTION_3(__test_food_supply_farm_produce)

int __test_food_supply_source(xstring name) {
    const food_supply_sources s = city_food_supply().gather();
    if (name == "floodplain_produce") {
        return s.floodplain_produce;
    }
    if (name == "meadow_produce") {
        return s.meadow_produce;
    }
    if (name == "ranch_food") {
        return s.ranch_food;
    }
    if (name == "hunting_food") {
        return s.hunting_food;
    }
    if (name == "fishing_food") {
        return s.fishing_food;
    }
    if (name == "import_food") {
        return s.import_food;
    }
    return name == "consumption_percentage" ? s.consumption_percentage : -1;
}
ANK_FUNCTION_1(__test_food_supply_source)

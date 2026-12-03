#include "scenario_difficulty.h"

#include "game/difficulty.h"
#include "scenario/scenario.h"

int scenario_difficulty_t::adjust_money(int money) const {
    return difficulty().adjust_money(money);
}

int scenario_difficulty_t::loan_money(int money) const {
    return adjust_money(money);
}

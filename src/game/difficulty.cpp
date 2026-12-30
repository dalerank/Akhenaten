#include "difficulty.h"

#include "core/calc.h"
#include "core/tokenum.h"
#include "das/das_vm.h"
#include "game/game_config.h"
#include "core/config_registry.h"

#include <algorithm>

stable_array<difficulty_level_t> DAS_CONFIG_TABLE(difficulty_levels);

using e_difficulty_tokens_t = token_holder<e_difficulty, DIFFICULTY_VERY_EASY, DIFFICULTY_MAX>;
const e_difficulty_tokens_t ANK_CONFIG_ENUM(e_difficulty_tokens);

difficulty_t& difficulty() {
    static difficulty_t instance;
    return instance;
}

e_difficulty difficulty_t::get() const {
    return (e_difficulty)game_features::gameopt_difficulty.to_int();
}

void difficulty_t::set(e_difficulty v) {
    game_features::gameopt_difficulty.set(std::clamp<e_difficulty>(v, DIFFICULTY_VERY_EASY, DIFFICULTY_VERY_HARD));
}

void difficulty_t::increase() {
    set((e_difficulty)(get() + 1));
}

void difficulty_t::decrease() {
    set((e_difficulty)(get() - 1));
}

const difficulty_level_t& difficulty_t::current_level() const {
    return difficulty_levels[get()];
}

const difficulty_level_t& difficulty_t::clamped_level() const {
    return difficulty_levels[std::clamp<int>(get(), DIFFICULTY_VERY_EASY, DIFFICULTY_VERY_HARD)];
}

int difficulty_t::starting_kingdom(int level) const {
    return difficulty_levels[level].starting_kingdom;
}

int difficulty_t::sentiment() const {
    return current_level().sentiment;
}

int difficulty_t::adjust_enemies(int enemies) const {
    return calc_adjust_with_percentage(enemies, current_level().enemies_pct);
}

int difficulty_t::adjust_money(int money) const {
    return calc_adjust_with_percentage(money, current_level().money_pct);
}

int difficulty_t::adjust_wolf_attack(int attack) const {
    const difficulty_level_t& level = current_level();
    return level.wolf_keeps_attack ? attack : level.wolf_attack;
}

int difficulty_t::multiply_risk(int risk_delta) const {
    return int(current_level().risk_multiplier * risk_delta);
}

int difficulty_t::robber_steal_pct() const {
    return clamped_level().robber_steal_pct;
}

int difficulty_t::tomb_robbery_kingdom_penalty() const {
    return clamped_level().tomb_robbery_kingdom_penalty;
}

int difficulty_t::mansion_enemy_theft_pct() const {
    return clamped_level().mansion_enemy_theft_pct;
}

int difficulty_t::adjust_food_consumption(int pct) const {
    const int reduced = pct * (100 - current_level().food_reduction_pct) / 100;
    return (reduced / 5) * 5;
}
#include "difficulty.h"

#include "core/calc.h"
#include "core/core.h"
#include "core/log.h"
#include "core/svector.h"
#include "core/tokenum.h"
#include "game/game_config.h"
#include "js/js_game.h"
#include "js/js_register.h"

#include <algorithm>

ANK_CONFIG_STRUCT(difficulty_level_t, difficulty, enemies_pct, money_pct, starting_kingdom, sentiment, risk_multiplier,
  food_reduction_pct, wolf_attack, wolf_keeps_attack, robber_steal_pct, tomb_robbery_kingdom_penalty,
  mansion_enemy_theft_pct, hint)

struct difficulty_rules_t {
    svector<difficulty_level_t, 8> levels;
};
ANK_CONFIG_STRUCT(difficulty_rules_t, levels)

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
    return levels[get()];
}

const difficulty_level_t& difficulty_t::clamped_level() const {
    return levels[std::clamp<int>(get(), DIFFICULTY_VERY_EASY, DIFFICULTY_VERY_HARD)];
}

void difficulty_t::load_config() {
    difficulty_rules_t config;
    const bool ok = g_config_arch.r("difficulty_rules", config);
    verify_no_crash_var(ok, "Variable not exist in config: %s", "difficulty_rules");

    std::array<bool, DIFFICULTY_MAX> found = {};
    levels.fill(difficulty_level_t{});
    for (const difficulty_level_t& row : config.levels) {
        if (row.difficulty < DIFFICULTY_VERY_EASY || row.difficulty >= DIFFICULTY_MAX) {
            logs::warn("[difficulty] row \"%s\" has no valid difficulty (%d)", row.hint.c_str(), (int)row.difficulty);
            continue;
        }
        if (found[row.difficulty]) {
            logs::warn("[difficulty] %s is listed twice, row \"%s\" ignored", e_difficulty_tokens.name(row.difficulty),
              row.hint.c_str());
            continue;
        }
        found[row.difficulty] = true;
        levels[row.difficulty] = row;
    }

    for (int d = DIFFICULTY_VERY_EASY; d < DIFFICULTY_MAX; ++d) {
        if (found[d]) {
            continue;
        }
        const e_difficulty level = (e_difficulty)d;
        if (found[DIFFICULTY_NORMAL]) {
            logs::warn("[difficulty] %s has no row, using %s", e_difficulty_tokens.name(level),
              e_difficulty_tokens.name(DIFFICULTY_NORMAL));
            levels[d] = levels[DIFFICULTY_NORMAL];
        } else {
            logs::warn("[difficulty] %s has no row, using defaults", e_difficulty_tokens.name(level));
        }
        levels[d].difficulty = level;
    }
}

void ANK_REGISTER_CONFIG_ITERATOR(config_load_difficulty_rules) {
    difficulty().load_config();
}

int difficulty_t::starting_kingdom(int level) const {
    return levels[level].starting_kingdom;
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

int difficulty_adjust_food_consumption(int pct) {
    return difficulty().adjust_food_consumption(pct);
}
ANK_FUNCTION_1(difficulty_adjust_food_consumption)

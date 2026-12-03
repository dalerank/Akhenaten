#include "difficulty.h"

#include "core/calc.h"
#include "core/core.h"
#include "core/log.h"
#include "core/svector.h"
#include "core/tokenum.h"
#include "core/xstring.h"
#include "game/game_config.h"
#include "js/js_game.h"
#include "js/js_register.h"

#include <algorithm>
#include <array>

struct difficulty_level_t {
    e_difficulty difficulty = DIFFICULTY_VERY_EASY;
    int32_t enemies_pct = 100;
    int32_t money_pct = 100;
    int32_t starting_kingdom = 0;
    int32_t sentiment = 0;
    float risk_multiplier = 1.f;
    int32_t food_reduction_pct = 0;
    int32_t wolf_attack = 0;
    bool wolf_keeps_attack = true;
    int32_t robber_steal_pct = 0;
    int32_t tomb_robbery_kingdom_penalty = 0;
    int32_t mansion_enemy_theft_pct = 0;
    xstring hint;
};
ANK_CONFIG_STRUCT(difficulty_level_t, difficulty, enemies_pct, money_pct, starting_kingdom, sentiment, risk_multiplier,
  food_reduction_pct, wolf_attack, wolf_keeps_attack, robber_steal_pct, tomb_robbery_kingdom_penalty,
  mansion_enemy_theft_pct, hint)

struct difficulty_rules_t {
    svector<difficulty_level_t, 8> levels;
};
ANK_CONFIG_STRUCT(difficulty_rules_t, levels)

e_difficulty game_difficulty() {
    return (e_difficulty)game_features::gameopt_difficulty.to_int();
}

void game_difficulty_set(e_difficulty v) {
    game_features::gameopt_difficulty.set(std::clamp<e_difficulty>(v, DIFFICULTY_VERY_EASY, DIFFICULTY_VERY_HARD));
}

void game_difficulty_increase() {
    game_difficulty_set((e_difficulty)(game_difficulty() + 1));
}

void game_difficulty_decrease() {
    game_difficulty_set((e_difficulty)(game_difficulty() - 1));
}

using e_difficulty_tokens_t = token_holder<e_difficulty, DIFFICULTY_VERY_EASY, DIFFICULTY_MAX>;
const e_difficulty_tokens_t ANK_CONFIG_ENUM(e_difficulty_tokens);

namespace {
    std::array<difficulty_level_t, DIFFICULTY_MAX> g_difficulty_levels;

    const difficulty_level_t& current_level() {
        return g_difficulty_levels[game_difficulty()];
    }

    const difficulty_level_t& clamped_level() {
        return g_difficulty_levels[std::clamp<int>(game_difficulty(), DIFFICULTY_VERY_EASY, DIFFICULTY_VERY_HARD)];
    }
} // namespace

void ANK_REGISTER_CONFIG_ITERATOR(config_load_difficulty_rules) {
    difficulty_rules_t config;
    const bool ok = g_config_arch.r("difficulty_rules", config);
    verify_no_crash_var(ok, "Variable not exist in config: %s", "difficulty_rules");

    std::array<bool, DIFFICULTY_MAX> found = {};
    g_difficulty_levels.fill(difficulty_level_t{});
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
        g_difficulty_levels[row.difficulty] = row;
    }

    for (int d = DIFFICULTY_VERY_EASY; d < DIFFICULTY_MAX; ++d) {
        if (found[d]) {
            continue;
        }
        const e_difficulty difficulty = (e_difficulty)d;
        if (found[DIFFICULTY_NORMAL]) {
            logs::warn("[difficulty] %s has no row, using %s", e_difficulty_tokens.name(difficulty),
              e_difficulty_tokens.name(DIFFICULTY_NORMAL));
            g_difficulty_levels[d] = g_difficulty_levels[DIFFICULTY_NORMAL];
        } else {
            logs::warn("[difficulty] %s has no row, using defaults", e_difficulty_tokens.name(difficulty));
        }
        g_difficulty_levels[d].difficulty = difficulty;
    }
}

int difficulty_starting_kingdom(int difficulty) {
    return g_difficulty_levels[difficulty].starting_kingdom;
}

int difficulty_sentiment(void) {
    return current_level().sentiment;
}

int difficulty_adjust_enemies(int enemies) {
    return calc_adjust_with_percentage(enemies, current_level().enemies_pct);
}

int difficulty_adjust_money(int money) {
    return calc_adjust_with_percentage(money, current_level().money_pct);
}

int difficulty_adjust_wolf_attack(int attack) {
    const difficulty_level_t& level = current_level();
    return level.wolf_keeps_attack ? attack : level.wolf_attack;
}

int difficulty_multiply_risk(int risk_delta) {
    return int(current_level().risk_multiplier * risk_delta);
}

int difficulty_robber_steal_pct() {
    return clamped_level().robber_steal_pct;
}

int difficulty_tomb_robbery_kingdom_penalty() {
    return clamped_level().tomb_robbery_kingdom_penalty;
}

int difficulty_mansion_enemy_theft_pct() {
    return clamped_level().mansion_enemy_theft_pct;
}

int difficulty_adjust_food_consumption(int pct) {
    const int reduced = pct * (100 - current_level().food_reduction_pct) / 100;
    return (reduced / 5) * 5;
}
ANK_FUNCTION_1(difficulty_adjust_food_consumption)

#pragma once

#include "core/archive.h"

enum e_difficulty {
    DIFFICULTY_VERY_EASY = 0,
    DIFFICULTY_EASY = 1,
    DIFFICULTY_NORMAL = 2,
    DIFFICULTY_HARD = 3,
    DIFFICULTY_VERY_HARD = 4,
    DIFFICULTY_MAX
};

e_difficulty game_difficulty();
void game_difficulty_set(e_difficulty v);
void game_difficulty_increase();
void game_difficulty_decrease();

int difficulty_starting_kingdom(int difficulty);

int difficulty_sentiment(void);

int difficulty_adjust_enemies(int enemies);

int difficulty_adjust_money(int money);

int difficulty_adjust_wolf_attack(int attack);

int difficulty_multiply_risk(int risk_delta);

int difficulty_robber_steal_pct();

int difficulty_tomb_robbery_kingdom_penalty();

int difficulty_mansion_enemy_theft_pct();

int difficulty_adjust_food_consumption(int pct);

template<typename T>
struct value_dcy {
    svector<T, 5> value;

    T get() const {
        uint8_t diff = game_difficulty();
        if (value.empty()) return T(0);
        return value[std::min<int>(diff, value.size() - 1)];
    }

    inline operator T() const { return get(); }
};
using int_dcy = value_dcy<int>;
using int8_dcy = value_dcy<int8_t>;
using uint8_dcy = value_dcy<uint8_t>;
using uint16_dcy = value_dcy<uint16_t>;

template<> inline void archive::r<int_dcy>(pcstr name, int_dcy &v) { r(name, v.value); }
template<> inline void archive::r<int8_dcy>(pcstr name, int8_dcy &v) { r(name, v.value); }
template<> inline void archive::r<uint8_dcy>(pcstr name, uint8_dcy &v) { r(name, v.value); }
template<> inline void archive::r<uint16_dcy>(pcstr name, uint16_dcy &v) { r(name, v.value); }
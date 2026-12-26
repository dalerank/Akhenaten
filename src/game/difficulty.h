#pragma once

#include "core/archive.h"
#include "core/xstring.h"

#include <array>

enum e_difficulty {
    DIFFICULTY_VERY_EASY = 0,
    DIFFICULTY_EASY = 1,
    DIFFICULTY_NORMAL = 2,
    DIFFICULTY_HARD = 3,
    DIFFICULTY_VERY_HARD = 4,
    DIFFICULTY_MAX
};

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

class difficulty_t {
public:
    bool options_locked = false;

    e_difficulty get() const;
    void set(e_difficulty v);
    void increase();
    void decrease();

    void load_config();

    int starting_kingdom(int level) const;
    int sentiment() const;
    int adjust_enemies(int enemies) const;
    int adjust_money(int money) const;
    int adjust_wolf_attack(int attack) const;
    int multiply_risk(int risk_delta) const;
    int robber_steal_pct() const;
    int tomb_robbery_kingdom_penalty() const;
    int mansion_enemy_theft_pct() const;
    int adjust_food_consumption(int pct) const;

private:
    const difficulty_level_t& current_level() const;
    const difficulty_level_t& clamped_level() const;

    std::array<difficulty_level_t, DIFFICULTY_MAX> levels;
};

difficulty_t& difficulty();

template<typename T>
struct value_dcy {
    svector<T, 5> value;

    T get() const {
        uint8_t diff = difficulty().get();
        if (value.empty()) return T(0);
        return value[std::min<int>(diff, static_cast<int>(value.size()) - 1)];
    }

    inline operator T() const { return get(); }
};
using int_dcy = value_dcy<int>;
using int8_dcy = value_dcy<int8_t>;
using uint8_dcy = value_dcy<uint8_t>;
using int16_dcy = value_dcy<int16_t>;
using uint16_dcy = value_dcy<uint16_t>;

template<> inline void archive::r<int_dcy>(pcstr name, int_dcy &v) { r(name, v.value); }
template<> inline void archive::r<int8_dcy>(pcstr name, int8_dcy &v) { r(name, v.value); }
template<> inline void archive::r<uint8_dcy>(pcstr name, uint8_dcy &v) { r(name, v.value); }
template <>
inline void archive::r<int16_dcy>(pcstr name, int16_dcy& v) {
    r(name, v.value);
}
template<> inline void archive::r<uint16_dcy>(pcstr name, uint16_dcy &v) { r(name, v.value); }
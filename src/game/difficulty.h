#pragma once

#include "core/archive.h"
#include "core/xstring.h"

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
ANK_CONFIG_STRUCT(difficulty_level_t, difficulty, enemies_pct, money_pct, starting_kingdom, sentiment, risk_multiplier,
  food_reduction_pct, wolf_attack, wolf_keeps_attack, robber_steal_pct, tomb_robbery_kingdom_penalty,
  mansion_enemy_theft_pct, hint)

template <>
struct stable_array_max_elements<difficulty_level_t> {
    enum { max_elements = DIFFICULTY_MAX };
};

template <>
struct std::hash<difficulty_level_t> {
    [[nodiscard]] size_t operator()(const difficulty_level_t& level) const noexcept { return level.difficulty; }
};

class difficulty_t {
public:
    bool options_locked = false;

    e_difficulty get() const;
    void set(e_difficulty v);
    void increase();
    void decrease();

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

namespace config_reflect {
    template <typename T>
    struct container_ops<value_dcy<T>> : container_ops<svector<T, 5>> {};
} // namespace config_reflect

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
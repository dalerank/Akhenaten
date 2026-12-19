#pragma once

#include "building/building.h"
#include "building/monuments.h"
#include "core/archive.h"
#include "game/game_system.h"
#include "game/gods.h"

class building_mastaba;

struct construction_blessing_config_t {
    int preparation_percent = 5;
    int major_speedup_below_percent = 50;
    int speedup_below_percent = 75;
    int preparation_steps_per_part = 2;
};
ANK_CONFIG_STRUCT(construction_blessing_config_t, preparation_percent, major_speedup_below_percent,
  speedup_below_percent, preparation_steps_per_part)

extern construction_blessing_config_t construction_blessing_config;

struct construction_blessing_t : public game_system {
    ANK_ESID(construction_blessing)

    int32_t speedup_countdown = 0;

    bool try_bless(e_god god, bool major, bool force_construction);
    bool speedup_running() const { return speedup_countdown > 0; }
    void update_tick();

private:
    template <typename F>
    static void mastabas_do(F func);
    static int progress_percent(building_mastaba& mastaba);
    static int steps_left(building_mastaba& mastaba, int multiplier);
    static void dismiss_workers(building_mastaba& mastaba);

    int speedup_level() const;
    bool start(int multiplier);
};

construction_blessing_t& construction_blessing();

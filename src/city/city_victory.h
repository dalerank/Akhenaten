#pragma once

#include "core/archive.h"
#include "core/svector.h"
#include "core/xstring.h"
#include "game/game_system.h"

struct event_update_victory_state { int population; };
struct event_mission_end {
    bool won;
};

enum e_victory_state {
    e_victory_state_lost = -1,
    e_victory_state_none = 0,
    e_victory_state_won = 1
};

struct city_victory_t : public game_system {
    ANK_ESID(city_victory)

    e_victory_state state;
    bool force_win;
    bool force_lost;
    bool lost_by_population;
    bool lost_can_replay;

    struct script_goal_t {
        xstring name;
        bool met;
    };
    svector<script_goal_t, 32> script_goals;

    void reset();
    void victory_check();
    void set_script_goal(const xstring& name, bool met);
    bool script_goals_met() const;
};

city_victory_t& city_victory();

#include "game/game_pace.h"

#include "core/archive.h"
#include "game/game_events.h"

game_pace_t& game_pace() {
    static game_pace_t pace;
    return pace;
}

void ANK_PERMANENT_CALLBACK(event_sim_time_runs, ev) {
    game_pace().time_runs = ev.runs;
}

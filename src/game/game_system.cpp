#include "game/game_system.h"

#include "js/js_events.h"

void game_system::emit(const bstring128& esname_str, const bvariant_map& args) {
    OZZY_PROFILER_SECTION(_, esname_str.c_str());
    script_game_event(esname_str.c_str(), args);
}

void game_system::emit(const bstring128& esname_str) {
    OZZY_PROFILER_SECTION(_, esname_str.c_str());
    emit(esname_str, {});
}


#include "game/session.h"

#include "city/city.h"
#include "core/random.h"
#include "figure/figure_names.h"
#include "game/animation_timers.h"
#include "game/game_events.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "grid/grid.h"
#include "grid/ring.h"

void game_session_t::start() {
    grids().init_all();
    g_simulation.reset_systems();
    events::start_session();
    init_state();
    animation_timers().init();
    figure_name_init();
    grids().clear_all();
}

void game_session_t::init_state() {
    map_ring_init();
    random_generate_pool();
}

void game_session_t::before_start_simulation() {
    events::emit(make_advance_event<event_advance_day>(simtime()));
}

void game_session_t::reload_objects() {
    city_reload_objects();

    events::emit(event_game_scripts_was_reloaded{});
}

game_session_t& game_session() {
    static game_session_t instance;
    return instance;
}

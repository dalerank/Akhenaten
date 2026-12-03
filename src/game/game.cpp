#include "game.h"
#include "city/city_migration.h"
#include "game/simulation.h"
#include "game/game_events.h"
#include "grid/grid.h"
#include "figure/figure_names.h"

#include "building/construction/build_planner.h"
#include "building/building_barracks.h"
#include "building/building_granary.h"
#include "building/building_burning_ruin.h"
#include "core/random.h"
#include "core/log.h"
#include "dev/debug.h"
#include "game/sim_schedule.h"
#include "grid/vegetation.h"
#include "grid/trees.h"
#include "grid/canals.h"
#include "grid/natives.h"
#include "game/game_config.h"
#include "io/gamefiles/lang.h"
#include "mission.h"
#include "figure/formation.h"
#include "scenario/scenario_event_manager.h"
#include "scenario/scenario.h"
#include "scenario/invasion_auto_resolve.h"
#include "scenario/scenario_invasion.h"
#include "graphics/view/view.h"
#include "city/city.h"
#include "city/city_victory.h"
#include "city/city_floods.h"
#include "city/city_population.h"
#include "city/city_message.h"
#include "city/city_industry.h"
#include "figuretype/figure_locust.h"
#include "scenario/distant_battle.h"
#include "scenario/empire.h"
#include "empire/empire.h"
#include "grid/ring.h"
#include "grid/routing/routing.h"
#include "grid/tiles.h"
#include "undo.h"


game_t game;

declare_console_ref_int16(gameyear, g_simulation.simtime.year);
declare_console_ref_uint8(gamemonth, g_simulation.simtime.month);

declare_console_command_p(nextyear) {
    g_simulation.simtime.advance_year();
    g_simulation.advance_year();
}

void game_t::animation_timers_init() {
    for (auto &timer: animation_timers) {
        timer.last_update = 0;
        timer.should_update = false;
    }
}

void game_t::animation_timers_update() {
    time_millis now_millis = time_get_millis();
    for (auto &timer : animation_timers) {
        timer.should_update = false;
    }

    unsigned int delay_millis = 0;
    for (auto &timer: animation_timers) {
        if (now_millis - timer.last_update >= delay_millis) {
            timer.should_update = true;
            timer.last_update = now_millis;
        }
        delay_millis += 20;
    }
}

bool game_t::animation_should_advance(uint32_t speed) {
    if (!animation || g_simulation.paused || redraw_read_only) {
        return false;
    }

    if (speed >= MAX_ANIM_TIMERS) {
        return false;
    }

    return animation_timers[speed].should_update;
}

void game_t::reload_objects() {
    city_reload_objects();

    events::emit(event_game_scripts_was_reloaded{});
}

void game_t::reload_language() {
    locale_determine_language();
}

void game_t::frame_end() {
    animation = true;

    on_frame_end.run_queued();
}

void game_t::start_session() {
    grids().init_all();
    g_simulation.reset_systems();
    events::start_session();
    init_state();
    animation_timers_init();
    figure_name_init();
    grids().clear_all();
}

void game_t::init_state() {
    map_ring_init();

    g_camera.reset_orientation();
    //    city_view_go_to_screen_tile_corner(screen_tile(76, 152), true);

    random_generate_pool();
}

void game_t::before_start_simulation() {
    events::emit(event_advance_day::from_simtime(g_simulation.simtime));
}

bool game_t::is_fullscreen(bool check_cli) const {
    return game_features::gameopt_fullscreen.to_bool() && (check_cli ? cli_fullscreen : true);
}

void game_t::set_fullscreen(bool v) {
    game_features::gameopt_fullscreen.set(v);
}

uint8_t game_difficulty() {
    return game.difficulty.get();
}

void game_t::difficulty_t::set(e_difficulty v) {
    game_features::gameopt_difficulty.set( std::clamp<e_difficulty>(v, DIFFICULTY_VERY_EASY, DIFFICULTY_VERY_HARD) );
}

e_difficulty game_t::difficulty_t::get() const {
    return (e_difficulty)game_features::gameopt_difficulty.to_int();
}

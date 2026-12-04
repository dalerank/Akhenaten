#include "game.h"

#include "core/locale.h"
#include "dev/debug.h"
#include "core/frame_hooks.h"
#include "game/animation_timers.h"
#include "game/simulation.h"

game_t game;

declare_console_ref_int16(gameyear, g_simulation.simtime.year);
declare_console_ref_uint8(gamemonth, g_simulation.simtime.month);

declare_console_command_p(nextyear) {
    g_simulation.simtime.advance_year();
    g_simulation.advance_year();
}

void game_t::reload_language() {
    locale_determine_language();
}

void game_t::frame_end() {
    animation_timers().enabled = true;

    frame_events().on_frame_end.run_queued();
}


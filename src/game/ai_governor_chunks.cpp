#include "game/ai_governor_chunks.h"

#include "core/core.h"
#include "game/ai_governor.h"
#include "io/io_buffer.h"

void ai_governor_chunk::bind_data(io_buffer* iob) {
    ai_governor_settings_t& settings = ai_governor().settings();
    bool active = ai_governor().active();
    iob->bind_bool(active);
    iob->bind_bool(settings.clear_ruins);
    iob->bind_bool(settings.cover_fire);
    iob->bind_bool(settings.cover_collapse);
    iob->bind_bool(settings.build_housing);
    iob->bind_i32(settings.target_population);
    iob->bind_i32(settings.min_funds);
    iob->bind_i32(settings.fire_risk);
    iob->bind_i32(settings.collapse_risk);
    iob->bind_i32(settings.cover_radius);
    iob->bind_i32(settings.place_radius);
    iob->bind_i32(settings.housing_room);
    iob->bind_i32(settings.lots_per_day);
    iob->bind_i32(settings.ruins_per_day);
    iob->bind_i32(settings.sites_per_day);
    verify_no_crash(iob->get_offset() == ai_governor_chunk::size);
    if (iob->is_read_access()) {
        ai_governor().loaded(active);
    }
}

void ai_governor_chunk::load_defaults() {
    ai_governor().reset();
}

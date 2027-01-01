#include "game/ai_governor_chunks.h"

#include "core/core.h"
#include "game/ai_governor.h"
#include "io/io_buffer.h"

void ai_governor_chunk::bind_data(io_buffer* iob) {
    ai_governor_t& governor = ai_governor();
    ai_governor_settings_t& settings = governor.settings();
    bool active = governor.active();
    uint8_t jobs_layout = ai_governor_chunk::jobs_layout;
    uint8_t outposts_layout = ai_governor_chunk::outposts_layout;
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
    iob->bind_u8(jobs_layout);
    iob->bind_bool(settings.serve_water);
    iob->bind_bool(settings.serve_food);
    iob->bind_bool(settings.serve_religion);
    iob->bind_bool(settings.serve_health);
    iob->bind_bool(settings.serve_entertainment);
    iob->bind_bool(settings.collect_taxes);
    iob->bind_i32(settings.needs_per_day);
    iob->bind_i32(settings.tax_radius);
    iob->bind_i32(settings.food_months);
    iob->bind_i32(settings.farm_radius);
    iob->bind_i32(settings.farm_days);
    iob->bind_i32(settings.max_unemployment);
    iob->bind_i32(settings.labor_shortage);
    iob->bind_i32(settings.retry_days);
    iob->bind_i32(governor._next_farm_day);
    iob->bind_bool(settings.defend_city);
    iob->bind_i32(settings.retarget_distance);
    iob->bind_bool(governor._defending);
    iob->bind_bool(settings.hold_funds);
    iob->bind_bool(settings.manage_trade);
    iob->bind_bool(settings.open_routes);
    iob->bind_i32(settings.target_funds);
    iob->bind_i32(settings.funds_margin);
    iob->bind_i32(settings.max_tax_rate);
    iob->bind_i32(settings.wage_cut);
    iob->bind_i32(settings.finance_days);
    iob->bind_i32(settings.trade_days);
    iob->bind_i32(settings.trade_changes);
    iob->bind_i32(settings.export_keep);
    iob->bind_i32(settings.route_margin);
    iob->bind_i32(settings.route_days);
    iob->bind_i32(governor._next_finance_day);
    iob->bind_i32(governor._next_trade_day);
    iob->bind_i32(governor._next_route_day);
    governor._requests.bind(iob);
    iob->bind_u8(outposts_layout);
    iob->bind_bool(settings.mine_gold);
    iob->bind_bool(settings.catch_fish);
    iob->bind_i32(settings.mine_funds);
    iob->bind_i32(settings.mine_people);
    iob->bind_i32(settings.mine_days);
    iob->bind_i32(settings.palace_radius);
    iob->bind_i32(settings.fish_months);
    iob->bind_i32(settings.fish_days);
    iob->bind_i32(settings.wharf_catch);
    iob->bind_i32(settings.wharves_per_point);
    iob->bind_i32(settings.boat_range);
    iob->bind_i32(settings.spare_workers);
    iob->bind_i32(settings.outpost_road);
    iob->bind_i32(settings.outpost_lots);
    iob->bind_i32(settings.outpost_radius);
    iob->bind_i32(governor._next_mine_day);
    iob->bind_i32(governor._next_wharf_day);
    iob->bind_i32(governor._hire_until_day);
    verify_no_crash(iob->get_offset() == ai_governor_chunk::size);
    if (iob->is_read_access()) {
        governor.loaded(active, jobs_layout == ai_governor_chunk::jobs_layout,
          outposts_layout == ai_governor_chunk::outposts_layout);
    }
}

void ai_governor_chunk::load_defaults() {
    ai_governor().reset();
}

#include "building/building_industry.h"
#include "city/buildings.h"

#include "city/city_buildings.h"
#include "core/calc.h"
#include "io/io_buffer.h"
#include "city/city.h"
#include "core/object_property.h"
#include "figuretype/figure_cartpusher.h"
#include "game/game_config.h"
#include "game/game_events.h"
#include "city/city_resource.h"
#include "das/das_vm.h"
#include "js/js_game.h"

enum e_industry_cycle {
    INDUSTRY_PROGRESS_RAW = 200,
    INDUSTRY_PROGRESS_WORKSHOP = 400,
    INDUSTRY_INPUT_LOAD = 100,
};
BUILDING_RUNTIME_DATA_IMPL(building_industry)

void building_industry::produce_uptick_per_day() {
    if (!das_hook(DAS_BUILDING_PRODUCE_UPTICK_PER_DAY)) {
        building_industry::base_produce_uptick_per_day();
    }
}

void building_industry::base_produce_uptick_per_day() {
    base.produce_uptick = base.num_workers;
    es("produce_uptick_per_day");
}

void building_industry::bind_dynamic(io_buffer* iob) {
    auto &d = runtime_data();

    short tmp_short = 0;
    iob->bind_i16(tmp_short);
    iob->bind____skip(2);
    iob->bind_bool(d.spawned_worker_this_month);
    iob->bind_u8(d.max_gatheres);
    iob->bind_u8(d.water_stored);

    iob->bind_u8(d.process_water);
    for (int i = 0; i < 8; i++) {
        iob->bind(BIND_SIGNATURE_UINT8, &d.unk_b[i]);
    }

    iob->bind____skip(1);
    for (int i = 0; i < 13; i++) {
        iob->bind(BIND_SIGNATURE_UINT8, &d.unk_c[i]);
    }
    iob->bind(BIND_SIGNATURE_UINT8, &d.produce_multiplier);
    iob->bind____skip(1);
    iob->bind____skip(1);
    iob->bind____skip(1);  // iob->bind(BIND_SIGNATURE_UINT8, &d.has_raw_materials);
    iob->bind____skip(1);
    iob->bind____skip(1);
    iob->bind____skip(2);
    if (iob->is_read_access() && base.progress_max == 0) {
        base.progress_max = 400;
    }

    iob->bind____skip(1);
    for (int i = 0; i < 3; i++) {
        iob->bind(BIND_SIGNATURE_UINT8, &d.unk_6[i]);
    }
    iob->bind(BIND_SIGNATURE_INT16, &d.reserved_id_13);

    for (int i = 0; i < 40; i++) {
        iob->bind(BIND_SIGNATURE_UINT8, &d.unk_40[i]);
    }
    iob->bind____skip(1);
    iob->bind____skip(1);
    for (int i = 0; i < 10; i++) {
        iob->bind(BIND_SIGNATURE_UINT8, &d.unk_12[i]);
    }
    iob->bind____skip(2);
    iob->bind____skip(2);
    iob->bind(BIND_SIGNATURE_UINT8, &d.processed_figure);

    int tmp = 0;
    iob->bind(BIND_SIGNATURE_UINT8, &tmp); // reserved for extended figure type
}

short building_industry::cycle_progress_max() const {
    return (base.input.resource != RESOURCE_NONE) ? INDUSTRY_PROGRESS_WORKSHOP : INDUSTRY_PROGRESS_RAW;
}

short building_industry::input_load(e_resource r) const {
    const uint8_t second_load = current_params().second_input_load;
    if (r == base.input.resource_second && second_load > 0) {
        return second_load;
    }
    return INDUSTRY_INPUT_LOAD;
}

bool building_industry::has_inputs() const {
    for (e_resource r : {base.input.resource, base.input.resource_second}) {
        if (r != RESOURCE_NONE && base.stored_amount(r) < input_load(r)) {
            return false;
        }
    }
    return true;
}

short building_industry::input_consumed(e_resource r) const {
    int result = 0;
    if (das_vm().building_call_int(DAS_BUILDING_INPUT_CONSUMED, base, r, result)) {
        return (short)result;
    }
    return base_input_consumed(r);
}

short building_industry::base_input_consumed(e_resource r) const {
    return input_load(r);
}

void building_industry::start_new_production() {
    base.progress = 0;
    for (e_resource r : {base.input.resource, base.input.resource_second}) {
        if (r == RESOURCE_NONE) {
            continue;
        }
        const short load = input_consumed(r);
        if (base.stored_amount(r) >= load) {
            consume_resource(r, load);
        }
    }
}

void building_industry::update_animation() {
    if (!das_hook(DAS_BUILDING_UPDATE_ANIMATION)) {
        building_industry::base_update_animation();
    }
}

void building_industry::base_update_animation() {
    building_impl::base_update_animation();
    if (city_resource().is_mothballed(base.output.resource)) {
        base.play_animation = false;
    }
}

void building_industry::update_preproduction() {
    das_hook(DAS_BUILDING_UPDATE_PREPRODUCTION);
}

void building_industry::update_production() {
    if (!das_hook(DAS_BUILDING_UPDATE_PRODUCTION)) {
        building_industry::base_update_production();
    }
}

void building_industry::base_update_production() {
    if (base.is_harverster()) {
        return;
    }

    if (!has_inputs()) {
        return;
    }

    if (city_resource().is_mothballed(base.output.resource)) {
        return;
    }

    // OG produce(): non-floodplain industry needs houses_covered >= 1.
    if (base.houses_covered < 1) {
        return;
    }

    if (base.num_workers <= 0) {
        return;
    }

    if (base.curse_days_left) {
        base.curse_days_left--;
        return;
    }

    if (base.blessing_days_left > 0) {
        base.blessing_days_left--;
    }

    base.progress_before = base.progress;

    produce_uptick_per_day();
    const int progress_per_day = base.produce_uptick;
    base.progress += progress_per_day;

    if (base.blessing_days_left) {
        const float normal_progress = progress_per_day;
        base.progress += normal_progress;
    }

    base.progress = std::clamp<uint16_t>(base.progress, 0, base.progress_max);

    es("update_production");
}

void building_industry::on_create(int orientation) {
    if (!das_hook(DAS_BUILDING_ON_CREATE, orientation)) {
        building_industry::base_on_create(orientation);
    }
}

void building_industry::base_on_create(int orientation) {
    building_impl::base_on_create(orientation);
    base.progress_max = cycle_progress_max();
}

int building_industry::stored_amount(e_resource r) const {
    if (r == RESOURCE_WATER) {
        return runtime_data().process_water;
    }
    return building_impl::stored_amount(r);
}

void building_industry::spawn_figure() {
    if (!das_hook(DAS_BUILDING_SPAWN_FIGURE)) {
        building_industry::base_spawn_figure();
    }
}

void building_industry::base_spawn_figure() {
    check_labor_problem();
    if (!has_road_access()) {
        return;
    }

    // Remake nearby-houses scan replaces labor-seeker for flagged industry types.
    const bool nearby_houses = !!game_features::gameplay_change_industry_nearby_houses
        && current_params().flags.need_nearby_houses_for_work;
    if (!nearby_houses) {
        common_spawn_labor_seeker(current_params().min_houses_coverage);
    }
    if (has_figure_of_type(BUILDING_SLOT_CARTPUSHER, FIGURE_CART_PUSHER)) {
        return;
    }

    const short load = ready_production();
    const bool legacy_stock = base.stored_amount(base.output.resource) >= load;
    if (!legacy_stock && base.progress < base.progress_max) {
        return;
    }
    if (legacy_stock) {
        consume_resource(base.output.resource, load);
    } else {
        start_new_production();
    }
    create_cartpusher(base.output.resource, load, (e_figure_action)ACTION_20_CARTPUSHER_INITIAL,
      BUILDING_SLOT_CARTPUSHER);
    produced_resources(base.output.resource, load);
}

void building_industry::update_count() const {
    if (!das_hook(DAS_BUILDING_UPDATE_COUNT)) {
        building_industry::base_update_count();
    }
}

void building_industry::base_update_count() const {
    building_impl::base_update_count();

    if (base.output.resource != RESOURCE_NONE) {
        city_building_stats().increase_industry_count(base.output.resource, num_workers() > 0);
    }

    if (base.output.resource_second != RESOURCE_NONE) {
        city_building_stats().increase_industry_count(base.output.resource_second, num_workers() > 0);
    }
}

void building_industry::update_day() {
    if (!das_hook(DAS_BUILDING_UPDATE_DAY)) {
        building_industry::base_update_day();
    }
}

void building_industry::base_update_day() {
    building_impl::base_update_day();
    if (base.is_harverster()) {
        return;
    }

    base.progress_max = cycle_progress_max();
}

int __building_industry_progress_pct(int bid) {
    building *b = building_get(bid);
    if (!b || !b->is_valid() || !b->dcast_industry()) {
        return 0;
    }

    return calc_percentage<int>(b->progress, b->progress_max);
}
ANK_FUNCTION_1(__building_industry_progress_pct)

int __building_industry_progress(int bid) {
    building *b = building_get(bid);
    if (!b || !b->is_valid() || !b->dcast_industry()) {
        return 0;
    }

    return b->progress;
}
ANK_FUNCTION_1(__building_industry_progress)


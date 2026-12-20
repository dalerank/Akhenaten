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
#include "js/js_game.h"

constexpr short MAX_PROGRESS_RAW = 200;
constexpr short MAX_PROGRESS_WORKSHOP = 400;
constexpr short OG_INPUT_LOAD = 100;
constexpr short OG_CART_LOAD = 100;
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

    for (int i = 0; i < 9; i++) {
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
    if (base.progress_max == 0) {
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

bool building_industry::og_cycle() const {
    return current_params().flags.og_production_cycle;
}

short building_industry::og_progress_max() const {
    return (base.input.resource != RESOURCE_NONE) ? MAX_PROGRESS_WORKSHOP : MAX_PROGRESS_RAW;
}

bool building_industry::og_has_inputs() const {
    if (base.input.resource != RESOURCE_NONE && base.stored_amount(base.input.resource) < OG_INPUT_LOAD) {
        return false;
    }
    if (base.input.resource_second != RESOURCE_NONE && base.stored_amount(base.input.resource_second) < OG_INPUT_LOAD) {
        return false;
    }
    return true;
}

short building_industry::og_input_consumed(e_resource r) const {
    return OG_INPUT_LOAD;
}

void building_industry::og_start_new_production() {
    base.progress = 0;
    for (e_resource r : {base.input.resource, base.input.resource_second}) {
        if (r != RESOURCE_NONE && base.stored_amount(r) >= OG_INPUT_LOAD) {
            consume_resource(r, og_input_consumed(r));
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

void building_industry::production_finished() {
    if (stored_amount(base.output.resource) >= base.max_storage_amount(base.output.resource)) {
        return;
    }

    if (base.progress >= base.progress_max) {
        store_resource(base.output.resource, ready_production());

        base.progress = 0;
        //d.has_raw_materials = false;
    }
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

    // d.has_raw_materials = false;

    if (og_cycle()) {
        if (!og_has_inputs()) {
            return;
        }
    } else if (base.progress == 0) {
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

    if (og_cycle()) {
        base.progress_max = og_progress_max();
    }

    if (base.progress_max <= 0) {
        const uint16_t maxp = base.is_workshop() ? MAX_PROGRESS_WORKSHOP : MAX_PROGRESS_RAW;
        base.progress_max = maxp;
    }
}

int building_industry::stored_amount(e_resource r) const {
    return building_impl::stored_amount(r);
}

void building_industry::start_production() {
    bool can_start_b = true;
    if (base.input.resource_second != RESOURCE_NONE) {
        can_start_b = (stored_amount(base.input.resource_second) >= 100);
    }

    bool can_start_a = true;
    if (base.input.resource != RESOURCE_NONE) {
        can_start_a = (stored_amount(base.input.resource) >= 100);
    }

    if (can_start_b && can_start_a) {
        base.progress = 1;

        if (stored_amount(base.input.resource_second) >= 100) {
            consume_resource(base.input.resource_second, 100);
        }

        if (stored_amount(base.input.resource) >= 100) {
            consume_resource(base.input.resource, 100);
        }

        production_started();
    }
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

    if (og_cycle()) {
        const bool legacy_stock = base.stored_amount(base.output.resource) >= OG_CART_LOAD;
        if (!legacy_stock && base.progress < base.progress_max) {
            return;
        }
        if (legacy_stock) {
            consume_resource(base.output.resource, OG_CART_LOAD);
        } else {
            og_start_new_production();
        }
        create_cartpusher(base.output.resource, OG_CART_LOAD, (e_figure_action)ACTION_20_CARTPUSHER_INITIAL,
          BUILDING_SLOT_CARTPUSHER);
        produced_resources(base.output.resource, OG_CART_LOAD);
        return;
    }

    const uint16_t stored_output = base.stored_amount(base.output.resource);
    const uint16_t load_to_cart = ready_production();
    if (stored_output >= load_to_cart) {
        create_cartpusher(base.output.resource, load_to_cart, (e_figure_action)ACTION_20_CARTPUSHER_INITIAL, BUILDING_SLOT_CARTPUSHER);
        consume_resource(base.output.resource, load_to_cart);
        produced_resources(base.output.resource, load_to_cart);
    }
}

void building_industry::update_count() const {
    building_impl::update_count();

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

    if (og_cycle()) {
        base.progress_max = og_progress_max();
        return;
    }

    verify_no_crash(base.progress_max > 100);
    const bool has_produced_resource = (base.progress >= base.progress_max);

    if (has_produced_resource) {
        production_finished();
        return;
    }

    if (base.progress == 0) {
        start_production();
    }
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


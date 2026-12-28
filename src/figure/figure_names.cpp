#include "figure/figure_names.h"
#include "core/xvalue.h"
#include "core/random.h"
#include "das/das_vm.h"
#include "figure/figure.h"
#include "game/localization.h"
#include "game/simulation_time.h"

figure_name_generator_t& figure_name_generator() {
    static figure_name_generator_t instance;
    return instance;
}

static das_table_reset reset_figure_names([] { figure_name_generator().clear(); });

void figure_name_generator_t::clear() {
    starts.clear();
    middles.clear();
    endings.clear();
    nameless.reset();
}

bstring32 figure_name_generator_t::get_name(uint32_t hash) const {
    if (starts.empty() || middles.empty() || endings.empty()) {
        return {};
    }

    const uint32_t start_idx = hash % starts.size();
    hash /= (uint32_t)starts.size();
    const uint32_t middle_idx = hash % middles.size();
    hash /= (uint32_t)middles.size();
    const uint32_t ending_idx = hash % endings.size();

    bstring32 name;
    name.printf("%s%s%s", starts[start_idx].c_str(), middles[middle_idx].c_str(), endings[ending_idx].c_str());
    return name;
}

pcstr figure_name_generator_t::shown_name(const figure& f) const {
    if (nameless[f.type] || f.name.empty()) {
        return localization().text_from_key("#TR_FIGURE_NO_NAME");
    }
    return f.name.c_str();
}

enum {
    FIGURE_NAME_COUNTER_MASK = 0xF,
};

int figure_name_counter(int slot) {
    auto& counters = xvalue<figure_name_counters_t>::ref().counters;
    return (slot >= 0 && slot < figure_name_counters_t::COUNT) ? counters[slot] : -1;
}

void figure_name_init() {
    auto& counters = xvalue<figure_name_counters_t>::ref().counters;
    // OG scenario_start.c figure_name_init: slots seeded high to low, one crt_rand each.
    for (int i = figure_name_counters_t::COUNT - 1; i >= 0; i--) {
        counters[i] = anti_scum_random_15bit() & FIGURE_NAME_COUNTER_MASK;
    }
}

int figure_get_next_name(int32_t& field, int offset, int max) {
    int name = offset + field;
    field = field + 1;
    if (field >= max) {
        field = 0;
    }

    return name;
}

bstring32 figure_name_get(int type, figure_id id) {
    const auto& generator = figure_name_generator();
    if (generator.nameless[type]) {
        return {};
    }
    return generator.get_name(random_hash(id, simtime().absolute_tick(), RANDOM_SALT_FIGURE_NAME));
}

#pragma once

#include "core/buffer.h"
#include "figure/figure_type.h"
#include "core/bstring.h"

#include <bitset>
#include <vector>

class figure;

struct figure_name_counters_t {
    static constexpr int COUNT = 41;
    int32_t counters[COUNT];
};

struct figure_name_generator_t {
    std::vector<bstring32> starts;
    std::vector<bstring32> middles;
    std::vector<bstring32> endings;
    std::bitset<FIGURE_MAX> nameless;

    void clear();
    bstring32 get_name(uint32_t hash) const;
    pcstr shown_name(const figure& f) const;
};

figure_name_generator_t& figure_name_generator();

/**
 * Initializes the figure name generator.
 */
void figure_name_init();

/**
 * Determines a new name for the figure type
 * @param type Type of figure
 * @return Name ID
 */
bstring32 figure_name_get(int type, figure_id id);

// OG name counter table (41 slots); -1 for an out-of-range slot or a type without an OG name group.
int figure_name_counter(int slot);

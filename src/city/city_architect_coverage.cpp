#include "city/city_architect_coverage.h"

#include "building/building.h"
#include "city/city_architect_coverage_chunks.h"
#include "core/app_module.h"
#include "core/log.h"
#include "core/profiler.h"
#include "core/thread_pools.h"
#include "core/xvalue.h"
#include "game/sim_schedule.h"
#include "game/simulation.h"
#include "grid/grid.h"
#include "io/chunk_serializer.h"

#include <algorithm>

city_architect_coverage_t& city_architect_coverage() {
    return xvalue<city_architect_coverage_t>::ref();
}

class architect_coverage_system : public sim_system {
public:
    const char* name() const override { return "architect_coverage"; }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_architect_coverage, SIM_PHASE_DAY, [](int) { city_architect_coverage().decay(); }});
    }
    void on_reset() override { city_architect_coverage().reload_config(); }
    void on_reload_config() override { city_architect_coverage().reload_config(); }
    void push_save_sections() override { g_chunk_io.push_chunk<city_architect_coverage_chunk>(GRID_SIZE_TOTAL, false); }
};

void ANK_REGISTER_APPLICATION_MODULE(register_architect_coverage_system) {
    static architect_coverage_system system;
    g_simulation.register_system(&system);
}

void city_architect_coverage_t::reload_config() {
    _config = {};
    const bool ok = g_config_arch.r("city_architect_coverage", _config);
    verify_no_crash_var(ok, "Variable not exist in config: %s", "city_architect_coverage");
    _config.full_value = std::clamp(_config.full_value, 0, 255);
}

void city_architect_coverage_t::visit(tile2i tile, int radius) const {
    grid_xx& grid = grids().get(e_grid_id::architect_coverage);
    map_grid_area_foreach(map_grid_get_area(tile, 1, radius), [&](tile2i at) { grid.set(at, _config.full_value); });
}

void city_architect_coverage_t::decay_offsets(int first, int last) const {
    grid_xx& grid = grids().get(e_grid_id::architect_coverage);
    for (int offset = first; offset < last; ++offset) {
        const int value = grid.get(offset);
        if (value > 0) {
            grid.set(offset, std::max(0, value - _config.daily_decay));
        }
    }
}

void city_architect_coverage_t::decay() const {
    OZZY_PROFILER_FUNCTION();
    if (_config.daily_decay <= 0) {
        return;
    }
    auto& pool = threading::task_pool();
    if (pool.get_thread_count() < 2) {
        decay_offsets(0, GRID_SIZE_TOTAL);
        return;
    }
    pool.submit_blocks(0, GRID_SIZE_TOTAL, [this](int first, int last) { decay_offsets(first, last); }).wait();
}

int city_architect_coverage_t::value(tile2i tile) const {
    return grids().get(e_grid_id::architect_coverage).get(tile);
}

bool city_architect_coverage_t::covered(const building& b, int covered_from) const {
    for (int i = 0; i < b.size * b.size; ++i) {
        if (value(tile2i(b.tile.x() + i % b.size, b.tile.y() + i / b.size)) >= covered_from) {
            return true;
        }
    }
    return false;
}

#include "building/construction_blessing.h"

#include "building/monument_mastaba.h"
#include "building/monument_mastaba_engine.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "city/city_message.h"
#include "core/app_module.h"
#include "core/random.h"
#include "core/xvalue.h"
#include "das/das_vm.h"
#include "figure/figure.h"
#include "game/game_config.h"
#include "game/sim_schedule.h"
#include "game/simulation.h"

#include <algorithm>
#include <array>

construction_blessing_config_t DAS_CONFIG_TABLE(construction_blessing_config);

construction_blessing_t& construction_blessing() {
    return xvalue<construction_blessing_t>::ref();
}

class construction_blessing_system : public sim_system {
public:
    const char* name() const override { return "construction_blessing"; }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add(
          {sim_step_construction_blessing, SIM_PHASE_TICK_END, [](int) { construction_blessing().update_tick(); }});
    }
    void on_reset() override { construction_blessing().speedup_countdown = 0; }
};

void ANK_REGISTER_APPLICATION_MODULE(register_construction_blessing_system) {
    static construction_blessing_system system;
    g_simulation.register_system(&system);
}

template <typename F>
void construction_blessing_t::mastabas_do(F func) {
    for (auto& b : city_buildings()) {
        if (!building_monument_is_alive(b) || !b.is_main() || !mastaba_engine_is(&b)) {
            continue;
        }
        if (building_mastaba* mastaba = b.dcast()->dcast_mastaba()) {
            func(*mastaba);
        }
    }
}

int construction_blessing_t::progress_percent(building_mastaba& mastaba) {
    const auto& cfg = construction_blessing_config;
    if (mastaba.is_finished() || mastaba.phase() >= MASTABA_PHASE_COMPLETE) {
        return 100;
    }
    if (mastaba.phase() < MASTABA_PHASE_BRICKS) {
        const int total = std::max(1, mastaba.preparation_total());
        return mastaba.preparation_done() * 100 / total * cfg.preparation_percent / 100;
    }
    const pyramid_main_state* ms = pyramid_main_state_get(mastaba.id());
    const int blocks = std::max(1, mastaba.brick_blocks_total());
    const int remaining = ms ? (int)ms->remaining_blocks : blocks;
    if (remaining <= 0) {
        return 100;
    }
    return (blocks - remaining) * (100 - cfg.preparation_percent) / blocks + cfg.preparation_percent;
}

int construction_blessing_t::steps_left(building_mastaba& mastaba, int multiplier) {
    const int parts = building_mastaba::get_params(mastaba.type()).part_count;
    if (mastaba.is_finished() || mastaba.phase() >= MASTABA_PHASE_COMPLETE) {
        return 0;
    }
    if (mastaba.phase() < MASTABA_PHASE_BRICKS) {
        const int left = mastaba.preparation_total() - mastaba.preparation_done() + 1;
        return std::min(left, parts * multiplier * construction_blessing_config.preparation_steps_per_part);
    }
    const pyramid_main_state* ms = pyramid_main_state_get(mastaba.id());
    if (ms && ms->block_phase_active && ms->remaining_blocks == 0) {
        return 0;
    }
    return parts * multiplier;
}

void construction_blessing_t::dismiss_workers(building_mastaba& mastaba) {
    const std::array<e_figure_type, 5> builders
      = {FIGURE_BRICKLAYER, FIGURE_LABORER, FIGURE_STONEMASON, FIGURE_CARPENTER, FIGURE_SLED_PULLER};
    figure_valid_do(
      [&mastaba](figure& f) {
          building* target = f.destinationID() ? f.destination() : nullptr;
          if (target && target->id && mastaba_chain_head(target) == &mastaba.base) {
              f.poof();
          }
      },
      builders);
}

int construction_blessing_t::speedup_level() const {
    if (!game_features::gameopt_pyramid_speedup.to_bool()) {
        return 0;
    }
    building_mastaba* largest = nullptr;
    int largest_parts = -1;
    mastabas_do([&](building_mastaba& mastaba) {
        const int parts = building_mastaba::get_params(mastaba.type()).part_count;
        if (parts > largest_parts) {
            largest_parts = parts;
            largest = &mastaba;
        }
    });
    if (!largest) {
        return 0;
    }
    const int percent = progress_percent(*largest);
    if (percent < construction_blessing_config.major_speedup_below_percent) {
        return 2;
    }
    return percent < construction_blessing_config.speedup_below_percent ? 1 : 0;
}

bool construction_blessing_t::start(int multiplier) {
    int shortest = 0;
    mastabas_do([&](building_mastaba& mastaba) {
        dismiss_workers(mastaba);
        const int steps = steps_left(mastaba, multiplier);
        if (steps > 0 && (shortest == 0 || steps < shortest)) {
            shortest = steps;
        }
    });
    speedup_countdown = shortest;
    return shortest > 0;
}

void construction_blessing_t::update_tick() {
    if (speedup_countdown <= 0) {
        return;
    }
    mastabas_do([](building_mastaba& mastaba) {
        if (mastaba.is_unfinished()) {
            mastaba.speedup_step();
        }
    });
    speedup_countdown--;
}

bool construction_blessing_t::try_bless(e_god god, bool major, bool force_construction) {
    const int level = speedup_level();
    if (major ? level == 0 : level != 2) {
        return false;
    }

    if (!force_construction && !anti_scum_random_bool()) {
        return false;
    }

    messages::god(god, major ? "message_construction_blessing" : "message_construction_blessing_minor");
    start((major && level == 2) ? 2 : 1);
    return true;
}

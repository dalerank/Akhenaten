#pragma once

#include "core/bstring.h"
#include "figure/figure_type.h"

#include <cstdint>

class figure;

enum e_das_figure_hook : uint8_t {
    DAS_FIGURE_CREATE,
    DAS_FIGURE_POST_LOAD,
    DAS_FIGURE_ACTION,
    DAS_FIGURE_ANIMATION,
    DAS_FIGURE_IMAGE,
    DAS_FIGURE_ACQUIRE_ATTACK,
    DAS_FIGURE_HERD_MOVED,
    DAS_FIGURE_HERD_REST,
    DAS_FIGURE_MOVE_TO,
    DAS_FIGURE_HERD_SCARE,
    DAS_FIGURE_DAMAGED,

    DAS_FIGURE_HOOKS
};

struct das_game_t;

struct das_vm_t {
    void init(pcstr scripts_folder);
    void shutdown();
    bool has_figure(e_figure_type type) const;
    bool figure_call(e_das_figure_hook hook, figure& f, int32_t arg = 0);
    int run_file(pcstr path);

private:
    das_game_t* game = nullptr;
};

das_vm_t& das_vm();

#pragma once

#include <cstdint>

#include "core/tokenum.h"

using e_figure_action = uint16_t;

enum e_common_action {
    ACTION_0_COMMON_NONE = 0,
    ACTION_8_RECALCULATE = 8,

    // Sentinel for JS token range (covers ACTION_8). High ids stay unbound.
    ACTION_9_COMMON_MAX = 9,

    ACTION_12_HERD_HUNTED = 12,

    // Delivery boy / caravan donkey flee to exit when leader dies (Enhanced: gameplay_change_follower_runaway).
    FIGURE_ACTION_132_FOLLOWER_RUNAWAY = 132,
    FIGURE_ACTION_148_FLEEING = 148,
    FIGURE_ACTION_149_CORPSE = 149,
};
using e_common_action_tokens_t = token_holder<e_common_action, ACTION_0_COMMON_NONE, ACTION_9_COMMON_MAX>;
extern const e_common_action_tokens_t e_common_action_tokens;

enum e_roamer_action {
    ACTION_10_ROAMER_GOING = 10,
    ACTION_125_ROAMER_ROAMING = 125,
    ACTION_126_ROAMER_RETURNING = 126,

    ACTION_127_ROAMER_MAX
};
using e_roamer_action_tokens_t = token_holder<e_roamer_action, ACTION_10_ROAMER_GOING, ACTION_127_ROAMER_MAX>;

enum e_lumberjack_action : uint16_t {
    ACTION_0_LUMBERJACK_CREATED = 0,
    ACTION_1_LUMBERJACK_RECALCULATE = 1,
    ACTION_2_LUMBERJACK_GOTO_RESOURCE = 2,
    ACTION_3_LUMBERJACK_WORK = 3,
    ACTION_4_LUMBERJACK_RETURN_HOME = 4,

    ACTION_5_LUMBERJACK_MAX
};
using e_lumberjack_action_tokens_t
  = token_holder<e_lumberjack_action, ACTION_0_LUMBERJACK_CREATED, ACTION_5_LUMBERJACK_MAX>;

enum e_reed_gatherer_action {
    ACTION_8_REED_GATHERER_RECALCULATE = 8,
    ACTION_9_REED_GATHERER_GOTO_RESOURCE = 9,
    ACTION_10_REED_GATHERER_WORK = 10,
    ACTION_11_REED_GATHERER_RETURN_HOME = 11,
    ACTION_14_REED_GATHERER_CREATED = 14,
};

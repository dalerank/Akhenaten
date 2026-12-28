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

enum e_fishing_boat_action : uint16_t {
    ACTION_0_FISHING_BOAT_CREATED = 0,
    ACTION_1_FISHING_BOAT_GOING_TO_FISH = 1,
    ACTION_2_FISHING_BOAT_FISHING = 2,
    ACTION_3_FISHING_BOAT_GOING_TO_WHARF = 3,
    ACTION_4_FISHING_BOAT_AT_WHARF = 4,
    ACTION_5_FISHING_BOAT_RETURNING_WITH_FISH = 5,
    // Remake-only (gameplay_change_fishing_boat_remake).
    ACTION_6_FISHING_BOAT_RANDOM_FPOINT = 6,
    ACTION_7_FISHING_BOAT_FIND_RANDOM_WHARF_FOR_RETURN = 7,
    ACTION_8_FISHING_BOAT_RETURN_TO_RANDOM_WHARF = 8,

    ACTION_9_FISHING_BOAT_MAX
};
using e_fishing_boat_action_tokens_t
  = token_holder<e_fishing_boat_action, ACTION_0_FISHING_BOAT_CREATED, ACTION_9_FISHING_BOAT_MAX>;

enum e_reed_gatherer_action {
    ACTION_8_REED_GATHERER_RECALCULATE = 8,
    ACTION_9_REED_GATHERER_GOTO_RESOURCE = 9,
    ACTION_10_REED_GATHERER_WORK = 10,
    ACTION_11_REED_GATHERER_RETURN_HOME = 11,
    ACTION_14_REED_GATHERER_CREATED = 14,
};

enum e_immigrant_action : uint16_t {
    ACTION_0_IMMIGRANT_CREATED = 0,
    ACTION_1_IMMIGRANT_ARRIVING = 1,
    ACTION_2_IMMIGRANT_ENTERING_HOUSE = 2,
    ACTION_3_IMMIGRANT_LEAVING = 3,

    ACTION_4_IMMIGRANT_MAX
};
using e_immigrant_action_tokens_t
  = token_holder<e_immigrant_action, ACTION_0_IMMIGRANT_CREATED, ACTION_4_IMMIGRANT_MAX>;

enum e_ferry_boat_action : uint16_t {
    ACTION_0_FERRY_BOAT_CREATED = 0,
    ACTION_1_FERRY_BOAT_GOING_TO_DESTINATION = 1,
    ACTION_2_FERRY_BOAT_AT_DESTINATION = 2,
    ACTION_3_FERRY_BOAT_RETURNING = 3,
    ACTION_4_FERRY_BOAT_WAITING = 4,
    ACTION_5_FERRY_BOAT_UNLOAD_HOME = 5,
    ACTION_6_FERRY_BOAT_LOAD_AWAY = 6,

    ACTION_7_FERRY_BOAT_MAX
};
using e_ferry_boat_action_tokens_t
  = token_holder<e_ferry_boat_action, ACTION_0_FERRY_BOAT_CREATED, ACTION_7_FERRY_BOAT_MAX>;

enum e_crime_action {
    ACTION_8_PROTESTOR_WAITING = 8,
    ACTION_10_ROBBER_FLEEING = 10,
    ACTION_120_RIOTER_CREATED = 120,
};

enum e_market_buyer_action {
    ACTION_145_MARKET_BUYER_GOING_TO_STORAGE = 145,
    ACTION_146_MARKET_BUYER_RETURNING = 146,
};

enum e_warehouse_cart_action {
    ACTION_9_WAREHOUSECART_DELIVERING_GOODS = 9,
    ACTION_50_WAREHOUSECART_CREATED = 50,
    ACTION_51_WAREHOUSECART_DELIVERING_RESOURCE = 51,
};

enum e_ostrich_hunter_action : uint16_t {
    ACTION_0_OSTRICH_HUNTER_NONE = 0,
    ACTION_8_OSTRICH_HUNTER_RECALCULATE = 8,
    ACTION_9_OSTRICH_HUNTER_CHASE_PREY = 9,
    ACTION_10_OSTRICH_HUNTER_PICKUP_ANIMAL = 10,
    ACTION_11_OSTRICH_HUNTER_GOING_TO_PICKUP_POINT = 11,
    ACTION_12_OSTRICH_HUNTER_MOVE_PACKED = 12,
    ACTION_13_OSTRICH_HUNTER_WAIT_FOR_ACTION = 13,
    ACTION_14_OSTRICH_HUNTER_UNLOADING = 14,
    ACTION_15_OSTRICH_HUNTER_HUNT = 15,
    ACTION_16_OSTRICH_HUNTER_INVESTIGATE = 16,
    ACTION_12_OSTRICH_HUNTER_MOVE_RANDOM_PACKED = 17,
    ACTION_12_OSTRICH_HUNTER_LOOK_RANDOM_PACKED = 18,
    ACTION_19_OSTRICH_HUNTER_RETURN_HOME = 19,

    ACTION_20_OSTRICH_HUNTER_MAX
};
using e_ostrich_hunter_action_tokens_t
  = token_holder<e_ostrich_hunter_action, ACTION_0_OSTRICH_HUNTER_NONE, ACTION_20_OSTRICH_HUNTER_MAX>;

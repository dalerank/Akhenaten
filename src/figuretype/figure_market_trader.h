#pragma once

#include "figure/figure.h"

enum e_market_trader_action {
    ACTION_125_MARKET_TRADER_ROAMING = 125,
    ACTION_126_MARKET_TRADER_RETURNING = 126,

    ACTION_127_MARKET_TRADER_MAX
};
using e_market_trader_action_tokens_t
  = token_holder<e_market_trader_action, ACTION_125_MARKET_TRADER_ROAMING, ACTION_127_MARKET_TRADER_MAX>;

class figure_market_trader : public figure_impl {
public:
    FIGURE_METAINFO(FIGURE_MARKET_TRADER, figure_market_trader)
    figure_market_trader(figure *f) : figure_impl(f) {}

    virtual void figure_action() override;
    virtual void figure_roaming_action() override;
    virtual int provide_service() override;
};
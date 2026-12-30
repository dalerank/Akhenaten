#pragma once

#include "core/buffer.h"
#include "game/resource.h"
#include "core/config_reflect.h"

struct trade_price {
    e_resource res;
    int32_t buy;
    int32_t sell;
};
ANK_CONFIG_STRUCT(trade_price, res, buy, sell)


template<>
struct stable_array_max_elements<trade_price> {
    enum { max_elements = RESOURCES_MAX };
};

template<>
struct std::hash<trade_price> {
    [[nodiscard]] size_t operator()(const trade_price &price) const noexcept {
        return price.res;
    }
};

enum e_price_rule {
    PRICE_WITH_BONUS,
    PRICE_ONLY_BASE,
    PRICE_ONLY_BONUS
};

struct trade_prices_t {
    trade_price prices[RESOURCES_MAX];

    void reset();
    int buy(e_resource resource) const;
    int sell(e_resource resource, int bonus_inclusion = PRICE_WITH_BONUS) const;
    bool change(e_resource resource, int amount);
};

trade_prices_t& trade_prices();

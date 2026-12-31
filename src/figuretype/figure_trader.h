#pragma once

#include "figure/figure.h"
#include "empire/empire_city.h"
#include "empire/trader_handler.h"

struct trader_bag_t {
    empire_trader_handle session;
    int bought = 0;
    int carried = 0;
    int capacity = 0;

    bool can_buy(building* b, empire_city_handle city) const;
    int closest_storageyard(tile2i tile, empire_city_handle city, int distance_from_entry, tile2i& warehouse) const;
};

class figure_trader : public figure_impl {
public:
    figure_trader(figure *f) : figure_impl(f) {}

    trader_bag_t bag() const { return {trade_session(), total_bought(), base.get_carrying_amount(), max_capacity()}; }

    bool can_buy(building* warehouse, empire_city_handle city) const { return bag().can_buy(warehouse, city); }
    bool can_sell(building* b, empire_city_handle city) const;

    virtual void buy(int amounts) = 0;
    virtual void sell(int amounts) = 0;

    virtual uint16_t total_bought() const = 0;
    virtual uint16_t max_capacity() const = 0;
    virtual empire_trader_handle trade_session() const { return {}; }
};

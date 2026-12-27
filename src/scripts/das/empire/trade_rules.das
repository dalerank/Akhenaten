module trade_rules

[config_table]
function default_prices(var prices : trade_price_table) {
    prices.add(res = Resource.grain, buy = 28, sell = 21)
    prices.add(res = Resource.meat, buy = 47, sell = 35)
    prices.add(res = Resource.lettuce, buy = 33, sell = 25)
    prices.add(res = Resource.chickpeas, buy = 33, sell = 25)
    prices.add(res = Resource.pomegranates, buy = 33, sell = 25)
    prices.add(res = Resource.figs, buy = 33, sell = 25)
    prices.add(res = Resource.fish, buy = 42, sell = 33)
    prices.add(res = Resource.gamemeat, buy = 44, sell = 34)
    prices.add(res = Resource.straw, buy = 21, sell = 16)
    prices.add(res = Resource.weapons, buy = 325, sell = 275)
    prices.add(res = Resource.clay, buy = 38, sell = 29)
    prices.add(res = Resource.bricks, buy = 150, sell = 120)
    prices.add(res = Resource.pottery, buy = 140, sell = 105)
    prices.add(res = Resource.barley, buy = 48, sell = 37)
    prices.add(res = Resource.beer, buy = 185, sell = 140)
    prices.add(res = Resource.flax, buy = 54, sell = 42)
    prices.add(res = Resource.linen, buy = 210, sell = 160)
    prices.add(res = Resource.gems, buy = 120, sell = 92)
    prices.add(res = Resource.luxury_goods, buy = 310, sell = 150)
    prices.add(res = Resource.timber, buy = 225, sell = 170)
    prices.add(res = Resource.gold, buy = 0, sell = 0)
    prices.add(res = Resource.reeds, buy = 31, sell = 23)
    prices.add(res = Resource.papyrus, buy = 200, sell = 165)
    prices.add(res = Resource.stone, buy = 38, sell = 29)
    prices.add(res = Resource.limestone, buy = 46, sell = 35)
    prices.add(res = Resource.granite, buy = 60, sell = 45)
    prices.add(res = Resource.chariots, buy = 375, sell = 315)
    prices.add(res = Resource.copper, buy = 240, sell = 185)
    prices.add(res = Resource.sandstone, buy = 40, sell = 32)
    prices.add(res = Resource.oil, buy = 110, sell = 85)
    prices.add(res = Resource.henna, buy = 40, sell = 30)
    prices.add(res = Resource.paint, buy = 155, sell = 116)
    prices.add(res = Resource.lamps, buy = 250, sell = 190)
    prices.add(res = Resource.marble, buy = 72, sell = 54)
}

let NO_LIMIT = 0

[config_table]
function empire_trade_rules(var rules : empire_trade_rules_t) {
    with (rules) {
        max_traders_per_city = 3
        import_debt_limit = -4999
        trader_limit_small = 1500
        trader_limit_medium = 2500

        keep_workshop_amount = 200
        keep_monument_amount = 500
        keep_other_amount = 1000
        stock_cap_small = 10000
        stock_cap_default = 15000
        stock_cap_large = 30000

        recommends.add(population_below = 1000, food = 600, pottery = 400, beer = 400, linen = 400, papyrus = 300, luxury_goods = 200)
        recommends.add(population_below = 2500, food = 1200, pottery = 800, beer = 800, linen = 800, papyrus = 600, luxury_goods = 400)
        recommends.add(population_below = 5000, food = 2400, pottery = 1600, beer = 1600, linen = 1600, papyrus = 1200, luxury_goods = 800)
        recommends.add(population_below = NO_LIMIT, food = 4000, pottery = 3000, beer = 3000, linen = 3000, papyrus = 2000, luxury_goods = 1500)

        monument_unplaced_needs.add(monument = 1, building = BuildingType.small_bent_pyramid, resource = Resource.stone, amount = 4800, limestone = 19200)
        monument_unplaced_needs.add(monument = 2, building = BuildingType.medium_bent_pyramid, resource = Resource.stone, amount = 21600, limestone = 43200)
        monument_unplaced_needs.add(monument = 3, building = BuildingType.small_mudbrick_pyramid, resource = Resource.bricks, amount = 4800, limestone = 19200)
        monument_unplaced_needs.add(monument = 4, building = BuildingType.medium_mudbrick_pyramid, resource = Resource.bricks, amount = 21600, limestone = 43200)
        monument_unplaced_needs.add(monument = 5, building = BuildingType.large_mudbrick_pyramid, resource = Resource.bricks, amount = 67200, limestone = 76800)
        monument_unplaced_needs.add(monument = 6, building = BuildingType.mudbrick_pyramid_complex, resource = Resource.bricks, amount = 144000, limestone = 120000)
        monument_unplaced_needs.add(monument = 7, building = BuildingType.grand_mudbrick_pyramid_complex, resource = Resource.bricks, amount = 264000, limestone = 160000)
        monument_unplaced_needs.add(monument = 8, building = BuildingType.small_stepped_pyramid, resource = Resource.stone, amount = 4800)
        monument_unplaced_needs.add(monument = 9, building = BuildingType.medium_stepped_pyramid, resource = Resource.stone, amount = 21600)
        monument_unplaced_needs.add(monument = 10, building = BuildingType.large_stepped_pyramid, resource = Resource.stone, amount = 67200)
        monument_unplaced_needs.add(monument = 11, building = BuildingType.stepped_pyramid_complex, resource = Resource.stone, amount = 144000)
        monument_unplaced_needs.add(monument = 12, building = BuildingType.grand_stepped_pyramid_complex, resource = Resource.stone, amount = 264000)
        monument_unplaced_needs.add(monument = 13, building = BuildingType.small_pyramid, resource = Resource.stone, amount = 4800, limestone = 19200)
        monument_unplaced_needs.add(monument = 14, building = BuildingType.medium_pyramid, resource = Resource.stone, amount = 21600, limestone = 43200)
        monument_unplaced_needs.add(monument = 15, building = BuildingType.large_pyramid, resource = Resource.stone, amount = 67200, limestone = 76800)
        monument_unplaced_needs.add(monument = 16, building = BuildingType.pyramid_complex, resource = Resource.stone, amount = 144000, limestone = 120000)
        monument_unplaced_needs.add(monument = 17, building = BuildingType.grand_pyramid_complex, resource = Resource.stone, amount = 264000, limestone = 160000)
        monument_unplaced_needs.add(monument = 18, building = BuildingType.small_mastaba, resource = Resource.bricks, amount = 10800)
        monument_unplaced_needs.add(monument = 19, building = BuildingType.medium_mastaba, resource = Resource.bricks, amount = 24000)
        monument_unplaced_needs.add(monument = 20, building = BuildingType.large_mastaba, resource = Resource.bricks, amount = 42000)
        monument_unplaced_needs.add(monument = 22, building = BuildingType.small_obelisk, resource = Resource.granite, amount = 10000)
        monument_unplaced_needs.add(monument = 23, building = BuildingType.large_obelisk, resource = Resource.granite, amount = 20000)
        monument_unplaced_needs.add(monument = 24, building = BuildingType.sun_temple, resource = Resource.sandstone, amount = 38000)
        monument_unplaced_needs.add(monument = 25, building = BuildingType.mausoleum, resource = Resource.sandstone, amount = 49600)
        monument_unplaced_needs.add(monument = 26, building = BuildingType.mausoleum, resource = Resource.sandstone, amount = 49600)
        monument_unplaced_needs.add(monument = 27, building = BuildingType.mausoleum, resource = Resource.sandstone, amount = 49600)
    }
}

[config_table]
function empire_trader_delays(var delays : empire_trader_delays_t) {
    delays.ship = int2(2, 5)
    delays.land = int2(1, 4)
}

module trade_caravan_walker

require service_walker
require figure_config

let cicero_quotes = fixed_array(
    "breathe", "books", "garden", "gratitude", "friendship", "money",
    "memory", "moderation", "mistakes", "history", "laws", "not_alone",
    "meta"
)

[figure(type=trade_caravan)]
struct TradeCaravanWalker : ServiceWalker {
    function config(var p : figure_trade_caravan_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_ambient, id = 20, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_ambient, id = 21, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.trade_caravan))
            sounds.trader_city_not_trades = Sound(file = "caravan_e01.wav", text = "#trader_city_not_trades")
            sounds.trader_buy_for_less_sell_for_more = Sound(file = "caravan_e02.wav", text = "#trader_buy_for_less_sell_for_more")
            sounds.trader_its_my_life = Sound(file = "caravan_e03.wav", text = "#trader_its_my_life")
            sounds.trader_i_ll_be_a_hero = Sound(file = "caravan_e04.wav", text = "#trader_i_ll_be_a_hero")
            sounds.trader_you_talk_a_fine_bargain = Sound(file = "caravan_e05.wav", text = "#trader_you_talk_a_fine_bargain")
            category = FigureCategory.citizen
            max_damage = 20
            wait_ticks_after_create = uint16(10)
            terrain_usage = TerrainUsage.prefer_roads
            max_capacity = uint16(800)
            min_capacity = uint16(100)
            capacity_random = uint16(701)
            can_cross_ferry = true
            boards_ferry = true
        }
    }

    function phrase_key() : string {
        let action = int(f.action_state)
        if (action == int(TradeCaravanAction.leaving)) {
            return f.has_traded ? "trader_you_talk_a_fine_bargain" : "trader_city_not_trades"
        } elif (action == int(TradeCaravanAction.trading)) {
            if (f.can_buy_at_destination) {
                return "trader_buy_for_less_sell_for_more"
            } elif (f.can_sell_at_destination) {
                return "trader_you_talk_a_fine_bargain"
            }
        } elif (action == int(TradeCaravanAction.arriving)) {
            return "trader_i_ll_be_a_hero"
        }
        return "trader_its_my_life"
    }
}

[figure(type=trade_caravan_donkey)]
struct CaravanDonkeyWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        p.sounds.add_quotes("donkey_cicero", cicero_quotes)
        p.sounds.add_quote("donkey_cicero_runaway")
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 52, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 53, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.trade_caravan_donkey))
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.prefer_roads
        }
    }

    function phrase_key() : string {
        return "donkey_cicero_{cicero_quotes[crt_random(length(cicero_quotes))]}"
    }
}

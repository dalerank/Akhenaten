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
        p {
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.prefer_roads
            can_cross_ferry = true
            boards_ferry = true

            animations {
                Anim walk { pack = Pack.spr_ambient; id = 20; max_frames = 12 }
                Anim death { pack = Pack.spr_ambient; id = 21; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.trade_caravan) }
            }

            sounds {
                Sound trader_city_not_trades { file = "caravan_e01.wav"; text = "#trader_city_not_trades" }
                Sound trader_buy_for_less_sell_for_more { file = "caravan_e02.wav"; text = "#trader_buy_for_less_sell_for_more" }
                Sound trader_its_my_life { file = "caravan_e03.wav"; text = "#trader_its_my_life" }
                Sound trader_i_ll_be_a_hero { file = "caravan_e04.wav"; text = "#trader_i_ll_be_a_hero" }
                Sound trader_you_talk_a_fine_bargain { file = "caravan_e05.wav"; text = "#trader_you_talk_a_fine_bargain" }
            }

            wait_ticks_after_create = 10
            max_capacity = 800
            min_capacity = 100
            capacity_random = 701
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
        p {
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.prefer_roads

            animations {
                Anim walk { pack = Pack.spr_main; id = 52; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 53; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.trade_caravan_donkey) }
            }

            sounds.add_quotes("donkey_cicero", cicero_quotes)
            sounds.add_quote("donkey_cicero_runaway")
        }
    }

    function phrase_key() : string {
        return "donkey_cicero_{cicero_quotes[crt_random(length(cicero_quotes))]}"
    }
}

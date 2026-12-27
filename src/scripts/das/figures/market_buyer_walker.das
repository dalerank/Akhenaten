module market_buyer_walker

require service_walker
require figure_config

[figure(type=market_buyer)]
struct MarketBuyerWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.bazaar_access
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            record_path = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 16; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 17; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.market_buyer) }
            }

            sounds {
                Sound buyer_goto_store { file = "mkt_buyer_e01.wav"; text = "#buyer_goto_store" }
                Sound buyer_back_to_market { file = "mkt_buyer_e02.wav"; text = "#buyer_back_to_market" }
                Sound buyer_city_has_low_health { file = "mkt_buyer_g01.wav"; text = "#buyer_city_has_low_health" }
                Sound buyer_no_food_in_city { file = "mkt_buyer_g02.wav"; text = "#buyer_no_food_in_city" }
                Sound buyer_city_have_no_army { file = "mkt_buyer_g03.wav"; text = "#buyer_city_have_no_army" }
                Sound buyer_much_unemployments { file = "mkt_buyer_g04.wav"; text = "#buyer_much_unemployments" }
                Sound buyer_gods_are_angry { file = "mkt_buyer_g05.wav"; text = "#buyer_gods_are_angry" }
                Sound buyer_city_is_bad_reputation { file = "mkt_buyer_g06.wav"; text = "#buyer_city_is_bad_reputation" }
                Sound buyer_too_much_unemployments { file = "mkt_buyer_g07.wav"; text = "#buyer_too_much_unemployments" }
                Sound buyer_low_entertainment { file = "mkt_buyer_g08.wav"; text = "#buyer_low_entertainment" }
                Sound buyer_city_is_good { file = "mkt_buyer_g09.wav"; text = "#buyer_city_is_good" }
                Sound buyer_city_is_amazing { file = "mkt_buyer_g10.wav"; text = "#buyer_city_is_amazing" }
            }
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let action = int(f.action_state)
        if (action == int(MarketBuyerAction.going_to_storage)) {
            keys.push("buyer_goto_store")
        } elif (action == int(MarketBuyerAction.returning)) {
            keys.push("buyer_back_to_market")
        }
        let sentiment = city().sentiment
        keys.add_if(city().health < 30, "buyer_city_has_low_health")
        keys.add_if(mood_is(LowMoodReason.no_food), "buyer_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "buyer_much_unemployments")
        keys.add_if(no_army(), "buyer_city_have_no_army")
        keys.add_if(gods_are_angry(), "buyer_gods_are_angry")
        keys.add_if(low_reputation(), "buyer_city_is_bad_reputation")
        keys.add_if(high_unemployment(), "buyer_too_much_unemployments")
        keys.add_if(low_entertainment(), "buyer_low_entertainment")
        if (sentiment > 90) {
            keys.push("buyer_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("buyer_city_is_good")
        }
        return keys.pick("buyer_city_is_good")
    }
}

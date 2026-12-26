module market_trader_walker

require service_walker
require walker_actions
require figure_config

struct Config {
    out_of_stock_roam_length : int = 96
}

let settings = Config()

[figure(type=market_trader)]
struct MarketTraderWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.bazaar_access
            animations.walk = Anim(pack = Pack.spr_main, id = 18, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 19, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.market_trader))
            sounds.goods_are_finished = Sound(file = "mkt_seller_e01.wav", text = "#goods_are_finished")
            sounds.we_are_selling_goods = Sound(file = "mkt_seller_e02.wav", text = "#we_are_selling_goods")
            sounds.seller_city_has_low_health = Sound(file = "seller_city_has_low_health.wav", text = "#seller_city_has_low_health")
            sounds.seller_no_food_in_city = Sound(file = "seller_no_food_in_city.wav", text = "#seller_no_food_in_city")
            sounds.seller_city_have_no_army = Sound(file = "seller_city_have_no_army.wav", text = "#seller_city_have_no_army")
            sounds.seller_much_unemployments = Sound(file = "seller_much_unemployments.wav", text = "#seller_much_unemployments")
            sounds.seller_gods_are_angry = Sound(file = "seller_gods_are_angry.wav", text = "#seller_gods_are_angry")
            sounds.seller_city_is_bad_reputation = Sound(file = "seller_city_is_bad_reputation.wav", text = "#seller_city_is_bad_reputation")
            sounds.seller_too_much_unemployments = Sound(file = "seller_too_much_unemployments.wav", text = "#seller_too_much_unemployments")
            sounds.seller_low_entertainment = Sound(file = "seller_low_entertainment.wav", text = "#seller_low_entertainment")
            sounds.seller_city_is_good = Sound(file = "seller_city_is_good.wav", text = "#seller_city_is_good")
            sounds.seller_city_is_amazing = Sound(file = "seller_city_is_amazing.wav", text = "#seller_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
            permission = Permission.market
            record_path = true
        }
    }

    function roaming() {
        let state = int(f.action_state)
        if (state == int(MarketTraderAction.roaming) || state == int(MarketTraderAction.returning)
                || state == ACTION_CORPSE) {
            f.base_roaming()
        } else {
            f.advance_action(int(MarketTraderAction.returning))
        }
    }

    function action() {
        if (int(f.roam_length) < settings.out_of_stock_roam_length) {
            return
        }
        var home = f.home
        if (home.building_type == BuildingType.bazaar && home.market_stock <= 0) {
            f.roam_length = f.max_roam_length
        }
    }

    function provide_service() : int {
        let houses = f.sell_market_goods()
        f.cover_inhabited_houses(HouseCoverage.bazaar)
        return houses
    }

    function phrase_key() : string {
        var keys : array<string>
        let returning = int(f.action_state) == int(MarketTraderAction.returning)
        let sentiment = city().sentiment
        keys.push(returning ? "goods_are_finished" : "we_are_selling_goods")
        keys.add_if(city().health < 30, "seller_city_has_low_health")
        keys.add_if(mood_is(LowMoodReason.no_food), "seller_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "seller_much_unemployments")
        keys.add_if(no_army(), "seller_city_have_no_army")
        keys.add_if(gods_are_angry(), "seller_gods_are_angry")
        keys.add_if(low_reputation(), "seller_city_is_bad_reputation")
        keys.add_if(high_unemployment(), "seller_too_much_unemployments")
        keys.add_if(low_entertainment(), "seller_low_entertainment")
        if (sentiment > 90) {
            keys.push("seller_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("seller_city_is_good")
        }
        return keys.pick("")
    }
}

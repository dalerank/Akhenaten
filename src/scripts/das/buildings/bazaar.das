module bazaar

require building_base
require building_config
require ../figures/walker_actions.das

struct Config {
    fancy_desirability : int = 30
    buyer_days : int = 8
    demand_radius : int = 10
}

let settings = Config()

[building(type=bazaar)]
struct Bazaar : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (8, 15, 30, 50, 100)
            laborers = 5
            fire_risk = 4
            damage_risk = 2
            min_houses_coverage = 50
            overlay = Overlay.bazaar_access
            info_sound = "Wavs/MARKET.WAV"
            city_sound = "market"

            meta { text_id = 97; help_link = "message_bazaar_history" }
            flags { is_food = true; keeps_visitor_paths = true }
            desirability { value = -2; step = 1; step_size = 1; radius = 6 }

            animations {
                Anim preview { pack = Pack.general; id = 22 }
                Anim base { pack = Pack.general; id = 22 }
                Anim base_work { pack = Pack.general; id = 22 }
                Anim fancy { pack = Pack.general; id = 45 }
                Anim fancy_work { pack = Pack.general; id = 45 }
                Anim minimap { pack = Pack.general; id = 149; offset = 160 }
            }

            bazaar {
                max_search_distance = 40
                max_buyers = 2
                fancy_treshold_desirability = uint8(settings.fancy_desirability)
                food_variety_target = 2
                minimal_pick_food_amount = 1
                pick_food_below = (600, 400, 200, 100)
                pick_good_below = (150, 100, 50, 25)
            }
        }
    }

    function total_stock() : int {
        var total = 0
        for (slot in 0..8) {
            total += b.bazaar_slot_stock(slot)
        }
        return total
    }

    function has_trader() : bool {
        return b.get_figure(BuildingSlot.service).figure_type == FigureType.market_trader
    }

    function has_second_trader() : bool {
        let second & = get_figure(b.bazaar_second_trader_id)
        return second.alive && second.figure_type == FigureType.market_trader
    }

    function keep_second_trader(stock : int) {
        let second & = get_figure(b.bazaar_second_trader_id)
        if (!second.alive || second.home_building_id != b.id
            || (second.figure_type != FigureType.market_trader && second.figure_type != FigureType.labor_seeker)) {
            b.bazaar_second_trader_id = 0
        }
        if (b.bazaar_second_trader_id == 0 && stock > 0 && b.tile.desirability() > settings.fancy_desirability) {
            var trader = figure_create(FigureType.market_trader, b.road_access.valid ? b.road_access : b.tile,
                b.roam_direction)
            trader.action_state = int16(int(MarketTraderAction.roaming))
            trader.roam_from(*b)
            b.bazaar_second_trader_id = int(trader.id)
        }
    }

    function send_buyers() {
        if (game_feature("gameplay_change_bazaar_multi_buyers")) {
            b.send_bazaar_buyer()
            return
        }
        b.send_bazaar_shopper(BuildingSlot.market_buyer, true)
        b.send_bazaar_shopper(BuildingSlot.market_buyer_2, false)
    }

    function spawn_figure() {
        b.check_labor_problem()
        if (!b.has_road_access) {
            return
        }
        b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        let stock = self.total_stock()
        self.keep_second_trader(stock)
        let turn = next_bazaar_turn()
        let delay = b.figure_spawn_timer()
        if (delay == -1) {
            return
        }
        b.figure_spawn_delay = b.figure_spawn_delay + 1
        let trader_due = b.figure_spawn_delay > delay
        if (trader_due) {
            b.figure_spawn_delay = 0
        }
        if (!game_feature("gameplay_change_bazaar_demand_from_trader")
            && (stock == 0 || self.has_trader() || self.has_second_trader())) {
            b.note_house_demands(settings.demand_radius)
        }
        let buyers_due = (game_feature("gameplay_change_bazaar_buyer_spawn_timer") ? trader_due
            : game_day() % settings.buyer_days == turn % settings.buyer_days)
        if (buyers_due) {
            self.send_buyers()
        }
        if (trader_due && stock > 0 && !self.has_trader()) {
            b.create_roaming_figure(FigureType.market_trader, int(MarketTraderAction.roaming), BuildingSlot.service)
        }
    }
}

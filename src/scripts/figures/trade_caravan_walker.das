module trade_caravan_walker

require service_walker
require figure_config
require ferry_boat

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

            sounds {
                Sound trader_city_not_trades { file = "caravan_e01.wav"; text = "#trader_city_not_trades" }
                Sound trader_buy_for_less_sell_for_more { file = "caravan_e02.wav"; text = "#trader_buy_for_less_sell_for_more" }
                Sound trader_its_my_life { file = "caravan_e03.wav"; text = "#trader_its_my_life" }
                Sound trader_i_ll_be_a_hero { file = "caravan_e04.wav"; text = "#trader_i_ll_be_a_hero" }
                Sound trader_you_talk_a_fine_bargain { file = "caravan_e05.wav"; text = "#trader_you_talk_a_fine_bargain" }
            }
            sounds.add_quotes("donkey_cicero", cicero_quotes)
            sounds.add_quote("donkey_cicero_runaway")
        }
    }

    function phrase_key() : string {
        return "donkey_cicero_{cicero_quotes[crt_random(length(cicero_quotes))]}"
    }

    function caravan_action() : int {
        let head = chain_head(*f)
        return head != 0 ? int(get_figure(head).action_state) : -1
    }

    function lost_leader() : bool {
        return f.leading_figure_id <= 0 || int(get_figure(f.leading_figure_id).action_state) == ACTION_CORPSE
    }

    function before_action() {
        if (int(f.action_state) != ACTION_FOLLOWER_RUNAWAY && self.lost_leader()) {
            f.start_follower_runaway()
        }
    }

    function keep_up() {
        if (int(f.action_state) == ACTION_FOLLOWER_RUNAWAY) {
            f.follower_runaway_tick()
            return
        }
        if (self.lost_leader()) {
            f.start_follower_runaway()
            return
        }
        let leader & = unsafe(get_figure(f.leading_figure_id))
        if (int(leader.action_state) == ACTION_FOLLOWER_RUNAWAY || !leader.alive) {
            f.start_follower_runaway()
        } elif (leader.figure_type != FigureType.trade_caravan && leader.figure_type != FigureType.trade_caravan_donkey) {
            f.poof()
        } else {
            let state = self.caravan_action()
            if (state != int(CartpusherAction.on_ferry) && state != int(CartpusherAction.wait_for_ferry)) {
                f.follow_leader(int(f.speed_multiplier))
            }
        }
    }

    function walk_image() : int {
        let facing = int(f.direction) < 8 ? int(f.direction) : int(f.previous_tile_direction)
        let direction = facing - view_orientation()
        return f.first_image("walk") + (direction < 0 ? direction + 8 : direction) + 8 * f.animation_frame
    }

    function action() {
        self.keep_up()
        let state = self.caravan_action()
        if (state == int(CartpusherAction.on_ferry)) {
            f.set_flag(FIGURE_FLAG_INVISIBLE, true)
            f.main_image_id = uint16(0)
            return
        }
        if (state == int(CartpusherAction.wait_for_ferry)) {
            f.set_animation_frame(0)
        }
        let leader = f.leading_figure_id
        f.set_flag(FIGURE_FLAG_INVISIBLE, leader > 0 && !get_figure(leader).is_visible)
        f.main_image_id = uint16(self.walk_image())
    }

    function animation() {
    }
}

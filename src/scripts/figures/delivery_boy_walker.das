module delivery_boy_walker

require service_walker
require figure_config

struct Config {
    work_phrase_percent : int = 45
    max_chain_length : int = 8
    basket_load : int = 100
}

let settings = Config()

function returns_alone() : bool {
    return game_feature("gameplay_change_delivery_boy_goes_to_market_alone")
}

[figure(type=delivery_boy)]
struct DeliveryBoyWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.bazaar_access
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads

            animations {
                Anim walk { pack = Pack.spr_main; id = 9; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 10; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.delivery_boy) }
            }

            sounds {
                Sound marketboy_these_baskets_are_too_heavy { file = "marketboy_e01.wav"; text = "#marketboy_these_baskets_are_too_heavy" }
                Sound marketboy_bossy_lady_makes_me_carry_goods { file = "marketboy_e02.wav"; text = "#marketboy_bossy_lady_makes_me_carry_goods" }
                Sound marketboy_one_day_ill_run_the_bazaar { file = "marketboy_e03.wav"; text = "#marketboy_one_day_ill_run_the_bazaar" }
                Sound marketboy_runaway { file = "marketboy_runaway.wav"; text = "#marketboy_runaway" }
                Sound marketboy_disease_risk { file = "marketboy_disease_risk.wav"; text = "#marketboy_disease_risk" }
                Sound marketboy_no_food_in_city { file = "marketboy_no_food_in_city.wav"; text = "#marketboy_no_food_in_city" }
                Sound marketboy_city_have_no_army { file = "marketboy_city_have_no_army.wav"; text = "#marketboy_city_have_no_army" }
                Sound marketboy_need_workers { file = "marketboy_need_workers.wav"; text = "#marketboy_need_workers" }
                Sound marketboy_gods_are_angry { file = "marketboy_gods_are_angry.wav"; text = "#marketboy_gods_are_angry" }
                Sound marketboy_city_is_bad { file = "marketboy_city_is_bad.wav"; text = "#marketboy_city_is_bad" }
                Sound marketboy_much_unemployment { file = "marketboy_much_unemployment.wav"; text = "#marketboy_much_unemployment" }
                Sound marketboy_low_entertainment { file = "marketboy_low_entertainment.wav"; text = "#marketboy_low_entertainment" }
                Sound marketboy_city_is_good { file = "marketboy_city_is_good.wav"; text = "#marketboy_city_is_good" }
                Sound marketboy_city_is_amazing { file = "marketboy_city_is_amazing.wav"; text = "#marketboy_city_is_amazing" }
            }
        }
    }

    function before_action() {
        if (int(f.action_state) == ACTION_FOLLOWER_RUNAWAY) {
            return
        }
        if (f.leading_figure_id <= 0) {
            if (!returns_alone()) {
                f.start_follower_runaway()
            }
            return
        }
        if (int(get_figure(f.leading_figure_id).action_state) == ACTION_CORPSE) {
            f.start_follower_runaway()
        }
    }

    function find_buyer() : int {
        var id = f.leading_figure_id
        for (_step in range(settings.max_chain_length)) {
            if (get_figure(id).figure_type == FigureType.market_buyer) {
                return id
            }
            id = get_figure(id).leading_figure_id
        }
        return 0
    }

    function unload_or_return() {
        var bazaar = f.home
        if (bazaar.building_type != BuildingType.bazaar) {
            f.poof()
            return
        }
        if (returns_alone()) {
            f.leading_figure_id = 0
            if (!f.return_home(TerrainUsage.roads, -1)) {
                return
            }
        }
        bazaar.add_market_goods(f.collecting_item_id, settings.basket_load)
        f.poof()
    }

    function hide() {
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        f.main_image_id = uint16(0)
    }

    function follow(leader : Figure) {
        let buyer = self.find_buyer()
        let buyer_waits = buyer > 0 && int(get_figure(buyer).action_state) == get_figure(buyer).ferry_wait_action
        let buyer_rides = buyer > 0 && int(get_figure(buyer).action_state) == get_figure(buyer).ferry_ride_action
        if (!buyer_waits && !buyer_rides) {
            f.follow_leader(int(f.speed_multiplier))
        }
        if (buyer_rides) {
            self.hide()
            return
        }
        if (buyer_waits) {
            f.set_animation_frame(0)
        }
        if (!leader.is_visible) {
            self.hide()
        }
    }

    function action() {
        if (int(f.action_state) == ACTION_FOLLOWER_RUNAWAY) {
            f.follower_runaway_tick()
            return
        }
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        f.cart_image_id = 0
        if (f.leading_figure_id <= 0) {
            if (returns_alone()) {
                self.unload_or_return()
            } else {
                f.start_follower_runaway()
            }
            return
        }
        let leader & = unsafe(get_figure(f.leading_figure_id))
        let leader_action = int(leader.action_state)
        if (leader_action == ACTION_CORPSE || leader_action == ACTION_FOLLOWER_RUNAWAY) {
            f.start_follower_runaway()
        } elif (!leader.alive) {
            self.unload_or_return()
        } elif (leader.figure_type == FigureType.market_buyer || leader.figure_type == FigureType.delivery_boy) {
            self.follow(leader)
        } else {
            f.poof()
        }
    }

    function animation() {
        if (f.is_visible) {
            f.set_default_animation()
        }
    }

    function work_phrase_key() : string {
        var keys : array<string>
        keys.push("marketboy_these_baskets_are_too_heavy")
        keys.push("marketboy_bossy_lady_makes_me_carry_goods")
        keys.push("marketboy_one_day_ill_run_the_bazaar")
        return keys.pick("")
    }

    function phrase_key() : string {
        if (int(f.action_state) == ACTION_FOLLOWER_RUNAWAY) {
            return "marketboy_runaway"
        }
        if (crt_random(100) < settings.work_phrase_percent) {
            return self.work_phrase_key()
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(city().health < 30, "marketboy_disease_risk")
        keys.add_if(mood_is(LowMoodReason.no_food), "marketboy_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "marketboy_much_unemployment")
        keys.add_if(no_army(), "marketboy_city_have_no_army")
        keys.add_if(need_workers(), "marketboy_need_workers")
        keys.add_if(gods_are_angry(), "marketboy_gods_are_angry")
        keys.add_if(low_reputation(), "marketboy_city_is_bad")
        keys.add_if(low_entertainment(), "marketboy_low_entertainment")
        keys.add_if(sentiment > 50, "marketboy_city_is_good")
        keys.add_if(sentiment > 90, "marketboy_city_is_amazing")
        return empty(keys) ? self.work_phrase_key() : keys.pick("")
    }
}

module trade_ship

require service_walker
require figure_config

[figure(type=trade_ship)]
struct TradeShip : ServiceWalker {
    function config(var p : figure_trade_ship_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 250
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 123; max_frames = 4; duration = 4 }
                Anim death { pack = Pack.spr_main; id = 124; max_frames = 8 }
                Anim idle { pack = Pack.spr_main; id = 125; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.trade_ship) }
            }

            sounds {
                Sound barge_have_no_place_for_dock { file = "barge_e01.wav"; text = "#barge_have_no_place_for_dock" }
                Sound barge_docked_wait_for_dockpushers { file = "barge_e02.wav"; text = "#barge_docked_wait_for_dockpushers" }
                Sound barge_city_not_trades { file = "barge_e03.wav"; text = "#barge_city_not_trades" }
                Sound barge_i_like_to_trage { file = "barge_e04.wav"; text = "#barge_i_like_to_trage" }
                Sound barge_amazing_trades { file = "barge_e05.wav"; text = "#barge_amazing_trades" }
            }

            max_capacity = 1200
        }
    }

    function phrase_key() : string {
        let action = int(f.action_state)
        if (action == int(TradeShipAction.leaving)) {
            return f.has_traded ? "barge_amazing_trades" : "barge_city_not_trades"
        } elif (action == int(TradeShipAction.moored)) {
            let rule = f.trade_rule
            if (rule == int(TradeShipRule.buying)) {
                return "barge_docked_wait_for_dockpushers"
            } elif (rule == int(TradeShipRule.selling)) {
                return "barge_have_no_place_for_dock"
            }
            return "barge_city_not_trades"
        }
        return "barge_i_like_to_trage"
    }
}

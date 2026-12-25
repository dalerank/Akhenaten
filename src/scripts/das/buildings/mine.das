module mine

require raw_site public

struct Mine : RawSite {
    function mine_config(var p : building_static_params) {
        self.raw_site_config(p)
        with (p) {
            flags.keeps_visitor_paths = true
            damage_risk.set(2)
        }
    }

    function on_before_collapse() {
        if (game_feature("gameplay_change_random_mine_or_pit_collapses_take_money")) {
            finance_request(FinanceRequestType.requests_and_festivals, 250)
        }
    }
}

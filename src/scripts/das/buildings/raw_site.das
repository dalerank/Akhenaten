module raw_site

require industry public

struct RawSite : Industry {
    function raw_site_config(var p : building_static_params) {
        with (p) {
            progress_max = 200
            production_rate = 100
            building_size = 2
            labor_category = LaborCategory.industry_commerce
            needs.rock = true
            flags.is_extractor = true
            flags.is_industry = true
            flags.work_anim = true
            fire_risk.set(0)
        }
    }

    function best_deposit_tile() : Tile {
        let resource = b.params().output.resource
        var best_tile = Tile()
        var best = 0
        for (dy in range(b.size)) {
            for (dx in range(b.size)) {
                let tile = b.tile + int2(dx, dy)
                let amount = tile.deposit(resource)
                if (amount > best) {
                    best_tile = tile
                    best = amount
                }
            }
        }
        return best_tile
    }

    function remake_rate(divisor : int) : int {
        if (!game_feature("gameplay_change_industry_remake_rates")) {
            return b.num_workers
        }
        return max(b.num_workers / divisor, 1)
    }

    function set_uptick(production : int; bonus : int) {
        if (b.num_workers <= 0) {
            b.produce_uptick = 0
            return
        }
        let best_tile = self.best_deposit_tile()
        b.produce_uptick = best_tile.valid ? production + bonus : 0
    }

    function update_production() {
        let progress = b.progress
        b.base_update_production()
        let delta = b.progress - progress
        if (delta <= 0) {
            return
        }
        let best_tile = self.best_deposit_tile()
        if (best_tile.valid) {
            best_tile.deplete(b.params().output.resource, delta)
        }
    }
}

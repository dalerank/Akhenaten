module quarry

require raw_site public

struct Quarry : RawSite {
    function quarry_config(var p : building_static_params) {
        self.raw_site_config(p)
        p {
            laborers = 12

            meta { help_link = "message_building_stone_quarries" }
            desirability { value = -6; step = 1; step_size = 1; radius = 6 }
        }
    }

    function produce_uptick_per_day() {
        self.set_uptick(self.remake_rate(2), self.ptah_altar_bonus())
    }
}

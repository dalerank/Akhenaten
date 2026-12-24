module quarry

require raw_site public

struct Quarry : RawSite {
    function quarry_config(var p : building_static_params) {
        self.raw_site_config(p)
        with (p) {
            meta.help_link = "message_building_stone_quarries"
            desirability.value.set(-6)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(6)
            laborers.set(12)
        }
    }

    function produce_uptick_per_day() {
        self.set_uptick(self.remake_rate(2), self.ptah_altar_bonus())
    }
}

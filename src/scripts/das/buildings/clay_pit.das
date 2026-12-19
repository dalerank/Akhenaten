module clay_pit

require akhenaten
require industry

[building(type=clay_pit)]
struct ClayPit : Industry {
    function produce_uptick_per_day() {
        b.produce_uptick += self.ptah_complex_bonus()
    }

    function update_graphic() {
        if (b.destroy_reason != DESTROY_SIMPLE) {
            b.play_animation = false
            b.set_animation("flooded")
            b.remove_overlay("clay")
            return
        }
        b.add_overlay("clay")
        b.set_animation(b.play_animation ? "work" : "none")
    }
}

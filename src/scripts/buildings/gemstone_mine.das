module gemstone_mine

require mine
require building_config

[building(type=gemstone_mine)]
struct GemstoneMine : Mine {
    function config(var p : building_static_params) {
        self.mine_config(p)
        p {
            cost = (50, 75, 100, 150, 300)
            laborers = 8

            meta { text_id = 163; help_link = "message_building_gemstone_mine" }
            desirability { value = -12; step = 2; step_size = 2; radius = 6 }
            output { resource = Resource.gems }

            animations {
                Anim preview { pack = Pack.general; id = 188 }
                Anim base { pack = Pack.general; id = 188 }
                Anim work {
                    pos = (54, 15)
                    pack = Pack.spr_ambient
                    id = 48
                    max_frames = 16
                    duration = 2
                    internal_offset = true
                }
            }

            overlay_anims {
                OverlayAnim gems {
                    pos = (93, 0)
                    pack = Pack.general
                    id = 203
                    resource = Resource.gems
                    default_active = true
                }
            }
        }
    }

    function produce_uptick_per_day() {
        self.set_uptick(self.remake_rate(3), self.ptah_complex_bonus())
    }
}

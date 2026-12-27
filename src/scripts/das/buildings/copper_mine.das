module copper_mine

require mine
require building_config

[building(type=copper_mine)]
struct CopperMine : Mine {
    function config(var p : building_static_params) {
        self.mine_config(p)
        p {
            cost = (50, 75, 100, 150, 300)
            laborers = 10
            info_sound = "Wavs/gold.wav"

            meta { text_id = 193; help_link = "message_building_gold_copper_mine" }
            desirability { value = -12; step = 2; step_size = 2; radius = 6 }
            output { resource = Resource.copper }
            needs { ore = true }

            animations {
                Anim preview { pack = Pack.general; id = 196 }
                Anim base { pack = Pack.general; id = 196 }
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
                OverlayAnim copper {
                    pos = (93, 0)
                    pack = Pack.general
                    id = 203
                    resource = Resource.copper
                    default_active = true
                }
            }
        }
    }

    function planner_needs(var needs : building_planner_need_rule) {
        if (game_feature("gameplay_copper_mine_can_build_near_mountains")) {
            needs.ore = false
        }
    }

    function produce_uptick_per_day() {
        self.set_uptick(self.remake_rate(2), self.ptah_complex_bonus())
    }
}

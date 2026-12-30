module gold_mine

require mine
require building_config

[building(type=gold_mine)]
struct GoldMine : Mine {
    function config(var p : building_static_params) {
        self.mine_config(p)
        p {
            cost = (50, 100, 150, 250, 400)
            laborers = 12
            info_sound = "Wavs/gold.wav"

            meta { text_id = 162; help_link = "message_building_gold_copper_mine" }
            flags { draw_normal_anim = true }
            desirability { value = -16; step = 2; step_size = 3; radius = 6 }
            output { resource = Resource.gold }
            needs { ore = true }

            animations {
                Anim preview { pack = Pack.general; id = 185 }
                Anim base { pack = Pack.general; id = 185 }
                Anim work {
                    pos = (54, 15)
                    pack = Pack.spr_ambient
                    id = 48
                    max_frames = 16
                    duration = 2
                    internal_offset = true
                }
            }
        }
    }

    function produce_uptick_per_day() {
        let reduced = game_feature("gameplay_change_goldmine_reduced_production")
        self.set_uptick(reduced ? max(b.num_workers / 10, 1) : b.num_workers, self.ptah_complex_bonus())
    }
}

module bricks_workshop

require workshop
require building_config

[building(type=bricks_workshop)]
struct BricksWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        p {
            cost = (12, 20, 30, 40, 50)
            laborers = 12
            fire_risk = 2
            damage_risk = 3
            second_input_load = 25
            progress_max = 400
            production_rate = 20
            production_rate_dcy = (100, 80, 70, 60, 50)
            labor_category = LaborCategory.industry_commerce
            info_sound = "Wavs/brick.wav"
            info_advisors = [Advisor.labor]

            meta { text_id = 180; help_link = "message_building_brickworks" }
            desirability { value = -4; step = 1; step_size = 1; radius = 4 }
            input { resource = Resource.clay; resource_second = Resource.straw }
            output { resource = Resource.bricks }

            animations {
                Anim preview { pack = Pack.general; id = 124 }
                Anim base { pack = Pack.general; id = 124 }
                Anim work { pos = (46, -20); pack = Pack.general; id = 124; offset = 1; max_frames = 10; duration = 5 }
            }

            overlay_anims {
                OverlayAnim clay {
                    pos = (46, 25)
                    pack = Pack.general
                    id = 207
                    resource = Resource.clay
                    stack = true
                    step = (5, -5)
                    max_count = 8
                    default_active = true
                }
                OverlayAnim straw {
                    pos = (51, 18)
                    pack = Pack.general
                    id = 206
                    resource = Resource.straw
                    stack = true
                    step = (5, -5)
                    max_count = 8
                    default_active = true
                }
            }
        }
    }

    function produce_uptick_per_day() {
        b.base_produce_uptick_per_day()
        b.produce_uptick += self.ptah_altar_bonus()
    }
}

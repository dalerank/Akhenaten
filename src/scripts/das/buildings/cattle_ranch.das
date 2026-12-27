module cattle_ranch

require industry
require building_config

[building(type=cattle_ranch)]
struct CattleRanch : Industry {
    function config(var p : building_static_params) {
        p {
            building_size = 3
            cost = (15, 20, 30, 50, 80)
            laborers = 12
            fire_risk = 1
            damage_risk = 2
            min_houses_coverage = 100
            info_sound = "Wavs/cowfarm_r.wav"
            info_advisors = [Advisor.labor]
            city_sound = "cowfarm"
            labor_category = LaborCategory.food_production

            meta { text_id = 117; help_link = "message_building_cattle_ranch" }
            flags { is_food = true; work_anim = true }
            desirability { value = -4; step = 1; step_size = 1; radius = 4 }
            input { resource = Resource.straw }
            output { resource = Resource.meat }

            animations {
                Anim preview { pack = Pack.general; id = 105 }
                Anim base { pack = Pack.general; id = 105 }
                Anim work { pack = Pack.general; id = 105; offset = 1; max_frames = 12 }
                Anim minimap { pack = Pack.general; id = 149; offset = 160 }
            }

            overlay_anims {
                OverlayAnim straw {
                    pos = (70, 40)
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

    function update_animation() {
        b.base_update_animation()
        if (b.play_animation && (b.stored_resource(Resource.straw) < 100 || b.worker_percentage < 50)) {
            b.play_animation = false
        }
    }
}

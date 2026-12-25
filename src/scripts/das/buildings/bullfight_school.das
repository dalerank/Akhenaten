module bullfight_school

require entertainment
require building_config

[building(type=bullfight_school)]
struct BullfightSchool : Entertainment {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.custom)
            animations.base = Anim(pack = Pack.custom)
            overlay_anims.straw = OverlayAnim(pos = int2(65, 3), pack = Pack.general, id = 206, resource = Resource.straw, stack = true, step = int2(5, -5), max_count = 8, default_active = true)
            meta.text_id = 78
            meta.help_link = "message_building_trading_centers"
            info_sound = "Wavs/bullfight_school.wav"
            building_size = 2
            cost.set(50, 80, 100, 150, 200)
            desirability.value.set(-3)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(3)
            laborers.set(15)
            fire_risk.set(4)
            damage_risk.set(3)
            flags.is_entertainment = true
        }
    }
}

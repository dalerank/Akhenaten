module dance_school

require building_base
require building_config

[building(type=dance_school)]
struct DanceSchool : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 52)
            animations.base = Anim(pack = Pack.general, id = 52)
            animations.work = Anim(pos = int2(104, 0), pack = Pack.spr_ambient, id = 6, max_frames = 35, duration = 2, internal_offset = true)
            city_sound = "dance_school"
            overlay = Overlay.entertainment
            min_houses_coverage = 50
            building_size = 4
            meta.text_id = 76
            meta.help_link = "message_building_trading_centers"
            info_sound = "Wavs/dance_school.wav"
            cost.set(30, 50, 100, 150, 200)
            desirability.value.set(-3)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(3)
            laborers.set(10)
            fire_risk.set(4)
            damage_risk.set(2)
            flags.is_entertainment = true
            flags.draw_normal_anim = true
            flags.work_anim = true
        }
    }
}

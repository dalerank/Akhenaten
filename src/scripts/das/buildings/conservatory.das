module conservatory

require building_base
require building_config

[building(type=conservatory)]
struct Conservatory : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 51)
            animations.base = Anim(pack = Pack.general, id = 51)
            animations.work = Anim(pos = int2(52, -18), pack = Pack.spr_ambient, id = 10, max_frames = 11, duration = 4)
            city_sound = "conservatory"
            labor_category = LaborCategory.entertainment
            overlay = Overlay.entertainment
            min_houses_coverage = 50
            meta.text_id = 75
            meta.help_link = "message_building_trading_centers"
            info_sound = "Wavs/music_school.wav"
            building_size = 3
            cost.set(20, 50, 90, 150, 200)
            desirability.value.set(-3)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(3)
            laborers.set(8)
            fire_risk.set(4)
            damage_risk.set(2)
            flags.draw_normal_anim = true
        }
        p.conservatory().spawn_interval = uint8(10)
    }
}

module reed_gatherer

require industry
require building_config

[building(type=reed_gatherer)]
struct ReedGatherer : Industry {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 24)
            animations.base = Anim(pack = Pack.general, id = 24)
            animations.work = Anim(pos = int2(30, -17), pack = Pack.general, id = 24, offset = 1, max_frames = 19, duration = 4)
            overlay_anims.reeds = OverlayAnim(pos = int2(35, 4), pack = Pack.general, id = 206, resource = Resource.reeds, max_count = 1, default_active = true)
            output.resource = Resource.reeds
            flags.is_harvester = true
            flags.is_industry = true
            flags.work_anim = true
            building_size = 2
            meta.text_id = 116
            meta.help_link = "message_building_woodcutter_and_reed_gatherer"
            info_sound = "Wavs/reedfarm.wav"
            city_sound = "reed_gatherer"
            labor_category = LaborCategory.industry_commerce
            min_houses_coverage = 100
            max_storage_amount = 200
            max_gatherers = 1
            cost.set(10, 20, 40, 80, 120)
            desirability.value.set(-2)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(2)
            laborers.set(8)
            fire_risk.set(2)
            damage_risk.set(3)
        }
    }
}

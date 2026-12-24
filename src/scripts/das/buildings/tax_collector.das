module tax_collector

require tax_office
require building_config

[building(type=tax_collector)]
struct TaxCollector : TaxOffice {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 63)
            animations.base = Anim(pack = Pack.general, id = 63)
            animations.work = Anim(pos = int2(60, -45), pack = Pack.general, id = 63, offset = 1, max_frames = 11)
            labor_category = LaborCategory.government
            overlay = Overlay.tax_income
            city_sound = "tax_collector"
            min_houses_coverage = 50
            meta.text_id = 106
            meta.help_link = "message_building_tax_collector"
            info_sound = "Wavs/taxfarm.wav"
            building_size = 2
            cost.set(15, 20, 40, 70, 100)
            desirability.value.set(3)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(3)
            laborers.set(6)
            fire_risk.set(4)
            damage_risk.set(3)
            flags.is_tax_collector = true
            flags.is_administration = true
            flags.work_anim = true
        }
    }
}

module tax_collector_upgraded

require tax_office
require building_config

[building(type=tax_collector_upgraded)]
struct TaxCollectorUpgraded : TaxOffice {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 63)
            animations.base = Anim(pack = Pack.general, id = 63)
            animations.work = Anim(pos = int2(60, -45), pack = Pack.general, id = 63, offset = 1, max_frames = 11)
            labor_category = LaborCategory.government
            overlay = Overlay.tax_income
            city_sound = "tax_collector"
            min_houses_coverage = 50
            meta.text_id = 120
            meta.help_link = "message_building_tax_collector"
            info_sound = "Wavs/taxfarm.wav"
            building_size = 2
            cost.set(15, 24, 40, 80, 100)
            desirability.value.set(3)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(3)
            laborers.set(8)
            fire_risk.set(4)
            damage_risk.set(3)
            flags.is_tax_collector = true
            flags.is_administration = true
            flags.work_anim = true
        }
    }
}

module tax_collector_upgraded

require tax_office
require building_config

[building(type=tax_collector_upgraded)]
struct TaxCollectorUpgraded : TaxOffice {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (15, 24, 40, 80, 100)
            laborers = 8
            fire_risk = 4
            damage_risk = 3
            labor_category = LaborCategory.government
            overlay = Overlay.tax_income
            city_sound = "tax_collector"
            min_houses_coverage = 50
            info_sound = "Wavs/taxfarm.wav"

            meta { text_id = 120; help_link = "message_building_tax_collector" }
            flags { is_tax_collector = true; is_administration = true; work_anim = true }
            desirability { value = 3; step = 1; step_size = -1; radius = 3 }

            animations {
                Anim preview { pack = Pack.general; id = 63 }
                Anim base { pack = Pack.general; id = 63 }
                Anim work { pos = (60, -45); pack = Pack.general; id = 63; offset = 1; max_frames = 11 }
            }
        }
    }
}

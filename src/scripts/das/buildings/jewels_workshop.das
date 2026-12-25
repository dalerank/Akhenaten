module jewels_workshop

require workshop
require building_config

struct Config {
    gems_to_work : int = 100
    discount_per_nearby_workshop : int = 5
    min_gems_per_batch : int = 50
}

let settings = Config()

[building(type=jewels_workshop)]
struct JewelsWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 119)
            animations.base = Anim(pack = Pack.general, id = 119)
            animations.work = Anim(pos = int2(7, -10), pack = Pack.general, id = 119, offset = 1, max_frames = 9)
            overlay_anims.gems = OverlayAnim(pos = int2(65, 3), pack = Pack.general, id = 200, resource = Resource.gems, max_count = 2, default_active = true)
            input.resource = Resource.gems
            output.resource = Resource.luxury_goods
            meta.text_id = 125
            meta.help_link = "message_building_jeweler_and_luxury_goods"
            info_sound = "Wavs/jewelry.wav"
            info_advisors.set(int(Advisor.labor))
            city_sound = "jewels_workshop"
            labor_category = LaborCategory.industry_commerce
            cost.set(18, 30, 50, 100, 200)
            desirability.value.set(-2)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(2)
            laborers.set(12)
            fire_risk.set(4)
            damage_risk.set(0)
        }

    }

    function produce_uptick_per_day() {
        b.base_produce_uptick_per_day()
        b.produce_uptick += self.ptah_complex_bonus()
    }

    function can_work() : bool {
        return b.stored_resource(Resource.gems) >= settings.gems_to_work
    }

    function input_consumed(resource : int) : int {
        let load = b.base_input_consumed(resource)
        if (!game_feature("gameplay_change_jeweler_nearby_discount")) {
            return load
        }
        let discount = b.count_adjacent_buildings(BuildingType.jewels_workshop) * settings.discount_per_nearby_workshop
        return max(load - discount, settings.min_gems_per_batch)
    }
}

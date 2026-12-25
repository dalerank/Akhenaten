module brewery

require workshop
require building_config

[building(type=brewery_workshop)]
struct Brewery : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 116)
            animations.base = Anim(pack = Pack.general, id = 116)
            animations.work = Anim(pos = int2(49, -10), pack = Pack.general, id = 116, offset = 1, max_frames = 10, duration = 4)
            overlay_anims.beer = OverlayAnim(pos = int2(28, -35), pack = Pack.general, id = 208, resource = Resource.beer, max_count = 2, default_active = true)
            input.resource = Resource.barley
            output.resource = Resource.beer
            overlay = Overlay.brewery
            progress_max = 400
            production_rate = 50
            production_rate_dcy.set(100, 80, 70, 60, 50)
            meta.text_id = 122
            meta.help_link = "message_building_brewery"
            info_sound = "Wavs/brewery.wav"
            info_advisors.set(int(Advisor.labor))
            city_sound = "brewery_workshop"
            cost.set(15, 25, 50, 80, 120)
            desirability.value.set(-5)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(5)
            laborers.set(12)
            fire_risk.set(4)
            damage_risk.set(2)
        }
        with (p.brewery()) {
            water_amount_for_production = 50
            max_water_storage = 100
        }
    }

    function needs_water() : bool {
        return game_feature("gameplay_brewery_requires_water")
    }

    function on_place_checks() {
        if (!self.needs_water()) {
            return
        }
        let has_water = (b.tile.terrain_in_area(b.size, TERRAIN_GROUNDWATER | TERRAIN_FOUNTAIN_RANGE)
            || b.tile.terrain_in_radius(b.size, 3, TERRAIN_WATER | TERRAIN_FLOODPLAIN))
        if (!has_water) {
            show_construction_warning("#needs_water_access")
        }
    }

    function can_work() : bool {
        return b.stored_resource(Resource.barley) >= 100 && (!self.needs_water() || b.stored_resource(Resource.water) >= 50)
    }
}

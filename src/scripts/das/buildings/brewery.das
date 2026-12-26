module brewery

require workshop
require building_config

struct Config {
    barley_to_work : int = 100
    water_per_batch : int = 50
    max_water : int = 100
    shore_radius : int = 3
}

let settings = Config()

[building(type=brewery_workshop)]
struct Brewery : Workshop {
    d : IndustryData?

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

    }

    function needs_water() : bool {
        return game_feature("gameplay_brewery_requires_water")
    }

    function has_water() : bool {
        return (b.tile.terrain_in_area(b.size, TERRAIN_GROUNDWATER | TERRAIN_FOUNTAIN_RANGE)
            || b.tile.terrain_in_radius(b.size, settings.shore_radius, TERRAIN_WATER | TERRAIN_FLOODPLAIN))
    }

    function on_place_checks() {
        if (self.needs_water() && !self.has_water()) {
            show_construction_warning("#needs_water_access")
        }
    }

    function can_work() : bool {
        return (b.stored_resource(Resource.barley) >= settings.barley_to_work
            && (!self.needs_water() || self.water() >= settings.water_per_batch))
    }

    function water() : int {
        return int(d.process_water)
    }

    function draw_water() {
        if (self.water() < settings.max_water && self.has_water()) {
            d.process_water = uint8(self.water() + 1)
        }
    }

    function on_create(value : int) {
        b.base_on_create(value)
        if (self.needs_water()) {
            d.process_water = uint8(0)
        }
    }

    function update_preproduction() {
        if (self.needs_water()) {
            self.draw_water()
        }
    }

    function brew() {
        if (b.progress > 0 && b.progress < b.progress_max) {
            if (self.water() == 0) {
                return
            }
            d.process_water = uint8(self.water() - 1)
        }
        self.draw_water()
        let starting = b.progress == 0
        if (starting && self.water() < settings.water_per_batch) {
            return
        }
        b.base_update_production()
        if (starting && b.progress > 0) {
            d.process_water = uint8(max(0, self.water() - settings.water_per_batch))
        }
    }

    function update_production() {
        if (self.needs_water()) {
            self.brew()
        } else {
            b.base_update_production()
        }
    }
}

module shipyard

require waterside

[building(type=shipwright)]
struct Shipyard : Waterside {
    function config(var p : building_static_params) {
        self.waterside_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.terrain, id = 26, max_frames = 1)
            animations.base = Anim(pack = Pack.terrain, id = 26, max_frames = 1)
            animations.wood = Anim(pos = int2(55, 20), pack = Pack.general, id = 202)
            animations.work_warship = Anim(pack = Pack.spr_ambient, id = 52, max_frames = 12, duration = 4)
            animations.work_fishing_boat = Anim(pack = Pack.spr_ambient, id = 54, max_frames = 11, duration = 4)
            animations.work_transport = Anim(pack = Pack.spr_ambient, id = 54, max_frames = 11, duration = 4)
            input.resource = Resource.timber
            city_sound = "shipyard"
            labor_category = LaborCategory.industry_commerce
            min_houses_coverage = 50
            meta.text_id = 100
            meta.help_link = "message_building_shipwright"
            info_sound = "Wavs/shipyrd.wav"
            building_size = 3
            cost.set(70, 100, 150, 200, 300)
            desirability.value.set(-12)
            desirability.step.set(2)
            desirability.step_size.set(2)
            desirability.radius.set(6)
            laborers.set(20)
            fire_risk.set(4)
            damage_risk.set(1)
            flags.is_industry = true
        }
        with (p.shipyard()) {
            transport_progress_cost = 400
            warship_progress_cost = 400
            fishingboat_progress_cost = 100
        }
    }
}

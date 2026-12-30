module shipyard

require waterside

[building(type=shipwright)]
struct Shipyard : Waterside {
    function config(var p : building_static_params) {
        self.waterside_config(p)
        p {
            building_size = 3
            cost = (70, 100, 150, 200, 300)
            laborers = 20
            fire_risk = 4
            damage_risk = 1
            city_sound = "shipyard"
            labor_category = LaborCategory.industry_commerce
            min_houses_coverage = 50
            info_sound = "Wavs/shipyrd.wav"

            meta { text_id = 100; help_link = "message_building_shipwright" }
            flags { is_industry = true }
            needs { river_access = true }
            desirability { value = -12; step = 2; step_size = 2; radius = 6 }
            input { resource = Resource.timber }

            animations {
                Anim preview { pack = Pack.terrain; id = 26; max_frames = 1 }
                Anim base { pack = Pack.terrain; id = 26; max_frames = 1 }
                Anim wood { pos = (55, 20); pack = Pack.general; id = 202 }
                Anim work_warship { pack = Pack.spr_ambient; id = 52; max_frames = 12; duration = 4 }
                Anim work_fishing_boat { pack = Pack.spr_ambient; id = 54; max_frames = 11; duration = 4 }
                Anim work_transport { pack = Pack.spr_ambient; id = 54; max_frames = 11; duration = 4 }
            }

            shipyard {
                transport_progress_cost = 400
                warship_progress_cost = 400
                fishingboat_progress_cost = 100
            }
        }
    }
}

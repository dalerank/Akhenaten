module pavilion

require building_base
require building_config

[building(type=pavillion)]
struct Pavilion : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 4
            cost = (100, 200, 300, 500, 800)
            laborers = 20
            fire_risk = 4
            damage_risk = 4
            city_sound = "pavilion"
            min_houses_coverage = 100

            meta { text_id = 74; help_link = "message_building_pavilion" }
            flags { no_map_edge_margin = true; is_entertainment = true }
            desirability { value = 6; step = 1; step_size = -1; radius = 6 }

            animations {
                Anim base { pack = Pack.general; id = 48 }
                Anim square { pack = Pack.general; id = 50 }
                Anim stand_sn_s { pack = Pack.general; id = 92 }
                Anim stand_sn_n { pack = Pack.general; id = 92; offset = 1 }
                Anim stand_sn_e { pack = Pack.general; id = 92; offset = 2 }
                Anim juggler {
                    pos = (35, 17)
                    pack = Pack.spr_ambient
                    id = 7
                    offset = -1
                    max_frames = 26
                    duration = 2
                }
                Anim dancer { pos = (65, 0); pack = Pack.spr_ambient; id = 6; max_frames = 35 }
                Anim musician_sn { pos = (50, 0); pack = Pack.spr_ambient; id = 9; max_frames = 11 }
                Anim musician_we { pos = (48, 4); pack = Pack.spr_ambient; id = 10; max_frames = 11 }
                Anim booth { pack = Pack.general; id = 114 }
            }
        }
        self.preview_config(p)
        self.place_config(p)
    }

    function preview_config(var p : building_static_params) {
        p.pavilion_preview(int2(-30, 15), int2(90, 45), int2(60, 60), int2(-60, 30), 0, 0)
        p.pavilion_preview(int2(30, 45), int2(0, 0), int2(-30, 15), int2(30, 75), 0, 0)
        p.pavilion_preview(int2(0, 30), int2(0, 90), int2(-30, 75), int2(90, 45), 2, 2)
        p.pavilion_preview(int2(-60, 60), int2(90, 45), int2(60, 30), int2(0, 90), 2, 2)
        p.pavilion_preview(int2(0, 60), int2(-60, 30), int2(-90, 45), int2(0, 90), 0, 0)
        p.pavilion_preview(int2(-60, 30), int2(30, 75), int2(0, 90), int2(-90, 45), 0, 0)
        p.pavilion_preview(int2(-90, 45), int2(30, 15), int2(0, 0), int2(-30, 75), 2, 2)
        p.pavilion_preview(int2(-30, 15), int2(-60, 60), int2(-90, 45), int2(60, 30), 2, 2)
    }

    function place_config(var p : building_static_params) {
        p.pavilion_item(0, BuildingType.gardens, int2(1, 2), false)
        p.pavilion_item(0, BuildingType.gardens, int2(3, 2), false)
        p.pavilion_item(0, BuildingType.pavillion, int2(0, 0), false)
        p.pavilion_item(0, BuildingType.bandstand, int2(3, 0), true)
        p.pavilion_item(0, BuildingType.bandstand, int2(3, 1), false)
        p.pavilion_item(0, BuildingType.booth, int2(0, 2), false)
        p.pavilion_item(1, BuildingType.gardens, int2(2, 2), false)
        p.pavilion_item(1, BuildingType.gardens, int2(0, 2), false)
        p.pavilion_item(1, BuildingType.pavillion, int2(2, 0), false)
        p.pavilion_item(1, BuildingType.bandstand, int2(0, 0), true)
        p.pavilion_item(1, BuildingType.bandstand, int2(0, 1), false)
        p.pavilion_item(1, BuildingType.booth, int2(3, 2), false)
        p.pavilion_item(2, BuildingType.gardens, int2(3, 0), false)
        p.pavilion_item(2, BuildingType.gardens, int2(3, 3), false)
        p.pavilion_item(2, BuildingType.pavillion, int2(1, 0), false)
        p.pavilion_item(2, BuildingType.bandstand, int2(1, 3), true)
        p.pavilion_item(2, BuildingType.bandstand, int2(2, 3), false)
        p.pavilion_item(2, BuildingType.booth, int2(3, 1), false)
        p.pavilion_item(3, BuildingType.gardens, int2(3, 3), false)
        p.pavilion_item(3, BuildingType.gardens, int2(1, 0), false)
        p.pavilion_item(3, BuildingType.pavillion, int2(1, 2), false)
        p.pavilion_item(3, BuildingType.bandstand, int2(2, 0), true)
        p.pavilion_item(3, BuildingType.bandstand, int2(3, 0), false)
        p.pavilion_item(3, BuildingType.booth, int2(3, 2), false)
        p.pavilion_item(4, BuildingType.gardens, int2(3, 3), false)
        p.pavilion_item(4, BuildingType.gardens, int2(0, 3), false)
        p.pavilion_item(4, BuildingType.pavillion, int2(2, 1), false)
        p.pavilion_item(4, BuildingType.bandstand, int2(0, 1), true)
        p.pavilion_item(4, BuildingType.bandstand, int2(0, 2), false)
        p.pavilion_item(4, BuildingType.booth, int2(2, 3), false)
        p.pavilion_item(5, BuildingType.gardens, int2(1, 3), false)
        p.pavilion_item(5, BuildingType.gardens, int2(3, 3), false)
        p.pavilion_item(5, BuildingType.pavillion, int2(0, 1), false)
        p.pavilion_item(5, BuildingType.bandstand, int2(3, 1), true)
        p.pavilion_item(5, BuildingType.bandstand, int2(3, 2), false)
        p.pavilion_item(5, BuildingType.booth, int2(0, 3), false)
        p.pavilion_item(6, BuildingType.gardens, int2(2, 0), false)
        p.pavilion_item(6, BuildingType.gardens, int2(2, 2), false)
        p.pavilion_item(6, BuildingType.pavillion, int2(0, 2), false)
        p.pavilion_item(6, BuildingType.bandstand, int2(0, 0), false)
        p.pavilion_item(6, BuildingType.bandstand, int2(1, 0), true)
        p.pavilion_item(6, BuildingType.booth, int2(2, 3), false)
        p.pavilion_item(7, BuildingType.gardens, int2(0, 3), false)
        p.pavilion_item(7, BuildingType.gardens, int2(2, 1), false)
        p.pavilion_item(7, BuildingType.pavillion, int2(0, 0), false)
        p.pavilion_item(7, BuildingType.bandstand, int2(1, 3), false)
        p.pavilion_item(7, BuildingType.bandstand, int2(2, 3), true)
        p.pavilion_item(7, BuildingType.booth, int2(2, 0), false)
    }
}

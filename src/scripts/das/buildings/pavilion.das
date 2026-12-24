module pavilion

require building_base
require building_config

[building(type=pavillion)]
struct Pavilion : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.base = Anim(pack = Pack.general, id = 48)
            animations.square = Anim(pack = Pack.general, id = 50)
            animations.stand_sn_s = Anim(pack = Pack.general, id = 92)
            animations.stand_sn_n = Anim(pack = Pack.general, id = 92, offset = 1)
            animations.stand_sn_e = Anim(pack = Pack.general, id = 92, offset = 2)
            animations.juggler = Anim(pos = int2(35, 17), pack = Pack.spr_ambient, id = 7, offset = -1, max_frames = 26, duration = 2)
            animations.dancer = Anim(pos = int2(65, 0), pack = Pack.spr_ambient, id = 6, max_frames = 35)
            animations.musician_sn = Anim(pos = int2(50, 0), pack = Pack.spr_ambient, id = 9, max_frames = 11)
            animations.musician_we = Anim(pos = int2(48, 4), pack = Pack.spr_ambient, id = 10, max_frames = 11)
            animations.booth = Anim(pack = Pack.general, id = 114)
            city_sound = "pavilion"
            min_houses_coverage = 100
            meta.text_id = 74
            meta.help_link = "message_building_pavilion"
            building_size = 4
            cost.set(100, 200, 300, 500, 800)
            desirability.value.set(6)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(6)
            laborers.set(20)
            fire_risk.set(4)
            damage_risk.set(4)
            flags.no_map_edge_margin = true
            flags.is_entertainment = true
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

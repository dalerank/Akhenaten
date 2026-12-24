module garden

require building_base
require building_config

[building(type=gardens)]
struct Garden : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 59)
            animations.base = Anim(pack = Pack.general, id = 59)
            planner_update_rule.is_draggable = true
            fire_proof = true
            damage_proof = true
            meta.text_id = 79
            meta.help_link = "message_building_garden_plaze_statue"
            info_sound = "Wavs/park1.wav"
            city_sound = "garden"
            building_size = 1
            cost.set(3, 5, 10, 15, 20)
            desirability.value.set(3)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(3)
            flags.is_beautification = true
            flags.no_road_access = true
        }
        for (i in range(4)) {
            fill(p.garden_variants(1).add("_{i + 1}"), Anim(pack = Pack.general, id = 59, offset = i))
        }
        for (i in range(3)) {
            fill(p.garden_variants(2).add("_{i + 1}"), Anim(pack = Pack.general, id = 59, offset = 4 + i))
        }
        fill(p.garden_variants(3).add("_1"), Anim(pack = Pack.general, id = 59, offset = 7))
    }
}

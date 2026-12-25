module plaza

require building_base
require building_config

[building(type=plaza)]
struct Plaza : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 168)
            animations.base = Anim(pack = Pack.general, id = 168)
            planner_update_rule.is_draggable = true
            fire_proof = true
            damage_proof = true
            meta.text_id = 137
            meta.help_link = "message_building_garden_plaze_statue"
            info_sound = "Wavs/FANFARE1.wav"
            building_size = 1
            cost.set(3, 5, 10, 15, 20)
            desirability.value.set(4)
            desirability.step.set(1)
            desirability.step_size.set(-2)
            desirability.radius.set(2)
            flags.is_beautification = true
        }
    }
}

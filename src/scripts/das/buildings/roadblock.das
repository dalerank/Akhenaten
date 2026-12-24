module roadblock

require building_base
require building_config

[building(type=roadblock)]
struct Roadblock : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 98)
            animations.base = Anim(pack = Pack.general, id = 98)
            animations.minimap = Anim(pack = Pack.general, id = 149, offset = 5)
            building_size = 1
            fire_proof = true
            damage_proof = true
            meta.text_id = 155
            meta.help_link = "message_building_roadblock"
            labor_category = LaborCategory.government
            cost.set(1, 2, 5, 10, 20)
            flags.no_road_access = true
        }
    }
}

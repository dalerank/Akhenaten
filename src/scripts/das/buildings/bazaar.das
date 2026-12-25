module bazaar

require building_base
require building_config

[building(type=bazaar)]
struct Bazaar : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 22)
            animations.base = Anim(pack = Pack.general, id = 22)
            animations.base_work = Anim(pack = Pack.general, id = 22)
            animations.fancy = Anim(pack = Pack.general, id = 45)
            animations.fancy_work = Anim(pack = Pack.general, id = 45)
            animations.minimap = Anim(pack = Pack.general, id = 149, offset = 160)
            overlay = Overlay.bazaar_access
            min_houses_coverage = 50
            meta.text_id = 97
            meta.help_link = "message_bazaar_history"
            info_sound = "Wavs/MARKET.WAV"
            city_sound = "market"
            building_size = 2
            cost.set(8, 15, 30, 50, 100)
            desirability.value.set(-2)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(6)
            laborers.set(5)
            fire_risk.set(4)
            damage_risk.set(2)
            flags.is_food = true
            flags.keeps_visitor_paths = true
        }
        with (p.bazaar()) {
            max_search_distance = uint8(40)
            fancy_treshold_desirability = uint8(30)
            minimal_pick_food_amount = uint8(1)
            max_buyers = uint8(2)
            food_variety_target = uint8(2)
            pick_food_below.set(600, 400, 200, 100)
            pick_good_below.set(150, 100, 50, 25)
        }
    }
}

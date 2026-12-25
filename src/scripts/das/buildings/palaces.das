module palaces

require palace

[building(type=village_palace)]
struct VillagePalace : Palace {
    function config(var p : building_static_params) {
        self.palace_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 47)
            animations.base = Anim(pack = Pack.general, id = 47)
            animations.work = Anim(pos = int2(24, -20), pack = Pack.general, id = 47, offset = 1, max_frames = 5, duration = 5, can_reverse = true)
            building_size = 4
            cost.set(100, 200, 300, 400, 500)
            desirability.value.set(8)
            desirability.step.set(2)
            desirability.step_size.set(-2)
            desirability.radius.set(6)
            laborers.set(20)
            fire_risk.set(4)
            damage_risk.set(1)
        }
    }
}

[building(type=town_palace)]
struct TownPalace : Palace {
    function config(var p : building_static_params) {
        self.palace_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 39)
            animations.base = Anim(pack = Pack.general, id = 39)
            animations.work = Anim(pos = int2(41, -11), pack = Pack.general, id = 39, offset = 1, max_frames = 5, duration = 5, can_reverse = true)
            building_size = 5
            cost.set(200, 300, 400, 500, 800)
            desirability.value.set(8)
            desirability.step.set(2)
            desirability.step_size.set(-1)
            desirability.radius.set(6)
            laborers.set(30)
            fire_risk.set(4)
            damage_risk.set(1)
        }
    }
}

[building(type=city_palace)]
struct CityPalace : Palace {
    function config(var p : building_static_params) {
        self.palace_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 18)
            animations.base = Anim(pack = Pack.general, id = 18)
            animations.work = Anim(pos = int2(49, -3), pack = Pack.general, id = 18, offset = 1, max_frames = 5, duration = 5, can_reverse = true)
            building_size = 6
            cost.set(300, 400, 500, 800, 1000)
            desirability.value.set(24)
            desirability.step.set(2)
            desirability.step_size.set(-6)
            desirability.radius.set(6)
            laborers.set(30)
            fire_risk.set(4)
            damage_risk.set(1)
        }
    }
}

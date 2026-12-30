module palaces

require palace

[building(type=village_palace)]
struct VillagePalace : Palace {
    function config(var p : building_static_params) {
        self.palace_config(p)
        p {
            building_size = 4
            cost = (100, 200, 300, 400, 500)
            laborers = 20
            fire_risk = 4
            damage_risk = 1

            desirability { value = 8; step = 2; step_size = -2; radius = 6 }

            animations {
                Anim preview { pack = Pack.general; id = 47 }
                Anim base { pack = Pack.general; id = 47 }
                Anim work {
                    pos = (24, -20)
                    pack = Pack.general
                    id = 47
                    offset = 1
                    max_frames = 5
                    duration = 5
                    can_reverse = true
                }
            }
        }
    }
}

[building(type=town_palace)]
struct TownPalace : Palace {
    function config(var p : building_static_params) {
        self.palace_config(p)
        p {
            building_size = 5
            cost = (200, 300, 400, 500, 800)
            laborers = 30
            fire_risk = 4
            damage_risk = 1

            desirability { value = 8; step = 2; step_size = -1; radius = 6 }

            animations {
                Anim preview { pack = Pack.general; id = 39 }
                Anim base { pack = Pack.general; id = 39 }
                Anim work {
                    pos = (41, -11)
                    pack = Pack.general
                    id = 39
                    offset = 1
                    max_frames = 5
                    duration = 5
                    can_reverse = true
                }
            }
        }
    }
}

[building(type=city_palace)]
struct CityPalace : Palace {
    function config(var p : building_static_params) {
        self.palace_config(p)
        p {
            building_size = 6
            cost = (300, 400, 500, 800, 1000)
            laborers = 30
            fire_risk = 4
            damage_risk = 1

            desirability { value = 24; step = 2; step_size = -6; radius = 6 }

            animations {
                Anim preview { pack = Pack.general; id = 18 }
                Anim base { pack = Pack.general; id = 18 }
                Anim work {
                    pos = (49, -3)
                    pack = Pack.general
                    id = 18
                    offset = 1
                    max_frames = 5
                    duration = 5
                    can_reverse = true
                }
            }
        }
    }
}

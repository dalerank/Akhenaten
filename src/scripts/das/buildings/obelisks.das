module obelisks

require monument
require strings

struct Config {
    small_granite : int = 100
    large_granite : int = 200
    bay_timber : int = 200
}

let settings = Config()

function small_bays() : array<int2> {
    return <- [int2(30, 10), int2(85, 10), int2(30, -50), int2(85, -50)]
}

function large_bays() : array<int2> {
    return <- [
        int2(86, 13), int2(158, 13), int2(86, -47), int2(158, -47),
        int2(86, -107), int2(158, -107), int2(86, -167), int2(158, -167)
    ]
}

function first_bays(bays : array<int2>; count : int) : array<int2> {
    var ladders : array<int2>
    for (i in range(count)) {
        ladders.push(bays[i])
    }
    return <- ladders
}

function set_art(var stage : obelisk_stage; art : Pack) {
    stage {
        obelisk_tx { pack = int16(int(art)); id = 1 }
    }
}

function raise_bay(var stages : obelisk_stage_list_18; bay : int; art : Pack; bays : array<int2>; ticks : int; point : int2) {
    var stage & = unsafe(stages.add(
        timber = settings.bay_timber, work_ticks = ticks, ladders = first_bays(bays, bay + 1),
        carpenter_point = point, carpenter_need = true
    ))
    stage.set_art(art)
}

function carve(var stages : obelisk_stage_list_18; bays_left : int; art : Pack; bays : array<int2>; ticks : int; point : int2) {
    var stage & = unsafe(stages.add(
        work_ticks = ticks, ladders = first_bays(bays, bays_left), stonemasons_point = point, stonemasons_need = true
    ))
    stage.set_art(art)
}

struct Obelisk : Monument {
    function obelisk_config(var p : building_static_params) {
        self.monument_config(p, "message_building_obelisk")
        p {
            animations {
                Anim ladder { pack = Pack.obelisk_extra; id = 1 }
            }
        }
    }

    function granite_need(obelisk : BuildingType) : int {
        return obelisk == BuildingType.large_obelisk ? settings.large_granite : settings.small_granite
    }

    function can_place(var p : PlannerPreview) {
        if (p.state != CAN_PLACE && p.state != CAN_NOT_BUT_GREEN) {
            return
        }
        if (has_unfinished_monument(BuildingType.small_obelisk) || has_unfinished_monument(BuildingType.large_obelisk)) {
            p.set_warning("#only_one_obelisk_at_a_time")
            p.state = CAN_NOT_PLACE
            return
        }
        let need = self.granite_need(p.building_type)
        if (yards_stored_staffed(Resource.granite) < need) {
            let warning = loc(19, p.building_type == BuildingType.large_obelisk ? 84 : 83)
            p.set_warning(warning.replace("%d", "{need}"))
            p.state = CAN_NOT_BUT_GREEN
        }
    }

    function on_place_checks() {
        b.base_on_place_checks()
        remove_from_staffed_yards(Resource.granite, self.granite_need(b.building_type))
    }
}

[building(type=small_obelisk)]
struct SmallObelisk : Obelisk {
    function config(var p : building_static_params) {
        self.obelisk_config(p)
        p {
            building_size = 3
            cost = (1500, 2000, 2500, 3500, 5000)
            info_title_id = "#building_small_obelisk"

            animations {
                Anim preview { pack = Pack.obelisk_x3_a; id = 1 }
            }

            small_obelisk {
                placement_resources.add(resource = Resource.granite, count = settings.small_granite)
                stages.raise_bay(0, Pack.obelisk_x3_a, small_bays(), 320, int2(30, 40))
                stages.raise_bay(1, Pack.obelisk_x3_a, small_bays(), 320, int2(120, -20))
                stages.raise_bay(2, Pack.obelisk_x3_a, small_bays(), 600, int2(160, 40))
                stages.raise_bay(3, Pack.obelisk_x3_a, small_bays(), 600, int2(70, -84))
                stages.carve(4, Pack.obelisk_x3_a, small_bays(), 580, int2(70, -84))
                stages.carve(4, Pack.obelisk_x3_a, small_bays(), 580, int2(120, -84))
                stages.carve(2, Pack.obelisk_x3_b, small_bays(), 520, int2(70, -24))
                stages.carve(2, Pack.obelisk_x3_b, small_bays(), 520, int2(120, -24))
                stages.carve(1, Pack.obelisk_x3_c, small_bays(), 340, int2(120, 0))
                stages.carve(0, Pack.obelisk_x3_d, small_bays(), 340, int2(70, 0))
            }
        }
    }
}

[building(type=large_obelisk)]
struct LargeObelisk : Obelisk {
    function config(var p : building_static_params) {
        self.obelisk_config(p)
        p {
            building_size = 5
            cost = (3000, 4000, 5000, 7000, 10000)
            info_title_id = "#building_large_obelisk"

            animations {
                Anim preview { pack = Pack.obelisk_x5_a; id = 1 }
            }

            large_obelisk {
                placement_resources.add(resource = Resource.granite, count = settings.large_granite)
                stages.raise_bay(0, Pack.obelisk_x5_a, large_bays(), 320, int2(86, 13))
                stages.raise_bay(1, Pack.obelisk_x5_a, large_bays(), 320, int2(158, 13))
                stages.raise_bay(2, Pack.obelisk_x5_a, large_bays(), 610, int2(86, -47))
                stages.raise_bay(3, Pack.obelisk_x5_a, large_bays(), 610, int2(158, -47))
                stages.raise_bay(4, Pack.obelisk_x5_a, large_bays(), 680, int2(86, -107))
                stages.raise_bay(5, Pack.obelisk_x5_a, large_bays(), 680, int2(158, -107))
                stages.raise_bay(6, Pack.obelisk_x5_a, large_bays(), 750, int2(86, -167))
                stages.raise_bay(7, Pack.obelisk_x5_a, large_bays(), 750, int2(158, -167))
                stages.carve(8, Pack.obelisk_x5_a, large_bays(), 740, int2(158, -167))
                stages.carve(8, Pack.obelisk_x5_a, large_bays(), 740, int2(86, -167))
                stages.carve(7, Pack.obelisk_x5_b, large_bays(), 670, int2(158, -167))
                stages.carve(6, Pack.obelisk_x5_b, large_bays(), 670, int2(86, -167))
                stages.carve(5, Pack.obelisk_x5_c, large_bays(), 500, int2(158, -107))
                stages.carve(4, Pack.obelisk_x5_d, large_bays(), 500, int2(86, -107))
                stages.carve(3, Pack.obelisk_x5_e, large_bays(), 530, int2(158, -47))
                stages.carve(2, Pack.obelisk_x5_e, large_bays(), 530, int2(86, -47))
                stages.carve(1, Pack.obelisk_x5_f, large_bays(), 340, int2(158, 13))
                stages.carve(0, Pack.obelisk_x5_f, large_bays(), 340, int2(122, 13))
            }
        }
    }
}

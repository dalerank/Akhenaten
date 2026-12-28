module immigrant_walker

require service_walker
require figure_data
require figure_config

struct Config {
    road_radius : int = 2
    min_wait_ticks : int = 10
    random_wait_mask : int = 0x7f
}

struct ImmigrantData {
    house_id : uint16
    people : uint8
}

let settings = Config()

function advance_action(var f : Figure; action : ImmigrantAction) {
    f.advance_action(int(action))
}

function expects(house : Building; f : Figure) : bool {
    return (int(house.id) != 0 && house.state == BuildingState.valid && house.is_house
        && house.slot_holds(BuildingSlot.immigrant, f))
}

[script_call]
function create_immigrant(house_id, people : int) {
    var house & = unsafe(get_building(house_id))
    if (!house.is_house) {
        return
    }
    var f = figure_create(FigureType.immigrant, city_entry_point(), DIR_TOP_RIGHT)
    if (int(f.id) == 0) {
        return
    }
    f.advance_action(ImmigrantAction.created)
    house.fill_slot(BuildingSlot.immigrant, *f)
    f.wait_ticks = int16(settings.min_wait_ticks + (int(house.map_random_7bit) & settings.random_wait_mask))
    var d = f.data(type<ImmigrantData>)
    d.house_id = uint16(house_id)
    d.people = uint8(people)
    f.home_building_id = uint16(house_id)
}

[figure(type=immigrant)]
struct ImmigrantWalker : ServiceWalker {
    d : ImmigrantData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.any
            can_cross_ferry = true
            can_move_by_water = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 14; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 15; max_frames = 8; loop = false }
                Anim swim { pack = Pack.spr_main; id = 138; max_frames = 4; duration = 4 }
                Anim cart { pack = Pack.spr_main; id = 52; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.immigrant) }
            }

            sounds {
                Sound immigrant_im_new_here { file = "immigrant_e01.wav"; text = "#immigrant_im_new_here" }
                Sound immigrant_heard_there_is_a_job_here { file = "immigrant_e02.wav"; text = "#immigrant_heard_there_is_a_job_here" }
                Sound immigrant_city_has_plenty_of_food { file = "immigrant_e03.wav"; text = "#immigrant_city_has_plenty_of_food" }
                Sound immigrant_disease_risk { file = "immigrant_disease_risk.wav"; text = "#immigrant_disease_risk" }
                Sound immigrant_city_have_no_army { file = "immigrant_city_have_no_army.wav"; text = "#immigrant_city_have_no_army" }
                Sound immigrant_need_workers { file = "immigrant_need_workers.wav"; text = "#immigrant_need_workers" }
                Sound immigrant_gods_are_angry { file = "immigrant_gods_are_angry.wav"; text = "#immigrant_gods_are_angry" }
                Sound immigrant_city_is_bad { file = "immigrant_city_is_bad.wav"; text = "#immigrant_city_is_bad" }
                Sound immigrant_much_unemployment { file = "immigrant_much_unemployment.wav"; text = "#immigrant_much_unemployment" }
                Sound immigrant_low_entertainment { file = "immigrant_low_entertainment.wav"; text = "#immigrant_low_entertainment" }
                Sound immigrant_city_is_good { file = "immigrant_city_is_good.wav"; text = "#immigrant_city_is_good" }
                Sound immigrant_city_is_amazing { file = "immigrant_city_is_amazing.wav"; text = "#immigrant_city_is_amazing" }
            }
        }
    }

    function house_id() : int {
        var id = int(d.house_id)
        if (id == 0 || id >= MAX_BUILDINGS) {
            id = int(f.home_building_id)
        }
        if (id >= MAX_BUILDINGS) {
            id = 0
        }
        if (id != 0) {
            d.house_id = uint16(id)
        }
        return id
    }

    function destroy() {
        var house & = unsafe(get_building(self.house_id()))
        house.forget_figure(*f)
        f.home.forget_figure(*f)
    }

    function before_action() {
        var house & = unsafe(get_building(self.house_id()))
        if (!expects(house, *f)) {
            f.poof()
        } elif (house.hsize <= 0 || house.house_room <= 0) {
            house.forget_figure(*f)
            f.poof()
        }
    }

    function wait_at_entry(house : Building) {
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        if (int(f.wait_ticks) > 0) {
            return
        }
        let road = closest_road(house, settings.road_radius)
        if (!road.valid) {
            f.poof()
            return
        }
        f.set_destination(road)
        f.roam_length = int16(0)
        f.advance_action(ImmigrantAction.arriving)
    }

    function walk_to_house(var house : Building) {
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        f.drop_route_into_water()
        f.do_goto(f.destination, int(TerrainUsage.any), int(ImmigrantAction.entering_house), -1)
        trample_floodplain(f.tile)
        let direction = int(f.direction)
        if (direction == DIR_REROUTE) {
            f.wait_ticks = int16(1)
            f.route_remove()
            f.advance_action(int(CommonAction.recalculate))
        } elif (direction == DIR_CAN_NOT_REACH) {
            house.forget_figure(*f)
            f.poof()
        }
    }

    function enter_house(var house : Building) {
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        if (!f.enter_building(house)) {
            f.set_flag(FIGURE_FLAG_INVISIBLE, int(f.in_building_wait_ticks) != 0)
            return
        }
        if (house.house_room > 0) {
            house.add_population(int(d.people), false)
        } else {
            house.forget_figure(*f)
        }
        f.poof()
    }

    function action() {
        f.terrain_usage = uint8(TerrainUsage.any)
        var house & = unsafe(get_building(self.house_id()))
        if (!expects(house, *f)) {
            f.poof()
            return
        }
        let state = int(f.action_state)
        if (state == int(ImmigrantAction.created) || state == int(CommonAction.recalculate)) {
            self.wait_at_entry(house)
        } elif (state == int(ImmigrantAction.arriving)) {
            self.walk_to_house(house)
        } elif (state == int(ImmigrantAction.entering_house)) {
            self.enter_house(house)
        }
    }

    function roaming() {
    }

    function phrase_key() : string {
        var keys : array<string>
        let state = int(f.action_state)
        let sentiment = city().sentiment
        if (state == int(ImmigrantAction.created) || state == int(CommonAction.recalculate)) {
            keys.push("immigrant_im_new_here")
        } elif (state == int(ImmigrantAction.arriving)) {
            keys.push("immigrant_heard_there_is_a_job_here")
        } elif (state == int(ImmigrantAction.entering_house)) {
            keys.push("immigrant_city_has_plenty_of_food")
        }
        keys.add_if(city().health < 30, "immigrant_disease_risk")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "immigrant_much_unemployment")
        keys.add_if(no_army(), "immigrant_city_have_no_army")
        keys.add_if(need_workers(), "immigrant_need_workers")
        keys.add_if(gods_are_angry(), "immigrant_gods_are_angry")
        keys.add_if(low_reputation(), "immigrant_city_is_bad")
        keys.add_if(low_entertainment(), "immigrant_low_entertainment")
        keys.add_if(sentiment > 50, "immigrant_city_is_good")
        keys.add_if(sentiment > 90, "immigrant_city_is_amazing")
        keys.add_if(empty(keys), "immigrant_im_new_here")
        return keys.pick("")
    }
}

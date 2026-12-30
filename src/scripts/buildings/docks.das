module docks

require waterside
require dock_ships

struct Config {
    max_docks : int = 10
    docking_offset : int = 2
}

struct DockerCrew {
    least_staff : int
    dockers : int
}

let settings = Config()
let docker_crews = fixed_array(
    DockerCrew(least_staff = 75, dockers = 3),
    DockerCrew(least_staff = 50, dockers = 2),
    DockerCrew(least_staff = 1, dockers = 1))

function docker_crew(staff : int) : int {
    for (crew in docker_crews) {
        if (staff >= crew.least_staff) {
            return crew.dockers
        }
    }
    return 0
}

function is_working_docker(id : int) : bool {
    let docker = figure_at(id)
    return docker != null && docker.figure_type == FigureType.docker && int(docker.action_state) != ACTION_CORPSE
}

struct DockBase : Pier {
    function dock_config(var p : building_static_params; image : int) {
        self.waterside_config(p)
        p {
            building_size = 3
            cost = (20, 40, 70, 100, 150)
            laborers = 12
            fire_risk = 4
            damage_risk = 1
            city_sound = "dock"
            labor_category = LaborCategory.industry_commerce
            min_houses_coverage = 50
            info_sound = "Wavs/DOCK1.WAV"

            meta { text_id = 101; help_link = "message_building_dock" }
            flags { is_industry = true }
            needs { river_access = true }
            desirability { value = -12; step = 2; step_size = 2; radius = 6 }

            animations {
                Anim preview { pack = Pack.terrain; id = image }
                Anim base { pack = Pack.terrain; id = image }
                Anim wait_n {
                    pos = (132, -7)
                    pack = Pack.spr_ambient
                    id = 55
                    offset = 3
                    max_frames = 25
                    duration = 8
                }
                Anim wait_w { pos = (115, 25); pack = Pack.spr_ambient; id = 55; max_frames = 25; duration = 8 }
                Anim wait_s {
                    pos = (60, 20)
                    pack = Pack.spr_ambient
                    id = 55
                    offset = 1
                    max_frames = 25
                    duration = 4
                }
                Anim wait_e {
                    pos = (49, -4)
                    pack = Pack.spr_ambient
                    id = 55
                    offset = 2
                    max_frames = 25
                    duration = 4
                }
                Anim work_n {
                    pos = (152, -13)
                    pack = Pack.spr_ambient
                    id = 56
                    offset = 3
                    max_frames = 20
                    duration = 8
                }
                Anim work_w { pos = (123, 16); pack = Pack.spr_ambient; id = 56; max_frames = 20; duration = 8 }
                Anim work_s {
                    pos = (65, 14)
                    pack = Pack.spr_ambient
                    id = 56
                    offset = 1
                    max_frames = 20
                    duration = 4
                }
                Anim work_e {
                    pos = (38, -12)
                    pack = Pack.spr_ambient
                    id = 56
                    offset = 2
                    max_frames = 20
                    duration = 4
                }
                Anim minimap { pack = Pack.general; id = 149; offset = 160 }
            }
        }
    }

    function no_more_docks() : bool {
        return (!game_feature("gameplay_change_unlimited_docks") &&
            count_buildings(BuildingType.dock) + count_buildings(BuildingType.dock_up) >= settings.max_docks)
    }

    function can_place(var p : PlannerPreview) {
        if (p.state == CAN_PLACE && self.no_more_docks()) {
            p.set_warning("#max_docks_reached")
            p.state = CAN_NOT_PLACE
        }
    }

    function finalize_check(var p : PlannerPreview) {
        self.can_place(p)
    }

    function on_create(orientation : int) {
        b.orientation = orientation
        b.dock_accept_all()
    }

    function on_place_update_tiles(orientation, style : int) {
        b.place_water_tiles(b.params().first_image("base") + orientation)
    }

    function update_map_orientation(orientation : int) {
        b.place_water_tiles(b.params().first_image("base") + view_orientation(b.orientation))
    }

    function update_month() {
        b.base_update_month()
        b.update_docking_points(settings.docking_offset)
    }

    function update_count() {
        b.track_building(b.num_workers > 0 && b.has_open_water_access)
    }

    function count_dockers() : int {
        var count = 0
        for (id in b.dock_data().docker_ids) {
            if (is_working_docker(int(id))) {
                count++
            } else {
                id = int16(0)
            }
        }
        return count
    }

    function dismiss_last_docker() {
        var data = b.dock_data()
        var last = 0
        for (place, id in count(), data.docker_ids) {
            last = int(id) != 0 ? place : last
        }
        figure_at(int(data.docker_ids[last])).poof()
        data.docker_ids[last] = int16(0)
    }

    function hire_docker() {
        var docker = figure_create(FigureType.docker, b.road_access, DIR_BOTTOM_LEFT)
        docker.action_state = int16(int(DockerAction.idling))
        docker.home_building_id = b.id
        for (id in b.dock_data().docker_ids) {
            if (int(id) == 0) {
                id = int16(int(docker.id))
                break
            }
        }
    }

    function spawn_figure() {
        if (!b.has_road_access) {
            return
        }
        b.check_labor_problem()
        b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        let crew = docker_crew(b.worker_percentage)
        let working = self.count_dockers()
        if (working > crew) {
            self.dismiss_last_docker()
        } elif (working < crew) {
            self.hire_docker()
        }
    }

    function update_animation() {
        b.base_update_animation()
        b.play_animation = b.num_workers > 0
    }

    function update_graphic() {
        b.base_update_graphic()
        let ship = b.trade_ship()
        self.animate_mooring(ship != null && int(ship.action_state) == int(TradeShipAction.moored))
    }
}

[building(type=dock)]
struct Dock : DockBase {
    function config(var p : building_static_params) {
        self.dock_config(p, 49)
    }
}

[building(type=dock_up)]
struct DockUp : DockBase {
    function config(var p : building_static_params) {
        self.dock_config(p, 27)
    }
}

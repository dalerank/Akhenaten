module docks

require waterside

struct Config {
    max_docks : int = 10
}

let settings = Config()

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

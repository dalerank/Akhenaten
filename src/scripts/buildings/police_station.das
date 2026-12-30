module police_station

require service
require building_config
require building_data public
require ../figures/walker_actions.das

struct PoliceData {
    weapon_requested_this_month : bool
}

struct Config {
    enough_weapons : int = 50
    weapons_per_patrol : int = 1
}

let settings = Config()

[building(type=police_station)]
struct PoliceStation : AnimatedServiceBuilding {
    d : PoliceData?

    function config(var p : building_static_params) {
        p {
            building_size = 1
            cost = (6, 24, 30, 36, 45)
            laborers = 6
            fire_risk = (2, 8, 10, 12, 15)
            damage_risk = 0
            labor_category = LaborCategory.infrastructure
            overlay = Overlay.crime
            city_sound = "police"
            min_houses_coverage = 100

            meta { text_id = 88; help_link = "message_building_police_station" }
            flags { is_infrastructure = true }
            desirability { value = -2; step = 1; step_size = 1; radius = 2 }

            animations {
                Anim preview { pack = Pack.general; id = 64 }
                Anim base { pack = Pack.general; id = 64 }
                Anim work { pos = (20, -40); pack = Pack.general; id = 64; offset = 1; max_frames = 12 }
            }

            overlay_anims {
                OverlayAnim weapons {
                    pos = (20, -20)
                    pack = Pack.general
                    id = 99
                    offset = 12
                    resource = Resource.weapons
                    stack = true
                    max_count = 1
                    default_active = true
                }
            }
        }
    }

    function uses_weapons() : bool {
        return game_feature("gameplay_change_police_weapons")
    }

    function send_constable(action : LawWalkerAction) : Figure? {
        return b.create_roaming_figure(FigureType.constable, int(action), BuildingSlot.service)
    }

    function request_weapons() : bool {
        if (d.weapon_requested_this_month || b.stored_resource(Resource.weapons) > settings.enough_weapons) {
            return false
        }
        d.weapon_requested_this_month = true
        let yard = b.nearest_storage_yard(Resource.weapons, settings.enough_weapons)
        if (yard == null) {
            return false
        }
        var constable = self.send_constable(LawWalkerAction.requesting_weapons)
        if (constable != null && yard.road_access.valid) {
            constable.set_destination(yard.road_access)
            constable.set_destination_building(int(yard.id))
        }
        return true
    }

    function spawn_figure() {
        if (!self.ready_to_serve()) {
            return
        }
        b.figure_spawn_delay += 1
        if (b.figure_spawn_delay <= b.figure_spawn_timer()) {
            return
        }
        b.figure_spawn_delay = 0
        if (self.uses_weapons()) {
            if (self.request_weapons()) {
                return
            }
            if (b.stored_resource(Resource.weapons) > 0) {
                b.consume_resource(Resource.weapons, settings.weapons_per_patrol)
            }
        }
        self.send_constable(LawWalkerAction.created)
    }

    function update_month() {
        b.base_update_month()
        d.weapon_requested_this_month = false
    }

    function add_resource(resource : int; amount : int) {
        if (resource == int(Resource.weapons) && self.uses_weapons()) {
            b.store_resource(Resource.weapons, amount)
        }
    }
}

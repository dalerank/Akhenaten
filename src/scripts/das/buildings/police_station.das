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
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 64)
            animations.base = Anim(pack = Pack.general, id = 64)
            animations.work = Anim(pos = int2(20, -40), pack = Pack.general, id = 64, offset = 1, max_frames = 12)
            overlay_anims.weapons = OverlayAnim(pos = int2(20, -20), pack = Pack.general, id = 99, offset = 12, resource = Resource.weapons, stack = true, max_count = 1, default_active = true)
            labor_category = LaborCategory.infrastructure
            overlay = Overlay.crime
            city_sound = "police"
            min_houses_coverage = 100
            meta.text_id = 88
            meta.help_link = "message_building_police_station"
            building_size = 1
            cost.set(6, 24, 30, 36, 45)
            desirability.value.set(-2)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(2)
            laborers.set(6)
            fire_risk.set(2, 8, 10, 12, 15)
            damage_risk.set(0)
            flags.is_infrastructure = true
        }
    }

    function uses_weapons() : bool {
        return game_feature("gameplay_change_police_weapons")
    }

    function send_constable(action : ConstableAction) : Figure? {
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
        var constable = self.send_constable(ConstableAction.requesting_weapons)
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
        self.send_constable(ConstableAction.created)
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

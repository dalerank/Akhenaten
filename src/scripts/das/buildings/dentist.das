module dentist

require service
require building_config
require building_data public
require ../figures/walker_actions.das

struct DentistData {
    residents_served_this_month : int
}

struct Config {
    spawn_delays : int[5] = fixed_array(3, 7, 15, 29, 44)
}

let settings = Config()

[building(type=dentist)]
struct Dentist : ServiceBuilding {
    d : DentistData?

    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 67)
            animations.base = Anim(pack = Pack.general, id = 67)
            animations.work = Anim(pack = Pack.general, id = 67, offset = 1, max_frames = 12)
            labor_category = LaborCategory.water_health
            overlay = Overlay.dentist
            city_sound = "dentist"
            min_houses_coverage = 50
            max_serve_clients = 1000
            meta.text_id = 84
            meta.help_link = "message_building_dentist"
            info_sound = "Wavs/DOCTOR.WAV"
            building_size = 1
            cost.set(10, 40, 50, 60, 75)
            desirability.value.set(2)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(2)
            laborers.set(2)
            fire_risk.set(4, 15, 20, 24, 30)
            damage_risk.set(0)
            flags.draw_normal_anim = true
            flags.work_anim = true
        }
    }

    function spawn_figure() {
        self.spawn_service_walker(FigureType.dentist, int(RoamerAction.roaming), settings.spawn_delays)
    }

    function can_visit(var house : Building) : bool {
        return (house.has_nobles && house.house_population > 0 && house.has_road_access
            && int(house.distance_from_entry) > 0 && house.road_network_id == b.road_network_id)
    }

    function noble_house_with_worst_teeth() : int {
        var worst_teeth = 0
        var house_id = 0
        each_house($(var house : Building) {
            let bad_teeth = house.nobles_with_bad_teeth
            if (bad_teeth > worst_teeth && self.can_visit(house)) {
                worst_teeth = bad_teeth
                house_id = int(house.id)
            }
        })
        return house_id
    }

    function update_month() {
        b.base_update_month()
        d.residents_served_this_month = 0
        if (!game_feature("gameplay_change_dentist_toothache") || b.has_figure(BuildingSlot.service)
            || b.num_workers <= 0 || !b.has_road_access) {
            return
        }
        let house_id = self.noble_house_with_worst_teeth()
        if (building_at(house_id) != null) {
            b.create_figure_to(FigureType.dentist, house_id, int(DentistAction.going_to_noble_house), BuildingSlot.service)
        }
    }
}

module mortuary

require service
require building_config
require building_data public

struct MortuaryData {
    residents_served_this_month : int
    residents_served_this_year : int
    total_residents_served : int
    months_active : int
}

struct Config {
    spawn_delays : int[5] = fixed_array(3, 7, 15, 29, 44)
    walker_cost : int[5] = fixed_array(5, 10, 20, 40, 60)
    seth_altar_walker_cost_pct : int[5] = fixed_array(12, 60, 60, 70, 90)
    linen_required_for_animation : int = 100
    monthly_linen_consumption : int = 20
}

let settings = Config()

[building(type=mortuary)]
struct Mortuary : ServiceBuilding {
    d : MortuaryData?

    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (20, 80, 100, 120, 150)
            laborers = 8
            fire_risk = (4, 17, 20, 24, 30)
            damage_risk = 0
            labor_category = LaborCategory.water_health
            overlay = Overlay.mortuary
            city_sound = "mortuary"
            min_houses_coverage = 50
            max_serve_clients = 1000
            info_sound = "Wavs/EMBALM.WAV"

            meta { text_id = 82; help_link = "message_building_mortuary" }
            flags { work_anim = true }
            desirability { value = -3; step = 2; step_size = 1; radius = 2 }
            input { resource = Resource.linen }

            animations {
                Anim preview { pack = Pack.general; id = 175 }
                Anim base { pack = Pack.general; id = 175 }
                Anim work { pos = (35, -20); pack = Pack.general; id = 175; offset = 1; max_frames = 12; duration = 4 }
            }

            overlay_anims {
                OverlayAnim linen {
                    pos = (45, 3)
                    pack = Pack.general
                    id = 206
                    resource = Resource.linen
                    stack = true
                    step = (5, -5)
                    max_count = 8
                    default_active = true
                }
            }
        }
    }

    function walker_cost() : int {
        let cost = by_difficulty(settings.walker_cost)
        if (temple_complex_has_altar(BuildingType.temple_complex_seth)) {
            return cost * by_difficulty(settings.seth_altar_walker_cost_pct) / 100
        }
        return cost
    }

    function spawn_figure() {
        if (game_feature("gameplay_change_mortuary_mothballed_linen") && resource_is_mothballed(Resource.linen)) {
            return
        }
        self.spawn_stock_walker(FigureType.embalmer, Resource.linen, self.walker_cost(), settings.spawn_delays)
    }

    function use_up_linen() {
        if (!game_feature("gameplay_change_mortuary_linen_upkeep") || b.num_workers <= 0 || !b.has_road_access) {
            return
        }
        let upkeep = settings.monthly_linen_consumption * b.worker_percentage / 100
        b.consume_resource(Resource.linen, min(b.stored_resource(Resource.linen), upkeep))
    }

    function update_month() {
        b.base_update_month()
        self.use_up_linen()
        if (d.residents_served_this_month > 0) {
            d.months_active++
        }
        d.total_residents_served += d.residents_served_this_month
        d.residents_served_this_year += d.residents_served_this_month
        d.residents_served_this_month = 0
    }

    function update_year() {
        b.base_update_year()
        d.residents_served_this_year = 0
    }

    function update_count() {
        b.base_update_count()
        add_mortuary_workers(b.num_workers)
    }

    function update_animation() {
        b.base_update_animation()
        if (resource_is_mothballed(Resource.linen)
            || b.stored_resource(Resource.linen) < settings.linen_required_for_animation) {
            b.play_animation = false
        }
    }
}

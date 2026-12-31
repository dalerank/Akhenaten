module hunting_lodge

require service
require building_config
require ../look/visitor_paths.das

struct Config {
    spawn_delays : int[5] = fixed_array(1, 5, 10, 15, 30)
    max_hunters : int = 3
    max_stored_meat : int = 500
    cart_load : int = 100
    hunter_by_climate : FigureType[3] = fixed_array(FigureType.birds_hunter, FigureType.antelope_hunter, FigureType.ostrich_hunter)
    hunter_by_climate_legacy : FigureType[3] = fixed_array(FigureType.antelope_hunter, FigureType.ostrich_hunter, FigureType.ostrich_hunter)
}

let settings = Config()

[building(type=hunting_lodge)]
struct HuntingLodge : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (5, 10, 25, 40, 60)
            laborers = 6
            fire_risk = 5
            damage_risk = 2
            labor_category = LaborCategory.food_production
            info_title_id = "#hunting_lodge"
            info_sound = "Wavs/lo_hunt.wav"
            city_sound = "hunter_lodge"
            min_houses_coverage = 100

            meta { help_link = "message_building_hunting_lodge" }
            flags { is_food = true; keeps_visitor_paths = true }
            desirability { value = -4; step = 1; step_size = 2; radius = 4 }
            output { resource = Resource.gamemeat }

            animations {
                Anim preview { pack = Pack.general; id = 176 }
                Anim base { pack = Pack.general; id = 176 }
                Anim work { pos = (20, -15); pack = Pack.general; id = 176; offset = 1; max_frames = 18; duration = 3 }
                Anim minimap { pack = Pack.general; id = 149; offset = 160 }
            }

            overlay_anims {
                OverlayAnim gamemeat {
                    pos = (61, 14)
                    pack = Pack.general
                    id = 205
                    max_frames = 5
                    resource = Resource.gamemeat
                    default_active = true
                }
            }
        }
    }

    function hunter_type() : FigureType {
        let climate = scenario_climate()
        if (climate < 0 || climate > 2) {
            return FigureType.ostrich_hunter
        }
        return scenario_has_prey_points() ? settings.hunter_by_climate[climate] : settings.hunter_by_climate_legacy[climate]
    }

    function hunters_count() : int {
        return (b.figures_count(FigureType.ostrich_hunter) + b.figures_count(FigureType.antelope_hunter)
            + b.figures_count(FigureType.birds_hunter))
    }

    function send_cart() {
        if (b.has_figure(BuildingSlot.cartpusher) || b.stored_resource(Resource.gamemeat) <= 0) {
            return
        }
        let taken = min(settings.cart_load, b.stored_resource(Resource.gamemeat))
        let amount = temple_complex_has_oracle(BuildingType.temple_complex_osiris) ? taken * 2 : taken
        b.consume_resource(Resource.gamemeat, taken)
        let cart = b.create_cartpusher(Resource.gamemeat, amount, int(CartpusherAction.initial), BuildingSlot.cartpusher)
        if (cart != null && int(cart.id) != 0) {
            b.produced_resources(Resource.gamemeat, amount)
        }
    }

    function spawn_figure() {
        if (resource_is_mothballed(Resource.gamemeat)) {
            return
        }
        b.check_labor_problem()
        if (!b.has_road_access) {
            return
        }
        if (b.num_workers < b.max_workers) {
            b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        }
        if (b.worker_percentage < 1) {
            return
        }
        self.send_cart()
        b.figure_spawn_delay += 1
        if (b.figure_spawn_delay < by_workers(settings.spawn_delays, b.worker_percentage)) {
            return
        }
        if (b.stored_resource(Resource.gamemeat) < settings.max_stored_meat && self.hunters_count() < settings.max_hunters) {
            b.figure_spawn_delay = 0
            b.create_figure(self.hunter_type(), int(CommonAction.recalculate), BuildingSlot.hunter)
        }
    }

    function update_animation() {
        b.base_update_animation()
        if (!b.play_animation) {
            return
        }
        b.play_animation = (b.worker_percentage > 50
            && (b.stored_resource(Resource.gamemeat) > 0 || self.hunters_count() > 0))
    }

    function update_graphic() {
        b.base_update_graphic()
        b.set_animation(b.play_animation ? "work" : "none")
    }

    function draw_visitor_paths() {
        b.draw_walker_paths([
            PathLook(walker = FigureType.ostrich_hunter, color = COLOR_MASK_RED),
            PathLook(walker = FigureType.antelope_hunter, color = COLOR_MASK_RED),
            PathLook(walker = FigureType.birds_hunter, color = COLOR_MASK_RED),
            PathLook(walker = FigureType.cart_pusher, color = COLOR_MASK_GREEN)])
    }
}

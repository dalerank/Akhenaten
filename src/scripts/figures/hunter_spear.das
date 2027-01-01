module hunter_spear

require figure_config
require figure_data
require missiles
require animal
require hunter_walker

struct HunterFlight {
    speed : int = 3
    flight_ticks : int = 104
    directions : int = 32
    central_frames : int = 5
}

let hunter_flight = HunterFlight()

struct HunterMissile : Missile {
    function is_prey(other : FigureView) : bool {
        let kind = other.figure_type
        let hunted = kind == FigureType.antelope || kind == FigureType.birds || kind == FigureType.ostrich
        return hunted && !prey_is_downed(other.id)
    }

    function prey_here() : int {
        var id = f.tile.figure_id()
        while (id > 0) {
            let other = figure_view(id)
            if (self.is_prey(*other)) {
                return id
            }
            id = other.next_on_tile == id ? 0 : other.next_on_tile
        }
        return 0
    }

    function catch_prey(prey_id : int) {
        var prey & = unsafe(get_figure(prey_id))
        prey.advance_action(AnimalAction.hunted)
        prey.wait_ticks = int16(0)
        hunter_spear_hit(int(d.shooter_id), prey_id)
    }

    function flight(step : int) {
        let prey_id = self.prey_here()
        if (prey_id != 0) {
            self.catch_prey(prey_id)
            f.poof()
        } elif (step == int(FlightStep.landed)) {
            hunter_spear_miss(int(d.shooter_id))
            f.poof()
        } elif (step == int(FlightStep.expired)) {
            f.poof()
        }
    }
}

[figure(type=hunter_spear)]
struct HunterSpear : HunterMissile {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 6
            terrain_usage = TerrainUsage.any
            flight_speed = hunter_flight.speed
            flight_ticks = hunter_flight.flight_ticks
            image_directions = uint8(hunter_flight.directions)
            image_shadow = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 0; max_frames = 32 }
                Anim shadow { pack = Pack.spr_main; id = 1; max_frames = 32 }
                Anim central { pack = Pack.spr_main; id = 11; max_frames = 5 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.hunter_spear) }
            }
        }
    }

    function image() {
        let central = scenario_climate() == int(Climate.central) ? f.first_image("central") : 0
        if (central == 0) {
            f.set_default_image()
            return
        }
        f.main_image_id = uint16(central + int(f.progress_on_tile) % hunter_flight.central_frames)
        f.cart_image_id = 0
    }
}

[figure(type=antelope_hunter_javelin)]
struct AntelopeHunterJavelin : HunterMissile {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 6
            terrain_usage = TerrainUsage.any
            flight_speed = hunter_flight.speed
            flight_ticks = hunter_flight.flight_ticks
            image_directions = uint8(hunter_flight.directions)
            image_shadow = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 0; max_frames = 32 }
                Anim shadow { pack = Pack.spr_main; id = 1; max_frames = 32 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.hunter_spear) }
            }
        }
    }
}

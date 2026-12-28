module senet_house

require entertainment
require building_config
require ../figures/walker_actions.das

struct Config {
    beer_per_trip : int[5] = fixed_array(5, 10, 20, 40, 60)
    min_houses : int = 100
    play_days : int = 32
}

let settings = Config()

[building(type=senet_house)]
struct SenetHouse : Entertainment {
    function config(var p : building_static_params) {
        p {
            building_size = 4
            cost = (300, 400, 500, 700, 1000)
            laborers = 25
            fire_risk = 1
            damage_risk = 1
            labor_category = LaborCategory.entertainment
            city_sound = "senet_house"

            meta { text_id = 73; help_link = "message_building_senet_house" }
            flags { is_entertainment = true; work_anim = true }
            desirability { value = -6; step = 1; step_size = 2; radius = 3 }
            crime { value = 5; step = 1; step_size = 1; radius = 3 }
            input { resource = Resource.beer }

            animations {
                Anim preview { pack = Pack.general; id = 17 }
                Anim base { pack = Pack.general; id = 17 }
                Anim work { pos = (30, -35); pack = Pack.general; id = 17; offset = 1; max_frames = 18; duration = 5 }
            }

            overlay_anims {
                OverlayAnim beer {
                    pos = (65, 3)
                    pack = Pack.general
                    id = 198
                    resource = Resource.beer
                    stack = true
                    step = (5, -5)
                    max_count = 8
                    default_active = true
                }
            }
        }
    }

    function add_resource(resource : int; amount : int) {
        if (resource == int(Resource.beer)) {
            b.store_resource(Resource.beer, amount)
        }
    }

    function send_player(beer : int) : bool {
        let need = by_difficulty(settings.beer_per_trip)
        if (beer < need || !b.common_spawn_figure_trigger(settings.min_houses, BuildingSlot.service)) {
            return false
        }
        b.consume_resource(Resource.beer, need)
        var venue = b.entertainment()
        venue.juggler_visited = uint8(settings.play_days)
        b.create_roaming_figure(FigureType.senet_player, int(EntertainerAction.roaming), BuildingSlot.service)
        return true
    }

    function spawn_figure() {
        let beer = b.stored_resource(Resource.beer)
        if (self.send_player(beer) || beer <= 0) {
            return
        }
        if (b.common_spawn_figure_trigger(settings.min_houses, BuildingSlot.drunkard)) {
            b.create_roaming_figure(FigureType.drunkard, int(DrunkardAction.created), BuildingSlot.drunkard)
        }
    }
}

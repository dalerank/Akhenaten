module senet_house

require entertainment
require building_config

struct Config {
    beer_per_trip : int[5] = fixed_array(5, 10, 20, 40, 60)
    min_houses : int = 100
    play_days : int = 32
}

let settings = Config()

[building(type=senet_house)]
struct SenetHouse : Entertainment {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 17)
            animations.base = Anim(pack = Pack.general, id = 17)
            animations.work = Anim(pos = int2(30, -35), pack = Pack.general, id = 17, offset = 1, max_frames = 18, duration = 5)
            overlay_anims.beer = OverlayAnim(pos = int2(65, 3), pack = Pack.general, id = 198, resource = Resource.beer, stack = true, step = int2(5, -5), max_count = 8, default_active = true)
            input.resource = Resource.beer
            meta.text_id = 73
            meta.help_link = "message_building_senet_house"
            building_size = 4
            labor_category = LaborCategory.entertainment
            city_sound = "senet_house"
            cost.set(300, 400, 500, 700, 1000)
            desirability.value.set(-6)
            desirability.step.set(1)
            desirability.step_size.set(2)
            desirability.radius.set(3)
            laborers.set(25)
            fire_risk.set(1)
            damage_risk.set(1)
            crime.value.set(5)
            crime.step.set(1)
            crime.step_size.set(1)
            crime.radius.set(3)
            flags.is_entertainment = true
            flags.work_anim = true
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
            b.create_roaming_figure(FigureType.drunkard, int(FigureDrunkardAction.created), BuildingSlot.drunkard)
        }
    }
}

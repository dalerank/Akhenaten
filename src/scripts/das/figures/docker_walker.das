module docker_walker

require service_walker
require figure_config

struct Config {
    ships_for_more_help : int = 60
    long_haul_tiles : int = 25
}

let settings = Config()

[figure(type=docker)]
struct DockerWalker : ServiceWalker {
    function config(var p : figure_docker_static_params) {
        p {
            use_cart = true
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            can_cross_ferry = true
            boards_ferry = true
            ferry_wait_action = int(DockerAction.wait_for_ferry)
            ferry_ride_action = int(DockerAction.on_ferry)

            animations {
                Anim walk { pack = Pack.spr_main; id = 43; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 44; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.docker) }
            }

            sounds {
                Sound docker_need_more_help { file = "dockpusher_e01.wav"; text = "#docker_need_more_help" }
                Sound docker_wait_until_space_opens_up { file = "dockpusher_e02.wav"; text = "#docker_wait_until_space_opens_up" }
                Sound docker_cant_haul_goods_much_farther { file = "dockpusher_e03.wav"; text = "#docker_cant_haul_goods_much_farther" }
                Sound docker_disease_risk { file = "docker_disease_risk.wav"; text = "#docker_disease_risk" }
                Sound docker_no_food_in_city { file = "docker_no_food_in_city.wav"; text = "#docker_no_food_in_city" }
                Sound docker_city_have_no_army { file = "docker_city_have_no_army.wav"; text = "#docker_city_have_no_army" }
                Sound docker_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound docker_gods_are_angry { file = "docker_gods_are_angry.wav"; text = "#docker_gods_are_angry" }
                Sound docker_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound docker_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound docker_low_entertainment { file = "docker_low_entertainment.wav"; text = "#docker_low_entertainment" }
                Sound docker_city_is_good { file = "docker_city_is_good.wav"; text = "#docker_city_is_good" }
                Sound docker_city_is_amazing { file = "docker_city_is_amazing.wav"; text = "#docker_city_is_amazing" }
            }

            load_amount = 100
            max_loads = 4
            room_capacity = 400
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let action = int(f.action_state)
        let waiting = action == int(DockerAction.import_queue) || action == int(DockerAction.export_queue)
        let hauling = action == int(DockerAction.import_going_to_warehouse) || action == int(DockerAction.export_going_to_warehouse)
        keys.add_if(waiting, "docker_wait_until_space_opens_up")
        keys.add_if(f.home_dock_ships > settings.ships_for_more_help, "docker_need_more_help")
        keys.add_if(hauling && f.haul_distance >= settings.long_haul_tiles, "docker_cant_haul_goods_much_farther")
        keys.add_city_phrases("docker")
        keys.add_if(empty(keys), "docker_need_more_help")
        return keys.pick("")
    }
}

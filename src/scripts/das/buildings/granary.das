module granary

require store_tasks

struct Config {
    workers_for_tasks : int = 50
    workers_for_getting : int = 100
    least_goods_to_get : int = 100
}

let settings = Config()

function empty_foods(var granary : Building) : StoreTask {
    for (food in foods) {
        if (granary.is_emptying(food) && granary.stock(food) > 0) {
            return StoreTask(job = StoreJob.emptying, resource = food, amount = granary.stock(food))
        }
    }
    return StoreTask()
}

function empty_largest_stock(var granary : Building) : StoreTask {
    var task = StoreTask()
    for (food in foods) {
        if (granary.stock(food) > task.amount) {
            task = StoreTask(job = StoreJob.emptying, resource = food, amount = granary.stock(food))
        }
    }
    return task
}

function get_foods_up(var granary : Building) : StoreTask {
    for (food in foods) {
        let stored = granary.stock(food)
        let elsewhere = goods_to_get(food) - stored
        if (granary.is_getting(food) && elsewhere > settings.least_goods_to_get) {
            let ordered = granary.accepting_amount(food)
            return StoreTask(job = goods_job(ordered, max(0, ordered - stored)), resource = food, amount = elsewhere)
        }
    }
    return StoreTask()
}

function granary_task(var granary : Building) : StoreTask {
    let staff = granary.worker_percentage
    if (staff < settings.workers_for_tasks) {
        return StoreTask()
    }
    let emptying = empty_foods(granary)
    if (emptying.job != StoreJob.nothing) {
        return emptying
    }
    if (granary.empties_all) {
        return empty_largest_stock(granary)
    }
    return granary.store_room > 0 && staff >= settings.workers_for_getting ? get_foods_up(granary) : StoreTask()
}

[script_call]
function granary_task_job(id : int) : int {
    return int(granary_task(get_building(id)).job)
}

[script_call]
function granary_task_food(id : int) : int {
    return int(granary_task(get_building(id)).resource)
}

[building(type=granary)]
struct Granary : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 4
            cost = (50, 70, 100, 200, 300)
            laborers = 20
            fire_risk = 0
            damage_risk = 5
            city_sound = "granary"
            overlay = Overlay.food_stocks
            labor_category = LaborCategory.infrastructure
            min_houses_coverage = 100
            info_sound = "Wavs/GRANARY1.wav"

            meta { text_id = 98; help_link = "message_building_granary" }
            flags { is_food = true; keeps_visitor_paths = true; perimeter_access = true }
            desirability { value = -8; step = 1; step_size = -2; radius = 4 }
            planner_update_rule { roads = true }

            animations {
                Anim preview { pack = Pack.general; id = 99 }
                Anim base { pack = Pack.general; id = 99 }
                Anim work { pack = Pack.spr_ambient; id = 47; max_frames = 23 }
                Anim resources { pack = Pack.general; id = 99; offset = 3 }
                Anim minimap { pack = Pack.general; id = 149; offset = 160 }
            }

            granary {
                begin_spot_pos = (110, -74)
                res_image_offsets = [(0, 0), (16, 9), (35, 18), (51, 26), (-16, 7), (1, 16), (20, 26), (37, 35)]
                min_workers_percent_for_accepting = 75
                min_workers_percent_for_getting = uint8(settings.workers_for_getting)
                max_capacty_stored = 3200
                allow_food_types = 4
            }
        }
    }

    function spawn_figure() {
        b.check_labor_problem()
        let road = b.road_access_tile()
        if (!road.valid) {
            return
        }
        let first_cart_out = has_store_cart(*b, BuildingSlot.service)
        let second_cart_out = has_store_cart(*b, BuildingSlot.cartpusher)
        if (!first_cart_out || !second_cart_out) {
            b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        }
        let task = granary_task(*b)
        if (task.job == StoreJob.nothing) {
            return
        }
        if (!first_cart_out) {
            send_store_cart(*b, BuildingSlot.service, road, task)
        } elif (task.job == StoreJob.getting_more && !second_cart_out) {
            send_store_cart(*b, BuildingSlot.cartpusher, road, task)
        }
    }
}

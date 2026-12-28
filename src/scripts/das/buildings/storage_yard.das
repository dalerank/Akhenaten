module storage_yard

require store_tasks

struct Config {
    workers_for_tasks : int = 50
    workshop_load : int = 100
    police_load : int = 50
    rooms : int = 8
    tile_offsets : int2[9] = fixed_array(int2(0, 0), int2(-30, 15), int2(30, 15), int2(0, 30), int2(-60, 30), int2(60, 30), int2(-30, 45), int2(30, 45), int2(0, 60))
    hut_tile_by_rotation : int[4] = fixed_array(0, 4, 8, 5)
    cover_offset : int2 = int2(-5, -45)
}

let settings = Config()

struct YardData {
    reserved : int
    weapon_requests : uint16[4]
}

struct Delivery {
    resource : Resource
    consumer : BuildingType
}

let zoo_feed = fixed_array(Delivery(resource = Resource.gamemeat, consumer = BuildingType.zoo),
    Delivery(resource = Resource.straw, consumer = BuildingType.zoo))
let scribe_supplies = fixed_array(Delivery(resource = Resource.papyrus, consumer = BuildingType.scribal_school),
    Delivery(resource = Resource.papyrus, consumer = BuildingType.library),
    Delivery(resource = Resource.papyrus, consumer = BuildingType.industry_office))

function get_goods_up(var yard : Building) : StoreTask {
    for (index in int(Resource.grain)..RESOURCES_MAX) {
        let resource = as_resource(index)
        if (!yard.is_getting(resource) || resource.is_stockpiled) {
            continue
        }
        let stored = yard.stock(resource)
        let ordered = yard.accepting_amount(resource)
        let lacking = ordered - stored
        if (lacking > 0 && yards_stored(resource) > stored && yard.getting_source(resource) != 0) {
            return StoreTask(job = goods_job(ordered, lacking), resource = resource, amount = lacking)
        }
    }
    return StoreTask()
}

function arm_police(var yard : Building) : StoreTask {
    let weapons = yard.stock(Resource.weapons)
    if (weapons <= 0 || !game_feature("gameplay_change_police_weapons")) {
        return StoreTask()
    }
    for (request in yard.data(type<YardData>).weapon_requests) {
        let station & = unsafe(get_building(int(request)))
        if (!station.valid || station.building_type != BuildingType.police_station) {
            request = uint16(0)
        } elif (int(station.road_network_id) == int(yard.road_network_id)) {
            return StoreTask(job = StoreJob.arming_police, resource = Resource.weapons,
                amount = min(settings.police_load, weapons), station_id = int(station.id))
        }
    }
    return StoreTask()
}

function deliver(var yard : Building; resource : Resource; consumer : BuildingType) : StoreTask {
    let available = yard.stock(resource)
    if (available <= 0 || resource.is_stockpiled || count_active_buildings(consumer) <= 0) {
        return StoreTask()
    }
    let shipment = Shipment(resource = resource, from = yard.tile, network = int(yard.road_network_id),
        entry_distance = int(yard.distance_from_entry))
    let target = shipment.to_consumer(consumer)
    if (target == 0) {
        return StoreTask()
    }
    let wanted = get_building(target).need_resource_amount(resource)
    return StoreTask(job = StoreJob.delivering, resource = resource, amount = min(available, wanted))
}

function deliver_first(var yard : Building; deliveries : Delivery[]) : StoreTask {
    for (delivery in deliveries) {
        let task = deliver(yard, delivery.resource, delivery.consumer)
        if (task.job != StoreJob.nothing) {
            return task
        }
    }
    return StoreTask()
}

function arm_recruits(var yard : Building) : StoreTask {
    if (!city_has_legions() && !game_feature("gameplay_recruiter_not_need_forts")) {
        return StoreTask()
    }
    let recruiter = first_building(BuildingType.recruiter)
    let chariots_first = (recruiter != null
        && recruiter.stored_resource(Resource.chariots) < recruiter.stored_resource(Resource.weapons))
    let weapons = Delivery(resource = Resource.weapons, consumer = BuildingType.recruiter)
    let chariots = Delivery(resource = Resource.chariots, consumer = BuildingType.recruiter)
    return deliver_first(yard, chariots_first ? fixed_array(chariots, weapons) : fixed_array(weapons, chariots))
}

function feed_zoo(var yard : Building) : StoreTask {
    return deliver_first(yard, zoo_feed)
}

function supply_workshops(var yard : Building) : StoreTask {
    var room = yard.next_part()
    while (room != null) {
        let goods = room.goods_in_room
        if (goods != Resource.none && !goods.is_stockpiled && workshops_need(goods, settings.workshop_load)) {
            return StoreTask(job = StoreJob.delivering, resource = goods, amount = settings.workshop_load)
        }
        room = room.next_part()
    }
    return StoreTask()
}

function supply_scribes(var yard : Building) : StoreTask {
    return deliver_first(yard, scribe_supplies)
}

function supply_senet_houses(var yard : Building) : StoreTask {
    return deliver(yard, Resource.beer, BuildingType.senet_house)
}

function supply_shipwrights(var yard : Building) : StoreTask {
    return deliver(yard, Resource.timber, BuildingType.shipwright)
}

function empty_goods(var yard : Building) : StoreTask {
    for (index in int(Resource.grain)..RESOURCES_MAX) {
        let resource = as_resource(index)
        if (yard.is_emptying(resource) && yard.stock(resource) > 0) {
            return StoreTask(job = StoreJob.emptying, resource = resource, amount = yard.stock(resource))
        }
    }
    return StoreTask()
}

function clear_rooms(var yard : Building) : StoreTask {
    if (!yard.empties_all) {
        return StoreTask()
    }
    var room = yard.next_part()
    while (room != null) {
        if (room.goods_in_room != Resource.none) {
            return StoreTask(job = StoreJob.delivering, resource = room.goods_in_room, amount = room.load_in_room)
        }
        room = room.next_part()
    }
    return StoreTask()
}

let yard_tasks = fixed_array(@@get_goods_up, @@arm_police, @@arm_recruits, @@feed_zoo, @@supply_workshops,
    @@supply_scribes, @@supply_senet_houses, @@supply_shipwrights, @@empty_goods, @@clear_rooms)

[building(type=storage_yard)]
struct StorageYard : BuildingBase {
    d : YardData?

    function config(var p : building_static_params) {
        p {
            building_size = 3
            cost = (14, 30, 50, 100, 150)
            laborers = 6
            fire_risk = 4
            damage_risk = 1
            city_sound = "storage_yard"
            labor_category = LaborCategory.industry_commerce
            min_houses_coverage = 100
            info_sound = "Wavs/warehouse1.wav"

            meta { text_id = 99; help_link = "message_building_storage_yard" }
            flags { is_industry = true; work_anim = true }
            desirability { value = -5; step = 2; step_size = 2; radius = 3 }

            animations {
                Anim preview { pack = Pack.general; id = 82 }
                Anim base { pack = Pack.general; id = 82 }
                Anim cover { pos = (-5, -42); pack = Pack.general; id = 82; offset = 17 }
                Anim work {
                    pos = (10, -10)
                    pack = Pack.spr_ambient
                    id = 51
                    offset = 1
                    max_frames = 14
                    duration = 3
                }
            }
        }
    }

    function next_task() : StoreTask {
        if (b.worker_percentage < settings.workers_for_tasks) {
            return StoreTask()
        }
        for (find_task in yard_tasks) {
            let task = invoke(find_task, *b)
            if (task.job != StoreJob.nothing) {
                return task
            }
        }
        return StoreTask()
    }

    function show_labor_problem_on_rooms() {
        var room = b.next_part()
        for (_ in range(settings.rooms)) {
            if (room == null) {
                return
            }
            room.show_on_problem_overlay = b.show_on_problem_overlay
            room = room.next_part()
        }
    }

    function send_weapons_to_police(var cart : Figure; station_id : int) {
        cart.set_destination(get_building(station_id).road_access)
        cart.set_destination_building(station_id)
        cart.advance_action(int(WarehouseCartAction.delivering_resource))
        for (request in d.weapon_requests) {
            if (int(request) == station_id) {
                request = uint16(0)
            }
        }
    }

    function spawn_figure() {
        b.check_labor_problem()
        if (!b.has_road_access || b.enemies_nearby()) {
            return
        }
        self.show_labor_problem_on_rooms()
        b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        let task = self.next_task()
        if (task.amount <= 0) {
            return
        }
        if (!b.has_figure(BuildingSlot.service)) {
            var cart = send_store_cart(*b, BuildingSlot.service, b.road_access, task)
            if (cart != null && task.job == StoreJob.arming_police) {
                self.send_weapons_to_police(*cart, task.station_id)
            }
        } elif (task.job == StoreJob.getting_more && !has_store_cart(*b, BuildingSlot.cartpusher)) {
            send_store_cart(*b, BuildingSlot.cartpusher, b.road_access, task)
        }
    }

    function hut_tile(p : PlannerPreview) : int {
        let rotation = (2 * p.global_rotation + camera_orientation()) % 8
        return rotation % 2 == 0 ? settings.hut_tile_by_rotation[rotation / 2] : 0
    }

    function ghost_preview(var p : PlannerPreview) {
        let base = building_params(BuildingType.storage_yard).first_image("base")
        let cover = building_params(BuildingType.storage_yard).first_image("cover")
        let space = building_params(BuildingType.storage_room).first_image("space_empty")
        let hut = self.hut_tile(p)
        for (i in range(9)) {
            let pixel = p.pixel + settings.tile_offsets[i]
            if (i == hut) {
                p.draw_ghost(pixel, base)
                p.draw_ghost_overlay(pixel + settings.cover_offset, cover)
            } else {
                p.draw_ghost(pixel, space)
            }
        }
    }
}

[building(type=storage_room)]
struct StorageRoom : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 1
            city_sound = "storage_yard"
            fire_proof = true

            flags { is_industry = true }

            animations {
                Anim space_empty { pack = Pack.general; id = 83 }
                Anim space_filled { pack = Pack.general; id = 84 }
            }
        }
    }
}

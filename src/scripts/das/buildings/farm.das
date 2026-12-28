module farm

require crops public
require building_base public
require building_config public

struct FarmConfig {
    ghost_offset : int2 = int2(-60, 30)
    floodplain_tiles : int2[9] = fixed_array(int2(60, 0), int2(90, 15), int2(120, 30), int2(30, 15), int2(60, 30), int2(90, 45), int2(0, 30), int2(30, 45), int2(60, 60))
    meadow_tiles : int2[5] = fixed_array(int2(0, 30), int2(30, 45), int2(60, 60), int2(90, 45), int2(120, 30))
    cycles_to_harvest_before_flood : int = 28
    meadow_harvest_days : int = 1
    meadow_harvest_days_with_retry : int = 2
    progress_per_unit : float = 2.5
    produce_progress_step : int = 20
    blessed_harvests : int = 2
    second_harvest_load : int = 100
    irrigated_soil_keeps : int = 50
    dry_soil_keeps : int = 20
    full_growth_malus : float = -100.0
}

struct FoodWarning {
    fertility_yield : double = 0.16lf
    fertility_scale : double = 99.0lf
    laborer_yield : double = 10.0lf
    produce_factor : int = 8
    min_produce : int = 800
    default_progress_max : int = 2000
    granary_gap : int = 50
    granaries_gap : int = 3200
    industrial_farms : BuildingType[3] = fixed_array(BuildingType.barley_farm, BuildingType.flax_farm, BuildingType.henna_farm)
}

let farm_settings = FarmConfig()
let food_warning = FoodWarning()

[config_table]
function farm_fields(var fields : farm_fields_t) {
    for (point in farm_settings.floodplain_tiles) {
        fields.floodplain.push(point)
    }
    for (point in farm_settings.meadow_tiles) {
        fields.meadow.push(point)
    }
}

function on_floodplain(farm : Building) : bool {
    return farm.is_farm && (farm.tile.terrain() & TERRAIN_FLOODPLAIN) != 0
}

[script_call]
function farm_next_harvest_month(bid : int) : int {
    return crop_of(get_building(bid)).next_harvest(city().month, game_day())
}

function expected_produce(farm : Building) : int {
    let ready = int(farm.farm().ready_production)
    var progress = ready > 0 ? ready : farm.progress
    if (!game_feature("gameplay_fix_farm_produce_quantity")) {
        progress = progress / farm_settings.produce_progress_step * farm_settings.produce_progress_step
    }
    let harvests = on_floodplain(farm) && osiris_blesses_harvest() ? farm_settings.blessed_harvests : 1
    return int(float(progress) / farm_settings.progress_per_unit * float(harvests))
}

[script_call]
function farm_expected_produce(bid : int) : int {
    return expected_produce(get_building(bid))
}

function deplete_soil_by_growth(farm : Building) {
    let malus = int(float(farm.progress) / float(farm.params().progress_max) * farm_settings.full_growth_malus)
    for (y in range(farm.size)) {
        for (x in range(farm.size)) {
            (farm.tile + int2(x, y)).set_soil_depletion(malus)
        }
    }
}

function deplete_soil_by_harvest(farm : Building) {
    let keeps = farm.tile.irrigated_for_farm() ? farm_settings.irrigated_soil_keeps : farm_settings.dry_soil_keeps
    for (y in range(farm.size)) {
        for (x in range(farm.size)) {
            let tile = farm.tile + int2(x, y)
            let fertility = max(1, tile.fertility() * keeps / 100)
            tile.set_soil_depletion(fertility - tile.full_fertility())
        }
    }
}

function deplete_soil(var farm : Building) {
    if (game_feature("gameplay_change_soil_depletion")) {
        deplete_soil_by_growth(farm)
    } else {
        deplete_soil_by_harvest(farm)
    }
    farm.update_farm_tiles()
}

[script_call]
function farm_deplete_soil(bid : int) {
    deplete_soil(unsafe(get_building(bid)))
}

function dismiss_laborer(var farm : Building) {
    if (farm.num_workers <= 0) {
        return
    }
    var field = farm.farm()
    field.labor_days_left = uint8(0)
    farm.num_workers = 0
    var laborer & = unsafe(get_figure(int(field.worker_id)))
    if (int(field.worker_id) != 0 && laborer.alive && laborer.figure_type == FigureType.laborer) {
        laborer.poof()
    }
    field.worker_id = uint16(0)
}

function ripe(farm : Building) : bool {
    if (on_floodplain(farm)) {
        return (city().floods_state == int(FloodState.imminent)
            && flood_cycle() >= flood_start_cycle() - farm_settings.cycles_to_harvest_before_flood)
    }
    let days = (
        game_feature("gameplay_change_farm_meadow_harvest_retry") ? farm_settings.meadow_harvest_days_with_retry
        : farm_settings.meadow_harvest_days
    )
    return crop_of(farm).ripe_in(city().month) && game_day() < days
}

function send_harvest(var farm : Building; resource : Resource; load : int; slot : BuildingSlot) : Figure? {
    farm.produced_resources(resource, load)
    return farm.create_cartpusher(resource, load, int(CartpusherAction.initial), slot)
}

function send_second_harvest(var farm : Building) {
    let resource = farm.output_resource_second
    if (resource == Resource.none || resource_is_mothballed(resource)) {
        return
    }
    var cart = send_harvest(farm, resource, farm_settings.second_harvest_load, BuildingSlot.cartpusher_2)
    cart.sender_building_id = farm.id
}

function harvest_floodplain(var farm : Building) {
    if (farm.progress <= 0) {
        return
    }
    var field = farm.farm()
    let by_fertility = game_feature("gameplay_change_farm_harvest_fertility")
    field.ready_production = uint16(by_fertility ? farm.progress * farm.tile.farm_fertility() / 100 : 0)
    if (osiris_blesses_harvest()) {
        osiris_blessing_used()
    }
    var cart = send_harvest(farm, farm.output_resource, expected_produce(farm), BuildingSlot.cartpusher)
    deplete_soil(farm)
    cart.sender_building_id = farm.id
    send_second_harvest(farm)
    farm.progress = 0
    field.ready_production = uint16(0)
    field.worker_id = uint16(0)
    field.work_camp_id = uint16(0)
    field.labor_state = LaborState.none
    field.labor_days_left = uint8(0)
    farm.num_workers = 0
}

function harvest_meadow(var farm : Building) {
    send_harvest(farm, farm.output_resource, expected_produce(farm), BuildingSlot.cartpusher)
    send_second_harvest(farm)
    farm.progress = 0
    farm.update_farm_tiles()
}

function harvest(var farm : Building) {
    if (!farm.has_road_access || farm.get_figure(BuildingSlot.cartpusher).figure_type == FigureType.cart_pusher) {
        return
    }
    if (on_floodplain(farm)) {
        harvest_floodplain(farm)
    } else {
        harvest_meadow(farm)
    }
}

[script_call]
function farm_harvest(bid : int) {
    harvest(unsafe(get_building(bid)))
}

function is_industrial(farm : Building) : bool {
    for (industrial in food_warning.industrial_farms) {
        if (industrial == farm.building_type) {
            return true
        }
    }
    return false
}

function food_before_flood(farm : Building) : int {
    let expected = max(1, int(double(farm.tile.farm_fertility()) * food_warning.fertility_yield
        * (1.0lf / food_warning.fertility_scale) * double(model_laborers(farm.building_type)) * food_warning.laborer_yield))
    let progress_max = farm.progress_max > 0 ? farm.progress_max : food_warning.default_progress_max
    let growth = calc_percentage(farm.progress, progress_max)
    let amount = max(food_warning.min_produce, (expected + growth) * food_warning.produce_factor)
    return osiris_blesses_harvest() ? amount + amount : amount
}

[script_call]
function farm_food_warning() : int {
    var produced = 0
    var free_space = 0
    each_building($(var place : Building) {
        if (place.building_type == BuildingType.granary || place.building_type == BuildingType.granary_up) {
            free_space += place.granary_space()
        } elif (on_floodplain(place) && !is_industrial(place)) {
            produced += food_before_flood(place)
        }
    })
    let gap = produced - free_space
    if (gap > food_warning.granaries_gap) {
        send_city_warning("#build_granaries")
        return 2
    }
    if (gap > food_warning.granary_gap) {
        send_city_warning("#build_granary")
        return 1
    }
    return 0
}

struct Farm : BuildingBase {
    function farm_config(var p : building_static_params; crop : Crop) {
        p {
            building_size = 3
            cost = (8, 10, 15, 20, 50)
            laborers = 10
            fire_risk = 0
            damage_risk = 0
            fire_proof = true
            damage_proof = true
            labor_category = LaborCategory.food_production
            progress_max = 2000
            city_sound = crop.city_sound
            info_sound = crop.info_sound

            meta { help_link = crop.help_link }
            flags { is_farm = true; is_industry = true; is_food = true }
            desirability { value = -2; step = 1; step_size = 1; radius = 2 }
            output { resource = crop.resource; resource_second = crop.second_resource }
            needs { meadow = true }

            animations {
                Anim preview { pack = Pack.general; id = 37 }
                Anim farm_house { pack = Pack.general; id = 225 }
                Anim crops { pack = Pack.general; id = 100; offset = crop.picture }
                Anim tiling { pack = Pack.spr_main; id = 118; max_frames = 12; duration = 2 }
                Anim seeding { pack = Pack.spr_main; id = 119; max_frames = 12; duration = 2 }
                Anim harvesting { pack = Pack.spr_main; id = 120; max_frames = 12; duration = 2 }
                Anim minimap { pack = Pack.general; id = 149; offset = 160 }
            }
        }
    }

    function on_create(orientation : int) {
        b.progress_max = int(b.params().progress_max)
        b.farm().is_floodplain = on_floodplain(*b)
    }

    function update_count() {
        super.update_count()
        count_industry(b.output_resource, b.num_workers > 0)
    }

    function update_month() {
        super.update_month()
        let worker & = unsafe(get_figure(int(b.farm().worker_id)))
        if (worker.figure_type != FigureType.laborer || int(worker.destination_building_id) != int(b.id)) {
            b.farm().worker_id = uint16(0)
        }
    }

    function spawn_figure() {
        if (!on_floodplain(*b)) {
            if (!b.has_road_access) {
                return
            }
            b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        }
        if (ripe(*b)) {
            harvest(*b)
        }
    }

    function draw_crops(var p : PlannerPreview; pixel : int2; flooded_land : bool) {
        let crops = building_params(p.building_type).first_image("crops")
        if (flooded_land) {
            for (point in farm_settings.floodplain_tiles) {
                p.draw_from_below(pixel + point, crops)
            }
        } else {
            for (point in farm_settings.meadow_tiles) {
                p.draw_from_below(pixel + point, crops)
            }
        }
    }

    function ghost_preview(var p : PlannerPreview) {
        let pixel = p.pixel + farm_settings.ghost_offset
        let flooded_land = (p.tile.terrain() & TERRAIN_FLOODPLAIN) != 0
        p.draw_ghost(pixel, p.tile.farm_image(p.building_type))
        self.draw_crops(p, pixel, flooded_land)
    }
}

struct FloodplainFarm : Farm {
    function floodplain_config(var p : building_static_params; crop : Crop) {
        self.farm_config(p, crop)
        p {
            animations {
                Anim base { pack = Pack.general; id = 37 }
                Anim work { pack = Pack.general; id = 37; offset = 1; max_frames = 12 }
                Anim farmland { pack = Pack.general; id = 37 }
            }
        }
    }
}

struct MeadowFarm : Farm {
    function meadow_config(var p : building_static_params; crop : Crop) {
        self.farm_config(p, crop)
        p {
            meta { text_id = 112 }

            animations {
                Anim base { pack = Pack.general; id = 225 }
                Anim work { pack = Pack.general; id = 225; max_frames = 1 }
                Anim farmland { pack = Pack.general; id = 225; offset = 1 }
                Anim farmland_watered { pack = Pack.general; id = 225 }
            }
        }
    }
}

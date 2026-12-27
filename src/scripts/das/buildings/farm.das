module farm

require building_base public
require building_config public

struct Config {
    ghost_offset : int2 = int2(-60, 30)
    floodplain_tiles : int2[9] = fixed_array(int2(60, 0), int2(90, 15), int2(120, 30), int2(30, 15), int2(60, 30), int2(90, 45), int2(0, 30), int2(30, 45), int2(60, 60))
    meadow_tiles : int2[5] = fixed_array(int2(0, 30), int2(30, 45), int2(60, 60), int2(90, 45), int2(120, 30))
}

let settings = Config()

struct Crop {
    resource : Resource
    second_resource : Resource = Resource.none
    picture : int
    harvest : Month
    late_harvest : Month = Month.count
    city_sound : string
    info_sound : string
    help_link : string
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

            farm { month_harvest.push(crop.harvest) }
        }
        if (crop.late_harvest != Month.count) {
            p.farm().month_harvest.push(crop.late_harvest)
        }
    }

    function draw_crops(var p : PlannerPreview; pixel : int2; on_floodplain : bool) {
        let crops = building_params(p.building_type).first_image("crops")
        if (on_floodplain) {
            for (point in settings.floodplain_tiles) {
                p.draw_from_below(pixel + point, crops)
            }
        } else {
            for (point in settings.meadow_tiles) {
                p.draw_from_below(pixel + point, crops)
            }
        }
    }

    function ghost_preview(var p : PlannerPreview) {
        let pixel = p.pixel + settings.ghost_offset
        let on_floodplain = (p.tile.terrain() & TERRAIN_FLOODPLAIN) != 0
        p.draw_ghost(pixel, p.tile.farm_image(p.building_type))
        self.draw_crops(p, pixel, on_floodplain)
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
        for (point in settings.floodplain_tiles) {
            p.farm().tile_offsets.push(point)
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
        for (point in settings.meadow_tiles) {
            p.farm().tile_offsets.push(point)
        }
    }
}

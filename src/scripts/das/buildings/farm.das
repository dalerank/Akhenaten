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
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 37)
            animations.farm_house = Anim(pack = Pack.general, id = 225)
            animations.crops = Anim(pack = Pack.general, id = 100, offset = crop.picture)
            animations.tiling = Anim(pack = Pack.spr_main, id = 118, max_frames = 12, duration = 2)
            animations.seeding = Anim(pack = Pack.spr_main, id = 119, max_frames = 12, duration = 2)
            animations.harvesting = Anim(pack = Pack.spr_main, id = 120, max_frames = 12, duration = 2)
            animations.minimap = Anim(pack = Pack.general, id = 149, offset = 160)
            output.resource = crop.resource
            output.resource_second = crop.second_resource
            city_sound = crop.city_sound
            info_sound = crop.info_sound
            meta.help_link = crop.help_link
            labor_category = LaborCategory.food_production
            building_size = 3
            progress_max = 2000
            fire_proof = true
            damage_proof = true
            needs.meadow = true
            cost.set(8, 10, 15, 20, 50)
            desirability.value.set(-2)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(2)
            laborers.set(10)
            fire_risk.set(0)
            damage_risk.set(0)
            flags.is_farm = true
            flags.is_industry = true
            flags.is_food = true
        }
        with (p.farm()) {
            month_harvest.push(crop.harvest)
            if (crop.late_harvest != Month.count) {
                month_harvest.push(crop.late_harvest)
            }
        }
    }

    function ground_image(p : PlannerPreview; on_floodplain : bool) : int {
        if (on_floodplain) {
            let fertility_look = clamp(p.tile.farm_fertility() / 12, 0, 7)
            return building_params(p.building_type).first_image("farmland") + fertility_look
        }
        return building_params(p.building_type).first_image("farm_house")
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
        p.draw_ghost(pixel, self.ground_image(p, on_floodplain))
        self.draw_crops(p, pixel, on_floodplain)
    }
}

struct FloodplainFarm : Farm {
    function floodplain_config(var p : building_static_params; crop : Crop) {
        self.farm_config(p, crop)
        with (p) {
            animations.base = Anim(pack = Pack.general, id = 37)
            animations.work = Anim(pack = Pack.general, id = 37, offset = 1, max_frames = 12)
            animations.farmland = Anim(pack = Pack.general, id = 37)
        }
        for (point in settings.floodplain_tiles) {
            p.farm().tile_offsets.push(point)
        }
    }
}

struct MeadowFarm : Farm {
    function meadow_config(var p : building_static_params; crop : Crop) {
        self.farm_config(p, crop)
        with (p) {
            animations.base = Anim(pack = Pack.general, id = 225)
            animations.work = Anim(pack = Pack.general, id = 225, max_frames = 1)
            animations.farmland = Anim(pack = Pack.general, id = 225, offset = 1)
            animations.farmland_watered = Anim(pack = Pack.general, id = 225)
            meta.text_id = 112
        }
        for (point in settings.meadow_tiles) {
            p.farm().tile_offsets.push(point)
        }
    }
}

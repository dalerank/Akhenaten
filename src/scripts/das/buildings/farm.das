module farm

require building_base public
require building_config public

struct Config {
    required_fertile_tiles : int = 4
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

    function footprint_size(p : PlannerPreview) : int {
        let size = int(building_params(p.building_type).building_size)
        return size * size
    }

    function is_occupied(tile : Tile) : bool {
        return tile.has_building() || tile.has_figure()
    }

    function is_fertile(tile : Tile) : bool {
        return tile.terrain_is(TERRAIN_MEADOW | TERRAIN_FLOODPLAIN)
    }

    function occupied_tiles(p : PlannerPreview; origin : Tile) : int {
        var count = 0
        for (i in range(self.footprint_size(p))) {
            count += self.is_occupied(p.footprint_tile(origin, i)) ? 1 : 0
        }
        return count
    }

    function fertile_tiles(p : PlannerPreview; origin : Tile) : int {
        var count = 0
        for (i in range(self.footprint_size(p))) {
            count += self.is_fertile(p.footprint_tile(origin, i)) ? 1 : 0
        }
        return count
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
        let occupied = self.occupied_tiles(p, p.tile) > 0
        if (occupied || self.fertile_tiles(p, p.tile) < settings.required_fertile_tiles) {
            for (i in range(self.footprint_size(p))) {
                let tile = p.footprint_tile(p.tile, i)
                p.draw_flat_tile(tile, occupied ? self.is_occupied(tile) : !self.is_fertile(tile))
            }
            return
        }
        let pixel = p.pixel + settings.ghost_offset
        let on_floodplain = p.tile.terrain_is(TERRAIN_FLOODPLAIN)
        p.draw_ghost(pixel, self.ground_image(p, on_floodplain))
        self.draw_crops(p, pixel, on_floodplain)
    }

    function refuse(var p : PlannerPreview; reason : string) {
        p.set_warning(reason)
        p.state = CAN_NOT_PLACE
    }

    function finalize_check(var p : PlannerPreview) {
        if (self.occupied_tiles(p, p.start) > 0) {
            self.refuse(p, "Some tiles blocked")
        } elif (self.fertile_tiles(p, p.start) < settings.required_fertile_tiles) {
            self.refuse(p, "Need more meadow tiles")
        }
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

    function update_graphic() {
        b.base_update_graphic()
        let progress = int(b.progress)
        if (progress < 100) {
            b.set_farm_worker(-1, int2(1, 1))
        } elif (progress < 400) {
            b.set_farm_worker(int(FarmWorkerState.tiling), int2(0, 1))
        } elif (progress < 800) {
            b.set_farm_worker(int(FarmWorkerState.seeding), int2(1, 2))
        } elif (progress < 1200) {
            b.set_farm_worker(int(FarmWorkerState.harvesting), int2(2, 2))
        } elif (progress < 1600) {
            b.set_farm_worker(int(FarmWorkerState.harvesting), int2(2, 1))
        } else {
            b.set_farm_worker(int(FarmWorkerState.harvesting), int2(2, 0))
        }
    }
}

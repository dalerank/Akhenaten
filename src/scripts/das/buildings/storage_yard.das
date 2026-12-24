module storage_yard

require building_base
require building_config

struct Config {
    tile_offsets : int2[9] = fixed_array(int2(0, 0), int2(-30, 15), int2(30, 15), int2(0, 30), int2(-60, 30), int2(60, 30), int2(-30, 45), int2(30, 45), int2(0, 60))
    hut_tile_by_rotation : int[4] = fixed_array(0, 4, 8, 5)
    cover_offset : int2 = int2(-5, -45)
}

let settings = Config()

[building(type=storage_yard)]
struct StorageYard : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 82)
            animations.base = Anim(pack = Pack.general, id = 82)
            animations.cover = Anim(pos = int2(-5, -42), pack = Pack.general, id = 82, offset = 17)
            animations.work = Anim(pos = int2(10, -10), pack = Pack.spr_ambient, id = 51, offset = 1, max_frames = 14, duration = 3)
            city_sound = "storage_yard"
            labor_category = LaborCategory.industry_commerce
            min_houses_coverage = 100
            meta.text_id = 99
            meta.help_link = "message_building_storage_yard"
            info_sound = "Wavs/warehouse1.wav"
            building_size = 3
            cost.set(14, 30, 50, 100, 150)
            desirability.value.set(-5)
            desirability.step.set(2)
            desirability.step_size.set(2)
            desirability.radius.set(3)
            laborers.set(6)
            fire_risk.set(4)
            damage_risk.set(1)
            flags.is_industry = true
            flags.work_anim = true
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
        with (p) {
            animations.space_empty = Anim(pack = Pack.general, id = 83)
            animations.space_filled = Anim(pack = Pack.general, id = 84)
            city_sound = "storage_yard"
            building_size = 1
            fire_proof = true
            flags.is_industry = true
        }
    }
}

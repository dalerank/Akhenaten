module forts

require building_base
require building_config
require ghost_tiles

struct Config {
    fort_view_offset : int2[4] = fixed_array(int2(-55, 20), int2(-55, -35), int2(-55, -35), int2(-60, -40))
    ground_view_offset : int2[4] = fixed_array(int2(35, 65), int2(5, -70), int2(-200, -55), int2(-180, 46))
    ground_tile_offset : int2[16] = fixed_array(
        int2(3, -1), int2(4, -1), int2(4, 0), int2(3, 0),
        int2(-1, -4), int2(0, -4), int2(0, -3), int2(-1, -3),
        int2(-4, 0), int2(-3, 0), int2(-3, 1), int2(-4, 1),
        int2(0, 3), int2(1, 3), int2(1, 4), int2(0, 4)
    )
}

let settings = Config()

struct MilitarySite : BuildingBase {
    function military_config(var p : building_static_params) {
        with (p) {
            labor_category = LaborCategory.military
            fire_proof = true
            damage_proof = true
            desirability.value.set(-20)
            desirability.step.set(2)
            desirability.step_size.set(2)
            desirability.radius.set(6)
            flags.is_fort = true
            flags.is_military = true
        }
    }
}

struct Fort : MilitarySite {
    function fort_config(var p : building_static_params; picture : int) {
        self.military_config(p)
        with (p) {
            animations.base = Anim(pack = Pack.general, id = 66)
            animations.ground = Anim(pack = Pack.general, id = 66, offset = 1)
            animations.picture = Anim(pos = int2(93, -21), pack = Pack.general, id = 66, offset = picture)
            building_size = 3
            meta.text_id = 89
            meta.help_link = "message_fort_and_company"
        }
    }

    function rotation(p : PlannerPreview) : int {
        return game_feature("gameplay_change_fort_rotation") ? p.global_rotation : 0
    }

    function ground_tile(p : PlannerPreview) : Tile {
        let offset = settings.ground_tile_offset[self.rotation(p) * 4 + camera_orientation() / 2]
        return Tile(p.tile.x + offset.x, p.tile.y + offset.y)
    }

    function ground_size() : int {
        return building_params(BuildingType.fort_ground).building_size
    }

    function no_more_forts() : bool {
        return city().num_forts >= city().max_forts
    }

    function check_site(var p : PlannerPreview) {
        if (p.state != CAN_PLACE) {
            return
        }
        if (self.ground_tile(p).is_footprint_blocked(self.ground_size(), TERRAIN_ALL)) {
            p.set_warning("#must_build_on_cleared_land")
            p.state = CAN_NOT_PLACE
        } elif (self.no_more_forts()) {
            p.set_warning("#army_has_full_complement_of_forts")
            p.state = CAN_NOT_PLACE
        }
    }

    function can_place(var p : PlannerPreview) {
        self.check_site(p)
    }

    function finalize_check(var p : PlannerPreview) {
        self.check_site(p)
    }

    function draw_ghost(var p : PlannerPreview) {
        let fort_size = building_params(p.building_type).building_size
        let ground = self.ground_tile(p)
        let fully_blocked = self.no_more_forts() || is_out_of_money()
        if (fully_blocked || p.tile.is_footprint_blocked(fort_size, TERRAIN_ALL) || ground.is_footprint_blocked(self.ground_size(), TERRAIN_ALL)) {
            p.draw_footprint(p.tile, fort_size, TERRAIN_ALL, fully_blocked)
            p.draw_footprint(ground, self.ground_size(), TERRAIN_ALL, fully_blocked)
            return
        }

        let view = (2 * self.rotation(p) + camera_orientation()) % 8 / 2
        let fort_pixel = p.pixel + settings.fort_view_offset[view]
        let ground_pixel = p.pixel + settings.ground_view_offset[view]
        let fort_image = building_params(p.building_type).first_image("base")
        let ground_image = building_params(p.building_type).first_image("ground")
        if (view == 0 || view == 3) {
            p.draw_ghost(fort_pixel, fort_image)
            p.draw_ghost(ground_pixel, ground_image)
        } else {
            p.draw_ghost(ground_pixel, ground_image)
            p.draw_ghost(fort_pixel, fort_image)
        }
    }

    function ghost_preview(var p : PlannerPreview) {
        self.draw_ghost(p)
    }

    function ghost_blocked(var p : PlannerPreview) {
        self.draw_ghost(p)
    }
}

[building(type=fort_charioteers)]
struct FortCharioteers : Fort {
    function config(var p : building_static_params) {
        self.fort_config(p, 3)
        with (p) {
            info_sound = "Wavs/f_chariot.wav"
            cost.set(500, 800, 1000, 1200, 1500)
        }
    }
}

[building(type=fort_infantry)]
struct FortInfantry : Fort {
    function config(var p : building_static_params) {
        self.fort_config(p, 4)
        with (p) {
            info_sound = "Wavs/f_infantry.wav"
            cost.set(200, 800, 1000, 1200, 1500)
        }
    }
}

[building(type=fort_archers)]
struct FortArchers : Fort {
    function config(var p : building_static_params) {
        self.fort_config(p, 2)
        with (p) {
            info_sound = "Wavs/F_ARCHER.WAV"
            cost.set(200, 800, 1000, 1200, 1500)
        }
    }
}

[building(type=fort_ground)]
struct FortGround : MilitarySite {
    function config(var p : building_static_params) {
        self.military_config(p)
        with (p) {
            building_size = 4
            fire_risk.set(0)
            damage_risk.set(0)
        }
    }
}

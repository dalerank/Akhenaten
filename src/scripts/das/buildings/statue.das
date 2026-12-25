module statue

require building_base public
require building_config public

struct Config {
    edge_margin : int = 3
    og_looks : int = 4
}

let settings = Config()

struct Statue : BuildingBase {
    function statue_config(var p : building_static_params) {
        with (p) {
            city_sound = "statue"
            meta.text_id = 80
            meta.help_link = "message_building_garden_plaze_statue"
            info_sound = "Wavs/STATUE1.WAV"
            flags.is_statue = true
            flags.is_beautification = true
            flags.allow_rotate = true
            flags.auto_cycle_variant = true
            flags.no_road_access = true
        }
    }

    function og_variants() : bool {
        return !game_feature("gameplay_change_statue_variants")
    }

    function next_og_look(var p : PlannerPreview) {
        let looks = settings.og_looks
        let look = (p.global_rotation * looks + p.building_variant % looks + 1) % (looks * 4)
        p.custom_variant = look % looks
        p.global_rotation = look / looks
    }

    function setup_preview_graphics(var p : PlannerPreview) {
        p.set_tiles(statue_image(p.building_type, p.relative_orientation, p.building_variant),
            building_params(p.building_type).building_size)
    }

    function setup_building_variant(var p : PlannerPreview) {
        p.custom_variant = self.og_variants() ? p.building_variant % settings.og_looks : crt_random(statue_variants(p.building_type))
    }

    function next_building_variant(var p : PlannerPreview) {
        if (self.og_variants()) {
            self.next_og_look(p)
            return
        }
        let count = statue_variants(p.building_type)
        if (p.current_variant < 0) {
            p.custom_variant = 0
        } else {
            p.custom_variant = count == 0 ? p.current_variant : (p.current_variant + 1) % count
        }
    }

    function update_relative_orientation(var p : PlannerPreview) {
        p.relative_orientation = (p.global_rotation + 1) % 4
    }

    function update_building_variant(var p : PlannerPreview) {
        p.building_variant = p.custom_variant
    }

    function ghost_allow_tile(var p : PlannerPreview) {
        p.allow = p.allow && (p.tile.terrain() & TERRAIN_FLOODPLAIN) == 0
        if (p.allow && !editor_is_active()) {
            let size = map_size()
            let margin = settings.edge_margin
            p.allow = p.tile.x >= margin && p.tile.y >= margin && p.tile.x < size.x - margin && p.tile.y < size.y - margin
        }
    }
}

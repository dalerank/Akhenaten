module well

require building_base
require building_config

struct Config {
    range_radius : int = 2
    moisture_per_radius : int = 40
    radius_max : int = 4
    fancy_desirability : int = 30
    unnecessary_range_check : int = 2
}

let settings = Config()

[building(type=well)]
struct Well : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 1
            cost = (1, 2, 5, 10, 20)
            laborers = 0
            fire_risk = 0
            damage_risk = 0
            fire_proof = true
            info_sound = "Wavs/WELL.WAV"
            city_sound = "well"
            labor_category = LaborCategory.water_health

            meta { text_id = 109; help_link = "message_building_well" }
            flags { no_road_access = true }
            desirability { value = 1; step = 1; step_size = -1; radius = 1 }
            needs { groundwater = true }

            animations {
                Anim preview { pack = Pack.general; id = 23; max_frames = 1 }
                Anim base { pack = Pack.general; id = 23; max_frames = 1 }
                Anim base_work { pos = (26, 12); pack = Pack.general; id = 23; offset = 1; max_frames = 1 }
                Anim fancy { pack = Pack.general; id = 23; offset = 2; max_frames = 1 }
                Anim fancy_work { pos = (28, 14); pack = Pack.general; id = 23; offset = 3; max_frames = 1 }
                Anim minimap { pack = Pack.general; id = 151 }
            }
        }
    }

    function water_radius() : int {
        if (game_feature("gameplay_change_well_radius_depends_moisture")) {
            return clamp(b.tile.moisture() / settings.moisture_per_radius, 1, settings.radius_max)
        }
        return settings.range_radius
    }

    function update_day() {
        b.base_update_day()
        b.tile.add_terrain_in_radius(1, self.water_radius(), TERRAIN_FOUNTAIN_RANGE)
    }

    function update_animation() {
        b.base_update_animation()
        b.play_animation = b.is_well_needed(settings.unnecessary_range_check)
    }

    function update_graphic() {
        b.base_update_graphic()
        b.set_animation(!b.play_animation ? "none" : b.is_fancy ? "fancy_work" : "base_work")
    }

    function update_month() {
        b.base_update_month()
        let fancy = b.tile.desirability() >= settings.fancy_desirability
        b.set_flag(BuildingFlag.fancy, fancy)
        b.set_tiles_image(fancy ? "fancy" : "base")
    }

    function ghost_preview(var p : PlannerPreview) {
        if (game_feature("gameui_show_water_structure_range")) {
            p.draw_range(p.tile, 1, settings.range_radius)
        }
        p.draw_ghost(p.pixel, building_params(BuildingType.well).first_image("preview"))
    }
}

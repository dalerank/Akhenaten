module mansions

require building_base
require building_config
require building_data
require mansion_savings

struct Config {
    governor_spawn_delay : int = 32
    governor_min_wait : int = 10
    road_radius : int = 2
}

let settings = Config()

struct Mansion : BuildingBase {
    d : MansionData?

    function saved_bytes() : int {
        return typeinfo sizeof(type<MansionData>)
    }

    function mansion_config(var p : building_static_params) {
        p {
            city_sound = "mansion"
            labor_category = LaborCategory.none

            flags { is_administration = true; draw_normal_anim = true }
            needs { groundwater = true }
            planner_update_rule { unique_building = true }
        }
    }

    function on_place(orientation, style : int) {
        b.base_on_place(orientation, style)
        b.track_building(false)
        d.personal_savings = 0
        share_mansion_savings()
    }

    function on_post_load() {
        b.base_on_post_load()
        b.track_building(true)
        share_mansion_savings()
    }

    function on_before_collapse() {
        let stolen = mansion_enemy_theft_percent() * kingdom().personal_savings / 100
        if (b.destroy_reason == DestroyReason.enemy && stolen > 0) {
            lose_savings(stolen)
            share_mansion_savings()
            send_city_warning("#thief_stole_savings")
        }
        b.base_on_before_collapse()
    }

    function update_count() {
        b.track_building(b.has_road_access)
    }

    function update_animation() {
        b.play_animation = true
    }

    function update_graphic() {
        b.set_animation("work")
    }

    function spawn_figure() {
        if (!b.has_road_access || b.has_figure(BuildingSlot.governor)) {
            return
        }
        b.figure_spawn_delay = b.figure_spawn_delay + 1
        if (b.figure_spawn_delay <= settings.governor_spawn_delay) {
            return
        }
        b.figure_spawn_delay = 0
        let road = b.road_access.valid ? b.road_access : b.closest_road(settings.road_radius)
        if (!road.valid) {
            return
        }
        var governor = figure_create(FigureType.governor, road, DIR_BOTTOM_LEFT)
        governor.set_home(*b)
        governor.wait_ticks = int16(settings.governor_min_wait + (int(b.map_random_7bit) & 0xf))
        b.fill_slot(BuildingSlot.governor, *governor)
    }
}

[building(type=personal_mansion)]
struct PersonalMansion : Mansion {
    function config(var p : building_static_params) {
        self.mansion_config(p)
        p {
            building_size = 3
            cost = (30, 50, 100, 200, 400)
            laborers = 0
            fire_risk = 4
            damage_risk = 1
            info_sound = "Wavs/GOV_MAN1.WAV"

            meta { text_id = 103; help_link = "message_building_mansion" }
            desirability { value = 12; step = 2; step_size = -2; radius = 4 }

            animations {
                Anim preview { pack = Pack.general; id = 85 }
                Anim base { pack = Pack.general; id = 85 }
                Anim work { pos = (30, -70); pack = Pack.general; id = 85; offset = 1; max_frames = 12; duration = 3 }
            }
        }
    }
}

[building(type=family_mansion)]
struct FamilyMansion : Mansion {
    function config(var p : building_static_params) {
        self.mansion_config(p)
        p {
            building_size = 4
            cost = (80, 120, 150, 200, 300)
            laborers = 0
            fire_risk = 4
            damage_risk = 1
            info_sound = "Wavs/GOV_MAN2.WAV"

            meta { text_id = 103; help_link = "message_building_mansion" }
            desirability { value = 20; step = 2; step_size = -3; radius = 5 }

            animations {
                Anim preview { pack = Pack.general; id = 86 }
                Anim base { pack = Pack.general; id = 86 }
                Anim work { pos = (46, -63); pack = Pack.general; id = 86; offset = 1; max_frames = 12; duration = 3 }
            }
        }
    }
}

[building(type=dynasty_mansion)]
struct DynastyMansion : Mansion {
    function config(var p : building_static_params) {
        self.mansion_config(p)
        p {
            building_size = 5
            cost = (140, 200, 300, 400, 500)
            laborers = 0
            fire_risk = 4
            damage_risk = 1
            info_sound = "Wavs/GOV_MAN3.WAV"

            desirability { value = 28; step = 2; step_size = -4; radius = 6 }

            animations {
                Anim preview { pack = Pack.general; id = 87 }
                Anim base { pack = Pack.general; id = 87 }
                Anim work { pos = (49, -64); pack = Pack.general; id = 87; offset = 1; max_frames = 12; duration = 3 }
            }
        }
    }
}

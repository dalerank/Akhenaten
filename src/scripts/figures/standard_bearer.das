module standard_bearer

require figure_config

struct StandardFlag {
    soldier : FigureType
    animation : string
}

let standard_flags = fixed_array(
    StandardFlag(soldier = FigureType.archer, animation = "flag_archers"),
    StandardFlag(soldier = FigureType.infantry, animation = "flag_infantry"),
    StandardFlag(soldier = FigureType.fcharioteer, animation = "flag_chariots")
)

function flag_of(soldier : FigureType) : string {
    for (flag in standard_flags) {
        if (flag.soldier == soldier) {
            return flag.animation
        }
    }
    return standard_flags[0].animation
}

function wave_flag(var bearer : Figure) {
    let legion & = unsafe(get_formation(int(bearer.formation_id)))
    bearer.set_animation(flag_of(legion.figure_type))
}

[figure(type=standard_bearer)]
struct StandardBearer : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            is_soldier = true
            category = FigureCategory.inactive
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 45; max_frames = 12 }
                Anim pole { pack = Pack.general; id = 54; max_frames = 21 }
                Anim flag_infantry { pack = Pack.general; id = 126; max_frames = 9; duration = 6 }
                Anim flag_archers { pack = Pack.general; id = 126; offset = 10; max_frames = 9; duration = 6 }
                Anim flag_chariots { pack = Pack.general; id = 126; offset = 20; max_frames = 9; duration = 6 }
                Anim sign { pack = Pack.general; id = 3 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.standard_bearer) }
            }
        }
    }

    function post_load() {
        f.default_post_load()
        wave_flag(*f)
    }

    function action() {
        let legion & = unsafe(get_formation(int(f.formation_id)))
        f.wait_ticks = int16(0)
        f.stand_in_center(legion.standing_tile)
    }

    function animation() {
        wave_flag(*f)
    }

    function image() {
        f.main_image_id = uint16(f.animation_image())
    }
}

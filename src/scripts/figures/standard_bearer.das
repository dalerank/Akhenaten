module standard_bearer

require figure_config

struct StandardFlag {
    soldier : FigureType
    waving : string
    halted : string
}

let standard_flags = fixed_array(
    StandardFlag(soldier = FigureType.archer, waving = "flag_archers", halted = "halted_archers"),
    StandardFlag(soldier = FigureType.infantry, waving = "flag_infantry", halted = "halted_infantry"),
    StandardFlag(soldier = FigureType.fcharioteer, waving = "flag_chariots", halted = "halted_chariots")
)

function flag_of(legion : Formation) : string {
    for (flag in standard_flags) {
        if (flag.soldier == legion.figure_type) {
            return legion.is_halted ? flag.halted : flag.waving
        }
    }
    return standard_flags[0].waving
}

function wave_flag(var bearer : Figure) {
    let legion & = unsafe(get_formation(int(bearer.formation_id)))
    bearer.set_animation(flag_of(legion))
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
                Anim training { pack = Pack.general; id = 224; max_frames = 21 }
                Anim emblem { pack = Pack.general; id = 127 }
                Anim flag_infantry { pack = Pack.general; id = 126; max_frames = 8; duration = 2 }
                Anim flag_archers { pack = Pack.general; id = 126; offset = 9; max_frames = 8; duration = 2 }
                Anim flag_chariots { pack = Pack.general; id = 126; offset = 18; max_frames = 8; duration = 2 }
                Anim halted_infantry { pack = Pack.general; id = 126; offset = 8; max_frames = 1 }
                Anim halted_archers { pack = Pack.general; id = 126; offset = 17; max_frames = 1 }
                Anim halted_chariots { pack = Pack.general; id = 126; offset = 26; max_frames = 1 }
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

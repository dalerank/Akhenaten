module academy_scriber_walker

require service_walker
require scriber_walker
require figure_config

[figure(type=academy_scriber)]
struct AcademyScriberWalker : ScriberWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.scribal_school
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384

            animations {
                Anim walk { pack = Pack.spr_main; id = 199; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 200; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 29 }
            }

            sounds {
                Sound scriber_these_festivals { file = "scribe_e01.wav"; text = "#scriber_these_festivals" }
                Sound scriber_plague_could_break_out { file = "scribe_g01.wav"; text = "#scriber_plague_could_break_out" }
                Sound scriber_no_food_in_city { file = "scribe_g02.wav"; text = "#scriber_no_food_in_city" }
                Sound scriber_defenses_are_weak { file = "scribe_g03.wav"; text = "#scriber_defenses_are_weak" }
                Sound scriber_need_more_workers { file = "scribe_g04.wav"; text = "#scriber_need_more_workers" }
                Sound scriber_gods_are_angry { file = "scribe_g05.wav"; text = "#scriber_gods_are_angry" }
                Sound scriber_reputation_is_low { file = "scribe_g06.wav"; text = "#scriber_reputation_is_low" }
                Sound scriber_high_unemployment { file = "scribe_g07.wav"; text = "#scriber_high_unemployment" }
                Sound scriber_low_entertainment { file = "scribe_g08.wav"; text = "#scriber_low_entertainment" }
                Sound scriber_city_is_ok { file = "scribe_g09.wav"; text = "#scriber_city_is_ok" }
                Sound scriber_city_is_amazing { file = "scribe_g10.wav"; text = "#scriber_city_is_amazing" }
            }
        }
    }
}

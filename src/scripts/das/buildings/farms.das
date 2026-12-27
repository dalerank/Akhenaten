module farms

require farm

let grain = Crop(
    resource = Resource.grain,
    second_resource = Resource.straw,
    picture = 12,
    harvest = Month.january,
    late_harvest = Month.may,
    city_sound = "grain_farm",
    info_sound = "Wavs/farm1.wav",
    help_link = "message_building_grain_farm"
)

let lettuce = Crop(
    resource = Resource.lettuce,
    picture = 18,
    harvest = Month.april,
    city_sound = "lettuce_farm",
    info_sound = "Wavs/lettucefarm.wav",
    help_link = "message_building_fruit_vegetables_farm"
)

let chickpeas = Crop(
    resource = Resource.chickpeas,
    picture = 30,
    harvest = Month.april,
    city_sound = "chickfarm",
    info_sound = "Wavs/chickfarm.wav",
    help_link = "message_building_fruit_vegetables_farm"
)

let pomegranates = Crop(
    resource = Resource.pomegranates,
    picture = 24,
    harvest = Month.june,
    late_harvest = Month.november,
    city_sound = "fig_farm",
    info_sound = "Wavs/pomfarm.wav",
    help_link = "message_building_fruit_vegetables_farm"
)

let figs = Crop(
    resource = Resource.figs,
    picture = 6,
    harvest = Month.september,
    city_sound = "fig_farm",
    info_sound = "Wavs/figs_farm.wav",
    help_link = "message_building_fruit_vegetables_farm"
)

let barley = Crop(
    resource = Resource.barley,
    picture = 0,
    harvest = Month.february,
    late_harvest = Month.august,
    city_sound = "grain_farm",
    info_sound = "Wavs/barleyfarm.wav",
    help_link = "message_building_barley_flax_henna_farm"
)

let flax = Crop(
    resource = Resource.flax,
    picture = 36,
    harvest = Month.december,
    city_sound = "grain_farm",
    info_sound = "Wavs/flaxfarm.wav",
    help_link = "message_building_barley_flax_henna_farm"
)

let henna = Crop(
    resource = Resource.henna,
    picture = 30,
    harvest = Month.december,
    city_sound = "grain_farm",
    info_sound = "Wavs/farm2.wav",
    help_link = "message_building_barley_flax_henna_farm"
)

[building(type=grain_farm)]
struct GrainFarm : FloodplainFarm {
    function config(var p : building_static_params) {
        self.floodplain_config(p, grain)
        p {
            meta { text_id = 112 }

            animations {
                Anim work { pack = Pack.general; id = 37; max_frames = 1 }
            }
        }
    }
}

[building(type=grain_meadow_farm)]
struct GrainMeadowFarm : MeadowFarm {
    function config(var p : building_static_params) {
        self.meadow_config(p, grain)
        p.build_menu_text = "#building_meadow_farm_grain"
    }
}

[building(type=lettuce_farm)]
struct LettuceFarm : FloodplainFarm {
    function config(var p : building_static_params) {
        self.floodplain_config(p, lettuce)
        p.meta.text_id = 113
    }
}

[building(type=lettuce_meadow_farm)]
struct LettuceMeadowFarm : MeadowFarm {
    function config(var p : building_static_params) {
        self.meadow_config(p, lettuce)
        p.build_menu_text = "#building_meadow_farm_lettuce"
    }
}

[building(type=chickpeas_farm)]
struct ChickpeasFarm : FloodplainFarm {
    function config(var p : building_static_params) {
        self.floodplain_config(p, chickpeas)
        p.meta.text_id = 182
    }
}

[building(type=chickpeas_meadow_farm)]
struct ChickpeasMeadowFarm : MeadowFarm {
    function config(var p : building_static_params) {
        self.meadow_config(p, chickpeas)
        p.build_menu_text = "#building_meadow_farm_chickpeas"
    }
}

[building(type=pomegranates_farm)]
struct PomegranatesFarm : FloodplainFarm {
    function config(var p : building_static_params) {
        self.floodplain_config(p, pomegranates)
        p {
            laborers = 12
            fire_risk = 4
            damage_risk = 1

            meta { text_id = 114 }

            animations {
                Anim farmland { pack = Pack.general; id = 37; offset = 20 }
            }
        }
    }
}

[building(type=pomegranates_meadow_farm)]
struct PomegranatesMeadowFarm : MeadowFarm {
    function config(var p : building_static_params) {
        self.meadow_config(p, pomegranates)
        p.build_menu_text = "#building_meadow_farm_pomegranates"
    }
}

[building(type=figs_farm)]
struct FigsFarm : FloodplainFarm {
    function config(var p : building_static_params) {
        self.floodplain_config(p, figs)
        p.meta.text_id = 183
    }
}

[building(type=figs_meadow_farm)]
struct FigsMeadowFarm : MeadowFarm {
    function config(var p : building_static_params) {
        self.meadow_config(p, figs)
        p.build_menu_text = "#building_meadow_farm_figs"
    }
}

[building(type=barley_farm)]
struct BarleyFarm : FloodplainFarm {
    function config(var p : building_static_params) {
        self.floodplain_config(p, barley)
        p.meta.text_id = 181
    }
}

[building(type=barley_meadow_farm)]
struct BarleyMeadowFarm : MeadowFarm {
    function config(var p : building_static_params) {
        self.meadow_config(p, barley)
        p.build_menu_text = "#building_meadow_farm_barley"
    }
}

[building(type=flax_farm)]
struct FlaxFarm : FloodplainFarm {
    function config(var p : building_static_params) {
        self.floodplain_config(p, flax)
        p {
            meta { text_id = 115 }
            flags { is_food = false }
        }
    }
}

[building(type=flax_meadow_farm)]
struct FlaxMeadowFarm : MeadowFarm {
    function config(var p : building_static_params) {
        self.meadow_config(p, flax)
        p {
            build_menu_text = "#building_meadow_farm_flax"

            flags { is_food = false }
        }
    }
}

[building(type=henna_farm)]
struct HennaFarm : FloodplainFarm {
    function config(var p : building_static_params) {
        self.floodplain_config(p, henna)
        p {
            meta { text_id = 306 }
            flags { is_food = false }
        }
    }
}

[building(type=henna_meadow_farm)]
struct HennaMeadowFarm : MeadowFarm {
    function config(var p : building_static_params) {
        self.meadow_config(p, henna)
        p {
            build_menu_text = "#building_meadow_farm_henna"

            flags { is_food = false }
        }
    }
}

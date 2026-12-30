module crops

struct Crop {
    resource : Resource
    second_resource : Resource = Resource.none
    picture : int
    harvest : Month
    late_harvest : Month = Month.count
    city_sound : string
    info_sound : string
    help_link : string

    function ripe_in(month : int) : bool {
        return month == int(harvest) || month == int(late_harvest)
    }

    function next_harvest(month, day : int) : int {
        for (ripe_month in fixed_array(harvest, late_harvest)) {
            let candidate = int(ripe_month)
            if (ripe_month != Month.count && (candidate > month || (candidate == month && day < 2))) {
                return candidate
            }
        }
        return int(harvest)
    }
}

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

let farm_crops = fixed_array(grain, lettuce, chickpeas, pomegranates, figs, barley, flax, henna)

function crop_of(farm : Building) : Crop {
    for (crop in farm_crops) {
        if (crop.resource == farm.output_resource) {
            return crop
        }
    }
    return Crop()
}

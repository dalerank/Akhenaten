module alexandria_library

require monument

struct Config {
    views : int = 4
    south_shift : int2 = int2(-82, 7)
    west_shift : int2 = int2(87, 6)
}

let settings = Config()

struct Place {
    north : int2
    east : int2
}

function at(north_x, north_y, east_x, east_y : int) : Place {
    return Place(north = int2(north_x, north_y), east = int2(east_x, east_y))
}

function views(place : Place) : array<int2> {
    return <- [place.north, place.east, place.north + settings.south_shift, place.east + settings.west_shift]
}

function choices(sequences : array<int>) : array<int2> {
    var slots : array<int2>
    for (sequence in sequences) {
        slots.push(int2(sequence, 0))
    }
    while (length(slots) < settings.views) {
        slots.push(int2(-1, 0))
    }
    return <- slots
}

function move(var script : library_anim_script; anim : string; frames : int; start, finish : Place; direction : int2; next : array<int>) {
    script.sequences.add(from_views = views(start), to_views = views(finish), anim = anim, frames = frames,
        next = choices(next), add = [direction.x, direction.y, direction.x, direction.y])
}

function stay(var script : library_anim_script; anim : string; frames : int; place : Place; direction : int2; next : array<int>) {
    script.move(anim, frames, place, place, direction, next)
}

[building(type=alexandria_library)]
struct AlexandriaLibrary : Monument {
    function config(var p : building_static_params) {
        self.monument_config(p, "message_building_alexandria_library")
        self.add_art(p)
        p {
            building_size = 13
            cost = 5000
            info_title_id = "#building_alexandria_library"
            guild_worker_terrain = TerrainUsage.any

            flags { allow_rotate = true }

            alexandria_library {
                leveled = "leveled"
                unbuilt = "unbuilt"
                preview = "preview"
                anim_offset = (-52, 287)

                parts.add(hint = "#0 kind 23", offset = (-3, -4), size = 0, kind = 23)
                parts.add(hint = "#1 kind 24", offset = (2, -4), size = 0, kind = 24)
                parts.add(hint = "#2 kind 0", offset = (-3, -3), size = 6, kind = 0)
                parts.add(hint = "#3 kind 1", offset = (-2, 3), size = 4, kind = 1)
                parts.add(hint = "#4 kind 2", offset = (-2, -7), size = 4, kind = 2)
                parts.add(hint = "#5 kind 7", offset = (-3, 3), size = 0, kind = 7)
                parts.add(hint = "#6 kind 8", offset = (2, 3), size = 0, kind = 8)
                parts.add(hint = "#7 kind 17", offset = (-4, -2), size = 0, kind = 17)
                parts.add(hint = "#8 kind 18", offset = (3, -2), size = 0, kind = 18)
                parts.add(hint = "#9 kind 13", offset = (-5, -1), size = 2, kind = 13)
                parts.add(hint = "#10 kind 14", offset = (3, -1), size = 2, kind = 14)
                parts.add(hint = "#11 kind 10", offset = (-4, 1), size = 0, kind = 10)
                parts.add(hint = "#12 kind 11", offset = (3, 1), size = 0, kind = 11)
                parts.add(hint = "#13 kind 3", offset = (-5, 4), size = 3, kind = 3)
                parts.add(hint = "#14 kind 4", offset = (2, 4), size = 3, kind = 4)
                parts.add(hint = "#15 kind 21", offset = (-5, -7), size = 3, kind = 21)
                parts.add(hint = "#16 kind 22", offset = (2, -7), size = 3, kind = 22)
                parts.add(hint = "#17 kind 6", offset = (3, 2), size = 2, kind = 6)
                parts.add(hint = "#18 kind 5", offset = (-5, 2), size = 2, kind = 5)
                parts.add(hint = "#19 kind 19", offset = (-5, -4), size = 2, kind = 19)
                parts.add(hint = "#20 kind 20", offset = (3, -4), size = 2, kind = 20)
                parts.add(hint = "#21 kind 9", offset = (-5, 1), size = 0, kind = 9)
                parts.add(hint = "#22 kind 12", offset = (4, 1), size = 0, kind = 12)
                parts.add(hint = "#23 kind 15", offset = (-5, -2), size = 0, kind = 15)
                parts.add(hint = "#24 kind 16", offset = (4, -2), size = 0, kind = 16)

                spots.add(stage = 3, figure = FigureType.stonemason, work = 500, script = "stages_0_to_3_stonemason")
                spots.add(stage = 4, figure = FigureType.stonemason, work = 900, script = "stage_4_stonemason")
                spots.add(stage = 5, figure = FigureType.stonemason, work = 750, script = "stage_5_stonemason")
                spots.add(stage = 6, figure = FigureType.stonemason, work = 600, script = "stage_6_stonemason")
                spots.add(stage = 6, figure = FigureType.carpenter, work = 400, script = "stage_6_carpenter")
                spots.add(stage = 7, figure = FigureType.stonemason, work = 1100, script = "stage_7_stonemason")
                spots.add(stage = 7, figure = FigureType.carpenter, work = 450, script = "stage_7_carpenter")
                spots.add(stage = 8, figure = FigureType.stonemason, work = 900, script = "stage_8_stonemason")
                spots.add(stage = 8, figure = FigureType.carpenter, work = 500, script = "stage_8_carpenter")
                spots.add(stage = 9, figure = FigureType.stonemason, work = 700, script = "stage_9_stonemason")
                spots.add(stage = 9, figure = FigureType.carpenter, work = 200, script = "stage_9_carpenter")
                spots.add(stage = 10, figure = FigureType.stonemason, work = 1300, script = "stage_10_stonemason")
                spots.add(stage = 10, figure = FigureType.carpenter, work = 750, script = "stage_10_carpenter")
                spots.add(stage = 11, figure = FigureType.stonemason, work = 900, script = "stage_11_stonemason")
                spots.add(stage = 11, figure = FigureType.carpenter, work = 800, script = "stage_11_carpenter")
                spots.add(stage = 12, figure = FigureType.stonemason, work = 600, script = "stage_12_stonemason")
                spots.add(stage = 13, figure = FigureType.stonemason, work = 1200, script = "stage_13_stonemason")
                spots.add(stage = 14, figure = FigureType.stonemason, work = 1000, script = "stage_14_stonemason")
                spots.add(stage = 15, figure = FigureType.stonemason, work = 1000, script = "stage_15_stonemason")
                spots.add(stage = 16, figure = FigureType.stonemason, work = 760, script = "stage_16_stonemason")
                spots.add(stage = 17, figure = FigureType.stonemason, work = 690, script = "stage_17_stonemason")
                spots.add(stage = 18, figure = FigureType.stonemason, work = 580, script = "stage_18_stonemason")
                spots.add(stage = 19, figure = FigureType.stonemason, work = 600, script = "stage_19_stonemason")
                spots.add(stage = 20, figure = FigureType.stonemason, work = 430, script = "stage_20_stonemason")

                worker_images.add_worker_images()
            }
        }
        self.add_image_steps(p)
        self.stages_0_to_3_stonemason(p)
        self.stage_4_stonemason(p)
        self.stage_5_stonemason(p)
        self.stage_6_stonemason(p)
        self.stage_6_carpenter(p)
        self.stage_7_stonemason(p)
        self.stage_7_carpenter(p)
        self.stage_8_stonemason(p)
        self.stage_8_carpenter(p)
        self.stage_9_stonemason(p)
        self.stage_9_carpenter(p)
        self.stage_10_stonemason(p)
        self.stage_10_carpenter(p)
        self.stage_11_stonemason(p)
        self.stage_11_carpenter(p)
        self.stage_12_stonemason(p)
        self.stage_13_stonemason(p)
        self.stage_14_stonemason(p)
        self.stage_15_stonemason(p)
        self.stage_16_stonemason(p)
        self.stage_17_stonemason(p)
        self.stage_18_stonemason(p)
        self.stage_19_stonemason(p)
        self.stage_20_stonemason(p)
    }

    function add_art(var p : building_static_params) {
        p {
            animations {
                Anim main_a1 { pack = Pack.lib_main_1; id = 1 }
                Anim main_a2 { pack = Pack.lib_main_2; id = 1 }
                Anim main_a3 { pack = Pack.lib_main_3; id = 1 }
                Anim main_a4 { pack = Pack.lib_main_4; id = 1 }
                Anim main_a5 { pack = Pack.lib_main_5; id = 1 }
                Anim main_b1 { pack = Pack.lib_main_b1; id = 1 }
                Anim main_b2 { pack = Pack.lib_main_b2; id = 1 }
                Anim main_b3 { pack = Pack.lib_main_b3; id = 1 }
                Anim main_b4 { pack = Pack.lib_main_b4; id = 1 }
                Anim main_b5 { pack = Pack.lib_main_b5; id = 1 }
                Anim main_c1 { pack = Pack.lib_main_c1; id = 1 }
                Anim main_c2 { pack = Pack.lib_main_c2; id = 1 }
                Anim main_c3 { pack = Pack.lib_main_c3; id = 1 }
                Anim main_c4 { pack = Pack.lib_main_c4; id = 1 }
                Anim main_c5 { pack = Pack.lib_main_c5; id = 1 }
                Anim preview { pack = Pack.lib_main_5; id = 1 }
                Anim leveled { pack = Pack.terrain; id = 10 }
                Anim unbuilt { pack = Pack.pyramid; id = 8 }
                Anim front { pack = Pack.lib_extra; id = 1 }
                Anim c4 { pack = Pack.lib_extra; id = 2 }
                Anim cc { pack = Pack.lib_extra; id = 3 }
                Anim dc { pack = Pack.lib_extra; id = 5 }
                Anim e4 { pack = Pack.lib_extra; id = 6 }
                Anim ec { pack = Pack.lib_extra; id = 7 }
                Anim f4 { pack = Pack.lib_extra; id = 8 }
                Anim fc { pack = Pack.lib_extra; id = 9 }
                Anim i04 { pack = Pack.lib_extra; id = 10 }
                Anim i0c { pack = Pack.lib_extra; id = 11 }
                Anim i14 { pack = Pack.lib_extra; id = 12 }
                Anim i1c { pack = Pack.lib_extra; id = 13 }
                Anim i24 { pack = Pack.lib_extra; id = 14 }
                Anim i2c { pack = Pack.lib_extra; id = 15 }
                Anim i34 { pack = Pack.lib_extra; id = 16 }
                Anim i3c { pack = Pack.lib_extra; id = 17 }
                Anim front_2 { pack = Pack.lib_extra_2; id = 1 }
                Anim c4_2 { pack = Pack.lib_extra_2; id = 2 }
                Anim cc_2 { pack = Pack.lib_extra_2; id = 3 }
                Anim dc_2 { pack = Pack.lib_extra_2; id = 5 }
                Anim e4_2 { pack = Pack.lib_extra_2; id = 6 }
                Anim ec_2 { pack = Pack.lib_extra_2; id = 7 }
                Anim f4_2 { pack = Pack.lib_extra_2; id = 8 }
                Anim fc_2 { pack = Pack.lib_extra_2; id = 9 }
                Anim i04_2 { pack = Pack.lib_extra_2; id = 10 }
                Anim i0c_2 { pack = Pack.lib_extra_2; id = 11 }
                Anim i14_2 { pack = Pack.lib_extra_2; id = 12 }
                Anim i1c_2 { pack = Pack.lib_extra_2; id = 13 }
                Anim i24_2 { pack = Pack.lib_extra_2; id = 14 }
                Anim i2c_2 { pack = Pack.lib_extra_2; id = 15 }
                Anim i34_2 { pack = Pack.lib_extra_2; id = 16 }
                Anim i3c_2 { pack = Pack.lib_extra_2; id = 17 }
            }
        }
    }

    function add_image_steps(var p : building_static_params) {
        p {
            alexandria_library {
                image_steps.add(kind = 0, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 0, until = 5, north = "leveled", south = "leveled")
                image_steps.add(kind = 0, until = 8, north = "main_b", south = "main_b", north_odd = 1, south_odd = 1, north_script = "main_b1", south_script = "main_b1")
                image_steps.add(kind = 0, until = 11, north = "main_b", south = "main_b", north_odd = 1, south_odd = 1, north_script = "main_b2", south_script = "main_b2")
                image_steps.add(kind = 0, until = 14, north = "main_b", south = "main_b", north_odd = 1, south_odd = 1, north_script = "main_b3", south_script = "main_b3")
                image_steps.add(kind = 0, until = 18, north = "main_b", south = "main_b", north_odd = 1, south_odd = 1, north_script = "main_b4", south_script = "main_b4")
                image_steps.add(kind = 0, until = 22, north = "main_b", south = "main_b", north_odd = 1, south_odd = 1, north_script = "main_b5", south_script = "main_b5")
                image_steps.add(kind = 1, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 1, until = 4, north = "leveled", south = "leveled")
                image_steps.add(kind = 1, until = 6, north = "main_a", south = "leveled", north_odd = 1, north_script = "main_a1")
                image_steps.add(kind = 1, until = 7, north = "main_a", south = "main_c", north_odd = 1, south_odd = 1, north_script = "main_a1", south_script = "main_c1")
                image_steps.add(kind = 1, until = 9, north = "main_a", south = "main_c", north_odd = 1, south_odd = 1, north_script = "main_a2", south_script = "main_c1")
                image_steps.add(kind = 1, until = 10, north = "main_a", south = "main_c", north_odd = 1, south_odd = 1, north_script = "main_a2", south_script = "main_c2")
                image_steps.add(kind = 1, until = 12, north = "main_a", south = "main_c", north_odd = 1, south_odd = 1, north_script = "main_a3", south_script = "main_c2")
                image_steps.add(kind = 1, until = 13, north = "main_a", south = "main_c", north_odd = 1, south_odd = 1, north_script = "main_a3", south_script = "main_c3")
                image_steps.add(kind = 1, until = 15, north = "main_a", south = "main_c", north_odd = 1, south_odd = 1, north_script = "main_a4", south_script = "main_c3")
                image_steps.add(kind = 1, until = 17, north = "main_a", south = "main_c", north_odd = 1, south_odd = 1, north_script = "main_a4", south_script = "main_c4")
                image_steps.add(kind = 1, until = 19, north = "main_a", south = "main_c", north_odd = 1, south_odd = 1, north_script = "main_a5", south_script = "main_c4")
                image_steps.add(kind = 1, until = 22, north = "main_a", south = "main_c", north_odd = 1, south_odd = 1, north_script = "main_a5", south_script = "main_c5")
                image_steps.add(kind = 2, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 2, until = 4, north = "leveled", south = "leveled")
                image_steps.add(kind = 2, until = 6, north = "leveled", south = "main_a", south_odd = 1, south_script = "main_a1")
                image_steps.add(kind = 2, until = 7, north = "main_c", south = "main_a", north_odd = 1, south_odd = 1, north_script = "main_c1", south_script = "main_a1")
                image_steps.add(kind = 2, until = 9, north = "main_c", south = "main_a", north_odd = 1, south_odd = 1, north_script = "main_c1", south_script = "main_a2")
                image_steps.add(kind = 2, until = 12, north = "main_c", south = "main_a", north_odd = 1, south_odd = 1, north_script = "main_c2", south_script = "main_a2")
                image_steps.add(kind = 2, until = 13, north = "main_a", south = "main_a", north_odd = 1, south_odd = 1, north_script = "main_a3", south_script = "main_a3")
                image_steps.add(kind = 2, until = 15, north = "main_c", south = "main_a", north_odd = 1, south_odd = 1, north_script = "main_c3", south_script = "main_a3")
                image_steps.add(kind = 2, until = 17, north = "main_c", south = "main_a", north_odd = 1, south_odd = 1, north_script = "main_c4", south_script = "main_a4")
                image_steps.add(kind = 2, until = 19, north = "main_c", south = "main_a", north_odd = 1, south_odd = 1, north_script = "main_c4", south_script = "main_a5")
                image_steps.add(kind = 2, until = 22, north = "main_c", south = "main_a", north_odd = 1, south_odd = 1, north_script = "main_c5", south_script = "main_a5")
                image_steps.add(kind = 3, until = 2, north = "front", south = "front")
                image_steps.add(kind = 3, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 3, until = 20, north = "leveled", south = "i2c", south_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 3, until = 21, north = "leveled", south = "i2c", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 3, until = 22, north = "c4", south = "i2c", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 4, until = 2, north = "front", south = "front")
                image_steps.add(kind = 4, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 4, until = 20, north = "leveled", south = "i24", south_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 4, until = 21, north = "leveled", south = "i24", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 4, until = 22, north = "c4", south = "i24", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 5, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 5, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 5, until = 20, north = "leveled", south = "i0c", south_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 5, until = 21, north = "leveled", south = "i0c", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 5, until = 22, north = "cc", south = "i0c", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 6, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 6, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 6, until = 20, north = "leveled", south = "i04", south_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 6, until = 21, north = "leveled", south = "i04", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 6, until = 22, north = "cc", south = "i04", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 7, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 7, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 7, until = 20, north = "leveled", south = "i3c", south_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 7, until = 22, north = "dc", south = "i3c", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 8, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 8, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 8, until = 20, north = "leveled", south = "i34", south_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 8, until = 22, north = "dc", south = "i34", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 9, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 9, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 9, until = 20, north = "leveled", south = "fc", south_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 9, until = 21, north = "leveled", south = "fc", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 9, until = 22, north = "e4", south = "fc", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 10, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 10, until = 21, north = "leveled", south = "leveled")
                image_steps.add(kind = 10, until = 22, north = "ec", south = "dc")
                image_steps.add(kind = 11, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 11, until = 21, north = "leveled", south = "leveled")
                image_steps.add(kind = 11, until = 22, north = "ec", south = "dc")
                image_steps.add(kind = 12, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 12, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 12, until = 20, north = "leveled", south = "f4", south_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 12, until = 21, north = "leveled", south = "f4", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 12, until = 22, north = "e4", south = "f4", south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 13, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 13, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 13, until = 20, north = "i14", south = "i1c", north_odd = 1, south_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 13, until = 22, north = "i14", south = "i1c", north_odd = 1, south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 14, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 14, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 14, until = 20, north = "i1c", south = "i14", north_odd = 1, south_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 14, until = 22, north = "i1c", south = "i14", north_odd = 1, south_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 15, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 15, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 15, until = 20, north = "f4", south = "leveled", north_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 15, until = 21, north = "f4", south = "leveled", north_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 15, until = 22, north = "f4", south = "e4", north_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 16, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 16, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 16, until = 20, north = "fc", south = "leveled", north_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 16, until = 21, north = "fc", south = "leveled", north_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 16, until = 22, north = "fc", south = "e4", north_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 17, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 17, until = 21, north = "leveled", south = "leveled")
                image_steps.add(kind = 17, until = 22, north = "dc", south = "ec")
                image_steps.add(kind = 18, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 18, until = 21, north = "leveled", south = "leveled")
                image_steps.add(kind = 18, until = 22, north = "dc", south = "ec")
                image_steps.add(kind = 19, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 19, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 19, until = 20, north = "i04", south = "leveled", north_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 19, until = 21, north = "i04", south = "leveled", north_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 19, until = 22, north = "i04", south = "cc", north_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 20, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 20, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 20, until = 20, north = "i0c", south = "leveled", north_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 20, until = 21, north = "i0c", south = "leveled", north_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 20, until = 22, north = "i0c", south = "cc", north_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 21, until = 2, north = "front", south = "front")
                image_steps.add(kind = 21, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 21, until = 20, north = "i24", south = "leveled", north_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 21, until = 21, north = "i24", south = "leveled", north_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 21, until = 22, north = "i24", south = "c4", north_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 22, until = 2, north = "front", south = "front")
                image_steps.add(kind = 22, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 22, until = 20, north = "i2c", south = "leveled", north_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 22, until = 21, north = "i2c", south = "leveled", north_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 22, until = 22, north = "i2c", south = "c4", north_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 23, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 23, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 23, until = 20, north = "i34", south = "leveled", north_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 23, until = 22, north = "i34", south = "dc", north_odd = 1, north_script = "extra2", south_script = "extra2")
                image_steps.add(kind = 24, until = 2, north = "blank", south = "blank")
                image_steps.add(kind = 24, until = 16, north = "leveled", south = "leveled")
                image_steps.add(kind = 24, until = 20, north = "i3c", south = "leveled", north_odd = 1, north_script = "extra", south_script = "extra")
                image_steps.add(kind = 24, until = 22, north = "i3c", south = "dc", north_odd = 1, north_script = "extra2", south_script = "extra2")
            }
        }
    }

    function stages_0_to_3_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stages_0_to_3_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-91, -272, 212, -250), int2(7, 5), [2])
        script.stay("stonemason_work", 100, at(-91, -272, 212, -250), int2(0, 6), [3])
        script.move("stonemason_walk", 50, at(-91, -272, 212, -250), at(-29, -318, 120, -281), int2(0, 6), [4])
        script.stay("stonemason_work", 50, at(-29, -318, 120, -281), int2(4, 2), [5])
        script.move("stonemason_walk", 50, at(-29, -318, 120, -281), at(8, -262, 232, -299), int2(2, 0), [6])
        script.stay("stonemason_work", 50, at(8, -262, 232, -299), int2(6, 4), [7])
        script.move("stonemason_work", 80, at(8, -262, 232, -299), at(-91, -272, 212, -250), int2(5, 3), [8])
        script.move("stonemason_work", 80, at(-91, -272, 212, -250), at(-29, -318, 120, -281), int2(7, 5), [4])
    }

    function stage_4_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_4_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(1, 7), [2])
        script.move("stonemason_walk", 75, at(-18, -221, 314, -286), at(101, -306, 144, -345), int2(0, 6), [4, 5, 4])
        script.move("stonemason_walk", 50, at(62, -378, 0, -326), at(133, -404, -52, -361), int2(0, 6), [11, 7])
        script.move("stonemason_work", 90, at(101, -306, 144, -345), at(62, -378, 0, -326), int2(7, 5), [9, 9, 9, 3])
        script.move("stonemason_walk", 50, at(101, -306, 144, -345), at(225, -368, 20, -407), int2(0, 6), [12, 8])
        script.move("stonemason_work", 70, at(133, -404, -52, -361), at(62, -378, 0, -326), int2(5, 3), [9])
        script.move("stonemason_work", 150, at(133, -404, -52, -361), at(225, -368, 20, -407), int2(4, 2), [8, 8, 12])
        script.move("stonemason_work", 150, at(225, -368, 20, -407), at(101, -306, 144, -345), int2(6, 4), [10, 4])
        script.stay("stonemason_work", 75, at(62, -378, 0, -326), int2(2, 0), [3])
        script.stay("stonemason_work", 75, at(101, -306, 144, -345), int2(7, 5), [5])
        script.stay("stonemason_work", 50, at(133, -404, -52, -361), int2(3, 1), [6, 7])
        script.stay("stonemason_work", 50, at(225, -368, 20, -407), int2(5, 3), [8])
    }

    function stage_5_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_5_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(1, 7), [2])
        script.move("stonemason_walk", 80, at(-18, -221, 314, -286), at(222, -284, 188, -406), int2(0, 6), [3])
        script.move("stonemason_walk", 50, at(222, -284, 188, -406), at(276, -386, -16, -433), int2(7, 5), [11, 11, 7, 6])
        script.move("stonemason_walk", 50, at(230, -438, -120, -410), at(276, -386, -16, -433), int2(2, 0), [11, 11, 6, 11])
        script.move("stonemason_walk", 50, at(230, -438, -120, -410), at(307, -454, -152, -448), int2(1, 7), [12, 12, 7, 9])
        script.move("stonemason_walk", 50, at(276, -386, -16, -433), at(230, -438, -120, -410), int2(6, 4), [13, 4, 5, 13])
        script.move("stonemason_work", 60, at(276, -386, -16, -433), at(307, -454, -152, -448), int2(7, 5), [12, 12, 8, 9])
        script.move("stonemason_work", 60, at(307, -454, -152, -448), at(230, -438, -120, -410), int2(5, 3), [10, 10, 4, 13])
        script.move("stonemason_work", 70, at(307, -454, -152, -448), at(276, -386, -16, -433), int2(4, 2), [11, 11, 6, 11])
        script.stay("stonemason_work", 60, at(230, -438, -120, -410), int2(0, 6), [13, 13, 4, 5])
        script.stay("stonemason_work", 60, at(276, -386, -16, -433), int2(7, 5), [6, 7])
        script.stay("stonemason_work", 60, at(307, -454, -152, -448), int2(2, 0), [8, 9])
        script.move("stonemason_work", 100, at(230, -438, -120, -410), at(307, -454, -152, -448), int2(2, 0), [8, 9, 12])
    }

    function stage_6_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_6_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1, 2, 2])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-91, -272, 212, -250), int2(7, 5), [10, 15, 4, 10])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(1, 7), [3])
        script.move("stonemason_walk", 50, at(-18, -221, 314, -286), at(8, -262, 232, -299), int2(0, 6), [12, 17, 7])
        script.move("stonemason_walk", 50, at(-91, -272, 212, -250), at(-61, -305, 146, -265), int2(0, 6), [14, 19, 20, 20])
        script.move("stonemason_walk", 30, at(-29, -318, 120, -281), at(-61, -305, 146, -265), int2(5, 2), [19, 14, 20, 20])
        script.move("stonemason_walk", 50, at(-29, -318, 120, -281), at(25, -290, 176, -308), int2(2, 0), [13, 18, 8, 9])
        script.move("stonemason_walk", 50, at(8, -262, 232, -299), at(25, -290, 176, -308), int2(7, 5), [18, 13, 9, 8])
        script.move("stonemason_walk", 50, at(25, -290, 176, -308), at(-29, -318, 120, -281), int2(6, 4), [16, 11, 5, 6])
        script.move("stonemason_walk", 50, at(25, -290, 176, -308), at(8, -262, 232, -299), int2(4, 2), [12, 12, 17, 7])
        script.stay("stonemason_work", 50, at(-91, -272, 212, -250), int2(2, 0), [4, 15, 15, 15])
        script.stay("stonemason_work_2", 50, at(-29, -318, 120, -281), int2(4, 2), [5, 6, 16, 6])
        script.stay("stonemason_work", 50, at(8, -262, 232, -299), int2(6, 4), [7, 17])
        script.stay("stonemason_work_2", 50, at(25, -290, 176, -308), int2(4, 2), [8, 18, 9])
        script.stay("stonemason_work_2", 50, at(-61, -305, 146, -265), int2(2, 0), [19, 20])
        script.move("stonemason_work_2", 100, at(-91, -272, 212, -250), at(-61, -305, 146, -265), int2(6, 4), [14, 19])
        script.move("stonemason_work_2", 75, at(-29, -318, 120, -281), at(-61, -305, 146, -265), int2(3, 1), [19, 14])
        script.move("stonemason_work_2", 75, at(8, -262, 232, -299), at(25, -290, 176, -308), int2(6, 4), [8, 13, 9])
        script.move("stonemason_work_2", 75, at(25, -290, 176, -308), at(-29, -318, 120, -281), int2(4, 2), [5, 11, 6])
        script.move("stonemason_work_2", 75, at(-61, -305, 146, -265), at(-91, -272, 212, -250), int2(2, 0), [4, 10, 4, 15])
        script.move("stonemason_work_2", 75, at(-61, -305, 146, -265), at(-29, -318, 120, -281), int2(3, 1), [16, 11, 6, 6])
    }

    function stage_6_carpenter(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_6_carpenter", entry = choices([0])))
        script.stay("carpenter_stand", 10, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("carpenter_walk", 50, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(1, 7), [2])
        script.move("carpenter_walk", 50, at(-18, -221, 314, -286), at(8, -262, 232, -299), int2(0, 6), [3])
        script.stay("carpenter_work", 70, at(8, -262, 232, -299), int2(6, 4), [4])
        script.stay("carpenter_work_2", 80, at(8, -262, 232, -299), int2(4, 2), [5])
        script.move("carpenter_walk", 30, at(8, -262, 232, -299), at(25, -290, 176, -308), int2(7, 5), [6])
        script.move("carpenter_walk", 40, at(25, -290, 176, -308), at(-29, -318, 120, -281), int2(6, 4), [7])
        script.stay("carpenter_work", 60, at(-29, -318, 120, -281), int2(4, 2), [8])
        script.stay("carpenter_work_2", 60, at(-29, -318, 120, -281), int2(3, 1), [7])
    }

    function stage_7_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_7_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(1, 7), [2])
        script.move("stonemason_walk", 80, at(-18, -221, 314, -286), at(222, -284, 188, -406), int2(0, 6), [3])
        script.move("stonemason_work_2", 100, at(222, -284, 188, -406), at(225, -368, 20, -407), int2(6, 4), [4])
        script.move("stonemason_work", 140, at(225, -368, 20, -407), at(133, -404, -52, -361), int2(4, 2), [5])
        script.move("stonemason_work_2", 110, at(133, -404, -52, -361), at(41, -395, -34, -316), int2(3, 1), [6])
        script.move("stonemason_work_2", 100, at(41, -395, -34, -316), at(-7, -359, 38, -292), int2(2, 0), [7])
        script.move("stonemason_work", 130, at(-7, -359, 38, -292), at(-6, -323, 110, -292), int2(1, 7), [8])
        script.move("stonemason_work_2", 140, at(-6, -323, 110, -292), at(71, -284, 188, -330), int2(0, 6), [])
    }

    function stage_7_carpenter(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_7_carpenter", entry = choices([0])))
        script.stay("carpenter_stand", 10, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("carpenter_walk", 50, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(1, 7), [2])
        script.move("carpenter_walk", 100, at(-18, -221, 314, -286), at(222, -284, 188, -406), int2(0, 6), [3])
        script.move("carpenter_walk", 50, at(222, -284, 188, -406), at(225, -368, 20, -407), int2(7, 5), [7])
        script.move("carpenter_walk", 50, at(225, -368, 20, -407), at(133, -404, -52, -361), int2(6, 4), [5])
        script.stay("carpenter_work", 50, at(133, -404, -52, -361), int2(4, 2), [6])
        script.stay("carpenter_work_2", 50, at(133, -404, -52, -361), int2(4, 2), [6])
        script.stay("carpenter_work", 50, at(225, -368, 20, -407), int2(5, 3), [8])
        script.stay("carpenter_work_2", 50, at(225, -368, 20, -407), int2(5, 3), [4])
    }

    function stage_8_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_8_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(1, 7), [2])
        script.move("stonemason_walk", 80, at(-18, -221, 314, -286), at(222, -284, 188, -406), int2(0, 6), [3])
        script.move("stonemason_walk", 60, at(222, -284, 188, -406), at(316, -402, -48, -453), int2(0, 6), [10])
        script.move("stonemason_walk", 50, at(307, -454, -152, -448), at(260, -425, -94, -425), int2(5, 3), [8])
        script.move("stonemason_walk", 50, at(260, -425, -94, -425), at(307, -454, -152, -448), int2(1, 7), [11, 4, 11])
        script.move("stonemason_walk", 50, at(260, -425, -94, -425), at(230, -438, -120, -410), int2(5, 3), [7])
        script.move("stonemason_work_2", 80, at(230, -438, -120, -410), at(270, -462, -168, -430), int2(2, 0), [12, 13])
        script.move("stonemason_climb_up", 50, at(260, -425, -94, -425), at(250, -395, -34, -420), int2(1, 0), [14])
        script.move("stonemason_climb_up", 50, at(250, -395, -34, -420), at(260, -425, -94, -425), int2(1, 0), [5, 6])
        script.move("stonemason_work_2", 80, at(316, -402, -48, -453), at(307, -454, -152, -448), int2(5, 3), [11, 11, 11, 4])
        script.move("stonemason_work", 60, at(307, -454, -152, -448), at(270, -462, -168, -430), int2(0, 6), [12, 13])
        script.move("stonemason_work_2", 60, at(270, -462, -168, -430), at(307, -454, -152, -448), int2(0, 6), [11, 11, 11, 4])
        script.move("stonemason_work", 80, at(270, -462, -168, -430), at(230, -438, -120, -410), int2(6, 4), [7])
        script.move("stonemason_work_2", 50, at(250, -395, -34, -420), at(270, -383, -10, -430), int2(0, 6), [15, 9, 9])
        script.move("stonemason_work_2", 50, at(270, -383, -10, -430), at(250, -395, -34, -420), int2(0, 6), [14])
    }

    function stage_8_carpenter(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_8_carpenter", entry = choices([0])))
        script.stay("carpenter_stand", 10, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("carpenter_walk", 50, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(1, 7), [2])
        script.move("carpenter_walk", 80, at(-18, -221, 314, -286), at(222, -284, 188, -406), int2(0, 6), [3])
        script.move("carpenter_walk", 60, at(222, -284, 188, -406), at(316, -402, -48, -453), int2(0, 6), [4])
        script.stay("carpenter_work", 60, at(316, -402, -48, -453), int2(0, 6), [5])
        script.stay("carpenter_work_2", 80, at(316, -402, -48, -453), int2(0, 6), [4])
    }

    function stage_9_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_9_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-198, -274, 208, -196), int2(6, 4), [2])
        script.move("stonemason_walk", 50, at(-198, -274, 208, -196), at(-106, -294, 168, -242), int2(0, 6), [3])
        script.stay("stonemason_work_2", 80, at(-106, -294, 168, -242), int2(2, 0), [4])
        script.move("stonemason_walk", 50, at(-106, -294, 168, -242), at(-198, -274, 208, -196), int2(4, 2), [5])
        script.move("stonemason_walk", 80, at(-198, -274, 208, -196), at(-95, -230, 296, -248), int2(2, 0), [6])
        script.move("stonemason_walk", 80, at(-95, -230, 296, -248), at(14, -266, 224, -302), int2(0, 6), [7])
        script.stay("stonemason_work", 80, at(14, -266, 224, -302), int2(2, 0), [8])
        script.stay("stonemason_work_2", 80, at(14, -266, 224, -302), int2(6, 4), [9])
        script.move("stonemason_walk", 40, at(14, -266, 224, -302), at(-37, -291, 174, -277), int2(5, 3), [10])
        script.stay("stonemason_work", 80, at(-37, -291, 174, -277), int2(4, 2), [11])
        script.stay("stonemason_work_2", 80, at(-37, -291, 174, -277), int2(6, 4), [10])
    }

    function stage_9_carpenter(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_9_carpenter", entry = choices([0])))
        script.stay("carpenter_stand", 10, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("carpenter_walk", 30, at(-95, -230, 296, -248), at(-35, -228, 300, -278), int2(1, 7), [2])
        script.stay("carpenter_work", 80, at(-35, -228, 300, -278), int2(0, 6), [3])
        script.stay("carpenter_work_2", 80, at(-35, -228, 300, -278), int2(0, 6), [2])
    }

    function stage_10_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_10_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 40, at(-95, -230, 296, -248), at(-198, -274, 208, -196), int2(7, 5), [2])
        script.move("stonemason_walk", 100, at(-198, -274, 208, -196), at(11, -393, -30, -301), int2(0, 6), [3])
        script.stay("stonemason_work_2", 80, at(11, -393, -30, -301), int2(2, 0), [4])
        script.move("stonemason_walk", 30, at(11, -393, -30, -301), at(30, -354, 48, -310), int2(2, 0), [5])
        script.stay("stonemason_work_2", 80, at(30, -354, 48, -310), int2(6, 4), [6])
        script.move("stonemason_walk", 30, at(30, -354, 48, -310), at(122, -319, 118, -356), int2(2, 0), [7])
        script.stay("stonemason_work_2", 100, at(122, -319, 118, -356), int2(3, 1), [8])
        script.move("stonemason_walk", 50, at(122, -319, 118, -356), at(119, -383, -10, -354), int2(7, 5), [9])
        script.move("stonemason_climb_up", 50, at(119, -383, -10, -354), at(119, -454, -152, -354), int2(1, 0), [10])
        script.stay("stonemason_work_2", 80, at(119, -454, -152, -354), int2(7, 5), [11])
        script.move("stonemason_climb_up", 50, at(119, -454, -152, -354), at(119, -383, -10, -354), int2(1, 0), [12])
        script.move("stonemason_walk", 50, at(119, -383, -10, -354), at(162, -350, 56, -376), int2(2, 0), [13])
        script.move("stonemason_climb_up", 50, at(162, -350, 56, -376), at(174, -396, -36, -382), int2(0, 1), [14])
        script.stay("stonemason_work", 100, at(174, -396, -36, -382), int2(0, 6), [15])
        script.stay("stonemason_work_2", 150, at(174, -396, -36, -382), int2(0, 6), [14])
    }

    function stage_10_carpenter(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_10_carpenter", entry = choices([0])))
        script.stay("carpenter_stand", 10, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("carpenter_walk", 50, at(-95, -230, 296, -248), at(-198, -274, 208, -196), int2(6, 4), [2])
        script.move("carpenter_walk", 80, at(-198, -274, 208, -196), at(-54, -350, 56, -268), int2(0, 6), [3])
        script.stay("carpenter_work", 80, at(-54, -350, 56, -268), int2(2, 0), [4])
        script.stay("carpenter_work_2", 80, at(-54, -350, 56, -268), int2(2, 0), [5])
        script.move("carpenter_walk", 80, at(-54, -350, 56, -268), at(-198, -274, 208, -196), int2(4, 2), [6])
        script.move("carpenter_walk", 80, at(-198, -274, 208, -196), at(-35, -228, 300, -278), int2(2, 0), [7])
        script.move("carpenter_walk", 100, at(-35, -228, 300, -278), at(112, -268, 220, -351), int2(0, 6), [8])
        script.stay("carpenter_work", 80, at(112, -268, 220, -351), int2(0, 6), [9])
        script.stay("carpenter_work_2", 80, at(112, -268, 220, -351), int2(0, 6), [8])
    }

    function stage_11_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_11_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(1, 7), [2])
        script.move("stonemason_walk", 80, at(-18, -221, 314, -286), at(222, -284, 188, -406), int2(0, 6), [3])
        script.move("stonemason_walk", 60, at(222, -284, 188, -406), at(342, -401, -46, -466), int2(0, 6), [4])
        script.stay("stonemason_work_2", 50, at(342, -401, -46, -466), int2(6, 4), [5])
        script.move("stonemason_walk", 50, at(342, -401, -46, -466), at(391, -420, -84, -490), int2(0, 6), [6])
        script.move("stonemason_walk", 50, at(391, -420, -84, -490), at(346, -445, -134, -468), int2(6, 4), [7])
        script.stay("stonemason_work_2", 50, at(346, -445, -134, -468), int2(4, 2), [8])
        script.move("stonemason_walk", 60, at(346, -445, -134, -468), at(289, -471, -186, -439), int2(6, 4), [9])
        script.stay("stonemason_work_2", 50, at(289, -471, -186, -439), int2(4, 2), [10])
        script.move("stonemason_walk", 40, at(289, -471, -186, -439), at(254, -487, -218, -422), int2(5, 3), [11])
        script.stay("stonemason_work", 50, at(254, -487, -218, -422), int2(2, 0), [12])
        script.stay("stonemason_work_2", 50, at(254, -487, -218, -422), int2(2, 0), [13])
        script.move("stonemason_walk", 50, at(254, -487, -218, -422), at(209, -450, -144, -399), int2(4, 2), [14])
        script.stay("stonemason_work", 50, at(209, -450, -144, -399), int2(2, 0), [15])
        script.stay("stonemason_work_2", 50, at(209, -450, -144, -399), int2(2, 0), [14])
    }

    function stage_11_carpenter(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_11_carpenter", entry = choices([0])))
        script.stay("carpenter_stand", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("carpenter_walk", 50, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(1, 7), [2])
        script.move("carpenter_walk", 80, at(-18, -221, 314, -286), at(222, -284, 188, -406), int2(0, 6), [3])
        script.move("carpenter_walk", 60, at(222, -284, 188, -406), at(342, -401, -46, -466), int2(0, 6), [4])
        script.stay("carpenter_work", 50, at(342, -401, -46, -466), int2(6, 4), [5])
        script.stay("carpenter_work_2", 80, at(342, -401, -46, -466), int2(6, 4), [6])
        script.move("carpenter_walk", 50, at(342, -401, -46, -466), at(391, -420, -84, -490), int2(0, 6), [7])
        script.move("carpenter_walk", 50, at(391, -420, -84, -490), at(346, -445, -134, -468), int2(6, 4), [8])
        script.move("carpenter_walk", 60, at(346, -445, -134, -468), at(289, -471, -186, -439), int2(6, 4), [9])
        script.move("carpenter_walk", 40, at(289, -471, -186, -439), at(254, -487, -218, -422), int2(6, 4), [10])
        script.move("carpenter_walk", 50, at(254, -487, -218, -422), at(209, -450, -144, -399), int2(4, 2), [11])
        script.stay("carpenter_work", 50, at(209, -450, -144, -399), int2(2, 0), [12])
        script.stay("carpenter_work_2", 50, at(209, -450, -144, -399), int2(2, 0), [11])
    }

    function stage_12_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_12_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 30, at(-95, -230, 296, -248), at(-58, -225, 306, -266), int2(1, 7), [2])
        script.move("stonemason_climb_up", 50, at(-58, -225, 306, -266), at(-47, -284, 188, -272), int2(1, 0), [3])
        script.move("stonemason_walk", 30, at(-47, -284, 188, -272), at(-22, -288, 180, -284), int2(0, 6), [4])
        script.move("stonemason_work", 50, at(-22, -288, 180, -284), at(3, -299, 158, -297), int2(0, 6), [5])
        script.move("stonemason_walk", 30, at(3, -299, 158, -297), at(-47, -284, 188, -272), int2(4, 2), [6])
        script.move("stonemason_work", 100, at(-47, -284, 188, -272), at(-23, -305, 146, -284), int2(7, 5), [7])
        script.stay("stonemason_work_2", 60, at(-23, -305, 146, -284), int2(0, 6), [8])
        script.stay("stonemason_work", 60, at(-23, -305, 146, -284), int2(7, 5), [7])
    }

    function stage_13_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_13_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 60, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(2, 0), [2])
        script.move("stonemason_walk", 80, at(-18, -221, 314, -286), at(125, -267, 222, -357), int2(0, 6), [3])
        script.move("stonemason_climb_up", 80, at(125, -267, 222, -357), at(123, -330, 96, -356), int2(1, 0), [4])
        script.move("stonemason_work", 80, at(123, -330, 96, -356), at(169, -336, 84, -379), int2(7, 5), [5])
        script.move("stonemason_work", 80, at(169, -336, 84, -379), at(211, -351, 54, -400), int2(7, 5), [6])
        script.move("stonemason_work_2", 80, at(211, -351, 54, -400), at(169, -336, 84, -379), int2(6, 4), [7])
        script.move("stonemason_work_2", 80, at(169, -336, 84, -379), at(123, -330, 96, -356), int2(6, 4), [8])
        script.move("stonemason_climb_up", 80, at(123, -330, 96, -356), at(125, -267, 222, -357), int2(1, 0), [9])
        script.move("stonemason_walk", 80, at(125, -267, 222, -357), at(-18, -221, 314, -286), int2(4, 2), [10])
        script.move("stonemason_walk", 60, at(-18, -221, 314, -286), at(-95, -230, 296, -248), int2(6, 4), [11])
        script.move("stonemason_walk", 60, at(-95, -230, 296, -248), at(-198, -274, 208, -196), int2(6, 4), [12])
        script.move("stonemason_walk", 80, at(-198, -274, 208, -196), at(-38, -356, 44, -276), int2(0, 6), [13])
        script.move("stonemason_climb_up", 80, at(-38, -356, 44, -276), at(-30, -408, -60, -280), int2(1, 0), [14])
        script.stay("stonemason_work", 80, at(-30, -408, -60, -280), int2(1, 7), [15])
        script.stay("stonemason_work_2", 80, at(-30, -408, -60, -280), int2(1, 7), [14])
    }

    function stage_14_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_14_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(1, 7), [2])
        script.move("stonemason_walk", 80, at(-18, -221, 314, -286), at(222, -284, 188, -406), int2(0, 6), [3])
        script.move("stonemason_walk", 60, at(222, -284, 188, -406), at(274, -364, 28, -432), int2(0, 6), [4])
        script.move("stonemason_climb_up", 60, at(274, -364, 28, -432), at(270, -427, -98, -430), int2(1, 0), [5])
        script.stay("stonemason_work", 50, at(270, -427, -98, -430), int2(6, 4), [6])
        script.move("stonemason_climb_up", 60, at(270, -427, -98, -430), at(274, -364, 28, -432), int2(1, 0), [7])
        script.move("stonemason_walk", 30, at(274, -364, 28, -432), at(308, -385, -14, -449), int2(0, 6), [8])
        script.move("stonemason_climb_up", 60, at(308, -385, -14, -449), at(305, -446, -136, -447), int2(1, 0), [9])
        script.stay("stonemason_work", 50, at(305, -446, -136, -447), int2(6, 4), [10])
        script.move("stonemason_climb_up", 60, at(305, -446, -136, -447), at(308, -385, -14, -449), int2(1, 0), [11])
        script.move("stonemason_walk", 50, at(308, -385, -14, -449), at(396, -431, -106, -493), int2(0, 6), [12])
        script.move("stonemason_walk", 50, at(396, -431, -106, -493), at(310, -481, -206, -450), int2(6, 4), [13])
        script.stay("stonemason_work_2", 60, at(310, -481, -206, -450), int2(4, 2), [14])
        script.move("stonemason_walk", 30, at(310, -481, -206, -450), at(256, -496, -236, -423), int2(6, 4), [15])
        script.stay("stonemason_work_2", 40, at(256, -496, -236, -423), int2(2, 0), [16])
        script.move("stonemason_walk", 50, at(256, -496, -236, -423), at(149, -437, -118, -369), int2(4, 2), [17])
        script.move("stonemason_climb_up", 60, at(149, -437, -118, -369), at(167, -479, -202, -378), int2(0, 1), [18])
        script.stay("stonemason_work", 50, at(167, -479, -202, -378), int2(2, 0), [19])
        script.stay("stonemason_work_2", 50, at(167, -479, -202, -378), int2(2, 0), [18])
    }

    function stage_15_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_15_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(1, 7), [2])
        script.move("stonemason_walk", 80, at(-18, -221, 314, -286), at(191, -281, 194, -390), int2(0, 6), [3])
        script.stay("stonemason_work", 50, at(191, -281, 194, -390), int2(0, 6), [4])
        script.move("stonemason_work", 60, at(191, -281, 194, -390), at(225, -264, 228, -407), int2(2, 0), [5])
        script.move("stonemason_work", 200, at(225, -264, 228, -407), at(435, -373, 10, -512), int2(0, 6), [6])
        script.move("stonemason_work", 70, at(435, -373, 10, -512), at(372, -409, -62, -481), int2(6, 4), [6])
    }

    function stage_16_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_16_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-132, -280, 196, -229), int2(7, 5), [2])
        script.stay("stonemason_work", 90, at(-132, -280, 196, -229), int2(0, 6), [3])
        script.stay("stonemason_work_2", 90, at(-132, -280, 196, -229), int2(0, 6), [4])
        script.move("stonemason_walk", 50, at(-132, -280, 196, -229), at(-14, -247, 262, -288), int2(2, 0), [5])
        script.stay("stonemason_work", 90, at(-14, -247, 262, -288), int2(4, 2), [6])
        script.stay("stonemason_work_2", 90, at(-14, -247, 262, -288), int2(4, 2), [7])
        script.move("stonemason_climb_up", 70, at(-14, -247, 262, -288), at(-23, -319, 118, -284), int2(1, 0), [8])
        script.move("stonemason_work", 90, at(-23, -319, 118, -284), at(62, -362, 32, -326), int2(6, 4), [9])
        script.move("stonemason_work", 90, at(62, -362, 32, -326), at(-23, -319, 118, -284), int2(6, 4), [8])
    }

    function stage_17_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_17_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-14, -247, 262, -288), int2(0, 6), [2])
        script.move("stonemason_climb_up", 70, at(-14, -247, 262, -288), at(-23, -319, 118, -284), int2(1, 0), [3])
        script.move("stonemason_walk", 60, at(-23, -319, 118, -284), at(62, -362, 32, -326), int2(0, 6), [4])
        script.move("stonemason_walk", 30, at(62, -362, 32, -326), at(43, -395, -34, -317), int2(7, 5), [5])
        script.move("stonemason_work", 80, at(43, -395, -34, -317), at(100, -381, -6, -345), int2(0, 6), [6])
        script.move("stonemason_work", 80, at(100, -381, -6, -345), at(183, -390, -24, -386), int2(7, 5), [7])
        script.move("stonemason_work", 80, at(183, -390, -24, -386), at(232, -420, -84, -411), int2(6, 4), [8])
        script.move("stonemason_walk", 30, at(232, -420, -84, -411), at(188, -476, -196, -389), int2(6, 4), [9])
        script.move("stonemason_work", 80, at(188, -476, -196, -389), at(139, -452, -148, -364), int2(6, 4), [10])
        script.move("stonemason_work", 80, at(139, -452, -148, -364), at(86, -452, -148, -338), int2(7, 5), [10])
    }

    function stage_18_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_18_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-14, -247, 262, -288), int2(0, 6), [2])
        script.move("stonemason_climb_up", 70, at(-14, -247, 262, -288), at(-23, -319, 118, -284), int2(1, 0), [3])
        script.move("stonemason_walk", 60, at(-23, -319, 118, -284), at(62, -362, 32, -326), int2(0, 6), [4])
        script.move("stonemason_walk", 30, at(62, -362, 32, -326), at(100, -381, -6, -345), int2(0, 6), [5])
        script.move("stonemason_walk", 40, at(100, -381, -6, -345), at(183, -390, -24, -386), int2(1, 7), [6])
        script.move("stonemason_walk", 40, at(183, -390, -24, -386), at(232, -420, -84, -411), int2(0, 6), [7])
        script.move("stonemason_walk", 40, at(232, -420, -84, -411), at(256, -448, -140, -423), int2(7, 5), [8])
        script.move("stonemason_work", 80, at(256, -448, -140, -423), at(352, -500, -244, -471), int2(6, 4), [9])
        script.move("stonemason_walk", 40, at(352, -500, -244, -471), at(319, -528, -300, -454), int2(6, 4), [10])
        script.move("stonemason_work", 80, at(319, -528, -300, -454), at(224, -482, -208, -407), int2(6, 4), [])
    }

    function stage_19_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_19_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-18, -221, 314, -286), int2(1, 7), [2])
        script.move("stonemason_walk", 80, at(-18, -221, 314, -286), at(175, -285, 186, -382), int2(0, 6), [3])
        script.move("stonemason_climb_up", 50, at(175, -285, 186, -382), at(188, -327, 102, -389), int2(1, 0), [4])
        script.move("stonemason_work", 80, at(188, -327, 102, -389), at(238, -303, 150, -414), int2(0, 6), [5])
        script.move("stonemason_work", 130, at(238, -303, 150, -414), at(447, -414, -72, -518), int2(6, 4), [6])
        script.move("stonemason_work", 80, at(447, -414, -72, -518), at(355, -446, -136, -472), int2(0, 6), [7])
        script.move("stonemason_walk", 20, at(355, -446, -136, -472), at(374, -464, -172, -482), int2(0, 6), [8])
        script.stay("stonemason_work", 80, at(374, -464, -172, -482), int2(4, 2), [8])
    }

    function stage_20_stonemason(var p : building_static_params) {
        var script & = unsafe(p.alexandria_library().anim_scripts.add("stage_20_stonemason", entry = choices([0])))
        script.stay("stonemason_block", 50, at(-95, -230, 296, -248), int2(0, 6), [1])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-156, -281, 194, -217), int2(6, 4), [2])
        script.move("stonemason_work", 90, at(-156, -281, 194, -217), at(-153, -345, 66, -219), int2(7, 5), [3])
        script.move("stonemason_walk", 50, at(-153, -345, 66, -219), at(-156, -281, 194, -217), int2(3, 1), [4])
        script.move("stonemason_walk", 50, at(-156, -281, 194, -217), at(-95, -230, 296, -248), int2(2, 0), [5])
        script.move("stonemason_walk", 50, at(-95, -230, 296, -248), at(-7, -207, 342, -292), int2(1, 7), [6])
        script.move("stonemason_work", 90, at(-7, -207, 342, -292), at(111, -208, 340, -350), int2(1, 7), [6])
    }
}

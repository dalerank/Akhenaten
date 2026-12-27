module monument

require building_base public
require building_config public

function add_entries(var points; part, first_height, last_height : int) {
    for (height in range(first_height, last_height + 1)) {
        points.add(part = part, height = height)
    }
}

function add_pairs(var list; pairs : array<int2>) {
    for (pair in pairs) {
        list.add(first = pair.x, second = pair.y)
    }
}

function add_worker_images(var images) {
    images.add("carpenter_walk", pack = int(Pack.spr_main), id = 145, frames = 12, step = 8)
    images.add("carpenter_work", pack = int(Pack.spr_main), id = 147, frames = 7, step = 8)
    images.add("carpenter_work_2", pack = int(Pack.spr_main), id = 148, frames = 7, step = 8)
    images.add("carpenter_slide_down", pack = int(Pack.spr_main), id = 146, frames = 8)
    images.add("carpenter_slide_down_end", pack = int(Pack.spr_main), id = 146, offset = 7)
    images.add("carpenter_stand", pack = int(Pack.spr_main), id = 145, offset = 10)
    images.add("carpenter_climb_up", pack = int(Pack.spr_main), id = 149, frames = 12, step = 2)
    images.add("stonemason_walk", pack = int(Pack.spr_main), id = 150, frames = 12, step = 8)
    images.add("stonemason_work", pack = int(Pack.spr_main), id = 152, frames = 7, step = 8)
    images.add("stonemason_slide_down", pack = int(Pack.spr_main), id = 151, frames = 8)
    images.add("stonemason_slide_down_end", pack = int(Pack.spr_main), id = 151, offset = 7)
    images.add("stonemason_block", pack = int(Pack.spr_main), id = 155, frames = 12, step = 8)
    images.add("stonemason_work_2", pack = int(Pack.spr_main), id = 153, frames = 7, step = 8)
    images.add("stonemason_climb_up", pack = int(Pack.spr_main), id = 154, frames = 12, step = 2)
}

struct Monument : BuildingBase {
    function monument_config(var p : building_static_params; help_link : string) {
        self.monument_flags(p)
        p {
            info_sound = "Wavs/rock3.wav"

            meta { text_id = 178; help_link = help_link }
        }
    }

    function monument_flags(var p : building_static_params) {
        p {
            fire_proof = true
            damage_proof = true

            flags { is_monument = true; non_deletable = true }
        }
    }

    function pack_after(first : Pack; count : int) : Pack {
        return unsafe(reinterpret<Pack>(int(first) + count))
    }

    function stage_art(var p : building_static_params; first : Pack; stages : int) {
        p {
            animations {
                Anim preview { pack = first; id = 1 }
                for (i in range(stages)) {
                    Anim "s{i + 1}" { pack = self.pack_after(first, i); id = 1 }
                }
            }
        }
    }
}

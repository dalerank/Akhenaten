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

struct WorkSpot {
    worker : FigureType = FigureType.none
    work : int
    point : int2
}

function at_monument_work(f : Figure) : bool {
    let action = int(f.action_state)
    return (f.figure_type == FigureType.carpenter ? action == int(CarpenterAction.work)
        : f.figure_type == FigureType.stonemason && action == int(StonemasonAction.work_obelisk))
}

struct SpotMonument : Monument {
    function stage_spots() : int {
        return 0
    }

    function stage_spot(index : int) : WorkSpot {
        return WorkSpot()
    }

    function finish_stage() {
    }

    function phase() : int {
        return int(b.monument_data().phase)
    }

    function finished() : bool {
        return self.phase() == MONUMENT_FINISHED
    }

    function stage_started() : bool {
        let site = b.monument_data()
        for (i in range(self.stage_spots())) {
            if (int(site.spots[i].work) > 0) {
                return true
            }
        }
        return false
    }

    function spot_worker(index : int) : int {
        let worker = int(b.monument_data().spots[index].worker)
        if (worker == 0) {
            return 0
        }
        let f & = get_figure(worker)
        return f.alive && f.at_monument_work() && int(f.destination_building_id) == int(b.id) ? worker : 0
    }

    function free_spot(trade : int) : int {
        if (self.finished()) {
            return -1
        }
        let site = b.monument_data()
        let started = self.stage_started()
        for (i in range(self.stage_spots())) {
            let has_work = !started || int(site.spots[i].work) > 0
            if (has_work && int(self.stage_spot(i).worker) == trade && self.spot_worker(i) == 0) {
                return i
            }
        }
        return -1
    }

    function held_spot(worker : int; trade : int) : int {
        let site = b.monument_data()
        for (i in range(self.stage_spots())) {
            let held = int(site.spots[i].worker) == worker && int(site.spots[i].work) > 0
            if (held && int(self.stage_spot(i).worker) == trade) {
                return i
            }
        }
        return -1
    }

    function take_spot(worker : int; trade : int) : int {
        let spot = self.free_spot(trade)
        if (spot < 0) {
            return -1
        }
        var site = b.monument_data()
        if (!self.stage_started()) {
            for (i in range(self.stage_spots())) {
                site.spots[i].work = uint16(self.stage_spot(i).work)
            }
        }
        site.spots[spot].worker = uint16(worker)
        return spot
    }

    function needs_worker(kind : int) : bool {
        return self.free_spot(kind) >= 0
    }

    function work_tick(worker : int) : bool {
        let trade = int(get_figure(worker).figure_type)
        let held = self.held_spot(worker, trade)
        let spot = held >= 0 ? held : self.take_spot(worker, trade)
        if (spot < 0) {
            return true
        }
        var site = b.monument_data()
        let left = int(site.spots[spot].work) - 1
        site.spots[spot].work = uint16(left)
        if (left > 0) {
            return false
        }
        site.spots[spot].worker = uint16(0)
        if (!self.stage_started()) {
            self.finish_stage()
        }
        return true
    }

    function on_phase_changed(before, now : int) {
        for (spot in b.monument_data().spots) {
            spot.work = uint16(0)
            spot.worker = uint16(0)
        }
    }

    function draw_workers() {
        for (i in range(self.stage_spots())) {
            let worker = self.spot_worker(i)
            let image = worker != 0 ? int(get_figure(worker).main_image_id) : 0
            if (image > 0) {
                b.draw_ornament_sprite(image, self.stage_spot(i).point)
            }
        }
    }
}

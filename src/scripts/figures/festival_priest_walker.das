module festival_priest_walker

require service_walker
require figure_data
require figure_config

enum Action {
    created = 8
    picking_spot = 9
    walking = 10
    arrived = 11
}

struct Config {
    trips : int = 10
    square_size : int = 5
    square_center : int = 2
}

struct Look {
    home : BuildingType
    walker : FigureType
    anim : string
}

struct CelebrantHome {
    group : int
    building : BuildingType
}

struct CountsAs {
    building : BuildingType
    counted : BuildingType
}

struct PriestData {
    trips : int8
    look : uint16
}

let settings = Config()

let default_look = Look(walker = FigureType.nobles, anim = "patrician_walk")
let looks = fixed_array(
    Look(home = BuildingType.bandstand, walker = FigureType.musician, anim = "musician_walk"),
    Look(home = BuildingType.conservatory, walker = FigureType.musician, anim = "musician_walk"),
    Look(home = BuildingType.booth, walker = FigureType.juggler, anim = "juggler_walk"),
    Look(home = BuildingType.senet_house, walker = FigureType.juggler, anim = "juggler_walk"),
    Look(home = BuildingType.juggler_school, walker = FigureType.juggler, anim = "juggler_walk"),
    Look(home = BuildingType.pavillion, walker = FigureType.dancer, anim = "dancer_walk"),
    Look(home = BuildingType.dance_school, walker = FigureType.dancer, anim = "dancer_walk"),
    Look(home = BuildingType.scribal_school, walker = FigureType.teacher, anim = "teacher_walk"),
    Look(home = BuildingType.library, walker = FigureType.teacher, anim = "teacher_walk"),
    Look(home = BuildingType.zoo, walker = FigureType.zookeeper, anim = "zookeeper_walk"),
    Look(home = BuildingType.temple_osiris, walker = FigureType.priest, anim = "priest_osiris_walk"),
    Look(home = BuildingType.temple_complex_osiris, walker = FigureType.priest, anim = "priest_osiris_walk"),
    Look(home = BuildingType.temple_ra, walker = FigureType.priest, anim = "priest_ra_walk"),
    Look(home = BuildingType.temple_complex_ra, walker = FigureType.priest, anim = "priest_ra_walk"),
    Look(home = BuildingType.temple_ptah, walker = FigureType.priest, anim = "priest_ptah_walk"),
    Look(home = BuildingType.temple_complex_ptah, walker = FigureType.priest, anim = "priest_ptah_walk"),
    Look(home = BuildingType.temple_seth, walker = FigureType.priest, anim = "priest_seth_walk"),
    Look(home = BuildingType.temple_complex_seth, walker = FigureType.priest, anim = "priest_seth_walk"),
    Look(home = BuildingType.temple_bast, walker = FigureType.priest, anim = "priest_bast_walk"),
    Look(home = BuildingType.temple_complex_bast, walker = FigureType.priest, anim = "priest_bast_walk")
)

let group_rates = fixed_array(15, 20, 30, 35)
let celebrant_homes = fixed_array(
    CelebrantHome(group = 0, building = BuildingType.scribal_school),
    CelebrantHome(group = 0, building = BuildingType.library),
    CelebrantHome(group = 1, building = BuildingType.house_common_manor),
    CelebrantHome(group = 1, building = BuildingType.house_spacious_manor),
    CelebrantHome(group = 1, building = BuildingType.house_elegant_manor),
    CelebrantHome(group = 1, building = BuildingType.house_stately_manor),
    CelebrantHome(group = 1, building = BuildingType.house_modest_estate),
    CelebrantHome(group = 1, building = BuildingType.house_palatial_estate),
    CelebrantHome(group = 2, building = BuildingType.temple_osiris),
    CelebrantHome(group = 2, building = BuildingType.temple_ra),
    CelebrantHome(group = 2, building = BuildingType.temple_ptah),
    CelebrantHome(group = 2, building = BuildingType.temple_seth),
    CelebrantHome(group = 2, building = BuildingType.temple_bast),
    CelebrantHome(group = 2, building = BuildingType.temple_complex_osiris),
    CelebrantHome(group = 2, building = BuildingType.temple_complex_ra),
    CelebrantHome(group = 2, building = BuildingType.temple_complex_ptah),
    CelebrantHome(group = 2, building = BuildingType.temple_complex_seth),
    CelebrantHome(group = 2, building = BuildingType.temple_complex_bast),
    CelebrantHome(group = 3, building = BuildingType.booth),
    CelebrantHome(group = 3, building = BuildingType.bandstand),
    CelebrantHome(group = 3, building = BuildingType.pavillion),
    CelebrantHome(group = 3, building = BuildingType.senet_house),
    CelebrantHome(group = 3, building = BuildingType.juggler_school),
    CelebrantHome(group = 3, building = BuildingType.conservatory),
    CelebrantHome(group = 3, building = BuildingType.pavillion)
)

let active_counts_as = fixed_array(
    CountsAs(building = BuildingType.bandstand, counted = BuildingType.booth),
    CountsAs(building = BuildingType.bandstand, counted = BuildingType.bandstand),
    CountsAs(building = BuildingType.pavillion, counted = BuildingType.booth),
    CountsAs(building = BuildingType.pavillion, counted = BuildingType.bandstand),
    CountsAs(building = BuildingType.pavillion, counted = BuildingType.pavillion)
)

function look_of(building : BuildingType) : Look {
    for (look in looks) {
        if (look.home == building) {
            return look
        }
    }
    return default_look
}

function counted_as(building, counted : BuildingType) : bool {
    var listed = false
    for (row in active_counts_as) {
        if (row.building == building) {
            if (row.counted == counted) {
                return true
            }
            listed = true
        }
    }
    return !listed && building == counted
}

function is_active(b : Building) : bool {
    return b.is_main && (b.is_house ? b.house_population != 0 : b.num_workers != 0)
}

function can_celebrate(b : Building) : bool {
    return b.is_lived_in ? b.house_population != 0 : b.num_workers != 0
}

function count_active_homes(var active : int[4]) {
    for (id in range(1, MAX_BUILDINGS)) {
        let b = building_at(id)
        if (b != null && is_active(*b)) {
            for (home in celebrant_homes) {
                if (counted_as(b.building_type, home.building)) {
                    active[home.group]++
                }
            }
        }
    }
}

function share_celebrants(size : int; var wanted : int[4]) {
    var active : int[4]
    count_active_homes(active)
    var carry = 0
    for (group in range(length(group_rates))) {
        let share = carry + group_rates[group] * size / 100
        wanted[group] = min(share, active[group])
        carry = share - wanted[group]
    }
}

function spawn_celebrant(var b : Building) {
    let road = b.road_access_tile()
    if (!road.valid) {
        return
    }
    var f = figure_create(FigureType.festival_priest, road, DIR_TOP_RIGHT)
    if (int(f.id) == 0) {
        return
    }
    b.fill_slot(BuildingSlot.service, *f)
    f.set_home(b)
    f.advance_action(int(Action.created))
    f.wait_ticks = int16(0)
    let look = look_of(b.building_type)
    data(*f, type<PriestData>).look = uint16(int(look.walker))
    f.take_name(look.walker)
}

[script_call]
function spawn_festival_priests(size : int) {
    var wanted : int[4]
    share_celebrants(size, wanted)
    for (id in range(1, MAX_BUILDINGS)) {
        var b = building_at(id)
        if (b == null || !can_celebrate(*b.main)) {
            continue
        }
        if (wanted[0] + wanted[1] + wanted[2] + wanted[3] == 0) {
            return
        }
        for (home in celebrant_homes) {
            if (home.building == b.building_type && wanted[home.group] > 0) {
                wanted[home.group]--
                spawn_celebrant(*b)
            }
        }
    }
}

[script_call]
function festival_walker(id : int) : int {
    return int(data(figure_record(id), type<PriestData>).look)
}

[figure(type=festival_priest)]
struct FestivalPriestWalker : ServiceWalker {
    d : PriestData?

    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.religion
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            permission = Permission.entertainer

            animations {
                Anim musician_walk { pack = Pack.spr_main; id = 191; max_frames = 12 }
                Anim juggler_walk { pack = Pack.spr_main; id = 130; max_frames = 12 }
                Anim dancer_walk { pack = Pack.spr_main; id = 128; max_frames = 12 }
                Anim teacher_walk { pack = Pack.spr_main; id = 57; max_frames = 12 }
                Anim zookeeper_walk { pack = Pack.expansion_spr; id = 20; max_frames = 12 }
                Anim priest_osiris_walk { pack = Pack.spr_main; id = 197; max_frames = 12 }
                Anim priest_ra_walk { pack = Pack.spr_main; id = 210; max_frames = 12 }
                Anim priest_ptah_walk { pack = Pack.spr_main; id = 187; max_frames = 12 }
                Anim priest_seth_walk { pack = Pack.spr_main; id = 193; max_frames = 12 }
                Anim priest_bast_walk { pack = Pack.spr_main; id = 208; max_frames = 12 }
                Anim patrician_walk { pack = Pack.spr_main; id = 199; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.festival_priest) }
            }

            sounds {
                Sound osiris_god_love_festival { file = "priest_osiris_e01.wav"; text = "#osiris_god_love_festival" }
                Sound ra_god_love_festival { file = "priest_ra_e01.wav"; text = "#ra_god_love_festival" }
                Sound ptah_god_love_festival { file = "priest_ptah_e01.wav"; text = "#ptah_god_love_festival" }
                Sound seth_god_love_festival { file = "priest_seth_e01.wav"; text = "#seth_god_love_festival" }
                Sound bast_god_love_festival { file = "priest_bast_e01.wav"; text = "#bast_god_love_festival" }
                Sound juggler_i_like_festivals { file = "juggler_e01.wav" }
                Sound musician_i_like_festivals { file = "musician_e01.wav" }
                Sound dancer_i_like_festivals { file = "dancer_e01.wav" }
            }
        }
    }

    function post_load() {
        f.default_post_load()
        if (int(d.look) == 0) {
            self.take_look()
        }
    }

    function take_look() {
        let home = f.home
        if (home.valid) {
            d.look = uint16(int(look_of(home.building_type).walker))
        }
    }

    function go_to_square() {
        let square = festival_square_tile()
        f.terrain_usage = uint8(TerrainUsage.roads)
        d.trips = int8(settings.trips)
        f.set_destination(Tile(square.x + settings.square_center, square.y + settings.square_center))
        f.advance_action(int(Action.walking))
    }

    function random_step() : int {
        return random_crt() * settings.square_size / 32768
    }

    function pick_spot() {
        let square = festival_square_tile()
        f.terrain_usage = uint8(TerrainUsage.any)
        if (!square.valid) {
            f.poof()
            return
        }
        var spot = f.tile
        while (spot == f.tile) {
            let y = square.y + self.random_step()
            let x = square.x + self.random_step()
            spot = Tile(x, y)
        }
        f.set_destination(spot)
        f.advance_action(int(Action.walking))
    }

    function arrive() {
        f.direction = f.previous_tile_direction
        f.advance_action(int(Action.arrived))
    }

    function walk() {
        f.move_ticks(1)
        let direction = int(f.direction)
        if (direction == DIR_NONE) {
            self.arrive()
        } elif (direction == DIR_CAN_NOT_REACH) {
            f.poof()
        } elif (direction == DIR_REROUTE) {
            f.route_remove()
            self.arrive()
            d.trips = int8(0)
        }
    }

    function rest() {
        d.trips = int8(int(d.trips) - 1)
        if (int(d.trips) > 0) {
            f.advance_action(int(Action.picking_spot))
        } else {
            f.poof()
        }
    }

    function action() {
        let state = int(f.action_state)
        if (state == int(Action.created)) {
            self.go_to_square()
        } elif (state == int(Action.picking_spot)) {
            self.pick_spot()
        } elif (state == int(Action.walking)) {
            self.walk()
        } elif (state == int(Action.arrived)) {
            self.rest()
        } else {
            f.advance_action(int(Action.picking_spot))
            f.terrain_usage = uint8(TerrainUsage.roads)
        }
        self.take_look()
    }

    function animation() {
        let home = f.home
        if (home.valid) {
            f.set_animation(look_of(home.building_type).anim)
        }
    }

    function phrase_key() : string {
        let home = figure_home_type(int(f.id))
        if (home == BuildingType.temple_osiris || home == BuildingType.temple_complex_osiris) {
            return "osiris_god_love_festival"
        } elif (home == BuildingType.temple_ra || home == BuildingType.temple_complex_ra) {
            return "ra_god_love_festival"
        } elif (home == BuildingType.temple_ptah || home == BuildingType.temple_complex_ptah) {
            return "ptah_god_love_festival"
        } elif (home == BuildingType.temple_seth || home == BuildingType.temple_complex_seth) {
            return "seth_god_love_festival"
        } elif (home == BuildingType.temple_bast || home == BuildingType.temple_complex_bast) {
            return "bast_god_love_festival"
        } elif (home == BuildingType.juggler_school) {
            return "juggler_i_like_festivals"
        } elif (home == BuildingType.conservatory) {
            return "musician_i_like_festivals"
        } elif (home == BuildingType.dance_school) {
            return "dancer_i_like_festivals"
        }
        return "empty"
    }
}

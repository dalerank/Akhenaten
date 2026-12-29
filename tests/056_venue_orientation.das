require tests/integral_test

// The roads under a venue give its orientation on the map and the camera only turns the view: the ghost, the placed tile
// and the latched stands stay put. A festival square is 5x5 and a city has one.

struct Venue {
    kind : BuildingType
    mode : VenueModeOrientation
    size : int

    function const cursor(origin : int2; camera : int) : int2 {
        let far = self.size - 1
        return origin + int2(camera == 2 || camera == 4 ? far : 0, camera == 4 || camera == 6 ? far : 0)
    }

    function const orientation(origin : int2; camera : int = 0) : int {
        return map_venue_build_orientation(self.cursor(origin, camera), int(self.mode))
    }

    function const place(origin : int2; camera : int = 0) : int {
        let id = test_building_place(self.kind, self.cursor(origin, camera))
        if (check_building_placed(id, self.kind)) {
            check_equal(building_tile(id), origin, "the tile of {self.kind} with the camera {camera}")
        }
        return id
    }
}

let CAMERAS = fixed_array(0, 2, 4, 6)

let BOOTH = Venue(kind = BuildingType.booth, mode = VenueModeOrientation.booth, size = 2)
let BANDSTAND = Venue(kind = BuildingType.bandstand, mode = VenueModeOrientation.bandstand, size = 3)
let PAVILION = Venue(kind = BuildingType.pavillion, mode = VenueModeOrientation.pavilion, size = 4)
let FESTIVAL = Venue(kind = BuildingType.festival_square, mode = VenueModeOrientation.festival_square, size = 5)

let CROSSING = fixed_array(
    ".#.",
    "###",
    ".#.")
let BANDSTAND_ROADS = fixed_array(
    ".#.",
    ".#.",
    "###")
let BANDSTAND_TURNED_ROADS = fixed_array(
    "#..",
    "###",
    "#..")
let PAVILION_ROADS = fixed_array(
    "..#.",
    "..#.",
    "..#.",
    "####")
let PAVILION_MIRRORED_ROADS = fixed_array(
    ".#..",
    ".#..",
    ".#..",
    "####")
let FESTIVAL_ROADS = fixed_array(
    "..#..",
    "..#..",
    "#####",
    "..#..",
    "..#..")

function turn_camera(orientation : int) {
    camera_rotate_north()
    for (_ in range(orientation / 2)) {
        camera_rotate_right()
    }
    check_equal(camera_orientation(), orientation, "the camera")
}

function paint_roads(origin : int2; rows) {
    for (row, y in rows, count()) {
        for (x in range(length(row))) {
            if (character_at(row, x) == '#') {
                map_terrain_add(origin + int2(x, y), TERRAIN_ROAD)
            }
        }
    }
}

function check_latch(id : int; origin, main, second : int2) {
    let venue = building_at(id).entertainment()
    check_equal(map_tile_at_grid_offset(int(venue.latched_venue_main_grid_offset)), origin + main, "the main stand")
    check_equal(map_tile_at_grid_offset(int(venue.latched_venue_add_grid_offset)), origin + second, "the second stand")
}

function check_cameras(venue : Venue; start : int2; step : int; roads) : int {
    var last = 0
    for (camera, slot in CAMERAS, count()) {
        turn_camera(camera)
        let origin = start + int2(slot * step, 0)
        paint_roads(origin, roads)
        check(venue.orientation(origin, camera) >= 0, "the ghost of {venue.kind} with the camera {camera}")
        last = venue.place(origin, camera)
    }
    return last
}

function check_booth_on_other_corners(start : int2) {
    turn_camera(0)
    for (corner, half in fixed_array(int2(0, 1), int2(0, 0), int2(1, 0)), range(1, 4)) {
        let origin = start + int2((half - 1) * 8, 0)
        paint_roads(origin + corner - int2(1), CROSSING)
        check_equal(BOOTH.orientation(origin), 2 * half, "the orientation of a booth with the crossing on {corner}")
        BOOTH.place(origin)
    }
}

function check_turned_bandstand(origin : int2) {
    turn_camera(0)
    paint_roads(origin, BANDSTAND_TURNED_ROADS)
    check_equal(BANDSTAND.orientation(origin) / 2, 1, "the orientation of a turned bandstand")
    check_latch(BANDSTAND.place(origin), origin, int2(1, 0), int2(2, 0))
}

function check_latch_stays(id : int) {
    let venue = building_at(id).entertainment()
    let main = int(venue.latched_venue_main_grid_offset)
    let second = int(venue.latched_venue_add_grid_offset)
    check(main != 0 && second != 0, "the pavilion has latched stands")
    for (camera in CAMERAS) {
        turn_camera(camera)
        check_equal(int(venue.latched_venue_main_grid_offset), main, "the main stand with the camera {camera}")
        check_equal(int(venue.latched_venue_add_grid_offset), second, "the second stand with the camera {camera}")
    }
}

function check_mirrored_pavilion(origin : int2) {
    turn_camera(0)
    paint_roads(origin, PAVILION_MIRRORED_ROADS)
    check_equal(PAVILION.orientation(origin), 1, "the orientation of a mirrored pavilion")
    check_latch(PAVILION.place(origin), origin, int2(0, 0), int2(0, 1))
}

function check_one_festival_square(origin : int2) {
    check_equal(building_params(FESTIVAL.kind).building_size, FESTIVAL.size, "the size of a festival square")
    turn_camera(2)
    paint_roads(origin, FESTIVAL_ROADS)
    check(FESTIVAL.orientation(origin, 2) >= 0, "the ghost of a festival square")
    FESTIVAL.place(origin, 2)

    turn_camera(0)
    let other = origin + int2(20, 0)
    paint_roads(other, FESTIVAL_ROADS)
    check(FESTIVAL.orientation(other) >= 0, "the ghost of a second festival square")
    check_equal(test_building_place(FESTIVAL.kind, other), 0, "a second festival square")
}

function check_view_follows_camera(origin : int2) {
    paint_roads(origin, BANDSTAND_ROADS)
    turn_camera(0)
    let on_map = BANDSTAND.orientation(origin)
    check(on_map >= 0, "the orientation on the map")
    for (camera in CAMERAS) {
        turn_camera(camera)
        check_equal(BANDSTAND.orientation(origin, camera), (on_map + 8 - camera) % 8, "the view with the camera {camera}")
    }
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(1000000)
    let center = map_center()
    check_cameras(BOOTH, center - int2(36, 30), 8, CROSSING)
    check_booth_on_other_corners(center - int2(36, 22))
    check_cameras(BANDSTAND, center - int2(36, 10), 10, BANDSTAND_ROADS)
    check_turned_bandstand(center + int2(20, -10))
    check_latch_stays(check_cameras(PAVILION, center + int2(-36, 10), 12, PAVILION_ROADS))
    check_mirrored_pavilion(center + int2(20, 10))
    check_one_festival_square(center + int2(-10, 30))
    check_view_follows_camera(center + int2(20, 30))
}

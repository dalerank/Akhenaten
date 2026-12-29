require tests/integral_test

// The shows of a booth, a pavilion and a bandstand move: seven ticks later every performer is on another frame. The frames
// need the Pharaoh images, the timing of the juggler does not.

struct Show {
    venue : BuildingType
    key : string
}

let SHOWS = fixed_array(
    Show(venue = BuildingType.booth, key = "juggler"),
    Show(venue = BuildingType.pavillion, key = "juggler"),
    Show(venue = BuildingType.pavillion, key = "musician_sn"),
    Show(venue = BuildingType.pavillion, key = "musician_we"),
    Show(venue = BuildingType.pavillion, key = "dancer"),
    Show(venue = BuildingType.bandstand, key = "juggler"),
    Show(venue = BuildingType.bandstand, key = "musician_sn"))
let JUGGLER_TIMING = int2(26, 2)
let ANIMATION_SLOTS = 4
let VISIT_DAYS = 30

struct Venues {
    booth : int
    pavilion : int
    bandstand : int

    function slot_frame(id : int; key : string) : int {
        for (slot in range(ANIMATION_SLOTS)) {
            if (test_building_slot_anim_key(id, slot) == key) {
                return test_building_slot_anim_frame(id, slot) + 1
            }
        }
        return 0
    }

    function frame(show : Show) : int {
        if (show.venue == BuildingType.bandstand) {
            return self.slot_frame(self.bandstand, show.key)
        }
        let id = show.venue == BuildingType.booth ? self.booth : self.pavilion
        return test_building_sprite_frame_of(id, building_params(show.venue).first_image(show.key))
    }

    function frames() : array<int> {
        return <- [for (show in SHOWS); self.frame(show)]
    }
}

function place_venue(kind : BuildingType; tile : int2; roads; workers : int) : int {
    for (road in roads) {
        map_terrain_add(tile + road, TERRAIN_ROAD)
    }
    let id = test_building_place(kind, tile)
    if (check_building_placed(id, kind)) {
        test_building_set_workers(id, workers)
        for (visitor in fixed_array("juggler_visited", "musician_visited", "dancer_visited")) {
            check(test_entertainment_set(id, visitor, VISIT_DAYS), "{visitor} of {kind}")
        }
        test_building_update_day(id)
    }
    return id
}

[export]
function run_test() {
    for (kind in fixed_array(BuildingType.booth, BuildingType.pavillion)) {
        check_equal(test_building_anim_timing(kind, "juggler"), JUGGLER_TIMING, "the timing of the juggler of {kind}")
    }

    test_reload_city_session()
    test_set_treasury(1000000)
    camera_rotate_north()
    let center = map_center()
    let booth = place_venue(BuildingType.booth, center - int2(30, 20),
        fixed_array(int2(1, 0), int2(0, 1), int2(1, 1), int2(1, 2), int2(2, 1)), 8)
    let pavilion = place_venue(BuildingType.pavillion, center - int2(10, 20),
        fixed_array(int2(2, 0), int2(2, 1), int2(2, 2), int2(0, 3), int2(1, 3), int2(2, 3), int2(3, 3)), 20)
    let bandstand = place_venue(BuildingType.bandstand, center - int2(20, 20),
        fixed_array(int2(0, 0), int2(0, 1), int2(0, 2), int2(1, 1), int2(2, 1)), 12)
    if (image_size(image_id(Pack.spr_ambient, 7, 0)).y <= 0) {
        return
    }

    var venues = Venues(booth = booth, pavilion = pavilion, bandstand = bandstand)
    test_run_ticks(2)
    test_camera_center_building(bandstand)
    test_draw_frames(1)
    let before <- venues.frames()
    test_run_ticks(7)
    test_draw_frames(1)
    let after <- venues.frames()
    for (show, first, second in SHOWS, before, after) {
        check(first > 0, "{show.key} of {show.venue} is drawn")
        check_not_equal(second, first, "the frame of {show.key} of {show.venue}")
    }
}

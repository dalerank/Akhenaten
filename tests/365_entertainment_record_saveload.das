require tests/integral_test

let BOOTH_ROADS = fixed_array(
    ".#.",
    "###",
    ".#.")
let BANDSTAND_ROADS = fixed_array(
    "#..",
    "###",
    "#..")
let PAVILION_ROADS = fixed_array(
    "..#.",
    "..#.",
    "..#.",
    "####")

let WRITTEN_FIELDS = fixed_array("num_shows", "juggler_visited", "musician_visited", "dancer_visited", "play_index",
    "spawned_entertainer_days", "conservatory_help", "consume_material_id")
let WRITTEN_VALUES = fixed_array(2, 11, 12, 13, 7, 9, 42, 5)
let BOOTH_CORNER = "booth_corner_grid_offset"
let STANDS = fixed_array("latched_venue_main_grid_offset", "latched_venue_add_grid_offset")

struct SavedVenue {
    id : int
    kind : BuildingType
    fields : table<string; int>
}

function venue_fields(id : int) : table<string; int> {
    let venue = building_at(id).entertainment()
    return <- { "num_shows" => int(venue.num_shows), "juggler_visited" => int(venue.juggler_visited),
        "musician_visited" => int(venue.musician_visited), "dancer_visited" => int(venue.dancer_visited),
        "play_index" => int(venue.play_index), "spawned_entertainer_days" => int(venue.spawned_entertainer_days),
        "conservatory_help" => int(venue.conservatory_help), "consume_material_id" => int(venue.consume_material_id),
        "booth_corner_grid_offset" => int(venue.booth_corner_grid_offset),
        "latched_venue_main_grid_offset" => int(venue.latched_venue_main_grid_offset),
        "latched_venue_add_grid_offset" => int(venue.latched_venue_add_grid_offset),
        "orientation" => building_at(id).orientation }
}

function write_field(venue : SavedVenue; name : string; value : int) {
    check(test_entertainment_set(venue.id, name, value), "{venue.kind} has {name}")
}

function add_venue(var venues : array<SavedVenue>; kind : BuildingType; origin : int2; roads) {
    paint_roads(origin, roads)
    let id = test_building_place(kind, origin)
    check_building_placed(id, kind)
    venues.emplace(SavedVenue(id = id, kind = kind))
}

function check_round_trip(name : string) : string {
    let changed = string(test_save_roundtrip(name))
    check(find(changed, "error:") < 0, "{name} is saved and loaded: {changed}")
    return changed
}

function check_stands_placed(venue : SavedVenue) {
    check(venue.fields?[BOOTH_CORNER] ?? 0 != 0, "the booth corner of {venue.kind}")
    if (venue.kind != BuildingType.booth) {
        for (stand in STANDS) {
            check(venue.fields?[stand] ?? 0 != 0, "{stand} of {venue.kind}")
        }
    }
    if (venue.kind == BuildingType.bandstand) {
        check_equal(venue.fields?["orientation"] ?? 0, 1, "the orientation of the bandstand")
    }
}

function check_all_fields(venue : SavedVenue) {
    let loaded <- venue_fields(venue.id)
    for (name, saved in keys(venue.fields), values(venue.fields)) {
        check_equal(loaded?[name] ?? -1, saved, "{name} of {venue.kind} after the load")
    }
}

function check_rebuilt(venue : SavedVenue) {
    let rebuilt <- venue_fields(venue.id)
    check_equal(rebuilt?[BOOTH_CORNER] ?? -1, venue.fields?[BOOTH_CORNER] ?? 0, "the rebuilt booth corner of {venue.kind}")
    if (venue.kind != BuildingType.booth) {
        for (stand in STANDS) {
            check_equal(rebuilt?[stand] ?? -1, venue.fields?[stand] ?? 0, "the rebuilt {stand} of {venue.kind}")
        }
    }
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(1000000)
    camera_rotate_north()

    let center = map_center()
    var venues : array<SavedVenue>
    venues.add_venue(BuildingType.booth, center - int2(30, 20), BOOTH_ROADS)
    venues.add_venue(BuildingType.bandstand, center - int2(20, 20), BANDSTAND_ROADS)
    venues.add_venue(BuildingType.pavillion, center - int2(10, 20), PAVILION_ROADS)
    test_run_ticks(200)
    test_process_events()

    for (venue in venues) {
        for (name, value in WRITTEN_FIELDS, WRITTEN_VALUES) {
            venue.write_field(name, value)
        }
        venue.fields <- venue_fields(venue.id)
        venue.check_stands_placed()
    }

    let changed = check_round_trip("365_entertainment")
    check(find(changed, "buildings") < 0, "the buildings are the same after the load: {changed}")
    for (venue in venues) {
        venue.check_all_fields()
        venue.write_field(BOOTH_CORNER, 0)
        for (stand in STANDS) {
            venue.write_field(stand, 0)
        }
    }

    check_round_trip("365_entertainment_zeroed")
    for (venue in venues) {
        venue.check_rebuilt()
    }
    test_reload_city_session()
}

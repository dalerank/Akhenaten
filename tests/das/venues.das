module venues shared public

require tests/integral_test public

let BOOTH_ROADS = fixed_array(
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

function place_venue(kind : BuildingType; origin : int2; roads) : int {
    paint_roads(origin, roads)
    let id = test_building_place(kind, origin)
    check_building_placed(id, kind)
    return id
}

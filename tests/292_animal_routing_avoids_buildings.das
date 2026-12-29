require tests/animals

// Animals and hunters walk only the open tiles of the noncitizen grid: an ordinary building there is a
// "break through" tile for enemies, and an animal routed onto it gets stuck against the building.

[export]
function run_test() {
    test_reload_city_session()
    let tile = building_tile(place_hunting_lodge())
    test_map_routing_update_land()
    check(test_animal_can_travel(tile.x + 4, tile.y, tile.x + 2, tile.y), "an animal reaches the open tile at the lodge")
    check(!test_animal_can_travel(tile.x + 4, tile.y, tile.x, tile.y), "an animal does not reach the tile of the lodge")
}

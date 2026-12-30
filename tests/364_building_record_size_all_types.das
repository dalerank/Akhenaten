require tests/venues

let STEP = 3
let MAX_TRIES = 300
let ENOUGH_TYPES = 80

struct Cursor {
    size : int2
    tile : int2

    function step() {
        self.tile.x += STEP
        if (self.tile.x >= self.size.x) {
            self.tile = int2(0, self.tile.y + STEP)
            if (self.tile.y >= self.size.y * 3 / 4) {
                self.tile.y = self.size.y / 4
            }
        }
    }

    function advance() {
        self.step()
        for (_ in range(self.size.x * self.size.y / (STEP * STEP))) {
            if (test_map_inside_building_area(self.tile.x, self.tile.y) != 0) {
                return
            }
            self.step()
        }
    }

    function place() : bool {
        for (_ in range(MAX_TRIES)) {
            if (planner_accepts(self.tile)) {
                construct(self.tile, self.tile)
                return true
            }
            self.advance()
        }
        return false
    }
}

function is_venue(kind : BuildingType) : bool {
    return kind == BuildingType.booth || kind == BuildingType.bandstand || kind == BuildingType.pavillion
}

function place_all_types() : int {
    var cursor = Cursor(size = map_size(), tile = int2(0, map_size().y / 4))
    cursor.advance()
    var placed = 0
    for (number in range(1, int(BuildingType.max))) {
        let kind = unsafe(reinterpret<BuildingType>(int16(number)))
        if (is_venue(kind) || empty(building_static_config_name(number)) || !test_planner_enter_build_mode(kind)) {
            continue
        }
        let start = cursor.tile
        if (cursor.place()) {
            placed++
            cursor.tile.x += building_static_building_size(kind) + 1
        } else {
            cursor.tile = start
        }
        test_planner_exit_build_mode()
    }
    return placed
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000000)
    camera_rotate_north()
    let center = map_center()
    place_venue(BuildingType.booth, center - int2(30, 20), BOOTH_ROADS)
    place_venue(BuildingType.bandstand, center - int2(20, 20), BANDSTAND_TURNED_ROADS)
    place_venue(BuildingType.pavillion, center - int2(10, 20), PAVILION_ROADS)
    let placed = 3 + place_all_types()
    check(placed >= ENOUGH_TYPES, "at least {ENOUGH_TYPES} types are placed, got {placed}")

    let changed = test_save_roundtrip("364_all_types.svx")
    check(find(changed, "error:") < 0, "the city is saved and loaded: {changed}")
    check_no_log("[record-overflow]")
}

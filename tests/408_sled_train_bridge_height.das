require tests/pyramid_crews

let STEPS_PER_TILE = 15
let TILE_CHANGE = 8
let CLIMB_TICKS = 18
let DOWN = 4

struct Crossing {
    laborer : int
    tile : int2
    train : array<int>
    entered : int
    counted : int

    function step(progress : int) {
        if (progress == TILE_CHANGE) {
            self.tile.y++
            test_figure_set_tile_raw(self.laborer, self.tile.x, self.tile.y)
        }
        test_figure_set_progress_on_tile(self.laborer, progress)
        act(self.train)
    }

    function check_puller(puller : int; before : int2; ticks : int) {
        let at = figure_get_tile(puller)
        let now = int(figure_at(puller).height_adjusted_ticks)
        if (!map_is_bridge(at)) {
            return
        }
        if (at != before) {
            check_equal(now, CLIMB_TICKS - 1, "the climb ticks on entering {at}")
            check_equal(test_figure_target_height(puller), test_map_bridge_height(at.x, at.y), "the height to reach at {at}")
            self.entered++
        } elif (ticks > 0) {
            check_equal(now, ticks - 1, "the climb ticks on {at}")
            self.counted++
        }
    }
}

[export]
function run_test() {
    start_monument_city()
    let center = map_center()
    test_prepare_shoreline_patch(center, 3, 4)
    allow_building(BuildingType.low_bridge)
    check(map_bridge_calculate_valid(center, false), "a place for a bridge")
    check_equal(map_bridge_add(center, false), 4, "the length of the bridge")

    var crossing = Crossing(tile = center - int2(0, 3))
    crossing.laborer = create_figure(FigureType.laborer, crossing.tile)
    load_sled(crossing.laborer, 1, Resource.stone)
    test_figure_set_direction(crossing.laborer, DOWN)
    crossing.train <- sled_train(crossing.laborer)
    let puller = crossing.train[0]
    for (step in range(1, STEPS_PER_TILE * 9)) {
        let before = figure_get_tile(puller)
        let ticks = int(figure_at(puller).height_adjusted_ticks)
        crossing.step(step % STEPS_PER_TILE)
        if (!check(lives(puller), "the puller lives at the step {step}")) {
            return
        }
        crossing.check_puller(puller, before, ticks)
    }
    check_equal(crossing.entered, 4, "the bridge tiles the puller entered")
    check_equal(crossing.counted, 56, "the ticks of the climb")
    for (_ in range(60)) {
        act(crossing.train)
    }
    check_equal(test_figure_current_height(puller), 0, "the height of the puller after the bridge")
}

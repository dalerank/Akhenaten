require tests/festivals

let ARRIVALS = 10
let SAVED_ARRIVALS = 4

struct Celebrant {
    home : int
    walker : FigureType
    animation : string
}

function priest_of(home : int) : int {
    return test_building_figure_id(home, int(BuildingSlot.service))
}

function check_celebrants(celebrants : array<Celebrant>) {
    check_equal(length(figures_of(PRIEST)), length(celebrants), "celebrants")
    for (celebrant in celebrants) {
        let priest = priest_of(celebrant.home)
        check_equal(figure_get_type(priest), int(PRIEST), "the celebrant of the building {celebrant.home}")
        check_equal(figure_get_home_building_id(priest), celebrant.home, "the home of the celebrant")
        check_equal(festival_walker(priest), int(celebrant.walker), "the looks of the celebrant of {celebrant.home}")
        check_equal(figure_get_action_state(priest), int(PriestAction.created), "the action of a new celebrant")
        check(map_terrain_is(figure_get_tile(priest), TERRAIN_ROAD), "a celebrant leaves on the road")
    }
}

function check_sets_out(celebrant : Celebrant) {
    let priest = priest_of(celebrant.home)
    test_figure_action_perform(priest)
    test_figure_update_animation(priest)
    check_equal(figure_get_anim_key(priest), celebrant.animation, "the animation of the celebrant")
    check_equal(test_festival_priest_trips(priest), ARRIVALS, "the walks of the celebrant")
    check_equal(figure_get_action_state(priest), int(PriestAction.walking), "the action of the celebrant")
}

function check_arrivals(priest, count : int; square : int2) {
    for (_ in range(count)) {
        let tile = next_arrival(priest) - square
        check(tile.x >= 0 && tile.x < SQUARE_SIZE && tile.y >= 0 && tile.y < SQUARE_SIZE, "the tile {tile} of the square")
    }
}

[export]
function run_test() {
    start_festival_city(30)
    let center = map_center()
    let square = center + int2(20, -2)
    place_festival_square(square)
    let ra = Celebrant(home = place_home(BuildingType.temple_ra, center + int2(-28, 1)), walker = FigureType.priest,
        animation = "priest_ra_walk")
    let osiris = Celebrant(home = place_home(BuildingType.temple_osiris, center + int2(-24, 1)), walker = FigureType.priest,
        animation = "priest_osiris_walk")
    let juggler = Celebrant(home = place_home(BuildingType.juggler_school, center + int2(-20, 1)),
        walker = FigureType.juggler, animation = "juggler_walk")
    let musician = Celebrant(home = place_home(BuildingType.conservatory, center + int2(-16, 1)),
        walker = FigureType.musician, animation = "musician_walk")
    let teacher = Celebrant(home = place_home(BuildingType.scribal_school, center + int2(-12, 1)),
        walker = FigureType.teacher, animation = "teacher_walk")
    update_festival_city()

    spawn_festival_priests(5)
    check_celebrants([ra, osiris, juggler])

    city_remove_figures(int(PRIEST))
    festival().planned_size = int(FestivalType.small)
    festival().planned_god = int(God.god_ra)
    hold_festival()
    let all <- [ra, osiris, juggler, musician, teacher]
    check_celebrants(all)
    for (celebrant in all) {
        check_sets_out(celebrant)
    }

    let priest = priest_of(ra.home)
    check_equal(next_arrival(priest), square + int2(2), "the first tile is the middle of the square")
    check_arrivals(priest, SAVED_ARRIVALS - 1, square)
    let trips = test_festival_priest_trips(priest)
    save_and_load("test_festival_priest.svx")
    check(figure_is_valid(priest), "the celebrant after loading")
    check_equal(test_festival_priest_trips(priest), trips, "the walks of the celebrant after loading")
    check_equal(festival_walker(priest), int(FigureType.priest), "the looks of the celebrant after loading")
    check_equal(figure_get_action_state(priest), int(PriestAction.arrived), "the action of the celebrant after loading")
    check_arrivals(priest, ARRIVALS - SAVED_ARRIVALS, square)
    check_equal(next_arrival(priest), NOWHERE, "the walk after the last one")
    check(!figure_is_valid(priest), "the celebrant is gone")
}

require tests/ships

// OG enemy_warship_patrol: after its wait a warship sails to the river entry, to the water at the landing point and back,
// without a landing point between the entry and the exit. Every 75 to 210 ticks it looks for a target.

struct Leg {
    from : int2
    to : int2
}

struct Patrol {
    ship : int
    ticks : int
    attacks : array<int>
    legs : array<Leg>

    function sail(count : int) {
        self.legs.clear()
        var goal = figure_get_destination_tile(self.ship)
        for (_ in range(6000)) {
            if (length(self.legs) == count) {
                return
            }
            test_figure_action_perform(self.ship)
            let action = test_figure_get_action(self.ship)
            if (action == int(ActionEnemyWarship.attacking)) {
                self.attacks.push(self.ticks)
            } elif (action != int(ActionEnemyWarship.patrolling)) {
                check(false, "a warship on patrol, action {action} in the tick {self.ticks}")
                return
            }
            let next = figure_get_destination_tile(self.ship)
            if (next != goal) {
                self.legs.push(Leg(from = figure_get_tile(self.ship), to = next))
                goal = next
            }
            self.ticks++
        }
    }
}

function near_landing(tile : int2) : bool {
    let way = tile - map_center()
    return abs(way.x) <= 3 && way.y >= 0 && way.y <= 2
}

function next_to(tile, other : int2) : bool {
    let way = tile - other
    return abs(way.x) <= 1 && abs(way.y) <= 1
}

[export]
function run_test() {
    start_lake_session()
    let center = map_center()
    test_disembark_point_add(center.x, center.y - 1)
    let entry = center + int2(7, 4)
    let exit = center + int2(-7, 4)
    set_river(entry, exit)
    var patrol = Patrol(ship = create_figure(FigureType.enemy_hittite_war_ship, center + int2(2, 5)))
    test_figure_set_wait_ticks(patrol.ship, 1)
    test_figure_action_perform(patrol.ship)
    check_equal(test_figure_get_action(patrol.ship), int(ActionEnemyWarship.patrolling), "the action after the wait")
    check_equal(figure_get_destination_tile(patrol.ship), entry, "the first goal")

    patrol.sail(3)
    if (check_equal(length(patrol.legs), 3, "legs of the patrol")) {
        check_equal(patrol.legs[0].from, entry, "the start of the first leg")
        check(near_landing(patrol.legs[0].to), "the goal of the first leg, {patrol.legs[0].to}")
        check(near_landing(patrol.legs[1].from), "the start of the second leg, {patrol.legs[1].from}")
        check_equal(patrol.legs[1].to, entry, "the goal of the second leg")
        check_equal(patrol.legs[2].from, entry, "the start of the third leg")
        check(near_landing(patrol.legs[2].to), "the goal of the third leg, {patrol.legs[2].to}")
    }

    test_invasion_points_clear()
    patrol.sail(3)
    if (check_equal(length(patrol.legs), 3, "legs without a landing point")) {
        check(next_to(patrol.legs[1].from, entry), "the leg to the exit starts at {patrol.legs[1].from}")
        check_equal(patrol.legs[1].to, exit, "the goal of the leg to the exit")
        check(next_to(patrol.legs[2].from, exit), "the leg to the entry starts at {patrol.legs[2].from}")
        check_equal(patrol.legs[2].to, entry, "the goal of the leg to the entry")
    }

    let attacks & = unsafe(patrol.attacks)
    check(length(attacks) >= 3, "looks for a target, {length(attacks)}")
    for (i in range(1, length(attacks))) {
        let gap = attacks[i] - attacks[i - 1]
        check(gap >= 76 && gap <= 211, "{gap} ticks between two looks for a target")
    }
}

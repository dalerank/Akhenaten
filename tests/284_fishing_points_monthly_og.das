require tests/land

function spot_states() : array<int2> {
    var states : array<int2>
    for (spot in figures_of(FigureType.fishing_point)) {
        states.push(int2(spot, test_fishing_spot_state(spot)))
    }
    return <- states
}

function states_over_a_month(respawn : bool) : tuple<before : string; after : string> {
    set_feature("gameplay_change_fishing_points_monthly_respawn", respawn)
    let spots <- create_fishing_spots()
    check_equal(length(spots), 2, "fishing spots")
    for (spot in spots) {
        for (_ in range(5)) {
            test_fishing_spot_og_tick(spot)
        }
    }
    let before = "{spot_states()}"
    test_city_update_month()
    check_equal(length(figures_of(FigureType.fishing_point)), 2, "fishing spots after a month")
    return (before = before, after = "{spot_states()}")
}

[export]
function run_test() {
    let kept = states_over_a_month(false)
    check_equal(kept.after, kept.before, "the fishing spots after a month")
    let respawned = states_over_a_month(true)
    check_not_equal(respawned.after, respawned.before, "the respawned fishing spots after a month")
}

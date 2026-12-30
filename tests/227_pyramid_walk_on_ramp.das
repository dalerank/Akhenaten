require tests/pyramid_crews

[export]
function run_test() {
    var crew = start_crew(MUDBRICK)
    crew.hire()
    check(pyramid_figure_begin_climb(crew.mason) != 0, "the bricklayer starts to climb")
    check_action(crew.mason, Bricklayer.climb_ramp, "at the foot of the ramp")
    let ticks = ticks_until(400) { return !lives(crew.mason) || !in_action(crew.mason, Bricklayer.climb_ramp); }
    check(ticks > 1, "the climb takes time")
    check_action(crew.mason, Bricklayer.find_part, "at the top of the ramp")
    let post = ticks_until(400) { return !in_action(crew.mason, Bricklayer.find_part); }
    check(post > 0, "the bricklayer finds a part")
    check_action(crew.mason, Bricklayer.walk_to_part, "after the search")
}

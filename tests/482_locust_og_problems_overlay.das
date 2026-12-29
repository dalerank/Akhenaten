require tests/animals

// OG problems_show_figure (widget/city_overlay_show.c): the problems overlay draws the frogs, mummies and locusts of the
// plagues and not an ordinary walker.

function check_drawn(kind : FigureType; drawn : int) {
    let figure = create_figure(kind)
    check_equal(test_overlay_show_figure(int(Overlay.problems), figure), drawn, "{kind} on the problems overlay")
}

[export]
function run_test() {
    test_reload_city_session()
    check_drawn(FigureType.locust, 1)
    check_drawn(FigureType.frog, 1)
    check_drawn(FigureType.mummy, 1)
    check_drawn(FigureType.fireman, 0)
}

require tests/integral_test

[export]
function run_test() {
    test_ensure_city_session()
    figure_follow_stop()
    check(!figure_follow_start(0), "nobody to follow")
    check(!figure_follow_enabled(), "the picture without a figure")

    let walker = create_figure(FigureType.labor_seeker, map_center())
    check(figure_follow_start(walker), "the picture starts")
    check(figure_follow_enabled(), "the picture is on")
    figure_follow_capture_if_due()
    check_equal(figure_follow_figure_id(), walker, "the figure in the picture")
    check(figure_follow_texture_id() > 0, "the picture is drawn")

    figure_follow_stop()
    check(!figure_follow_enabled(), "the picture is off")
    check_equal(figure_follow_texture_id(), 0, "the texture after the stop")

    check(figure_follow_start(walker), "the picture starts again")
    test_figure_kill(walker)
    figure_follow_capture_if_due()
    check(!figure_follow_enabled(), "the picture of a dead figure")
}

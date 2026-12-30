require tests/city_view

[export]
function run_test() {
    test_reload_city_session()
    set_feature("gameui_house_interior", true)
    look_at(create_hut(), 10)
    check_draw_changes_nothing()
}

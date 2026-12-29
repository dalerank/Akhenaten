require tests/animals

// A staffed hunting lodge sends max_hunters hunters (#421).

[export]
function run_test() {
    test_reload_city_session()
    let lodge = place_staffed_lodge()
    for (_ in range(5)) {
        test_hunting_lodge_spawn_figure(lodge)
    }
    check_equal(count_hunters(), 3, "the hunters after 5 days")
}

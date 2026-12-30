require tests/integral_test

let NO_MISSION = 999

[export]
function run_test() {
    check_equal(mission_title(NO_MISSION), "No title", "the title of a mission that is not there")
}

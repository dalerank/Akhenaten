require tests/pyramid_crews

[export]
function run_test() {
    var crew = start_crew(MUDBRICK)
    crew.hire()
    crew.place_block()
    check(lives(crew.mason), "the bricklayer stays")
    check_action(crew.mason, Bricklayer.walk_to_part, "after the block")
}

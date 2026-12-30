require tests/pyramid_crews

[export]
function run_test() {
    check_first_block(MUDBRICK, CREW_SITE, 216, true)
}

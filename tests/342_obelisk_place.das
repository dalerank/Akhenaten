require tests/monuments

[export]
function run_test() {
    check_obelisk(Obelisk(kind = BuildingType.small_obelisk, size = 3, granite = 100, stages = 10, name = "342"))
}

require tests/monuments

[export]
function run_test() {
    check_obelisk(Obelisk(kind = BuildingType.large_obelisk, size = 5, granite = 200, stages = 18, name = "348"))
}

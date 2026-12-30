require tests/industry

[export]
function run_test() {
    let ranch = check_animation_needs(BuildingType.cattle_ranch, [Resource.straw])
    building_at(ranch).num_workers = 0
    check(!animates(ranch), "a ranch without workers stands")
    building_at(ranch).consume_resource(Resource.straw, LOAD)
    check_day_stops_animation(ranch)
}

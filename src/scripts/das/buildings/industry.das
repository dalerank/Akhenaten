module industry

require building_base public
require building_data public

struct IndustryData {
    spawned_worker : uint8
    max_gatherers : uint8
    water_stored : uint8
    process_water : uint8
}

struct Industry : BuildingBase {
    function ptah_complex_bonus() : int {
        return temple_complex_id(BuildingType.temple_complex_ptah) > 0 ? b.num_workers / 2 : 0
    }

    function ptah_altar_bonus() : int {
        let has_altar = temple_complex_has_altar(BuildingType.temple_complex_ptah)
        return has_altar ? b.num_workers / 2 : 0
    }
}

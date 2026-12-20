module industry

require building_base public

struct Industry : BuildingBase {
    function ptah_complex_bonus() : int {
        return temple_complex_id(BuildingType.temple_complex_ptah) > 0 ? b.num_workers / 2 : 0
    }
}

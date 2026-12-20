module industry

require building_base public

struct Industry : BuildingBase {
    function ptah_complex_bonus() : int {
        return temple_complex_id(BUILDING_TEMPLE_COMPLEX_PTAH) > 0 ? b.num_workers / 2 : 0
    }
}

module industry

require akhenaten

struct Industry {
    b : Building?

    function ptah_complex_bonus() : int {
        return temple_complex_id(BUILDING_TEMPLE_COMPLEX_PTAH) > 0 ? b.num_workers / 2 : 0
    }
}

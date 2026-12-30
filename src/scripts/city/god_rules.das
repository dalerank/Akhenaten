module god_rules

[config_table]
function god_buildings(var gods : god_state_static_params_t_table) {
    gods.add(god = God.god_osiris, shrine_type = BuildingType.shrine_osiris, temple_type = BuildingType.temple_osiris, complex_type = BuildingType.temple_complex_osiris)
    gods.add(god = God.god_ra, shrine_type = BuildingType.shrine_ra, temple_type = BuildingType.temple_ra, complex_type = BuildingType.temple_complex_ra)
    gods.add(god = God.god_ptah, shrine_type = BuildingType.shrine_ptah, temple_type = BuildingType.temple_ptah, complex_type = BuildingType.temple_complex_ptah)
    gods.add(god = God.god_seth, shrine_type = BuildingType.shrine_seth, temple_type = BuildingType.temple_seth, complex_type = BuildingType.temple_complex_seth)
    gods.add(god = God.god_bast, shrine_type = BuildingType.shrine_bast, temple_type = BuildingType.temple_bast, complex_type = BuildingType.temple_complex_bast)
}

[on_load]
function load_god_mood_bolts() {
    add_god_mood_bolts(90, [6, 4, 2, 1, 1], [0, 0, 0, 0, 0])
    add_god_mood_bolts(80, [3, 2, 1, 1, 0], [0, 0, 0, 0, 0])
    add_god_mood_bolts(70, [2, 1, 0, 0, 0], [0, 0, 0, 0, 0])
    add_god_mood_bolts(31, [0, 0, 0, 0, 0], [0, 0, 0, 0, 0])
    add_god_mood_bolts(21, [0, 0, 0, 0, 0], [0, 0, 0, 1, 2])
    add_god_mood_bolts(11, [0, 0, 0, 0, 0], [0, 1, 1, 2, 3])
    add_god_mood_bolts(0, [0, 0, 0, 0, 0], [1, 1, 2, 4, 5])
}

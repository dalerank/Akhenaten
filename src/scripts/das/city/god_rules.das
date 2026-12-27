module god_rules

[config_table]
function god_buildings(var gods : god_state_static_params_t_table) {
    gods.add(god = God.god_osiris, shrine_type = BuildingType.shrine_osiris, temple_type = BuildingType.temple_osiris, complex_type = BuildingType.temple_complex_osiris)
    gods.add(god = God.god_ra, shrine_type = BuildingType.shrine_ra, temple_type = BuildingType.temple_ra, complex_type = BuildingType.temple_complex_ra)
    gods.add(god = God.god_ptah, shrine_type = BuildingType.shrine_ptah, temple_type = BuildingType.temple_ptah, complex_type = BuildingType.temple_complex_ptah)
    gods.add(god = God.god_seth, shrine_type = BuildingType.shrine_seth, temple_type = BuildingType.temple_seth, complex_type = BuildingType.temple_complex_seth)
    gods.add(god = God.god_bast, shrine_type = BuildingType.shrine_bast, temple_type = BuildingType.temple_bast, complex_type = BuildingType.temple_complex_bast)
}

[config_table]
function god_mood_bolts(var rows : god_mood_bolts_t_list_16) {
    rows.add(min_mood = 90, happy_ankhs = [6, 4, 2, 1, 1], wrath_bolts = [0, 0, 0, 0, 0])
    rows.add(min_mood = 80, happy_ankhs = [3, 2, 1, 1, 0], wrath_bolts = [0, 0, 0, 0, 0])
    rows.add(min_mood = 70, happy_ankhs = [2, 1, 0, 0, 0], wrath_bolts = [0, 0, 0, 0, 0])
    rows.add(min_mood = 31, happy_ankhs = [0, 0, 0, 0, 0], wrath_bolts = [0, 0, 0, 0, 0])
    rows.add(min_mood = 21, happy_ankhs = [0, 0, 0, 0, 0], wrath_bolts = [0, 0, 0, 1, 2])
    rows.add(min_mood = 11, happy_ankhs = [0, 0, 0, 0, 0], wrath_bolts = [0, 1, 1, 2, 3])
    rows.add(min_mood = 0, happy_ankhs = [0, 0, 0, 0, 0], wrath_bolts = [1, 1, 2, 4, 5])
}

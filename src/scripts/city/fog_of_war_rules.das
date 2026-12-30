module fog_of_war_rules

let NOT_SEEING = -1

[config_table]
function fog_of_war_rules(var rules : fog_of_war_config_t) {
    with (rules) {
        update_every_ticks = 5
        soft_edge_tiles = 3
        fogged_mask = 0xff606060
        edge_mask = 0xff8c8c8c
        initial_reveal_radius = 12
        default_building_radius = 3

        building_radius_by_size.add(size = 1, radius = 3, hint = "shrine, well, small house")
        building_radius_by_size.add(size = 2, radius = 4, hint = "bazaar, workshop")
        building_radius_by_size.add(size = 3, radius = 5, hint = "temple, big house")
        building_radius_by_size.add(size = 4, radius = 6, hint = "palace, mansion")
        building_radius_by_size.add(size = 5, radius = 6, hint = "large buildings")

        building_radius.add(building = BuildingType.mud_tower, radius = 10, hint = "watch tower")
        building_radius.add(building = BuildingType.brick_tower, radius = 10, hint = "watch tower")
        building_radius.add(building = BuildingType.tower, radius = 10, hint = "watch tower")
        building_radius.add(building = BuildingType.fort_infantry, radius = 8, hint = "fort")
        building_radius.add(building = BuildingType.fort_archers, radius = 8, hint = "fort")
        building_radius.add(building = BuildingType.fort_charioteers, radius = 8, hint = "fort")
        building_radius.add(building = BuildingType.village_palace, radius = 8, hint = "palace")
        building_radius.add(building = BuildingType.town_palace, radius = 8, hint = "palace")
        building_radius.add(building = BuildingType.city_palace, radius = 8, hint = "palace")
        building_radius.add(building = BuildingType.ferry, radius = 6, hint = "ferry sees across the river")
        building_radius.add(building = BuildingType.dock, radius = 6, hint = "dock sees the river")
        building_radius.add(building = BuildingType.burning_ruin, radius = NOT_SEEING, hint = "ruins do not see")

        figure_radius_by_category.add(category = FigureCategory.inactive, radius = NOT_SEEING, hint = "not on the map")
        figure_radius_by_category.add(category = FigureCategory.citizen, radius = 1, hint = "walkers")
        figure_radius_by_category.add(category = FigureCategory.armed, radius = 6, hint = "player soldiers")
        figure_radius_by_category.add(category = FigureCategory.hostile, radius = NOT_SEEING, hint = "enemies")
        figure_radius_by_category.add(category = FigureCategory.criminal, radius = NOT_SEEING, hint = "robbers, rioters")
        figure_radius_by_category.add(category = FigureCategory.native, radius = NOT_SEEING, hint = "natives")
        figure_radius_by_category.add(category = FigureCategory.animal, radius = NOT_SEEING, hint = "animals")
        figure_radius_by_category.add(category = FigureCategory.missile, radius = NOT_SEEING, hint = "arrows, spears")
        figure_radius_by_category.add(category = FigureCategory.military, radius = 6, hint = "player military")
        figure_radius_by_category.add(category = FigureCategory.transport, radius = 1, hint = "cart pushers, boats")
        figure_radius_by_category.add(category = FigureCategory.worker, radius = 1, hint = "service workers")
        figure_radius_by_category.add(category = FigureCategory.entertainer, radius = 1, hint = "entertainers")
        figure_radius_by_category.add(category = FigureCategory.religious, radius = 1, hint = "priests")
        figure_radius_by_category.add(category = FigureCategory.merchant, radius = NOT_SEEING, hint = "foreign traders and ships")
        figure_radius_by_category.add(category = FigureCategory.special, radius = 1, hint = "player special walkers")

        figure_radius.add(figure = FigureType.tower_sentry, radius = 8, hint = "sentry on the tower")
        figure_radius.add(figure = FigureType.warship, radius = 6, hint = "warship")
    }
}

module ai_governor

[config_table]
function ai_governor_defaults(var rules : ai_governor_settings_t) {
    with (rules) {
        clear_ruins = true
        cover_fire = true
        cover_collapse = true
        build_housing = true
        serve_water = true
        serve_food = true
        serve_religion = true
        serve_health = true
        serve_entertainment = true
        collect_taxes = true
        defend_city = true
        hold_funds = true
        manage_trade = true
        open_routes = true
        mine_gold = true
        catch_fish = true
        target_population = 0
        min_funds = 300
        fire_risk = 300
        collapse_risk = 300
        cover_radius = 8
        place_radius = 6
        housing_room = 16
        lots_per_day = 4
        ruins_per_day = 8
        sites_per_day = 2
        needs_per_day = 2
        tax_radius = 10
        food_months = 2
        farm_radius = 12
        farm_days = 90
        max_unemployment = 15
        labor_shortage = 10
        retry_days = 30
        retarget_distance = 4
        target_funds = 1000
        funds_margin = 1000
        max_tax_rate = 12
        wage_cut = 2
        finance_days = 30
        trade_days = 7
        trade_changes = 2
        export_keep = 400
        route_margin = 500
        route_days = 180
        mine_funds = 5000
        mine_people = 100
        mine_days = 30
        palace_radius = 20
        fish_months = 6
        fish_days = 30
        wharf_catch = 100
        wharves_per_point = 3
        boat_range = 40
        spare_workers = 3
        outpost_road = 30
        outpost_lots = 3
        outpost_radius = 4
        with (care) {
            mood_low = 55
            mood_high = 65
            tax_floor = 5
            tax_step = 3
            wages_over = 4
            square_radius = 20
            square_funds = 900
            festival_funds = 400
            god_low = 40
            god_festival_months = 6
            god_coverage = 60
            temple_funds = 1000
            health_risk = 400
            health_radius = 8
            health_days = 4
            malaria_months = 12
            malaria_months_near = 4
            malaria_people = 60
            malaria_reach = 5
            malaria_grace_days = 64
            malaria_healers = 2
            request_funds = 500
            request_margin = 2
            request_radius = 16
            request_shortage = 10
        }
        care.retry_days = 60
        needs.add(need = "well", job = "serve_water", urgent = true, any_serves = true, radius = 2,
            buildings = [BuildingType.well, BuildingType.water_supply])
        needs.add(need = "fountain", job = "serve_water", urgent = true, any_serves = true, radius = 6,
            buildings = [BuildingType.water_supply])
        needs.add(need = "food", job = "serve_food", urgent = true, any_serves = true, radius = 8,
            supplier = BuildingType.granary, buildings = [BuildingType.bazaar])
        needs.add(need = "entertainment", job = "serve_entertainment", urgent = false, any_serves = true, radius = 8,
            supplier = BuildingType.juggler_school, buildings = [BuildingType.booth])
        needs.add(need = "more_entertainment", job = "serve_entertainment", urgent = false, any_serves = true, radius = 8,
            supplier = BuildingType.juggler_school, buildings = [BuildingType.booth])
        needs.add(need = "religion", job = "serve_religion", urgent = false, any_serves = true, radius = 8,
            buildings = [
                BuildingType.temple_osiris, BuildingType.temple_ra, BuildingType.temple_ptah,
                BuildingType.temple_seth, BuildingType.temple_bast
            ])
        needs.add(need = "second_religion", job = "serve_religion", urgent = false, any_serves = false, radius = 8,
            buildings = [
                BuildingType.temple_osiris, BuildingType.temple_ra, BuildingType.temple_ptah,
                BuildingType.temple_seth, BuildingType.temple_bast
            ])
        needs.add(need = "third_religion", job = "serve_religion", urgent = false, any_serves = false, radius = 8,
            buildings = [
                BuildingType.temple_osiris, BuildingType.temple_ra, BuildingType.temple_ptah,
                BuildingType.temple_seth, BuildingType.temple_bast
            ])
        needs.add(need = "dentist", job = "serve_health", urgent = false, any_serves = true, radius = 8,
            buildings = [BuildingType.dentist])
        needs.add(need = "health", job = "serve_health", urgent = false, any_serves = true, radius = 8,
            buildings = [BuildingType.physician, BuildingType.mortuary])
        needs.add(need = "more_health", job = "serve_health", urgent = false, any_serves = false, radius = 8,
            buildings = [BuildingType.physician, BuildingType.mortuary])
        for (farm in fixed_array(BuildingType.grain_farm, BuildingType.chickpeas_farm, BuildingType.lettuce_farm,
                BuildingType.pomegranates_farm, BuildingType.figs_farm)) {
            food_farms.push(farm)
        }
        mines.push(BuildingType.gold_mine)
    }
}

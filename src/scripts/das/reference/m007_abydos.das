require plan_rows

[config_table]
function reference_mission(var mission : reference_mission_t) {
    with (mission) {
        seed = 1
        month_cap = 420
        blocked_days = 64
        ticks_per_day = 50
        city_stored.set([Resource.fish, Resource.chickpeas, Resource.figs, Resource.gamemeat])
        yards_stored.set([
            Resource.fish, Resource.flax, Resource.linen, Resource.clay, Resource.straw, Resource.reeds,
            Resource.papyrus, Resource.bricks
        ])
    }
    with (mission.governor) {
        fire_cover_radius = 5
        collapse_cover_radius = 5
        place_radius = 8
        reclear_ruins = 1
        shortage_unemployment = 6
        shortage_days = 6
        shortage_max_lots = 5
        jobs_unemployment = 1
        jobs_days = 4
        jobs_funds = 300
        labor_focus.set([LaborCategory.industry_commerce, LaborCategory.infrastructure])
        labor_focus_people = 1000
        labor_focus_below = 14
        labor_focus_drop = 30
        monument_funds_low = 1000
        monument_funds_high = 6000
        monument_export_keep = 4000
        services_every = 8
        services_min_funds = 1500
        services_cooldown = 48
        services_radius = 12
        zones.add(kind = "residential", x = 24, y = 76, w = 17, h = 4)
        zones.add(kind = "residential", x = 41, y = 76, w = 15, h = 4)
        zones.add(kind = "residential", x = 24, y = 80, w = 17, h = 9)
        zones.add(kind = "residential", x = 41, y = 80, w = 15, h = 9)
        zones.add(kind = "residential", x = 56, y = 76, w = 24, h = 4)
        zones.add(kind = "residential", x = 46, y = 88, w = 46, h = 8)
        zones.add(kind = "residential", x = 80, y = 76, w = 10, h = 7)
        zones.add(kind = "services", x = 20, y = 70, w = 95, h = 27)
        import_pause_below = 100
        import_resume_above = 600
        keep_food_imports = 1
        tax_min_houses = 6
        tax_min = 7
        tax_max = 0
        tax_lower_above = 2000
        temple = BuildingType.temple_osiris
        defend_city = 1
        retarget_distance = 3
    }
    with (mission.governor.beauty) {
        radius = 48
        funds = 4000
        houses = 40
        margin = 1
        by_road = 1
        prosperity_over = 5
        days = 2
        types.set([BuildingType.large_statue, BuildingType.medium_statue, BuildingType.small_statue])
    }
    with (mission.governor.care) {
        mood_low = 48
        mood_high = 55
        tax_floor = 7
        tax_step = 2
        wages_over = 4
        square_radius = 24
        square_funds = 1200
        festival_funds = 1000
        god_low = 45
        god_festival_months = 4
        god_coverage = 70
        temple_funds = 1500
        health_risk = 300
        health_radius = 8
        health_days = 4
        malaria_months = 12
        malaria_months_near = 4
        malaria_people = 60
        malaria_reach = 5
        malaria_grace_days = 64
        malaria_healers = 2
        request_funds = 300
        request_margin = 2
        request_radius = 16
        request_shortage = 10
        retry_days = 16
    }
    with (mission.governor.ruins) {
        days = 4
        funds = 1000
        radius = 3
        tiles = 16
    }
    with (mission) {
        plan.road(month = 0, name = "road_s1", from = int2(79, 79), to = int2(105, 79))
        plan.road(month = 0, name = "road_reeds", from = int2(105, 80), to = int2(105, 88))
        plan.lots(month = 0, name = "lots_a", at = int2(90, 77), size = int2(6, 2))
        plan.build(month = 0, name = "water_1", building = BuildingType.water_supply, at = int2(96, 77))
        plan.lots(month = 0, name = "lots_b", at = int2(98, 77), size = int2(3, 2))
        plan.lots(month = 0, name = "lots_c", at = int2(88, 80), size = int2(5, 2))
        plan.build(month = 0, name = "reed_1", building = BuildingType.reed_gatherer, at = int2(106, 82))
        plan.build(month = 0, name = "reed_2", building = BuildingType.reed_gatherer, at = int2(106, 84))
        plan.build(month = 0, name = "papyrus_1", building = BuildingType.papyrus_workshop, at = int2(103, 80))
        plan.build(month = 0, name = "papyrus_2", building = BuildingType.papyrus_workshop, at = int2(100, 80))
        plan.build(month = 0, name = "yard_papyrus", building = BuildingType.storage_yard, at = int2(102, 82))
        plan.yard_only(month = 0, name = "yard_papyrus_only", yard = "yard_papyrus", resource = Resource.papyrus)
        plan.build(month = 0, name = "architect_1", building = BuildingType.architect_post, at = int2(104, 85))
        plan.set_salary(month = 1, name = "salary", value = 0)
        plan.open_trade(month = 1, name = "open_timna", city = 48)
        plan.export(month = 1, name = "export_papyrus", resource = Resource.papyrus, amount = 0)
        plan.build(month = 1, name = "reed_3", building = BuildingType.reed_gatherer, at = int2(106, 86))
        plan.build(month = 1, name = "papyrus_3", building = BuildingType.papyrus_workshop, at = int2(96, 80))
        plan.build(month = 1, name = "firehouse_2", building = BuildingType.firehouse, at = int2(86, 80))
        plan.build(month = 1, name = "architect_2", building = BuildingType.architect_post, at = int2(85, 80))
        plan.lots(month = 1, name = "lots_d", at = int2(80, 77), size = int2(4, 2), reserve = "housing")
        plan.build(month = 1, name = "water_2", building = BuildingType.water_supply, at = int2(78, 77))
        plan.road(month = 1, name = "road_x79", from = int2(79, 80), to = int2(79, 90))
        plan.road(month = 1, name = "road_s2", from = int2(80, 86), to = int2(104, 86))
        plan.build(month = 1, name = "firehouse_1", building = BuildingType.firehouse, at = int2(103, 85))
        plan.build(month = 2, name = "shrine_1", building = BuildingType.shrine_osiris, at = int2(87, 80))
        plan.build(month = 2, name = "water_3", building = BuildingType.water_supply, at = int2(92, 84))
        plan.lots(month = 2, name = "lots_e", at = int2(94, 84), size = int2(7, 2), reserve = "housing")
        plan.build(month = 5, name = "apoth_e2", building = BuildingType.apothecary, at = int2(101, 85), min_funds = 500)
        plan.lots(month = 2, name = "lots_f", at = int2(86, 84), size = int2(4, 2), reserve = "housing")
        plan.build(month = 4, name = "physician_e1", building = BuildingType.physician, at = int2(84, 84), min_funds = 500)
        plan.build(month = 4, name = "physician_e2", building = BuildingType.physician, at = int2(88, 77), min_funds = 500)
        plan.build(month = 3, name = "reed_4", building = BuildingType.reed_gatherer, at = int2(106, 80), reserve = "jobs")
        plan.build(month = 3, name = "papyrus_4", building = BuildingType.papyrus_workshop, at = int2(106, 88), reserve = "jobs")
        plan.road(month = 4, name = "road_link84", from = int2(84, 75), to = int2(84, 78))
        plan.road(month = 4, name = "road_n", from = int2(85, 75), to = int2(106, 75))
        plan.road(month = 4, name = "road_s1w", from = int2(56, 79), to = int2(78, 79))
        plan.lots(month = 4, name = "lots_g", at = int2(94, 87), size = int2(6, 2), reserve = "housing")
        plan.build(month = 4, name = "firehouse_s2", building = BuildingType.firehouse, at = int2(100, 87))
        plan.build(month = 6, name = "shipwright", building = BuildingType.shipwright, at = int2(91, 72), min_funds = 900, reserve = "jobs")
        plan.build(month = 6, name = "granary", building = BuildingType.granary, at = int2(101, 87), reserve = "jobs")
        plan.build(month = 6, name = "firehouse_n", building = BuildingType.firehouse, at = int2(90, 74))
        plan.build(month = 6, name = "architect_n", building = BuildingType.architect_post, at = int2(89, 74))
        plan.build(month = 6, name = "wharf_1", building = BuildingType.fishing_wharf, at = int2(101, 73), reserve = "jobs")
        plan.road(month = 6, name = "road_stub", from = int2(94, 74), to = int2(95, 74), min_funds = 900)
        plan.build(month = 6, name = "wharf_0", building = BuildingType.fishing_wharf, at = int2(94, 72), reserve = "jobs")
        plan.build(month = 6, name = "wharf_2", building = BuildingType.fishing_wharf, at = int2(103, 73), reserve = "jobs")
        plan.build(month = 6, name = "bazaar_1", building = BuildingType.bazaar, at = int2(92, 87), reserve = "jobs")
        plan.build(month = 6, name = "bazaar_2", building = BuildingType.bazaar, at = int2(86, 77), reserve = "jobs")
        plan.build(month = 6, name = "wharf_3", building = BuildingType.fishing_wharf, at = int2(105, 73), reserve = "jobs")
        plan.lots(month = 6, name = "lots_h", at = int2(88, 87), size = int2(4, 2), reserve = "housing")
        plan.build(month = 6, name = "village_palace", building = BuildingType.village_palace, at = int2(71, 80), min_funds = 500, reserve = "jobs")
        plan.set_tax(month = 8, name = "tax", value = 8)
        plan.build(month = 7, name = "tax_collector", building = BuildingType.tax_collector, at = int2(76, 77), reserve = "jobs")
        plan.build(month = 8, name = "water_w1", building = BuildingType.water_supply, at = int2(64, 77))
        plan.build(month = 8, name = "physician_m1", building = BuildingType.physician, at = int2(66, 77), min_funds = 600)
        plan.lots(month = 8, name = "lots_w1", at = int2(68, 77), size = int2(6, 2), reserve = "housing")
        plan.build(month = 8, name = "apoth_m1", building = BuildingType.apothecary, at = int2(63, 78), min_funds = 600)
        plan.lots(month = 8, name = "lots_w2", at = int2(56, 77), size = int2(7, 2), reserve = "housing")
        plan.build(month = 8, name = "fire_w1", building = BuildingType.firehouse, at = int2(66, 80))
        plan.build(month = 8, name = "arch_w1", building = BuildingType.architect_post, at = int2(67, 80))
        plan.build(month = 8, name = "shrine_w1", building = BuildingType.shrine_osiris, at = int2(65, 80))
        plan.road(month = 8, name = "road_x75", from = int2(75, 75), to = int2(75, 78), min_funds = 900)
        plan.road(month = 8, name = "road_mid", from = int2(59, 75), to = int2(77, 75), min_funds = 900)
        plan.road(month = 8, name = "road_farm_a", from = int2(61, 74), to = int2(61, 70), min_funds = 900)
        plan.road(month = 8, name = "road_farm_b", from = int2(68, 74), to = int2(68, 71), min_funds = 900)
        plan.build(month = 8, name = "farm_flax_1", building = BuildingType.flax_farm, at = int2(62, 70), min_funds = 900)
        plan.build(month = 8, name = "farm_flax_2", building = BuildingType.flax_farm, at = int2(65, 71), min_funds = 900)
        plan.build(month = 8, name = "farm_flax_3", building = BuildingType.flax_farm, at = int2(58, 70), min_funds = 900)
        plan.build(month = 8, name = "farm_flax_4", building = BuildingType.flax_farm, at = int2(69, 71), min_funds = 900)
        plan.build(month = 8, name = "work_camp_1", building = BuildingType.work_camp, at = int2(76, 73), reserve = "jobs")
        plan.build(month = 8, name = "weaver_1", building = BuildingType.weaver_workshop, at = int2(62, 80), reserve = "jobs")
        plan.build(month = 8, name = "yard_linen", building = BuildingType.storage_yard, at = int2(68, 80), reserve = "jobs")
        plan.yard_only(month = 8, name = "yard_linen_only", yard = "yard_linen", resource = Resource.linen)
        plan.export(month = 8, name = "export_linen", resource = Resource.linen, amount = 0)
        plan.build(month = 8, name = "weaver_2", building = BuildingType.weaver_workshop, at = int2(60, 80), reserve = "jobs")
        plan.build(month = 22, name = "dock", building = BuildingType.dock, at = int2(97, 72), min_funds = 250)
        plan.open_trade(month = 22, name = "open_behdet", city = 4, min_funds = 600)
        plan.road(month = 8, name = "road_n2", from = int2(78, 75), to = int2(83, 75), min_funds = 900)
        plan.build(month = 8, name = "wharf_4", building = BuildingType.fishing_wharf, at = int2(80, 73), min_funds = 900, reserve = "jobs")
        plan.build(month = 10, name = "juggler_school", building = BuildingType.juggler_school, at = int2(86, 87), min_funds = 900, reserve = "jobs")
        plan.build(month = 10, name = "booth", building = BuildingType.booth, at = int2(79, 79), reserve = "jobs")
        plan.build(month = 10, name = "bazaar_w", building = BuildingType.bazaar, at = int2(58, 80), reserve = "jobs")
        plan.road(month = 12, name = "road_x105b", from = int2(105, 89), to = int2(105, 91))
        plan.road(month = 12, name = "road_s3", from = int2(92, 91), to = int2(104, 91))
        plan.build(month = 12, name = "water_5", building = BuildingType.water_supply, at = int2(98, 89))
        plan.build(month = 10, name = "apoth_e1", building = BuildingType.apothecary, at = int2(97, 90), min_funds = 600)
        plan.lots(month = 12, name = "lots_j", at = int2(92, 89), size = int2(5, 2), reserve = "housing")
        plan.build(month = 12, name = "physician_s1", building = BuildingType.physician, at = int2(92, 92), min_funds = 600)
        plan.lots(month = 12, name = "lots_k", at = int2(94, 92), size = int2(6, 2), reserve = "housing")
        plan.build(month = 12, name = "yard_fish_e", building = BuildingType.storage_yard, at = int2(106, 90), min_funds = 900, reserve = "jobs")
        plan.yard_only(month = 12, name = "yard_fish_e_only", yard = "yard_fish_e", resource = Resource.fish)
        plan.build(month = 12, name = "weaver_3", building = BuildingType.weaver_workshop, at = int2(56, 80), reserve = "jobs")
        plan.build(month = 84, name = "dentist", building = BuildingType.dentist, at = int2(90, 84), min_funds = 1300)
        plan.build(month = 84, name = "conservatory", building = BuildingType.conservatory, at = int2(83, 87), min_funds = 1300)
        plan.road(month = 14, name = "road_pav", from = int2(80, 89), to = int2(82, 89))
        plan.build(month = 84, name = "pavillion", building = BuildingType.pavillion, at = int2(79, 87), min_funds = 1300)
        plan.build(month = 14, name = "dance_school", building = BuildingType.dance_school, at = int2(75, 87), min_funds = 2000, reserve = "jobs")
        plan.road(month = 20, name = "road_x64", from = int2(64, 80), to = int2(64, 90), min_funds = 1500)
        plan.road(month = 20, name = "road_y91", from = int2(54, 91), to = int2(91, 91), min_funds = 1500)
        plan.build(month = 21, name = "small_mastaba", building = BuildingType.small_mastaba, at = int2(55, 92))
        plan.build(month = 21, name = "medium_mastaba", building = BuildingType.medium_mastaba, at = int2(60, 92))
        plan.build(month = 21, name = "small_mastaba_b", building = BuildingType.small_mastaba, at = int2(67, 92))
        plan.lots(month = 21, name = "lots_m", at = int2(74, 92), size = int2(4, 2), min_funds = 1500)
        plan.build(month = 39, name = "camp_m", building = BuildingType.work_camp, at = int2(72, 92), min_funds = 900, pop = 1800)
        plan.lots(month = 22, name = "lots_m2", at = int2(86, 89), size = int2(6, 2), min_funds = 1500)
        plan.build(month = 60, name = "camp_m2", building = BuildingType.work_camp, at = int2(79, 92), min_funds = 2500)
        plan.build(month = 38, name = "yard_bricks", building = BuildingType.storage_yard, at = int2(59, 88), min_funds = 900, pop = 1800)
        plan.yard_only(month = 38, name = "yard_bricks_only", yard = "yard_bricks", resource = Resource.bricks, pop = 1800)
        plan.build(month = 38, name = "guild", building = BuildingType.bricklayers_guild, at = int2(73, 89), min_funds = 900, pop = 1800)
        plan.build(month = 44, name = "guild_2", building = BuildingType.bricklayers_guild, at = int2(62, 88), min_funds = 1500, pop = 1800)
        plan.road(month = 40, name = "road_w55", from = int2(55, 80), to = int2(55, 75), min_funds = 1300)
        plan.road(month = 40, name = "road_w75", from = int2(54, 75), to = int2(24, 75), min_funds = 1300)
        plan.road(month = 40, name = "road_w80", from = int2(54, 80), to = int2(28, 80), min_funds = 1300)
        plan.road(month = 40, name = "road_w40", from = int2(40, 76), to = int2(40, 88), min_funds = 900)
        plan.road(month = 40, name = "road_w85", from = int2(54, 85), to = int2(30, 85), min_funds = 1300)
        plan.road(month = 40, name = "road_w55s", from = int2(55, 81), to = int2(55, 85), min_funds = 1300)
        plan.build(month = 16, name = "yard_flax", building = BuildingType.storage_yard, at = int2(56, 82), min_funds = 1500, reserve = "jobs")
        plan.yard_only(month = 16, name = "yard_flax_only", yard = "yard_flax", resource = Resource.flax)
        plan.road(month = 40, name = "road_farm_c", from = int2(57, 75), to = int2(57, 74), min_funds = 1300)
        plan.build(month = 40, name = "farm_flax_5", building = BuildingType.flax_farm, at = int2(55, 71), min_funds = 1300)
        plan.build(month = 60, name = "bandstand_w", building = BuildingType.bandstand, at = int2(39, 75), min_funds = 1500)
        plan.build(month = 60, name = "booth_w", building = BuildingType.booth, at = int2(40, 80), min_funds = 1500)
        plan.build(month = 40, name = "water_w2", building = BuildingType.water_supply, at = int2(36, 76), min_funds = 1300)
        plan.build(month = 40, name = "granary_w", building = BuildingType.granary, at = int2(28, 71), min_funds = 1100)
        plan.build(month = 40, name = "arch_gw", building = BuildingType.architect_post, at = int2(27, 74), min_funds = 1100)
        plan.build(month = 40, name = "yard_fish", building = BuildingType.storage_yard, at = int2(32, 72), min_funds = 1300)
        plan.yard_only(month = 16, name = "yard_fish_only", yard = "yard_fish", resource = Resource.fish)
        plan.build(month = 40, name = "fire_w2", building = BuildingType.firehouse, at = int2(38, 76), min_funds = 1300)
        plan.build(month = 40, name = "arch_w2", building = BuildingType.architect_post, at = int2(38, 79), min_funds = 1300)
        plan.build(month = 40, name = "temple_w", building = BuildingType.temple_osiris, at = int2(38, 72), min_funds = 1300)
        plan.build(month = 40, name = "statue_r76_1", building = BuildingType.medium_statue, at = int2(29, 76), min_funds = 1300)
        plan.lots(month = 40, name = "lots_r76_2", at = int2(31, 76), size = int2(5, 2), min_funds = 1400)
        plan.lots(month = 40, name = "lots_r76_3", at = int2(24, 76), size = int2(5, 2), min_funds = 1400)
        plan.open_trade(month = 39, name = "open_mennefer", city = 29, min_funds = 1500, pop = 1800)
        plan.build(month = 40, name = "bazaar_w3", building = BuildingType.bazaar, at = int2(36, 78), min_funds = 1300)
        plan.build(month = 17, name = "physician_r78_1", building = BuildingType.physician, at = int2(31, 78), min_funds = 900)
        plan.build(month = 40, name = "statue_r78_2", building = BuildingType.medium_statue, at = int2(29, 78), min_funds = 1300)
        plan.lots(month = 40, name = "lots_r78_3", at = int2(33, 78), size = int2(3, 2), min_funds = 1400)
        plan.lots(month = 40, name = "lots_r78_4", at = int2(24, 78), size = int2(5, 2), min_funds = 1400)
        plan.build(month = 40, name = "water_w4", building = BuildingType.water_supply, at = int2(36, 81), min_funds = 1300)
        plan.build(month = 60, name = "dentist_w", building = BuildingType.dentist, at = int2(38, 81), min_funds = 1500)
        plan.build(month = 40, name = "statue_r81_1", building = BuildingType.medium_statue, at = int2(29, 81), min_funds = 1300)
        plan.lots(month = 40, name = "lots_r81_2", at = int2(31, 81), size = int2(5, 2), min_funds = 1400)
        plan.build(month = 40, name = "fire_w4", building = BuildingType.firehouse, at = int2(38, 84), min_funds = 1300)
        plan.build(month = 40, name = "arch_w4", building = BuildingType.architect_post, at = int2(39, 84), min_funds = 1300)
        plan.build(month = 40, name = "water_w5", building = BuildingType.water_supply, at = int2(36, 83), min_funds = 1300)
        plan.build(month = 19, name = "apoth_r83_1", building = BuildingType.apothecary, at = int2(31, 84), min_funds = 900)
        plan.build(month = 40, name = "statue_r83_2", building = BuildingType.medium_statue, at = int2(29, 83), min_funds = 1300)
        plan.lots(month = 40, name = "lots_r83_3", at = int2(32, 83), size = int2(4, 2), min_funds = 1400)
        plan.lots(month = 40, name = "lots_r86_1", at = int2(33, 86), size = int2(3, 2), min_funds = 1400)
        plan.road(month = 14, name = "road_x105c", from = int2(105, 92), to = int2(105, 95), min_funds = 400)
        plan.build(month = 14, name = "yard_beer", building = BuildingType.storage_yard, at = int2(106, 93), min_funds = 400)
        plan.road(month = 7, name = "road_fish", from = int2(103, 76), to = int2(103, 78))
        plan.build(month = 12, name = "granary_n", building = BuildingType.granary, at = int2(85, 71), min_funds = 700)
        plan.yard_only(month = 14, name = "yard_beer_only", yard = "yard_beer", resource = Resource.beer)
        plan.import(month = 14, name = "import_beer", resource = Resource.beer, amount = 1000)
        plan.build(month = 22, name = "weaver_4", building = BuildingType.weaver_workshop, at = int2(83, 92), reserve = "jobs")
        plan.build(month = 22, name = "weaver_5", building = BuildingType.weaver_workshop, at = int2(85, 92), reserve = "jobs")
        plan.build(month = 22, name = "weaver_6", building = BuildingType.weaver_workshop, at = int2(87, 92), reserve = "jobs")
        plan.build(month = 30, name = "arch_m", building = BuildingType.architect_post, at = int2(78, 92))
        plan.build(month = 24, name = "police_mid", building = BuildingType.police_station, at = int2(77, 80), min_funds = 600)
        plan.build(month = 30, name = "police_q", building = BuildingType.police_station, at = int2(92, 95), min_funds = 600)
        plan.build(month = 41, name = "police_w", building = BuildingType.police_station, at = int2(39, 83), min_funds = 600)
        plan.build(month = 30, name = "fire_m", building = BuildingType.firehouse, at = int2(89, 92))
        plan.lots(month = 34, name = "lots_m3", at = int2(45, 92), size = int2(2, 2), min_funds = 1500)
        plan.build(month = 40, name = "statue_e_1", building = BuildingType.medium_statue, at = int2(86, 82), min_funds = 2000)
        plan.build(month = 40, name = "statue_e_2", building = BuildingType.medium_statue, at = int2(88, 82), min_funds = 2000)
        plan.build(month = 40, name = "statue_e_3", building = BuildingType.medium_statue, at = int2(90, 82), min_funds = 2000)
        plan.build(month = 40, name = "statue_e_4", building = BuildingType.medium_statue, at = int2(92, 82), min_funds = 2000)
        plan.build(month = 52, name = "statue_n_1", building = BuildingType.small_statue, at = int2(85, 76), min_funds = 3000)
        plan.build(month = 52, name = "statue_n_2", building = BuildingType.small_statue, at = int2(86, 76), min_funds = 3000)
        plan.build(month = 52, name = "statue_n_3", building = BuildingType.small_statue, at = int2(87, 76), min_funds = 3000)
        plan.build(month = 52, name = "statue_n_4", building = BuildingType.small_statue, at = int2(88, 76), min_funds = 3000)
        plan.build(month = 52, name = "statue_n_5", building = BuildingType.small_statue, at = int2(89, 76), min_funds = 3000)
        plan.build(month = 52, name = "statue_n_6", building = BuildingType.small_statue, at = int2(90, 76), min_funds = 3000)
        plan.build(month = 52, name = "statue_n_7", building = BuildingType.small_statue, at = int2(91, 76), min_funds = 3000)
        plan.build(month = 52, name = "statue_n_8", building = BuildingType.small_statue, at = int2(92, 76), min_funds = 3000)
        plan.build(month = 52, name = "statue_n_9", building = BuildingType.small_statue, at = int2(93, 76), min_funds = 3000)
        plan.build(month = 52, name = "statue_n_10", building = BuildingType.small_statue, at = int2(94, 76), min_funds = 3000)
        plan.build(month = 52, name = "statue_n_11", building = BuildingType.small_statue, at = int2(95, 76), min_funds = 3000)
        plan.build(month = 52, name = "statue_n_12", building = BuildingType.small_statue, at = int2(96, 76), min_funds = 3000)
        plan.build(month = 52, name = "statue_n_13", building = BuildingType.small_statue, at = int2(97, 76), min_funds = 3000)
        plan.build(month = 54, name = "temple_se", building = BuildingType.temple_osiris, at = int2(101, 92), min_funds = 2500)
        plan.open_trade(month = 100, name = "open_perwadjyt", city = 35, min_funds = 2000)
        plan.build(month = 60, name = "temple_w40", building = BuildingType.temple_osiris, at = int2(36, 86), min_funds = 1500)
        plan.road(month = 26, name = "road_q1", from = int2(100, 92), to = int2(100, 101), min_funds = 1300)
        plan.road(month = 26, name = "road_q2", from = int2(74, 96), to = int2(99, 96), min_funds = 1300)
        plan.road(month = 26, name = "road_q3", from = int2(91, 92), to = int2(91, 103), min_funds = 1300)
        plan.road(month = 26, name = "road_q4", from = int2(74, 101), to = int2(99, 101), min_funds = 1300)
        plan.build(month = 26, name = "water_q1", building = BuildingType.water_supply, at = int2(98, 94), min_funds = 1300)
        plan.build(month = 27, name = "water_q2", building = BuildingType.water_supply, at = int2(96, 94), min_funds = 1300)
        plan.build(month = 26, name = "bazaar_q", building = BuildingType.bazaar, at = int2(84, 102), min_funds = 1300)
        plan.build(month = 26, name = "fire_q", building = BuildingType.firehouse, at = int2(90, 97), min_funds = 1300)
        plan.build(month = 26, name = "arch_q", building = BuildingType.architect_post, at = int2(90, 98), min_funds = 1300)
        plan.build(month = 26, name = "apoth_q", building = BuildingType.apothecary, at = int2(90, 99), min_funds = 1300)
        plan.build(month = 39, name = "statue_q1", building = BuildingType.medium_statue, at = int2(78, 97), min_funds = 900)
        plan.build(month = 39, name = "statue_q2", building = BuildingType.medium_statue, at = int2(97, 97), min_funds = 900)
        plan.build(month = 39, name = "statue_q3", building = BuildingType.medium_statue, at = int2(78, 99), min_funds = 900)
        plan.build(month = 39, name = "statue_q4", building = BuildingType.medium_statue, at = int2(96, 99), min_funds = 900)
        plan.build(month = 39, name = "statue_q5", building = BuildingType.medium_statue, at = int2(84, 99), min_funds = 900)
        plan.build(month = 39, name = "statue_q6", building = BuildingType.medium_statue, at = int2(78, 102), min_funds = 900)
        plan.build(month = 27, name = "physician_q", building = BuildingType.physician, at = int2(84, 97), min_funds = 1300)
        plan.lots(month = 27, name = "lots_qa_1", at = int2(86, 97), size = int2(4, 2), min_funds = 1300)
        plan.lots(month = 27, name = "lots_qa_2", at = int2(93, 97), size = int2(4, 2), min_funds = 1300)
        plan.lots(month = 27, name = "lots_qa_3", at = int2(80, 97), size = int2(4, 2), min_funds = 1300)
        plan.lots(month = 27, name = "lots_qa_4", at = int2(74, 97), size = int2(4, 2), min_funds = 1300)
        plan.build(month = 28, name = "temple_q", building = BuildingType.temple_osiris, at = int2(96, 102), min_funds = 1300)
        plan.build(month = 28, name = "booth_q", building = BuildingType.booth, at = int2(91, 96), min_funds = 1300)
        plan.build(month = 28, name = "juggler_q", building = BuildingType.juggler_school, at = int2(86, 94), min_funds = 1300)
        plan.lots(month = 29, name = "lots_qb_1", at = int2(86, 99), size = int2(4, 2), min_funds = 1300)
        plan.lots(month = 29, name = "lots_qb_2", at = int2(92, 99), size = int2(4, 2), min_funds = 1300)
        plan.lots(month = 29, name = "lots_qb_3", at = int2(98, 99), size = int2(2, 2), min_funds = 1300)
        plan.lots(month = 29, name = "lots_qb_4", at = int2(80, 99), size = int2(4, 2), min_funds = 1300)
        plan.lots(month = 29, name = "lots_qb_5", at = int2(74, 99), size = int2(4, 2), min_funds = 1300)
        plan.build(month = 29, name = "apoth_q2", building = BuildingType.apothecary, at = int2(99, 97), min_funds = 1300)
        plan.build(month = 30, name = "booth_q2", building = BuildingType.booth, at = int2(91, 101), min_funds = 1300)
        plan.build(month = 30, name = "fire_q2", building = BuildingType.firehouse, at = int2(90, 102), min_funds = 1300)
        plan.build(month = 30, name = "arch_q2", building = BuildingType.architect_post, at = int2(90, 100), min_funds = 1300)
        plan.lots(month = 31, name = "lots_qc_1", at = int2(86, 102), size = int2(4, 2), min_funds = 1300)
        plan.lots(month = 31, name = "lots_qc_2", at = int2(93, 102), size = int2(3, 2), min_funds = 1300)
        plan.lots(month = 31, name = "lots_qc_3", at = int2(80, 102), size = int2(4, 2), min_funds = 1300)
        plan.lots(month = 31, name = "lots_qc_4", at = int2(74, 102), size = int2(4, 2), min_funds = 1300)
        plan.clear(month = 78, name = "clear_1", at = int2(98, 76), size = int2(3, 3), pop = 1900)
        plan.clear(month = 72, name = "clear_2", at = int2(94, 77), size = int2(2, 2), pop = 2700)
        plan.clear(month = 73, name = "clear_3", at = int2(94, 84), size = int2(4, 2), pop = 2250)
        plan.clear(month = 78, name = "clear_3e", at = int2(98, 84), size = int2(3, 2), pop = 1900)
        plan.clear(month = 74, name = "clear_4", at = int2(96, 87), size = int2(4, 2), pop = 2700)
        plan.clear(month = 75, name = "clear_5", at = int2(92, 89), size = int2(5, 2), pop = 2700)
        plan.clear(month = 76, name = "clear_6", at = int2(86, 89), size = int2(6, 2), pop = 2700)
        plan.clear(month = 77, name = "clear_7", at = int2(52, 76), size = int2(1, 4), pop = 2250)
        plan.clear(month = 78, name = "clear_8", at = int2(94, 92), size = int2(6, 2), pop = 2700)
        plan.set_tax(month = 84, name = "tax_2", value = 12)
        plan.build(month = 38, name = "dock_p1", building = BuildingType.dock, at = int2(46, 72), min_funds = 700, pop = 1800)
        plan.open_trade(month = 38, name = "open_nubt", city = 33, min_funds = 600, pop = 1800)
        plan.build(month = 38, name = "yard_clay_p", building = BuildingType.storage_yard, at = int2(42, 76), min_funds = 700, pop = 1800)
        plan.yard_only(month = 38, name = "yard_clay_p_only", yard = "yard_clay_p", resource = Resource.clay, pop = 1800)
        plan.build(month = 38, name = "yard_straw_p", building = BuildingType.storage_yard, at = int2(45, 76), min_funds = 700, pop = 1800)
        plan.yard_only(month = 38, name = "yard_straw_p_only", yard = "yard_straw_p", resource = Resource.straw, pop = 1800)
        plan.import(month = 41, name = "import_clay", resource = Resource.clay, amount = 2400, min_funds = 700, pop = 1800)
        plan.import(month = 38, name = "import_straw", resource = Resource.straw, amount = 2400, min_funds = 700, pop = 1800)
        plan.build(month = 38, name = "yard_bricks_p", building = BuildingType.storage_yard, at = int2(42, 81), min_funds = 700, pop = 1800)
        plan.yard_only(month = 38, name = "yard_bricks_p_only", yard = "yard_bricks_p", resource = Resource.bricks, pop = 1800)
        plan.export(month = 39, name = "export_bricks", resource = Resource.bricks, amount = 0, pop = 1800)
        plan.build(month = 39, name = "fire_p", building = BuildingType.firehouse, at = int2(50, 79), min_funds = 700, pop = 1800)
        plan.build(month = 39, name = "arch_p", building = BuildingType.architect_post, at = int2(49, 79), min_funds = 700, pop = 1800)
        plan.build(month = 42, name = "dock_p2", building = BuildingType.dock, at = int2(49, 72), min_funds = 700, pop = 1800)
        plan.build(month = 46, name = "dock_p3", building = BuildingType.dock, at = int2(43, 72), min_funds = 700, pop = 1800)
        plan.build(month = 38, name = "bricks_p1", building = BuildingType.bricks_workshop, at = int2(45, 81), min_funds = 700, pop = 1800)
        plan.build(month = 39, name = "bricks_p2", building = BuildingType.bricks_workshop, at = int2(47, 81), min_funds = 700, pop = 1800)
        plan.build(month = 40, name = "bricks_p3", building = BuildingType.bricks_workshop, at = int2(49, 81), min_funds = 700, pop = 1800)
        plan.build(month = 41, name = "bricks_p4", building = BuildingType.bricks_workshop, at = int2(51, 81), min_funds = 700, pop = 1800)
        plan.build(month = 44, name = "yard_straw_p2", building = BuildingType.storage_yard, at = int2(48, 76), min_funds = 700, pop = 1800)
        plan.yard_only(month = 44, name = "yard_straw_p2_only", yard = "yard_straw_p2", resource = Resource.straw, pop = 1800)
        plan.build(month = 44, name = "fire_p2", building = BuildingType.firehouse, at = int2(53, 81), min_funds = 700, pop = 1800)
        plan.build(month = 44, name = "arch_p2", building = BuildingType.architect_post, at = int2(54, 81), min_funds = 700, pop = 1800)
        plan.build(month = 44, name = "bazaar_mid", building = BuildingType.bazaar, at = int2(65, 82), min_funds = 700)
        plan.storage_get(month = 7, name = "granary_get_fish", yard = "granary", resource = Resource.fish)
        plan.storage_get(month = 7, name = "granary_get_chickpeas", yard = "granary", resource = Resource.chickpeas)
        plan.storage_get(month = 7, name = "granary_get_gamemeat", yard = "granary", resource = Resource.gamemeat)
        plan.storage_get(month = 13, name = "granary_n_get_fish", yard = "granary_n", resource = Resource.fish)
        plan.storage_get(month = 13, name = "granary_n_get_chickpeas", yard = "granary_n", resource = Resource.chickpeas)
        plan.storage_get(month = 13, name = "granary_n_get_gamemeat", yard = "granary_n", resource = Resource.gamemeat)
        plan.storage_get(month = 41, name = "granary_w_get_fish", yard = "granary_w", resource = Resource.fish)
        plan.storage_get(month = 41, name = "granary_w_get_chickpeas", yard = "granary_w", resource = Resource.chickpeas)
        plan.storage_get(month = 41, name = "granary_w_get_gamemeat", yard = "granary_w", resource = Resource.gamemeat)
        plan.road(month = 58, name = "road_east", from = int2(106, 79), to = int2(109, 79), min_funds = 1200)
        plan.road(month = 58, name = "road_east2", from = int2(109, 80), to = int2(110, 80), min_funds = 1200)
        plan.build(month = 58, name = "wharf_5", building = BuildingType.fishing_wharf, at = int2(111, 79), min_funds = 1200)
        plan.road(month = 84, name = "road_c", from = int2(65, 85), to = int2(71, 85), min_funds = 2000)
        plan.build(month = 84, name = "water_c", building = BuildingType.water_supply, at = int2(62, 82), min_funds = 2000)
        plan.lots(month = 84, name = "lots_c1", at = int2(67, 83), size = int2(4, 2), min_funds = 2000)
        plan.lots(month = 86, name = "lots_c2", at = int2(62, 84), size = int2(2, 4), min_funds = 2000)
        plan.build(month = 86, name = "fire_c", building = BuildingType.firehouse, at = int2(66, 84), min_funds = 2000)
        plan.build(month = 86, name = "arch_c", building = BuildingType.architect_post, at = int2(65, 84), min_funds = 2000)
        plan.build(month = 90, name = "senet", building = BuildingType.senet_house, at = int2(80, 81), min_funds = 2000)
        plan.import(month = 100, name = "import_pottery", resource = Resource.pottery, amount = 300, min_funds = 2000)
        plan.build(month = 66, name = "bricks_q1", building = BuildingType.bricks_workshop, at = int2(45, 83), min_funds = 900, pop = 2000)
        plan.build(month = 66, name = "bricks_q2", building = BuildingType.bricks_workshop, at = int2(47, 83), min_funds = 900, pop = 2000)
        plan.build(month = 66, name = "bricks_q3", building = BuildingType.bricks_workshop, at = int2(49, 83), min_funds = 900, pop = 2000)
        plan.build(month = 66, name = "bricks_q4", building = BuildingType.bricks_workshop, at = int2(51, 83), min_funds = 900, pop = 2000)
        plan.build(month = 60, name = "yard_clay_2", building = BuildingType.storage_yard, at = int2(45, 86), min_funds = 1200, pop = 1800)
        plan.yard_only(month = 60, name = "yard_clay_2_only", yard = "yard_clay_2", resource = Resource.clay)
        plan.build(month = 86, name = "dentist_c", building = BuildingType.dentist, at = int2(65, 86), min_funds = 1500)
        plan.build(month = 62, name = "yard_straw_3", building = BuildingType.storage_yard, at = int2(42, 86), min_funds = 1200, pop = 1800)
        plan.yard_only(month = 62, name = "yard_straw_3_only", yard = "yard_straw_3", resource = Resource.straw)
        plan.build(month = 64, name = "yard_pottery", building = BuildingType.storage_yard, at = int2(51, 77), min_funds = 1200, pop = 1800)
        plan.yard_only(month = 64, name = "yard_pottery_only", yard = "yard_pottery", resource = Resource.pottery)
        plan.build(month = 80, name = "temple_ne", building = BuildingType.temple_osiris, at = int2(98, 76), min_funds = 1200, pop = 1900)
        plan.build(month = 80, name = "temple_e", building = BuildingType.temple_osiris, at = int2(98, 83), min_funds = 1200, pop = 1900)
        plan.build(month = 86, name = "temple_c", building = BuildingType.temple_osiris, at = int2(66, 88), min_funds = 1400)
        plan.build(month = 86, name = "bazaar_c", building = BuildingType.bazaar, at = int2(67, 86), min_funds = 1400)
        plan.build(month = 88, name = "bazaar_s", building = BuildingType.bazaar, at = int2(71, 89), min_funds = 1400)
        plan.lots(month = 88, name = "lots_c4", at = int2(69, 89), size = int2(2, 2), min_funds = 1400)
        plan.build(month = 86, name = "pottery_1", building = BuildingType.pottery_workshop, at = int2(48, 86), min_funds = 1200, pop = 1800)
        plan.build(month = 88, name = "pottery_2", building = BuildingType.pottery_workshop, at = int2(50, 86), min_funds = 1200, pop = 1800)
        plan.build(month = 66, name = "bricks_q5", building = BuildingType.bricks_workshop, at = int2(53, 83), min_funds = 900, pop = 2000)
        plan.build(month = 110, name = "bricks_r1", building = BuildingType.bricks_workshop, at = int2(35, 73), min_funds = 900, pop = 2000, reserve = "jobs")
        plan.build(month = 110, name = "bricks_r2", building = BuildingType.bricks_workshop, at = int2(41, 73), min_funds = 900, pop = 2000, reserve = "jobs")
    }
}

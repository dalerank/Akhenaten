module m_024_waset

require mission_base

// Mission 24 — Waset (Thebes), "Civil War". Rank 8 (Chancellor).
//
// - A refused oil request brings an Egyptian raid (on_request_cleared). No Nubian army is sent.
// - The original's route event names Kharga Oasis with the route number of Kerma: it is pointed at Kerma, whose goods
//   are filled in because the original leaves them empty.
// - Tags: 1000 + i chained events, 2000 + i calendar events, 3000 + i * 100 + year yearly requests, 7000 + i Egyptian
//   army; i and the raid ids are event indices of the original scenario.
[mission(id = 24)]
struct Waset : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Waset"
        m.map_file = "data/maps/m_024_waset.map"
        m.briefing_speech = "Voice/Mission/224_mission.mp3"
        m.victory_speech = "Voice/Mission/224_victory.mp3"

        m.choice_title = int2(144, 52)
        m.choice.add(id = 25, name = "Kebet", tooltip = int2(144, 53), pos = int2(620, 420))
        m.choice.add(id = 26, name = "Menat Khufu", tooltip = int2(144, 54), pos = int2(640, 480))

        m.player_rank = 8
        m.initial_funds.set(18000, 9000, 9000, 9000, 6750)
        m.rescue_loans.set(8000, 5300, 4000, 2700, 2000)
        m.debt_interest.set(10, 15, 20, 25, 30)

        m.goals.population = 6000
        m.goals.culture = 55
        m.goals.prosperity = 45
        m.goals.monuments = 20
        m.goals.kingdom = 70
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station,
            BuildingType.water_supply, BuildingType.apothecary, BuildingType.physician, BuildingType.dentist,
            BuildingType.mortuary, BuildingType.well, BuildingType.water_lift, BuildingType.irrigation_ditch,
            BuildingType.village_palace, BuildingType.town_palace, BuildingType.city_palace,
            BuildingType.hunting_lodge, BuildingType.work_camp, BuildingType.wood_cutters,
            BuildingType.stonemasons_guild, BuildingType.carpenters_guild, BuildingType.bricklayers_guild,
            BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.gardens,
            BuildingType.plaza, BuildingType.pottery_workshop, BuildingType.brewery_workshop,
            BuildingType.jewels_workshop, BuildingType.weaver_workshop, BuildingType.papyrus_workshop,
            BuildingType.bricks_workshop, BuildingType.tax_collector, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.bazaar, BuildingType.granary,
            BuildingType.storage_yard, BuildingType.recruiter, BuildingType.weaponsmith,
            BuildingType.military_academy, BuildingType.fort_infantry, BuildingType.fort_archers,
            BuildingType.fort_charioteers, BuildingType.mud_wall, BuildingType.decorative_gatehouse,
            BuildingType.mud_tower, BuildingType.warship_wharf, BuildingType.transport_wharf,
            BuildingType.shipwright, BuildingType.dock, BuildingType.low_bridge, BuildingType.ferry,
            BuildingType.fishing_wharf, BuildingType.grain_farm, BuildingType.figs_farm, BuildingType.stone_quarry,
            BuildingType.limestone_quarry, BuildingType.granite_quarry, BuildingType.copper_mine,
            BuildingType.clay_pit, BuildingType.sun_temple, BuildingType.small_pyramid, BuildingType.temple_osiris,
            BuildingType.shrine_osiris, BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.temple_bast,
            BuildingType.shrine_bast, BuildingType.temple_complex_osiris, BuildingType.temple_complex_ra,
            BuildingType.temple_complex_bast, BuildingType.festival_square, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.scribal_school, BuildingType.library
        ])
        m.burial_provisions.set([(Resource.weapons, 16), (Resource.pottery, 16), (Resource.luxury_goods, 10)])

        m.entry_point = int2(139, 114)
        m.exit_point = int2(104, 20)
        m.river_entry_point = int2(110, 141)
        m.river_exit_point = int2(47, 38)
        m.disembark_points.set([(77, 73), (74, 86), (86, 125)])
        m.fishing_points.set([(96, 118), (58, 50)])
        m.invasion_points_land.set([(23, 48)])
        m.invasion_points_sea.set([(63, 37)])
        m.predators.add(tile = int2(94, 93))
        m.predators.add(tile = int2(32, 107))
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Waset", kind = EmpireCity.ours, idx = 10, pos = int2(811, 968),
            produces = [Resource.grain, Resource.figs, Resource.fish, Resource.clay, Resource.stone,
                Resource.limestone, Resource.granite, Resource.copper])
        m.cities.add(name = "Dakhla Oasis", kind = EmpireCity.egyptian_trading, idx = 0, pos = int2(349, 1037),
            route = 4, cost_to_open = 800, sells = [(Resource.bricks, 2500), (Resource.timber, 2500)],
            buys = [(Resource.meat, 2500), (Resource.linen, 2500), (Resource.luxury_goods, 2500),
                (Resource.papyrus, 2500), (Resource.granite, NO_LIMIT)])
        m.cities.add(name = "Thinis", kind = EmpireCity.egyptian_trading, idx = 9, pos = int2(687, 871), route = 1,
            cost_to_open = 375,
            sells = [(Resource.chickpeas, NO_LIMIT), (Resource.pottery, 1500), (Resource.beer, 4000)],
            buys = [(Resource.copper, 1500)])
        m.cities.add(name = "Dunqul Oasis", kind = EmpireCity.egyptian_trading, idx = 44, pos = int2(795, 1202),
            route = 3, cost_to_open = 400,
            sells = [(Resource.gems, 2500), (Resource.timber, 2500), (Resource.granite, 4000),
                (Resource.sandstone, 4000)],
            buys = [(Resource.clay, 2500), (Resource.pottery, 2500), (Resource.beer, 2500), (Resource.reeds, 2500),
                (Resource.papyrus, 2500)])
        m.cities.add(name = "Men-nefer", kind = EmpireCity.egyptian_trading, idx = 5, pos = int2(545, 487),
            route = 5, cost_to_open = 1250, by_sea = true,
            sells = [(Resource.pottery, 2500), (Resource.papyrus, 2500)],
            buys = [(Resource.lettuce, 2500), (Resource.bricks, 2500), (Resource.barley, 2500),
                (Resource.beer, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Khmun", kind = EmpireCity.egyptian_trading, idx = 4, pos = int2(577, 758), route = 6,
            cost_to_open = 700, by_sea = true, sells = [(Resource.linen, 2500), (Resource.stone, 2500)],
            buys = [(Resource.pottery, 2500), (Resource.timber, 2500), (Resource.papyrus, 2500)])
        m.cities.add(name = "Henen-nesw", kind = EmpireCity.foreign, idx = 1, pos = int2(529, 635), route = 2,
            by_sea = true)
        m.cities.add(name = "Kerma", kind = EmpireCity.foreign, idx = 2, pos = int2(732, 1491), route = 23,
            cost_to_open = 1000, sells = [(Resource.luxury_goods, 2500)],
            buys = [(Resource.linen, 2500), (Resource.luxury_goods, 2500)])
        m.cities.add(name = "Kharga Oasis", kind = EmpireCity.foreign, idx = 3, pos = int2(627, 1123))
        m.cities.add(name = "Nekhen", kind = EmpireCity.egyptian, idx = 7, pos = int2(797, 1011))
        m.cities.add(name = "Sauty", kind = EmpireCity.egyptian, idx = 8, pos = int2(627, 801))

        m.routes.add(route = 1, points = [(699, 898), (707, 923), (733, 948), (772, 971), (818, 983)])
        m.routes.add(route = 2, by_sea = true, points = [
            (559, 659), (562, 693), (563, 705), (557, 711), (565, 733), (573, 757), (593, 790), (611, 812),
            (640, 818), (652, 831), (653, 843), (678, 853), (679, 865), (704, 880), (712, 882), (719, 897),
            (744, 916), (756, 914), (759, 923), (775, 936), (786, 930), (789, 922), (801, 919), (807, 913),
            (811, 907), (821, 914), (825, 929), (825, 944), (815, 957), (818, 977), (828, 992)
        ])
        m.routes.add(route = 3, points = [
            (811, 1207), (836, 1182), (858, 1158), (861, 1143), (868, 1130), (871, 1113), (872, 1107), (870, 1096),
            (865, 1083), (860, 1074), (850, 1061), (845, 1055), (837, 1046), (827, 1040), (819, 1035), (810, 1025),
            (809, 1009), (813, 1000), (829, 988)
        ])
        m.routes.add(route = 4, points = [
            (367, 1053), (372, 1026), (392, 1009), (408, 1004), (423, 999), (432, 998), (437, 998), (444, 1001),
            (455, 1008), (469, 1016), (472, 1025), (480, 1036), (492, 1046), (504, 1055), (515, 1062), (534, 1072),
            (557, 1081), (562, 1083), (578, 1090), (588, 1095), (599, 1107), (630, 1133), (632, 1135), (642, 1142),
            (659, 1150), (676, 1157), (712, 1147), (728, 1138), (745, 1126), (752, 1115), (760, 1102), (770, 1095),
            (779, 1079), (800, 1061), (808, 1029), (812, 1021), (827, 987)
        ])
        m.routes.add(route = 5, by_sea = true, points = [
            (563, 502), (573, 517), (588, 526), (598, 606), (580, 634), (572, 661), (570, 708), (560, 713),
            (567, 727), (583, 736), (608, 811), (648, 821), (662, 848), (679, 856), (742, 916), (759, 916),
            (773, 932), (812, 907), (824, 925), (828, 939), (817, 958), (813, 974), (820, 988)
        ])
        m.routes.add(route = 6, by_sea = true, points = [
            (590, 781), (611, 812), (648, 825), (662, 847), (740, 913), (761, 918), (774, 934), (813, 907),
            (826, 926), (823, 944), (815, 970), (826, 985)
        ])
        m.routes.add(route = 23, points = [
            (752, 1508), (731, 1486), (727, 1483), (713, 1482), (702, 1474), (700, 1470), (695, 1464), (717, 1459),
            (723, 1447), (730, 1438), (750, 1422), (777, 1399), (789, 1376), (796, 1369), (803, 1350), (803, 1345),
            (811, 1337), (820, 1320), (844, 1306), (857, 1313), (863, 1320), (870, 1311), (878, 1301), (887, 1267),
            (898, 1255), (904, 1235), (904, 1224), (900, 1217), (891, 1210), (891, 1203), (894, 1197), (894, 1178),
            (880, 1158), (886, 1137), (879, 1111), (882, 1102), (877, 1092), (878, 1079), (878, 1067), (870, 1056),
            (866, 1049), (862, 1036), (852, 1025), (845, 1019), (834, 1014), (822, 992)
        ])

        m.ornaments.add(pos = int2(515, 531), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(601, 537), image = "pharaoh_general/empire_bits_00114")
        m.ornaments.add(pos = int2(571, 598), image = "pharaoh_general/empire_bits_00128")
        m.ornaments.add(pos = int2(514, 551), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(618, 555), image = "pharaoh_general/empire_bits_00118")
        m.ornaments.add(pos = int2(717, 912), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(841, 1087), image = "pharaoh_general/empire_bits_00127")
        m.ornaments.add(pos = int2(817, 890), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(592, 449), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(518, 489), image = "pharaoh_general/empire_bits_00126")
        m.ornaments.add(pos = int2(771, 1354), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(775, 1194), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(379, 1042), image = "pharaoh_general/empire_bits_00122")
        m.ornaments.add(pos = int2(484, 518), image = "pharaoh_general/empire_bits_00123")
        m.ornaments.add(pos = int2(534, 423), image = "pharaoh_general/empire_bits_00124")
        m.ornaments.add(pos = int2(418, 649), image = "pharaoh_general/empire_bits_00124")

        m.add_region_labels()
    }

    function timeline(var t : mission_timeline_t) {
        t.start_message = "message_mission_thebes"
        t.image_packs.set([
            Pack.enemy_nubian, Pack.enemy_egyptian, Pack.sun_temple_1, Pack.sun_temple_2, Pack.sun_temple_3,
            Pack.sun_temple_extra
        ])
        t.empire_map = 1
        t.empire_access = EmpireAccess.open
        t.enemy = EnemyType.nubian

        t.scenario_events.add(tag = 7041, event = EventType.invasion, trigger = EventTriggerType.by_favour,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 66, amount_range = int2(60, 90),
            months = 9, point = 1, ok = 1, ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7043, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 40, point = 2, ok = 2,
            ok_reason = EventReason.specific)
        t.scenario_events.add(tag = 7044, event = EventType.invasion, trigger = EventTriggerType.only_via_event,
            year = 0, month = Month.january, invader = EventInvader.egypt, amount = 40, point = 9, warships = 9)

        t.chained_group("fish_leaves_wired")
        t.chained.add(tag = 1001, event = EventType.reputation_increase, amount = 9, months = 2)
        t.chained.add(tag = 1002, event = EventType.reputation_decrease, amount = 8, months = 2)
        t.chained.add(tag = 1003, event = EventType.reputation_increase, amount = 4, months = 2)

        t.chained_group("oil_i4_leaves_wired")
        t.chained.add(tag = 1005, event = EventType.message, amount = 9, months = 2,
            subtype = EventSubtype.msg_acknowledgement, city = "Nekhen", ok = 1006)
        t.chained.add(tag = 1006, event = EventType.reputation_decrease, amount = 6, months = 2)
        t.chained.add(tag = 1008, event = EventType.message, amount = 7, months = 2,
            subtype = EventSubtype.msg_acknowledgement, city = "Nekhen", ok = 1009)
        t.chained.add(tag = 1009, event = EventType.reputation_decrease, amount = 1, months = 2)

        t.chained_group("troops_i10_leaves_wired")
        t.chained.add(tag = 1011, event = EventType.reputation_increase, amount = 7, months = 2)
        t.chained.add(tag = 1012, event = EventType.reputation_decrease, amount = 7, months = 2)
        t.chained.add(tag = 1013, event = EventType.reputation_increase, amount = 4, months = 2)

        t.chained_group("copper_i14_leaves_wired")
        t.chained.add(tag = 1015, event = EventType.reputation_increase, amount = 8, months = 2)
        t.chained.add(tag = 1016, event = EventType.reputation_decrease, amount = 9, months = 2)
        t.chained.add(tag = 1017, event = EventType.reputation_increase, amount = 2, months = 2)

        t.chained_group("oil_i18_leaves_wired")
        t.chained.add(tag = 1019, event = EventType.message, amount = 6, months = 2,
            subtype = EventSubtype.msg_acknowledgement, city = "Nekhen", ok = 1020)
        t.chained.add(tag = 1020, event = EventType.reputation_decrease, amount = 15, months = 2)
        t.chained.add(tag = 1022, event = EventType.message, amount = 7, months = 2,
            subtype = EventSubtype.msg_acknowledgement, city = "Nekhen", ok = 1023)
        t.chained.add(tag = 1023, event = EventType.reputation_decrease, amount = 7, months = 2)

        t.chained_group("weapons_i25_leaves_wired")
        t.chained.add(tag = 1026, event = EventType.reputation_increase, amount = 15, months = 2)
        t.chained.add(tag = 1027, event = EventType.reputation_decrease, amount = 15, months = 2)
        t.chained.add(tag = 1028, event = EventType.reputation_increase, amount = 9, months = 2)

        t.chained_group("troops_i29_leaves_wired")
        t.chained.add(tag = 1030, event = EventType.message, amount = 5, months = 2,
            subtype = EventSubtype.msg_city_saved, city = "Kharga Oasis", ok = 1031)
        t.chained.add(tag = 1031, event = EventType.reputation_increase, amount = 25, months = 2)
        t.chained.add(tag = 1032, event = EventType.message, amount = 5, months = 2,
            subtype = EventSubtype.msg_distant_battle_lost, city = "Khmun", ok = 1033)
        t.chained.add(tag = 1033, event = EventType.city_status_change, amount = 6, months = 2,
            subtype = EventSubtype.city_fell_to_enemy, city = "Kharga Oasis", ok = 1034)
        t.chained.add(tag = 1034, event = EventType.reputation_decrease, amount = 34, months = 2)
        t.chained.add(tag = 1035, event = EventType.message, amount = 5, months = 2,
            subtype = EventSubtype.msg_city_saved, city = "Nekhen", ok = 1036)
        t.chained.add(tag = 1036, event = EventType.reputation_increase, amount = 16, months = 2)

        t.chained_group("granite_leaves_wired")
        t.chained.add(tag = 1038, event = EventType.reputation_increase, amount = 16, months = 2)
        t.chained.add(tag = 1039, event = EventType.reputation_decrease, amount = 11, months = 2)
        t.chained.add(tag = 1040, event = EventType.reputation_increase, amount = 7, months = 2)

        t.gates.add(name = "fish_recurring", resource = Resource.fish)
        t.gates.add(name = "granite_recurring", resource = Resource.granite)

        t.calendar.add(tag = 3000, event = EventType.request, year = 2, month = Month.april, every_year = true,
            resource = Resource.fish, amount = 11, months = 12, subtype = EventSubtype.famine, city = "Nekhen",
            sender = EventSender.city, ok = 1001, refused = 1002, late = 1003, gate = "fish_recurring",
            done = "event0_fish_last_year")
        t.calendar.add(tag = 6700, event = EventType.request, year = 19, month = Month.may, every_year = true,
            resource = Resource.granite, amount = 20, months = 24, city = "Men-nefer", sender = EventSender.city,
            ok = 1038, refused = 1039, late = 1040, gate = "granite_recurring", done = "event37_granite_last_year")
        t.calendar.add(tag = 2004, event = EventType.request, year = 4, month = Month.november,
            resource = Resource.oil, amount = 884, months = 18, subtype = EventSubtype.city_generic_trouble,
            city = "Nekhen", sender = EventSender.city, ok = 1005, late = 1008, done = "event4_oil_done")
        t.calendar.add(tag = 2010, event = EventType.request, year = 7, month = Month.march,
            resource = Resource.troops, amount = 8, months = 12, subtype = EventSubtype.city_asks_for_troops,
            city = "Nekhen", sender = EventSender.city, ok = 1011, refused = 1012, late = 1013,
            done = "event10_troops_done")
        t.calendar.add(tag = 2014, event = EventType.request, year = 9, month = Month.february,
            resource = Resource.copper, amount = 7, months = 18, city = "Sauty", sender = EventSender.city,
            ok = 1015, refused = 1016, late = 1017, done = "event14_copper_done")
        t.calendar.add(tag = 2018, event = EventType.request, year = 10, month = Month.may, resource = Resource.oil,
            amount = 238, months = 18, subtype = EventSubtype.city_generic_trouble, city = "Sauty",
            sender = EventSender.city, ok = 1019, late = 1022, done = "event18_oil_done")
        t.calendar.add(tag = 2024, event = EventType.failed_flood, year = 11, month = Month.june, amount = 8,
            done = "event24_flood_done")
        t.calendar.add(tag = 2025, event = EventType.request, year = 12, month = Month.february,
            resource = Resource.weapons, amount = 16, months = 24, city = "Kharga Oasis", sender = EventSender.city,
            ok = 1026, refused = 1027, late = 1028, done = "event25_weapons_done")
        t.calendar.add(tag = 2029, event = EventType.request, year = 15, month = Month.february,
            resource = Resource.troops, amount = 20, months = 24, subtype = EventSubtype.city_asks_for_troops,
            city = "Men-nefer", sender = EventSender.city, ok = 1030, refused = 1032, late = 1035,
            done = "event29_troops_done")
        t.calendar.add(tag = 2042, event = EventType.city_status_change, year = 3, month = Month.february,
            or_later = true, amount = 7, subtype = EventSubtype.new_trade_route, city = "Kerma",
            done = "event42_trade_done")

        t.raids.add(key = "i7", id = 7, invader = EventInvader.egypt, size = 6, months = 2, point = 9,
            target = EventAttack.vaults, warships = 1)
        t.raids.add(key = "i21", id = 21, invader = EventInvader.egypt, size = 4, months = 3, point = 9,
            target = EventAttack.vaults, warships = 1)
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
        if (outcome != RequestOutcome.refused) {
            return
        }
        if (tag == 2004) {
            self.schedule_raid("i7", 4)
        } elif (tag == 2018) {
            self.schedule_raid("i21", 4)
        }
    }
}

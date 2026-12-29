module m_024_waset

require mission_base

// Mission 24 — Waset (Thebes), "Civil War". Rank 8 (Chancellor).
//
// - The numbered rows are the event table of the original scenario, run by the event manager. ok, refused, late and
//   defeat are row numbers.
// - No Nubian army is sent.
// - The original gives Kerma no goods; they are filled in so that its route is playable.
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

        self.events_0_to_19(t)
        self.events_20_to_39(t)
        self.events_40_to_44(t)
    }

    function events_0_to_19(var t : mission_timeline_t) {
        t.request(0, Resource.grain, or_resources = [Resource.figs, Resource.fish], amount_range = int2(8, 12),
            year_range = int2(2, 4), month = Month.april, recurring = true, months = 12,
            subtype = EventSubtype.famine, city = "Thinis", ok = 1, refused = 2, late = 3)
        t.reputation(1, amount_range = int2(6, 10), delay = 2)
        t.reputation(2, amount_range = int2(-9, -5), delay = 2)
        t.reputation(3, amount_range = int2(1, 5), delay = 2)
        t.request(4, Resource.deben, amount_range = int2(600, 1000), year = 4, month = Month.november, months = 18,
            subtype = EventSubtype.city_generic_trouble, city = "Henen-nesw", ok = 5, refused = 7, late = 8)
        t.message(5, EventSubtype.msg_acknowledgement, delay = 2, city = "Henen-nesw", ok = 6)
        t.reputation(6, amount_range = int2(-9, -5), delay = 2)
        t.invasion(7, EventInvader.egypt, amount_range = int2(4, 8), delay_range = int2(3, 5), months = 2, point = 9,
            target = EventAttack.vaults, warships = 1)
        t.message(8, EventSubtype.msg_acknowledgement, delay = 2, city = "Henen-nesw", ok = 9)
        t.reputation(9, amount_range = int2(-4, 0), delay = 2)
        t.request(10, Resource.troops, amount_range = int2(6, 10), year = 7, month = Month.march, months = 12,
            subtype = EventSubtype.city_asks_for_troops, city = "Thinis", ok = 11, refused = 12, late = 13)
        t.reputation(11, amount_range = int2(6, 10), delay = 2)
        t.reputation(12, amount_range = int2(-9, -5), delay = 2)
        t.reputation(13, amount_range = int2(1, 5), delay = 2)
        t.request(14, Resource.copper, amount_range = int2(6, 10), year = 9, month = Month.february, months = 18,
            city = "Thinis", ok = 15, refused = 16, late = 17)
        t.reputation(15, amount_range = int2(6, 10), delay = 2)
        t.reputation(16, amount_range = int2(-9, -5), delay = 2)
        t.reputation(17, amount_range = int2(1, 5), delay = 2)
        t.request(18, Resource.deben, amount_range = int2(150, 250), year = 10, month = Month.may, months = 18,
            subtype = EventSubtype.city_generic_trouble, city = "Henen-nesw", ok = 19, refused = 21, late = 22)
        t.message(19, EventSubtype.msg_acknowledgement, delay = 2, city = "Henen-nesw", ok = 20)
    }

    function events_20_to_39(var t : mission_timeline_t) {
        t.reputation(20, amount_range = int2(-24, -14), delay = 2)
        t.invasion(21, EventInvader.egypt, amount_range = int2(4, 8), delay_range = int2(4, 6), months = 3, point = 9,
            target = EventAttack.vaults, warships = 1)
        t.message(22, EventSubtype.msg_acknowledgement, delay = 2, city = "Henen-nesw", ok = 23)
        t.reputation(23, amount_range = int2(-14, -4), delay = 2, city = "Henen-nesw")
        t.event(24, EventType.failed_flood, year = 11, month = Month.june)
        t.request(25, Resource.granite, or_resources = [Resource.limestone, Resource.weapons],
            amount_range = int2(10, 20), year = 12, month = Month.february, months = 24, city = "Thinis", ok = 26,
            refused = 27, late = 28)
        t.reputation(26, amount_range = int2(10, 20), delay = 2)
        t.reputation(27, amount_range = int2(-19, -9), delay = 2)
        t.reputation(28, amount_range = int2(5, 10), delay = 2)
        t.request(29, Resource.troops, amount_range = int2(20, 30), year = 15, month = Month.february, months = 24,
            subtype = EventSubtype.city_asks_for_troops, city = "Thinis", ok = 30, refused = 32, late = 35)
        t.message(30, EventSubtype.msg_city_saved, delay_range = int2(6, 8), city = "Thinis", ok = 31)
        t.reputation(31, amount_range = int2(25, 35), delay = 1)
        t.message(32, EventSubtype.msg_distant_battle_lost, delay_range = int2(6, 8), city = "Thinis", ok = 33)
        t.city_status(33, EventSubtype.city_fell_to_enemy, delay = 1, city = "Thinis", ok = 34)
        t.reputation(34, amount_range = int2(-34, -24), delay = 1)
        t.message(35, EventSubtype.msg_city_saved, delay_range = int2(6, 8), city = "Thinis", ok = 36)
        t.reputation(36, amount_range = int2(10, 20), delay = 1)
        t.request(37, Resource.granite, amount_range = int2(20, 30), year = 19, month = Month.may, recurring = true,
            months = 24, city = "Thinis", ok = 38, refused = 39, late = 40)
        t.reputation(38, amount_range = int2(15, 20), delay = 2)
        t.reputation(39, amount_range = int2(-14, -9), delay = 2)
    }

    function events_40_to_44(var t : mission_timeline_t) {
        t.reputation(40, amount_range = int2(5, 10), delay = 2)
        t.invasion(41, EventInvader.egypt, amount_range = int2(60, 90), by_favour = true, months = 9, point = 1,
            ok = 43, ok_reason = EventReason.specific)
        t.city_status(42, EventSubtype.new_trade_route, year = 3, month = Month.february, city = "Kerma")
        t.invasion(43, EventInvader.egypt, 40, point = 2, ok = 44, ok_reason = EventReason.specific)
        t.invasion(44, EventInvader.egypt, 40, point = 9, warships = 9)
    }
}

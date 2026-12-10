// Custom mission 130 — Sandbox, "Just city-building" (Cleopatra map Sandbox.map). Rank 9 (Vizier).
//
// Goals:     none — the map is open play: no win check, the kingdom rating stays fixed.
// Start:     funds 20000, rescue loan 10000, debt interest 20% (normal difficulty).
// Gods:      Osiris (patron), Ra, Ptah, Bast — statuses come from the map; Osiris temple complex.
// Monuments: none.
// Trade:     can open — Waset, Men-nefer (both by sea); trade later — Byblos, Meidum, Henen-nesw, Abedju,
//            Kebet, Dakhla Oasis, Behdet, Abu, Kerma (each can trade once its new trade route event fires);
//            display only — Buhen, Jericho, Dunqul Oasis, Kharga Oasis. Our city is Menat Khufu.
// Enemies:   none — no invasion points, no military buildings.
// Timeline:  new trade routes y1m0 Byblos, y3m1 Meidum, y5m2 Henen-nesw, y12m3 Abedju, y18m4 Kebet, y25m5 Dakhla
//            Oasis, y30m6 Behdet, y45m7 Abu, y54m8 Kerma (the player still pays to open each route); demand rises
//            y9m9 for chickpeas (Men-nefer route), y9m10 for granite (Waset route).
//
// Notes for developers:
// - The building list is what OG building_menu_update enables for this map: the map's editor flags (no
//   walls, towers, gatehouses, recruiter, forts, academy, chariot maker, warship or transport wharf), the
//   goods Menat Khufu sells (farms and raw materials) and rank 9 (city palace, dynasty mansion).
// - No guilds: OG shows them only while a monument needs them, and the map has no monument.
// - events[] are Sandbox.map's own events (map index i); they replace the events saved in the map. An event
//   finds its city by the route in location_fields, as OG does. Years and the demand-change good are the
//   values saved in the map; OG rolls them again at start from the map's ranges (y12 from 9..12, y18 15..18,
//   y25 19..28, y30 29..38, y45 39..48, y54 50..74, y9m9 7..9, y9m10 9..13; the good limestone or granite).

mission130 { // Sandbox.map — Just city-building
	selection_title : "Sandbox"
	player_rank : 9

	initial_funds [40000, 26667, 20000, 13333, 10667]
	rescue_loans [20000, 13333, 10000, 6667, 5333]
	debt_interest [20, 20, 20, 20, 20]

	enable_scenario_events : true
	events [
		{ // map i=0, route 3 Byblos
			type : EVENT_TYPE_CITY_STATUS_CHANGE
			time { year : 1, month : 0 }
			item { value : 1 }
			amount { value : 5 }
			months_initial : 2
			location_fields [ 3, 3, -1, -1 ]
			event_trigger_type : EVENT_TRIGGER_ONCE
			tag_id : 0
			on_completed_action : -1
			on_refusal_action : -1
			on_too_late_action : -1
			on_defeat_action : -1
			sender_faction : 0
			subtype : EVENT_SUBTYPE_NEW_TRADE_ROUTE
		}
		{ // map i=1, route 4 Meidum
			type : EVENT_TYPE_CITY_STATUS_CHANGE
			time { year : 3, month : 1 }
			item { value : 1 }
			amount { value : 7 }
			months_initial : 2
			location_fields [ 4, 4, -1, -1 ]
			event_trigger_type : EVENT_TRIGGER_ONCE
			tag_id : 1
			on_completed_action : -1
			on_refusal_action : -1
			on_too_late_action : -1
			on_defeat_action : -1
			sender_faction : 0
			subtype : EVENT_SUBTYPE_NEW_TRADE_ROUTE
		}
		{ // map i=2, route 5 Henen-nesw
			type : EVENT_TYPE_CITY_STATUS_CHANGE
			time { year : 5, month : 2 }
			item { value : 1 }
			amount { value : 7 }
			months_initial : 2
			location_fields [ 5, 5, -1, -1 ]
			event_trigger_type : EVENT_TRIGGER_ONCE
			tag_id : 2
			on_completed_action : -1
			on_refusal_action : -1
			on_too_late_action : -1
			on_defeat_action : -1
			sender_faction : 0
			subtype : EVENT_SUBTYPE_NEW_TRADE_ROUTE
		}
		{ // map i=3, route 6 Abedju
			type : EVENT_TYPE_CITY_STATUS_CHANGE
			time { year : 12, month : 3 }
			item { value : 1 }
			amount { value : 8 }
			months_initial : 2
			location_fields [ 6, 6, -1, -1 ]
			event_trigger_type : EVENT_TRIGGER_ONCE
			tag_id : 3
			on_completed_action : -1
			on_refusal_action : -1
			on_too_late_action : -1
			on_defeat_action : -1
			sender_faction : 0
			subtype : EVENT_SUBTYPE_NEW_TRADE_ROUTE
		}
		{ // map i=4, route 7 Kebet
			type : EVENT_TYPE_CITY_STATUS_CHANGE
			time { year : 18, month : 4 }
			item { value : 1 }
			amount { value : 6 }
			months_initial : 2
			location_fields [ 7, 7, -1, -1 ]
			event_trigger_type : EVENT_TRIGGER_ONCE
			tag_id : 4
			on_completed_action : -1
			on_refusal_action : -1
			on_too_late_action : -1
			on_defeat_action : -1
			sender_faction : 0
			subtype : EVENT_SUBTYPE_NEW_TRADE_ROUTE
		}
		{ // map i=5, route 8 Dakhla Oasis
			type : EVENT_TYPE_CITY_STATUS_CHANGE
			time { year : 25, month : 5 }
			item { value : 1 }
			amount { value : 9 }
			months_initial : 2
			location_fields [ 8, 8, -1, -1 ]
			event_trigger_type : EVENT_TRIGGER_ONCE
			tag_id : 5
			on_completed_action : -1
			on_refusal_action : -1
			on_too_late_action : -1
			on_defeat_action : -1
			sender_faction : 0
			subtype : EVENT_SUBTYPE_NEW_TRADE_ROUTE
		}
		{ // map i=6, route 9 Behdet
			type : EVENT_TYPE_CITY_STATUS_CHANGE
			time { year : 30, month : 6 }
			item { value : 1 }
			amount { value : 7 }
			months_initial : 2
			location_fields [ 9, 9, -1, -1 ]
			event_trigger_type : EVENT_TRIGGER_ONCE
			tag_id : 6
			on_completed_action : -1
			on_refusal_action : -1
			on_too_late_action : -1
			on_defeat_action : -1
			sender_faction : 0
			subtype : EVENT_SUBTYPE_NEW_TRADE_ROUTE
		}
		{ // map i=7, route 10 Abu
			type : EVENT_TYPE_CITY_STATUS_CHANGE
			time { year : 45, month : 7 }
			item { value : 1 }
			amount { value : 9 }
			months_initial : 2
			location_fields [ 10, 10, -1, -1 ]
			event_trigger_type : EVENT_TRIGGER_ONCE
			tag_id : 7
			on_completed_action : -1
			on_refusal_action : -1
			on_too_late_action : -1
			on_defeat_action : -1
			sender_faction : 0
			subtype : EVENT_SUBTYPE_NEW_TRADE_ROUTE
		}
		{ // map i=8, route 11 Kerma
			type : EVENT_TYPE_CITY_STATUS_CHANGE
			time { year : 54, month : 8 }
			item { value : 1 }
			amount { value : 8 }
			months_initial : 2
			location_fields [ 11, 11, -1, -1 ]
			event_trigger_type : EVENT_TRIGGER_ONCE
			tag_id : 8
			on_completed_action : -1
			on_refusal_action : -1
			on_too_late_action : -1
			on_defeat_action : -1
			sender_faction : 0
			subtype : EVENT_SUBTYPE_NEW_TRADE_ROUTE
		}
		{ // map i=9, route 2 Men-nefer
			type : EVENT_TYPE_DEMAND_INCREASE
			time { year : 9, month : 9 }
			item { value : RESOURCE_CHICKPEAS }
			amount { value : 5 }
			months_initial : 2
			location_fields [ 2, 2, -1, -1 ]
			event_trigger_type : EVENT_TRIGGER_ONCE
			tag_id : 9
			on_completed_action : -1
			on_refusal_action : -1
			on_too_late_action : -1
			on_defeat_action : -1
			sender_faction : 0
		}
		{ // map i=10, route 1 Waset
			type : EVENT_TYPE_DEMAND_INCREASE
			time { year : 9, month : 10 }
			item { value : RESOURCE_GRANITE }
			amount { value : 9 }
			months_initial : 2
			location_fields [ 1, 1, -1, -1 ]
			event_trigger_type : EVENT_TRIGGER_ONCE
			tag_id : 10
			on_completed_action : -1
			on_refusal_action : -1
			on_too_late_action : -1
			on_defeat_action : -1
			sender_faction : 0
		}
	]

	env {
		has_animals : true
		marshland_grow : default_marshland_grow
		tree_grow : default_tree_grow
	}
	religion_enabled : true
	hide_won_screen : false

	buildings [
		BUILDING_HOUSE_VACANT_LOT, BUILDING_CLEAR_LAND, BUILDING_ROAD, BUILDING_ROADBLOCK,
		BUILDING_LOW_BRIDGE, BUILDING_FERRY,
		BUILDING_FIREHOUSE, BUILDING_ARCHITECT_POST, BUILDING_POLICE_STATION,
		BUILDING_TAX_COLLECTOR, BUILDING_COURTHOUSE, BUILDING_CITY_PALACE, BUILDING_DYNASTY_MANSION,
		BUILDING_WELL, BUILDING_WATER_SUPPLY, BUILDING_APOTHECARY, BUILDING_PHYSICIAN, BUILDING_DENTIST, BUILDING_MORTUARY,
		BUILDING_WATER_LIFT, BUILDING_IRRIGATION_DITCH,
		BUILDING_GRAIN_FARM, BUILDING_BARLEY_FARM, BUILDING_FLAX_FARM, BUILDING_CHICKPEAS_FARM, BUILDING_CATTLE_RANCH,
		BUILDING_CLAY_PIT, BUILDING_GEMSTONE_MINE, BUILDING_GOLD_MINE, BUILDING_WOOD_CUTTERS, BUILDING_REED_GATHERER,
		BUILDING_FISHING_WHARF, BUILDING_SHIPWRIGHT,
		BUILDING_POTTERY_WORKSHOP, BUILDING_BREWERY_WORKSHOP, BUILDING_WEAVER_WORKSHOP, BUILDING_PAPYRUS_WORKSHOP,
		BUILDING_JEWELS_WORKSHOP, BUILDING_BRICKS_WORKSHOP, BUILDING_WEAPONSMITH,
		BUILDING_WORK_CAMP, BUILDING_BAZAAR, BUILDING_GRANARY, BUILDING_STORAGE_YARD, BUILDING_DOCK,
		BUILDING_TEMPLE_OSIRIS, BUILDING_SHRINE_OSIRIS, BUILDING_TEMPLE_RA, BUILDING_SHRINE_RA,
		BUILDING_TEMPLE_PTAH, BUILDING_SHRINE_PTAH, BUILDING_TEMPLE_BAST, BUILDING_SHRINE_BAST,
		BUILDING_TEMPLE_COMPLEX_OSIRIS, BUILDING_TEMPLE_COMPLEX_ALTAR_AMON, BUILDING_TEMPLE_COMPLEX_ORACLE_THOTH,
		BUILDING_FESTIVAL_SQUARE,
		BUILDING_SCRIBAL_SCHOOL, BUILDING_LIBRARY,
		BUILDING_BOOTH, BUILDING_JUGGLER_SCHOOL, BUILDING_BANDSTAND, BUILDING_CONSERVATORY,
		BUILDING_PAVILLION, BUILDING_DANCE_SCHOOL, BUILDING_SENET_HOUSE, BUILDING_ZOO,
		BUILDING_GARDENS, BUILDING_PLAZA, BUILDING_SMALL_STATUE, BUILDING_MEDIUM_STATUE, BUILDING_LARGE_STATUE,
	]

	entry_point [112, 222]
	exit_point [205, 131]
	river_entry_point [214, 122]
	river_exit_point [4, 110]
	fishing_points [
		[203, 120], [188, 119], [171, 118], [153, 117], [134, 115], [115, 114], [91, 113], [66, 112]
	]

	hide_pak_cities : true
	cities [
		{
			name : "Abu"
			idx : 0
			pos : [874, 1158]
			route : 10
			is_open : false
			cost_to_open : 675
			is_sea_trade : false
			trade : false
			type : EMPIRE_CITY_EGYPTIAN
			sells [ RESOURCE_GRAIN, RESOURCE_FLAX ]
			buys [ RESOURCE_CLAY, RESOURCE_POTTERY, RESOURCE_LINEN, RESOURCE_REEDS, RESOURCE_PAPYRUS ]
			route_limits [
				{ resource: RESOURCE_GRAIN, limit: 4000 }
				{ resource: RESOURCE_CLAY, limit: 4000 }
				{ resource: RESOURCE_POTTERY, limit: 4000 }
				{ resource: RESOURCE_FLAX, limit: 4000 }
				{ resource: RESOURCE_LINEN, limit: 4000 }
				{ resource: RESOURCE_REEDS, limit: 4000 }
				{ resource: RESOURCE_PAPYRUS, limit: 4000 }
			]
		}

		{
			name : "Abedju"
			idx : 1
			pos : [696, 907]
			route : 6
			is_open : false
			cost_to_open : 225
			is_sea_trade : false
			trade : false
			type : EMPIRE_CITY_EGYPTIAN
			sells [ RESOURCE_FISH, RESOURCE_BARLEY, RESOURCE_BEER, RESOURCE_LINEN ]
			buys [ RESOURCE_CLAY, RESOURCE_BRICKS, RESOURCE_POTTERY, RESOURCE_TIMBER, RESOURCE_PAPYRUS ]
			route_limits [
				{ resource: RESOURCE_FISH, limit: 4000 }
				{ resource: RESOURCE_CLAY, limit: 4000 }
				{ resource: RESOURCE_BRICKS, limit: 4000 }
				{ resource: RESOURCE_POTTERY, limit: 0 }
				{ resource: RESOURCE_BARLEY, limit: 4000 }
				{ resource: RESOURCE_BEER, limit: 4000 }
				{ resource: RESOURCE_LINEN, limit: 4000 }
				{ resource: RESOURCE_TIMBER, limit: 4000 }
				{ resource: RESOURCE_PAPYRUS, limit: 4000 }
			]
		}

		{
			name : "Behdet"
			idx : 2
			pos : [836, 1069]
			route : 9
			is_open : false
			cost_to_open : 450
			is_sea_trade : false
			trade : false
			type : EMPIRE_CITY_EGYPTIAN
			sells [ RESOURCE_FISH, RESOURCE_CLAY, RESOURCE_POTTERY, RESOURCE_BEER, RESOURCE_REEDS, RESOURCE_PAPYRUS ]
			buys [ RESOURCE_BRICKS, RESOURCE_LINEN, RESOURCE_GEMS, RESOURCE_LUXURY_GOODS, RESOURCE_TIMBER ]
			route_limits [
				{ resource: RESOURCE_FISH, limit: 4000 }
				{ resource: RESOURCE_CLAY, limit: 4000 }
				{ resource: RESOURCE_BRICKS, limit: 4000 }
				{ resource: RESOURCE_POTTERY, limit: 4000 }
				{ resource: RESOURCE_BEER, limit: 4000 }
				{ resource: RESOURCE_LINEN, limit: 4000 }
				{ resource: RESOURCE_GEMS, limit: 4000 }
				{ resource: RESOURCE_LUXURY_GOODS, limit: 4000 }
				{ resource: RESOURCE_TIMBER, limit: 4000 }
				{ resource: RESOURCE_REEDS, limit: 4000 }
				{ resource: RESOURCE_PAPYRUS, limit: 4000 }
			]
		}

		{
			name : "Buhen"
			idx : 3
			pos : [766, 1345]
			route : 0
			trade : false
			type : EMPIRE_CITY_FOREIGN
		}

		{
			name : "Byblos"
			idx : 4
			pos : [891, 68]
			route : 3
			is_open : false
			cost_to_open : 950
			is_sea_trade : true
			trade : false
			type : EMPIRE_CITY_EGYPTIAN
			sells [ RESOURCE_LUXURY_GOODS, RESOURCE_TIMBER, RESOURCE_COPPER ]
			buys [ RESOURCE_MEAT ]
			route_limits [
				{ resource: RESOURCE_MEAT, limit: 0 }
				{ resource: RESOURCE_LUXURY_GOODS, limit: 4000 }
				{ resource: RESOURCE_TIMBER, limit: 4000 }
				{ resource: RESOURCE_COPPER, limit: 4000 }
			]
		}

		{
			name : "Dakhla Oasis"
			idx : 5
			pos : [349, 1037]
			route : 8
			is_open : false
			cost_to_open : 400
			is_sea_trade : false
			trade : false
			type : EMPIRE_CITY_EGYPTIAN
			sells [ RESOURCE_LUXURY_GOODS, RESOURCE_TIMBER ]
			buys [ RESOURCE_MEAT, RESOURCE_WEAPONS, RESOURCE_LINEN, RESOURCE_GEMS, RESOURCE_LUXURY_GOODS, RESOURCE_PAPYRUS ]
			route_limits [
				{ resource: RESOURCE_MEAT, limit: 4000 }
				{ resource: RESOURCE_WEAPONS, limit: 0 }
				{ resource: RESOURCE_LINEN, limit: 4000 }
				{ resource: RESOURCE_GEMS, limit: 0 }
				{ resource: RESOURCE_LUXURY_GOODS, limit: 4000 }
				{ resource: RESOURCE_TIMBER, limit: 4000 }
				{ resource: RESOURCE_PAPYRUS, limit: 4000 }
			]
		}

		{
			name : "Dunqul Oasis"
			idx : 6
			pos : [795, 1191]
			route : 0
			trade : false
			type : EMPIRE_CITY_EGYPTIAN
		}

		{
			name : "Henen-nesw"
			idx : 7
			pos : [534, 626]
			route : 5
			is_open : false
			cost_to_open : 250
			is_sea_trade : true
			trade : false
			type : EMPIRE_CITY_EGYPTIAN
			sells [ RESOURCE_CLAY, RESOURCE_BEER, RESOURCE_FLAX ]
			buys [ RESOURCE_FISH, RESOURCE_STRAW, RESOURCE_BRICKS, RESOURCE_TIMBER ]
			route_limits [
				{ resource: RESOURCE_FISH, limit: 0 }
				{ resource: RESOURCE_STRAW, limit: 0 }
				{ resource: RESOURCE_CLAY, limit: 1500 }
				{ resource: RESOURCE_BRICKS, limit: 0 }
				{ resource: RESOURCE_BEER, limit: 1500 }
				{ resource: RESOURCE_FLAX, limit: 1500 }
				{ resource: RESOURCE_TIMBER, limit: 0 }
			]
		}

		{
			name : "Jericho"
			idx : 8
			pos : [896, 233]
			route : 0
			trade : false
			type : EMPIRE_CITY_FOREIGN
		}

		{
			name : "Kebet"
			idx : 9
			pos : [829, 900]
			route : 7
			is_open : false
			cost_to_open : 450
			is_sea_trade : false
			trade : false
			type : EMPIRE_CITY_EGYPTIAN
			sells [ RESOURCE_CLAY, RESOURCE_POTTERY, RESOURCE_COPPER ]
			buys [ RESOURCE_STRAW, RESOURCE_BRICKS, RESOURCE_BEER ]
			route_limits [
				{ resource: RESOURCE_STRAW, limit: 0 }
				{ resource: RESOURCE_CLAY, limit: 4000 }
				{ resource: RESOURCE_BRICKS, limit: 0 }
				{ resource: RESOURCE_POTTERY, limit: 4000 }
				{ resource: RESOURCE_BEER, limit: 0 }
				{ resource: RESOURCE_COPPER, limit: 4000 }
			]
		}

		{
			name : "Kerma"
			idx : 10
			pos : [732, 1491]
			route : 11
			is_open : false
			cost_to_open : 1225
			is_sea_trade : false
			trade : false
			type : EMPIRE_CITY_FOREIGN
			sells [ RESOURCE_LUXURY_GOODS ]
			buys [ RESOURCE_LINEN ]
			route_limits [
				{ resource: RESOURCE_LINEN, limit: 4000 }
				{ resource: RESOURCE_LUXURY_GOODS, limit: 4000 }
			]
		}

		{
			name : "Kharga Oasis"
			idx : 11
			pos : [567, 1048]
			route : 0
			trade : false
			type : EMPIRE_CITY_EGYPTIAN
		}

		{
			name : "Meidum"
			idx : 12
			pos : [572, 592]
			route : 4
			is_open : false
			cost_to_open : 150
			is_sea_trade : false
			trade : false
			type : EMPIRE_CITY_EGYPTIAN
			sells [ RESOURCE_CLAY, RESOURCE_POTTERY ]
			buys [ RESOURCE_BARLEY, RESOURCE_BEER, RESOURCE_LINEN, RESOURCE_PAPYRUS ]
			route_limits [
				{ resource: RESOURCE_CLAY, limit: 2500 }
				{ resource: RESOURCE_POTTERY, limit: 1500 }
				{ resource: RESOURCE_BARLEY, limit: 1500 }
				{ resource: RESOURCE_BEER, limit: 1500 }
				{ resource: RESOURCE_LINEN, limit: 2500 }
				{ resource: RESOURCE_PAPYRUS, limit: 1500 }
			]
		}

		{
			name : "Men-nefer"
			idx : 13
			pos : [545, 487]
			route : 2
			is_open : false
			cost_to_open : 300
			is_sea_trade : true
			type : EMPIRE_CITY_EGYPTIAN_TRADING
			sells [ RESOURCE_POTTERY, RESOURCE_PAPYRUS ]
			buys [ RESOURCE_CHICKPEAS, RESOURCE_BARLEY, RESOURCE_BEER, RESOURCE_LUXURY_GOODS ]
			route_limits [
				{ resource: RESOURCE_CHICKPEAS, limit: 2500 }
				{ resource: RESOURCE_POTTERY, limit: 2500 }
				{ resource: RESOURCE_BARLEY, limit: 2500 }
				{ resource: RESOURCE_BEER, limit: 2500 }
				{ resource: RESOURCE_LUXURY_GOODS, limit: 2500 }
				{ resource: RESOURCE_PAPYRUS, limit: 2500 }
			]
		}

		{
			name : "Menat Khufu"
			idx : 14
			pos : [578, 720]
			route : 0
			type : EMPIRE_CITY_OURS
			sells [ RESOURCE_GRAIN, RESOURCE_MEAT, RESOURCE_CHICKPEAS, RESOURCE_FISH, RESOURCE_CLAY, RESOURCE_BARLEY, RESOURCE_FLAX, RESOURCE_GEMS, RESOURCE_TIMBER, RESOURCE_REEDS ]
			buys [ RESOURCE_BRICKS, RESOURCE_LIMESTONE, RESOURCE_GRANITE ]
		}

		{
			name : "Waset"
			idx : 16
			pos : [811, 968]
			route : 1
			is_open : false
			cost_to_open : 500
			is_sea_trade : true
			type : EMPIRE_CITY_PHARAOH_TRADING
			sells [ RESOURCE_CLAY, RESOURCE_POTTERY ]
			buys [ RESOURCE_WEAPONS, RESOURCE_BEER, RESOURCE_LINEN, RESOURCE_PAPYRUS ]
			route_limits [
				{ resource: RESOURCE_WEAPONS, limit: 0 }
				{ resource: RESOURCE_CLAY, limit: 2500 }
				{ resource: RESOURCE_POTTERY, limit: 2500 }
				{ resource: RESOURCE_BEER, limit: 0 }
				{ resource: RESOURCE_LINEN, limit: 0 }
				{ resource: RESOURCE_PAPYRUS, limit: 0 }
			]
		}
	]

	hide_pak_routes : true
	empire_routes [
		{
			route : 1 // Waset sea
			type : 2
			points [
				[832, 997], [817, 965], [819, 956], [829, 946], [824, 924], [814, 907], [801, 920], [794, 919],
				[775, 935], [760, 922], [761, 914], [746, 919], [719, 898], [718, 887], [702, 884], [677, 864],
				[677, 855], [652, 841], [654, 833], [641, 823], [632, 824], [622, 815], [613, 815], [595, 793],
				[596, 777], [593, 748]
			]
		}
		{
			route : 2 // Men-nefer sea
			type : 2
			points [
				[565, 505], [584, 525], [584, 534], [592, 545], [589, 561], [592, 581], [589, 614], [584, 627],
				[583, 645], [572, 664], [571, 682], [568, 712], [566, 714], [568, 728], [590, 745]
			]
		}
		{
			route : 3 // Byblos sea
			type : 2
			points [
				[904, 88], [874, 105], [839, 284], [824, 305], [774, 335], [702, 348], [641, 355], [614, 389],
				[604, 397], [591, 398], [587, 404], [590, 408], [586, 423], [573, 433], [564, 457], [556, 483],
				[578, 528], [580, 547], [584, 551], [585, 585], [578, 644], [566, 666], [562, 719], [569, 740],
				[592, 747]
			]
		}
		{
			route : 4 // Meidum land
			type : 1
			points [
				[593, 609], [590, 636], [590, 647], [580, 664], [577, 708], [573, 721], [592, 743]
			]
		}
		{
			route : 5 // Henen-nesw sea
			type : 2
			points [
				[553, 646], [561, 669], [560, 698], [558, 714], [573, 754], [575, 766], [584, 776], [585, 786],
				[594, 795], [600, 777], [588, 767], [591, 746]
			]
		}
		{
			route : 6 // Abedju land
			type : 1
			points [
				[710, 922], [661, 878], [604, 817], [605, 784], [600, 748]
			]
		}
		{
			route : 7 // Kebet land
			type : 1
			points [
				[848, 915], [823, 893], [810, 859], [799, 822], [786, 783], [780, 752], [764, 722], [698, 697],
				[661, 712], [643, 721], [602, 743]
			]
		}
		{
			route : 8 // Dakhla Oasis land
			type : 1
			points [
				[367, 1052], [595, 747]
			]
		}
		{
			route : 9 // Behdet land
			type : 1
			points [
				[848, 1081], [821, 1028], [801, 979], [777, 942], [767, 913], [615, 787], [598, 745]
			]
		}
		{
			route : 10 // Abu land
			type : 1
			points [
				[888, 1175], [882, 1155], [887, 1138], [880, 1121], [878, 1108], [882, 1100], [875, 1089], [879, 1078],
				[877, 1062], [863, 1049], [864, 1036], [829, 994], [817, 964], [822, 946], [815, 917], [797, 927],
				[784, 939], [770, 943], [752, 928], [698, 891], [646, 844], [587, 798], [596, 749]
			]
		}
		{
			route : 11 // Kerma land
			type : 1
			points [
				[743, 1500], [732, 1483], [712, 1483], [692, 1464], [718, 1459], [726, 1439], [749, 1425], [782, 1395],
				[790, 1376], [792, 1353], [809, 1340], [813, 1333], [820, 1323], [845, 1304], [862, 1320], [878, 1303],
				[887, 1268], [899, 1250], [905, 1231], [901, 1219], [890, 1213], [888, 1204], [897, 1200], [892, 1194],
				[887, 1153], [895, 1138], [884, 1116], [891, 1100], [882, 1088], [887, 1066], [872, 1047], [871, 1033],
				[823, 963], [834, 951], [835, 935], [818, 900], [779, 920], [777, 926], [613, 796], [600, 747]
			]
		}
	]

	hide_pak_objects : true
	empire_texts [
		{ name : "#crete", pos : [83, 159] }
		{ name : "#cyprus", pos : [594, 107] }
		{ name : "#eastern_africa", pos : [1051, 1561] }
		{ name : "#eastern_desert", pos : [702, 773] }
		{ name : "#greece", pos : [1, 67] }
		{ name : "#libya", pos : [17, 425] }
		{ name : "#lower_egypt", pos : [440, 480] }
		{ name : "#delta", pos : [518, 362] }
		{ name : "#fayuum", pos : [428, 580] }
		{ name : "#nubia", pos : [806, 1445] }
		{ name : "#palestine", pos : [833, 182] }
		{ name : "#sinai", pos : [787, 478] }
		{ name : "#syria", pos : [1003, 46] }
		{ name : "#upper_egypt", pos : [696, 993] }
		{ name : "#western_desert", pos : [230, 774] }
		{ name : "#lebanon", pos : [877, 109] }
		{ name : "#canaan", pos : [850, 271] }
	]
}

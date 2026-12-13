log_info("akhenaten: localization_en config started")

localization_en = [
  {key:"#TR_NO_PATCH_TITLE", text:"Patch ???"}
  {key:"#TR_NO_PATCH_MESSAGE", text:"Your Pharahoh installation does not have patch installed. "}
  {key:"#TR_MISSING_FONTS_TITLE", text:"Missing fonts"}
  {key:"#TR_MISSING_FONTS_MESSAGE", text:"Pharahoh installation requires extra font files. "}
  {key:"#TR_NO_EDITOR_TITLE", text:"Editor not installed"}
  {key:"#TR_NO_EDITOR_MESSAGE", text:"Your Pharahoh installation does not contain the editor files. "}
  {key:"#editor_generate_map", text:"Generate map"}
  {key:"#TR_INVALID_LANGUAGE_TITLE", text:"Invalid language directory"}
  {key:"#TR_INVALID_LANGUAGE_MESSAGE", text:"The directory you selected does not contain a valid language pack. Please check the log for errors."}
  {key:"#TR_BUTTON_OK", text:"OK"}
  {key:"#TR_CONFIG_IRONWILL", text:"Ironwill mode — save only when exiting to the main menu (blocks Save, Ctrl+S, autosave, quicksave/load)"}
  {key:"#TR_CONFIG_UNLOCK_ALL_CAMPAIGNS", text:"Unlock all campaign periods in Family History"}
  {key:"#ironwill_briefing_label", text:"Ironwill"}
  {key:"#ironwill_save_blocked", text:"Ironwill: save only on Exit to menu"}
  {key:"#ironwill_load_blocked", text:"Ironwill: load only from the main menu (Continue)"}
  {key:"#ironwill_save_failed", text:"Ironwill checkpoint failed — still in city"}
  {key:"#TR_BUTTON_CANCEL", text:"Cancel"}
  {key:"#TR_BUTTON_PAUSE", text:"Pause"}
  {key:"#TR_BUTTON_RESUME", text:"Resume"}
  {key:"#TR_GAME_PAUSED", text:"Game paused ('{0}' key continues)"}
  {key:"#TR_BUTTON_RESET_DEFAULTS", text:"Reset defaults"}
  {key:"#TR_BUTTON_CONFIGURE_HOTKEYS", text:"Configure hotkeys"}
  {key:"#TR_BUTTON_NEXT", text:"+"}
  {key:"#TR_BUTTON_PREV", text:"-"}
  {key:"#TR_CONFIG_TITLE", text:"Enhanced settings"}
  {key:"#TR_CONFIG_LANGUAGE_LABEL", text:"Language:"}
  {key:"#TR_CONFIG_LANGUAGE_DEFAULT", text:"(default)"}
  {key:"#TR_CONFIG_PAGE_LABEL", text:"Page"}
  {key:"#TR_CONFIG_HEADER_UI_CHANGES", text:"User interface changes"}
  {key:"#TR_CONFIG_HEADER_GAMEPLAY_CHANGES", text:"Gameplay changes"}
  {key:"#TR_CONFIG_HEADER_GODS_CHANGES", text:"Gods changes"}
  {key:"#TR_CONFIG_HEADER_BUILDING_CHANGES", text:"Building changes"}
  {key:"#TR_CONFIG_HEADER_RESOURCE_CHANGES", text:"Resource changes"}
  {key:"#TR_CONFIG_HEADER_INTERFACE", text:"Interface"}
  {key:"#TR_CONFIG_HEADER_MAP_VIEW", text:"Camera and map"}
  {key:"#TR_CONFIG_HEADER_GRAPHICS_SOUND", text:"Graphics and sound"}
  {key:"#TR_CONFIG_HEADER_GAME_OPTIONS", text:"Game options"}
  {key:"#TR_CONFIG_HEADER_FIXES", text:"Fixes and original rules"}
  {key:"#TR_CONFIG_HEADER_CITY", text:"City and population"}
  {key:"#TR_CONFIG_HEADER_SERVICES", text:"Services and religion"}
  {key:"#TR_CONFIG_HEADER_INDUSTRY", text:"Farms and industry"}
  {key:"#TR_CONFIG_HEADER_STORAGE_TRADE", text:"Storage and trade"}
  {key:"#TR_CONFIG_HEADER_WALKERS_BUILDINGS", text:"Walkers and buildings"}
  {key:"#TR_CONFIG_HEADER_MILITARY_DISASTERS", text:"Military and disasters"}
  {key:"#TR_CONFIG_HEADER_NEW_FEATURES", text:"New features"}
  {key:"#TR_CONFIG_HEADER_OTHER_CHANGES", text:"Other"}
  {key:"#TR_CONFIG_SHOW_INTRO_VIDEO", text:"Play intro videos"}
  {key:"#TR_CONFIG_AUTO_UPDATE", text:"Download new builds automatically"}
  {key:"#TR_CONFIG_HIDE_NEW_GAME_TOP_MENU", text:"Hide top menu new game button"}
  {key:"#TR_CONFIG_SAVE_YEAR_KINGDOME_RATING", text:"Save kingdom rating on yearly update"}
  {key:"#TR_CONFIG_SIDEBAR_INFO", text:"Extra information in the control panel"}
  {key:"#TR_CONFIG_BUILDING_MOTHBALL_BUTTON", text:"Show mothball button on building info windows"}
  {key:"#TR_CONFIG_PROMPT_SAVE_ON_EXIT", text:"Prompt to save when closing the game (Alt+F4)"}
  {key:"#dock_order_trade", text:"Trade"}
  {key:"#dock_order_dont_trade", text:"Don't trade"}
  {key:"#dock_order_accept_all", text:"Accept all"}
  {key:"#dock_orders_hint", text:"Ships only use this dock if at least one of their goods is set to Trade."}
  {key:"#dock_orders_closed", text:"This dock accepts no goods — ships will not moor here."}
  {key:"#TR_CONFIG_SMOOTH_SCROLLING", text:"Enable smooth scrolling"}
  {key:"#TR_CONFIG_SMOOTH_ZOOM", text:"Enable smooth zoom"}
  {key:"#TR_CONFIG_VISUAL_FEEDBACK_ON_DELETE", text:"Improve visual feedback when clearing land"}
  {key:"#TR_CONFIG_ALLOW_CYCLING_TEMPLES", text:"Allow building each temple in succession"}
  {key:"#TR_CONFIG_SHOW_WATER_STRUCTURE_RANGE", text:"Show range when building reservoirs, fountains and wells"}
  {key:"#TR_CONFIG_SHOW_BUILDING_ROAD_ACCESS", text:"Show building road access tile when placing or hovering (classic: one tile)"}
  {key:"#TR_CONFIG_SHOW_DELIVERY_PATHS", text:"Show recent delivery paths while holding Alt over a granary or hunting lodge"}
  {key:"#delivery_path_no_road", text:"No road access — cannot deliver"}
  {key:"#delivery_path_understaffed", text:"No accepting storage — yards understaffed"}
  {key:"#delivery_path_no_destination", text:"No accepting destination for this good"}
  {key:"#delivery_path_no_route", text:"Destination found, but no road path"}
  {key:"#TR_CONFIG_FLAT_BUILDINGS", text:"Flat buildings view (Shift+F) — flatten tall buildings to see roads behind them"}
  {key:"#TR_CONFIG_SHOW_CONSTRUCTION_SIZE", text:"Show draggable construction size"}
  {key:"#TR_CONFIG_PAUSE_SIM_WHILE_BUILDING", text:"Pause simulation while placing buildings"}
  {key:"#TR_CONFIG_HIGHLIGHT_LEGIONS", text:"Highlight legion on cursor hover"}
  {key:"#TR_CONFIG_ROTATE_MANUALLY", text:"Rotate Gatehouse and Triumph Arch by hotkey"}
  {key:"#TR_CONFIG_HOUSE_INTERIOR", text:"Show the inside of merged houses under the cursor"}
  {key:"#TR_CONFIG_FIX_IMMIGRATION_BUG", text:"Fix immigration bug on very hard"}
  {key:"#TR_CONFIG_FIX_100_YEAR_GHOSTS", text:"Fix 100-year-old ghosts"}
  {key:"#TR_CONFIG_FIX_EDITOR_EVENTS", text:"Fix Emperor change and survival time in custom missions"}
  {key:"#TR_CONFIG_DRAW_WALKER_WAYPOINTS", text:"Draw walker waypoints on overlay after right clicking on a building"}
  {key:"#TR_CONFIG_ZOOM_STEPPED", text:"Enable zoom (can be slow, uses more RAM)"}
  {key:"#TR_CONFIG_COMPLETE_RATING_COLUMNS", text:"Fix uncompleted rating columns on low targets"}
  {key:"#TR_CONFIG_GRANDFESTIVAL", text:"Grand festivals allow extra blessing from a god"}
  {key:"#TR_CONFIG_JEALOUS_GODS", text:"Disable jealousness of gods"}
  {key:"#TR_CONFIG_GLOBAL_LABOUR", text:"Enable global labour pool"}
  {key:"#TR_CONFIG_NOBLES_DONT_PROVIDE_LABOR", text:"Manor houses and above do not provide labor"}
  {key:"#TR_CONFIG_SCHOOL_WALKERS", text:"Extend school walkers range"}
  {key:"#TR_CONFIG_RETIRE_AT_60", text:"Change citizens' retirement age from 50 to 60"}
  {key:"#TR_CONFIG_FIXED_WORKERS", text:"Fixed worker pool — 38% of commoners"}
  {key:"#workers_staffing_tooltip", text:"%d / %d employees"}
  {key:"#TR_CONFIG_EXTRA_FORTS", text:"Allow building 4 extra forts"}
  {key:"#TR_CONFIG_WOLVES_BLOCK", text:"Block building around wolves"}
  {key:"#TR_CONFIG_DYNAMIC_GRANARIES", text:"Block unconnected granary roads"}
  {key:"#TR_CONFIG_MORE_STOCKPILE", text:"Houses stockpile more goods from market"}
  {key:"#TR_CONFIG_NO_BUYER_DISTRIBUTION", text:"Buying market ladies don't distribute goods"}
  {key:"#TR_CONFIG_IMMEDIATELY_DELETE_BUILDINGS", text:"Immediately destroy buildings"}
  {key:"#TR_CONFIG_GETTING_GRANARIES_GO_OFFROAD", text:"Cart pushers from getting granaries can go offroad"}
  {key:"#TR_CONFIG_GRANARIES_GET_DOUBLE", text:"Double the capacity of cart pushers from getting granaries"}
  {key:"#TR_CONFIG_DOCK_DOUBLE_HAUL", text:"Double the haul amount of dockers (800 per trip)"}
  {key:"#TR_CONFIG_DOCK_SMART_ROUTING", text:"Smart dock routing: score pier by orders/goods, hop to a better free pier (not original Pharaoh)"}
  {key:"#TR_CONFIG_SLED_PULLERS_FLEE", text:"Sled pullers drop the sled and flee to the map exit when enemies come near; the sled stays where it was left (not original Pharaoh)"}
  {key:"#TR_CONFIG_SLED_RETURN_EMPTY", text:"After unloading at a monument, laborers pull the empty sled train back to the storage yard it came from (not original Pharaoh)"}
  {key:"#TR_CONFIG_FOLLOWER_RUNAWAY", text:"Followers flee to the map exit when their leader dies (caravan donkeys, delivery boys; not original Pharaoh)"}
  {key:"#TR_CONFIG_ROBBER_REMAKE", text:"Mugger remake: steal on spawn, always head for the palace, ambient mansion theft (not original Pharaoh)"}
  {key:"#TR_CONFIG_TOMB_ROBBER_REMAKE", text:"Tomb-robber remake: monthly spawn, flee/arrest, fixed kingdom hit (not original Pharaoh)"}
  {key:"#TR_CONFIG_POLICE_WEAPONS", text:"Police stations fetch weapons from storage yards, each constable takes one (not original Pharaoh)"}
  {key:"#TR_CONFIG_WALKER_PHRASES_REMAKE", text:"Walker phrases remake: each walker picks its own lines, soldiers and enemies talk too (not original Pharaoh)"}
  {key:"#TR_CONFIG_PROTESTOR_HUNT_NOBLES", text:"Protestors hunt noble citizens and manor/estate houses (not original Pharaoh)"}
  {key:"#TR_CONFIG_PLAGUED_CITIZEN_REMAKE", text:"Plague carrier remake: one per sick house, cured near herbalists, corpse fades (not original Pharaoh)"}
  {key:"#TR_CONFIG_REMAKE_DISEASE", text:"Disease remake: plague kills one resident a day by service coverage instead of OG house malaria and disease risks (not original Pharaoh)"}
  {key:"#TR_CONFIG_FISHING_BOAT_REMAKE", text:"Fishing-boat remake: faster with staff, half load, sticky spots, soft lose-home (not original Pharaoh)"}
  {key:"#TR_CONFIG_FERRY_REMAKE", text:"Ferry remake: landings pair with the nearest landing nearby instead of the one placed with them (not original Pharaoh)"}
  {key:"#TR_CONFIG_BAZAAR_MULTI_BUYERS", text:"Bazaars can send two buyers at once (food + goods)"}
  {key:"#TR_CONFIG_BAZAAR_BUYER_SPAWN_TIMER", text:"Bazaar buyers use labor spawn timer instead of original every-8-days stagger (not original Pharaoh)"}
  {key:"#TR_CONFIG_BAZAAR_DEMAND_FROM_TRADER", text:"Bazaar goods demand only when a trader visits houses, instead of original radius-10 scan (not original Pharaoh)"}
  {key:"#TR_CONFIG_MARKET_DISTRIBUTE_REMAKE", text:"Market distribute remake: one food type per visit, storage-multiplier fill (not original Pharaoh)"}
  {key:"#TR_CONFIG_LIBRARY_SERVICE_CAP", text:"Library remake: librarian serves up to max_service residents per walk, only houses near a road (not original Pharaoh)"}
  {key:"#TR_CONFIG_DENTIST_SERVICE_CAP", text:"Dentist remake: a dentist serves up to max_serve_clients residents per month and refreshes only houses below half coverage (not original Pharaoh)"}
  {key:"#TR_CONFIG_DENTIST_TOOTHACHE", text:"Dentist remake: nobles get toothaches, dentists seek out and treat noble houses (not original Pharaoh)"}
  {key:"#TR_CONFIG_PHYSICIAN_SERVICE_CAP", text:"Physician remake: serves up to max_serve_clients residents per month, refreshes only houses below half coverage and raises house health instead of lowering malaria risk (not original Pharaoh)"}
  {key:"#TR_CONFIG_APOTHECARY_REMAKE", text:"Apothecary remake: herbalist raises house health to 50 and lowers malaria risk by 30 (not original Pharaoh)"}
  {key:"#TR_CONFIG_MORTUARY_SERVICE_CAP", text:"Mortuary remake: embalmer serves up to max_serve_clients residents per month and refreshes only houses below half coverage (not original Pharaoh)"}
  {key:"#TR_CONFIG_MORTUARY_LINEN_UPKEEP", text:"Mortuary remake: staffed mortuaries also use up linen every month (not original Pharaoh)"}
  {key:"#TR_CONFIG_MORTUARY_MOTHBALLED_LINEN", text:"Mortuary remake: no embalmers while linen is mothballed (not original Pharaoh)"}
  {key:"#TR_CONFIG_FORT_ROTATION", text:"Fort remake: the rotate key moves the parade ground around the fort (not original Pharaoh)"}
  {key:"#TR_CONFIG_FORT_REFUND_CARRY_TROOPS", text:"Fort remake: demolishing a fort returns troops carried over from the previous mission (not original Pharaoh)"}
  {key:"#TR_CONFIG_STATUE_VARIANTS", text:"Statue remake: random starting look, separate rotate and variant keys, extra statue looks (not original Pharaoh)"}
  {key:"#TR_CONFIG_GUILD_STATUE_SERVICE", text:"Guild remake: idle guild workers tend statues (not original Pharaoh)"}
  {key:"#TR_CONFIG_MASTABA_CLAY_DELIVERY", text:"Mastaba remake: laborers also haul the clay listed in brick phases on sled trains (original only hauled bricks)"}
  {key:"#TR_CONFIG_RECRUIT_NEAREST_FORT", text:"Recruiter remake: recruits go to the nearest fort instead of chariots first, then infantry, then archers (not original Pharaoh)"}
  {key:"#TR_CONFIG_TRADER_CAPACITY_1600", text:"Larger trader capacity (1600 per visit; not yearly empire limit)"}
  {key:"#TR_CONFIG_TRADER_RANDOM_CAPACITY", text:"Random trade caravan capacity (100 up to the full load; original Pharaoh always carries the full 8 loads)"}
  {key:"#TR_CONFIG_TRADER_PER_GOOD_1600", text:"New Era: traders buy/sell up to 1600 of each good per visit (not yearly limit; not total-bag only)"}
  {key:"#trader_capacity_per_good", text:"Capacity (per good)"}
  {key:"#TR_CONFIG_BAST_LION_RAID", text:"Bast major curse: lion raid from temples/zoo (TEMP Enhanced)"}
  {key:"#TR_CONFIG_SETH_ASP_RAID", text:"Seth major curse: asp raid from temples when no company to curse (TEMP Enhanced)"}
  {key:"#TR_CONFIG_PTAH_SCORPION_RAID", text:"Ptah major curse: scorpion raid from temples when no industry to smash (TEMP Enhanced)"}
  {key:"#TR_CONFIG_AUTO_RESOLVE_INVASIONS", text:"Auto-resolve invasions: freeze at entry, quick battle in 8 days (walls/towers ignored; Pharaoh included; not uprisings)"}
  {key:"#TR_CONFIG_INVASION_BRIBE", text:"Bribe invaders: pay deben to make a foreign/Pharaoh invasion withdraw (not kingdom army or uprisings)"}
  {key:"#invasion_bribe_button", text:"Bribe"}
  {key:"#invasion_bribe_cost_line", text:"Bribe: {cost} Db   Treasury: {treasury}"}
  {key:"#TR_CONFIG_FLOOD_BASINS", text:"Enhanced: floodplain dikes / basin irrigation (seal farms for better post-flood yields)"}
  {key:"#TR_CONFIG_FOOD_MILL", text:"Enhanced: bazaar food variety + Food Mill building (placeholder art)"}
  {key:"#TR_CONFIG_INDUSTRY_OFFICE", text:"Enhanced: Industry Office — radius mothball for workshops (papyrus + scribes)"}
  {key:"#TR_CONFIG_LABOR_CATEGORY_SPLIT", text:"Enhanced: split Storage yards/docks from Industry in the labor advisor"}
  {key:"#TR_CONFIG_WALKER_SPAWN_BOOST", text:"Enhanced: faster service walker respawn (understaffed less harsh)"}
  {key:"#TR_CONFIG_WALKER_MOVE_BOOST", text:"Enhanced: faster citizen walkers / shorter cart wait"}
  {key:"#TR_CONFIG_CITY_AMBIENT", text:"Enhanced: positional city ambience (nearby buildings, crossfades)"}
  {key:"#TR_CONFIG_FESTIVAL_CALENDAR", text:"Enhanced: seasonal calendar rites (extra festival themes)"}
  {key:"#TR_CONFIG_LOCAL_CULTS", text:"Enhanced: local cults via temple complex altar/oracle"}
  {key:"#local_cult_anubis", text:"Anubis"}
  {key:"#local_cult_thoth", text:"Thoth"}
  {key:"#local_cult_hathor", text:"Hathor"}
  {key:"#local_cult_inactive", text:"Build the matching altar or oracle on the host complex"}
  {key:"#local_cults_header", text:"Local cults"}
  {key:"#festival_calendar_upcoming", text:"Upcoming rite"}
  {key:"#labor_category_storage", text:"Storage & distribution"}
  {key:"#labor_category_industry", text:"Industry"}
  {key:"#labor_category_industry_commerce", text:"Industry & Commerce"}
  {key:"#labor_category_culture", text:"Culture"}
  {key:"#TR_CONFIG_HISTORICAL_ECONOMY", text:"Enhanced: historical economy — deben as unit of account; part of wages paid in granary grain"}
  {key:"#finance_deben_unit_of_account", text:"deben-weight"}
  {key:"#finance_historical_economy_hint", text:"Debens measure value (metal-weight account). Part of labour is paid from granary grain when available."}
  {key:"#finance_wages_paid_in_grain", text:"Wages paid in grain (deben-eq)"}
  {key:"#building_food_mill", text:"Food Mill (temp)"}
  {key:"#building_food_mill_info", text:"Food staging for bazaars. Farms fill granaries; set the mill to GET food from granaries or yards. Bazaars prefer a staffed mill and can take several food types in one visit. Art is temporary (green cubes)."}
  {key:"#building_industry_office", text:"Industry Office (temp)"}
  {key:"#building_industry_office_info", text:"Scribes manage nearby industry while stocked with papyrus. Green cubes mark the footprint until art lands."}
  {key:"#industry_office_managing", text:"Managing workshops:"}
  {key:"#industry_office_needs_papyrus", text:"Needs papyrus"}
  {key:"#industry_office_needs_workers", text:"Needs scribes (workers)"}
  {key:"#industry_office_inactive", text:"Office inactive"}
  {key:"#industry_office_working", text:"Issuing production orders"}
  {key:"#industry_office_mothball_all", text:"Mothball all"}
  {key:"#industry_office_unmothball_all", text:"Resume all"}
  {key:"#food_mill_no_road_access", text:"This mill has no road access. Workers cannot bring food in."}
  {key:"#food_mill_storing", text:"Storing"}
  {key:"#food_mill_space_for", text:"Space for"}
  {key:"#food_mill_units", text:"units"}
  {key:"#food_mill_quality_now", text:"Food quality now:"}
  {key:"#food_mill_variety_none", text:"none (empty)"}
  {key:"#food_mill_variety_bland", text:"Bland"}
  {key:"#food_mill_variety_plain", text:"Plain"}
  {key:"#food_mill_variety_appetizing", text:"Appetizing"}
  {key:"#food_mill_variety_tasty", text:"Tasty"}
  {key:"#bazaar_desired_variety", text:"Desired food types:"}
  {key:"#bazaar_min_variety", text:"Minimum mill variety:"}
  {key:"#bazaar_waiting_mill_variety", text:"Waiting for mill food variety."}
  {key:"#tower_gatehouse", text:"Tower Gatehouse"}
  {key:"#building_dike", text:"Dike"}
  {key:"#building_dike_info", text:"Earth embankment for floodplain basin irrigation. Seal a contour around farms to improve yields after the inundation."}
  {key:"#terrain_dike_sealed", text:"Sealed basin"}
  {key:"#terrain_dike_breached", text:"No sealed basin adjacent — close a contour around floodplain farms to hold the flood's gift."}
  {key:"#terrain_dike_tiles", text:"tiles"}
  {key:"#terrain_dike_farms", text:"farms"}
  {key:"#terrain_dike_bonus_hint", text:"Fertility and farm growth improve while sealed."}
  {key:"#farm_in_flood_basin", text:"In flood basin — better yields after the inundation while the contour stays sealed."}
  {key:"#cannot_demolish_flooded_farm", text:"Cannot demolish a farm while the floodplain is under water"}
  {key:"#monument_not_demolishable", text:"Monuments can not be demolished"}
  {key:"#overlay_flood_basin", text:"Flood basins"}
  {key:"#overlay_flood_basin_off", text:"Flood basins (Enhanced) are disabled"}
  {key:"#overlay_flood_basin_open", text:"Open floodplain — not in a sealed basin"}
  {key:"#overlay_flood_basin_none", text:"No flood basin here"}
  {key:"#warning_auto_resolve_orders_blocked", text:"Cannot march companies onto a frozen invasion wave"}
  {key:"#warning_auto_resolve_queue_full", text:"Too many pending invasions — this wave fights on the map"}
  {key:"#follow_walker", text:"Follow walker"}
  {key:"#stop_following", text:"Stop"}
  {key:"#warning_follow_walker_lost", text:"Lost track of followed walker"}
  {key:"#invasion_quick_battle_title", text:"Quick battle"}
  {key:"#invasion_quick_battle_hint", text:"Invaders wait at the entry point. Recruit if you need to. Resolve now or wait for the timer."}
  {key:"#invasion_quick_battle_resolve", text:"Resolve now"}
  {key:"#invasion_quick_battle_wait", text:"Wait"}
  {key:"#invasion_quick_battle_strength", text:"Your forces: {player}   Enemy: {enemy}"}
  {key:"#invasion_quick_battle_days", text:"Battle in {days} days"}
  {key:"#invasion_quick_battle_queue", text:"({n} in queue)"}
  {key:"#invasion_quick_battle_head", text:"Wave #{id} ({i}/{n})"}
  {key:"#invasion_quick_battle_none", text:"No pending battle"}
  {key:"#TR_CONFIG_TOWER_SENTRIES_GO_OFFROAD", text:"Tower sentries don't need road access from barracks"}
  {key:"#TR_CONFIG_FARMS_DELIVER_CLOSE", text:"Farms and wharves deliver only to nearby granaries"}
  {key:"#TR_CONFIG_FARM_HARVEST_FERTILITY", text:"Floodplain harvest scaled by fertility (remake; original uses progress only)"}
  {key:"#TR_CONFIG_FARM_MEADOW_HARVEST_RETRY", text:"Meadow farms also harvest on day 1 (remake; original day 0 only)"}
  {key:"#TR_CONFIG_INDUSTRY_NEARBY_HOUSES", text:"Industry labor access from houses in building nearby_houses_radius (weekly; remake; original uses labor seekers)"}
  {key:"#TR_CONFIG_JEWELER_NEARBY_DISCOUNT", text:"Jewelers take 5 fewer gems per neighbouring jeweler, down to 50 (remake; original always takes 100)"}
  {key:"#TR_CONFIG_DELIVER_ONLY_TO_ACCEPTING_GRANARIES", text:"Food isn't delivered to getting granaries"}
  {key:"#TR_CONFIG_ALL_HOUSES_MERGE", text:"All houses merge"}
  {key:"#TR_CONFIG_RANDOM_COLLAPSES_TAKE_MONEY", text:"Randomly collapsing clay pits and iron mines take some money instead"}
  {key:"#TR_CONFIG_DISASTER_EVENTS_USE_AMOUNT", text:"Clay flood / gold collapse destroy amount buildings from event"}
  {key:"#TR_CONFIG_MULTIPLE_BARRACKS", text:"Allow building multiple barracks."}
  {key:"#TR_CONFIG_NOT_ACCEPTING_WAREHOUSES", text:"Warehouses don't accept anything when built"}
  {key:"#TR_CONFIG_HOUSES_DONT_EXPAND_INTO_GARDENS", text:"Houses don't expand into gardens"}
  {key:"#TR_CONFIG_IRRIGATION_RANGE_5X5", text:"Farms irrigated from a 5x5 area"}
  {key:"#TR_CONFIG_FIX_FARM_PRODUCING", text:"Fix farm producing"}
  {key:"#TR_CONFIG_EMPIRE_MAP_RUNS_SIMULATION", text:"Run city simulation while empire map is open"}
  {key:"#TR_CONFIG_CAMERA_KEEP_INERTIA", text:"Camera keep inertia"}
  {key:"#TR_CONFIG_UNDERSTAFFED_ACCEPT_GOODS", text:"Understaffed accept goods"}
  {key:"#TR_CONFIG_MULTIPLE_TEMPLE_COMPLEXES", text:"Multiple temple complexes"}
  {key:"#TR_CONFIG_MULTIPLE_MONUMENTS", text:"Multiple monuments"}
  {key:"#TR_CONFIG_SOIL_DEPLETION", text:"Soil depletion"}
  {key:"#TR_CONFIG_MULTIPLE_GATHERERS", text:"Multiple gatherers"}
  {key:"#TR_CONFIG_WOOD_CUTTER_SINGLE_GATHERER", text:"Wood cutters: one lumberjack + any-tree spawn gate (remake; original 1/2/3 by staffing, grown trees only)"}
  {key:"#TR_CONFIG_FIREMAN_RETURNING", text:"Fireman returning after fight fire"}
  {key:"#TR_CONFIG_FISHING_POINTS_MONTHLY_RESPAWN", text:"Fishing spots respawn every month"}
  {key:"#TR_CONFIG_FISHING_POINTS_DRIFT", text:"Fishing spots drift around their point"}
  {key:"#TR_CONFIG_MIGRATION_UNEMPLOYMENT", text:"Unemployment also lowers immigration"}
  {key:"#TR_CONFIG_HOUSE_EVOLVE_DELAY", text:"Houses evolve at most once every 7 days"}
  {key:"#TR_CONFIG_ABU_SIMBEL_DRAW_SCAFFOLDS", text:"Abu Simbel shows its scaffolds while it is built"}
  {key:"#TR_CONFIG_FOOD_CONSUMPTION_REMAKE", text:"Houses eat their level's share of food twice a month"}
  {key:"#TR_CONFIG_ARCHITECT_PATROL_MOST_DAMAGED", text:"Architects path to most damaged buildings"}
  {key:"#TR_CONFIG_OG_ARCHITECT", text:"Original Pharaoh architect (subtract damage, repair walls)"}
  {key:"#TR_CONFIG_OG_FIREMAN", text:"Original Pharaoh fireman (subtract fire risk, detect fires farther)"}
  {key:"#TR_CONFIG_OG_WAREHOUSEMAN", text:"Original Pharaoh storage-yard cart (fetch amounts, no-target despawn, granary take quirk)"}
  {key:"#TR_CONFIG_CART_SPEED_DEPENDS_QUANTITY", text:"Cart speed depends from quantity resource"}
  {key:"#TR_CONFIG_CH_CITIZEN_ROAD_OFFSET", text:"Use different offsets for citizens in road"}
  {key:"#TR_CONFIG_CH_WORK_CAMP_ONE_WORKER_PER_MONTH", text:"Work camp spawn one worker per month"}
  {key:"#TR_CONFIG_CH_WORK_CAMP_DESTINATION_AT_SPAWN", text:"Work camp laborers get their farm or monument when they leave the camp"}
  {key:"#TR_CONFIG_CH_WORK_CAMP_DISTANCE_SCALED_FARM_WORKERS", text:"Farm laborers from a work camp scale with its distance (2 to 10)"}
  {key:"#TR_CONFIG_CH_CLAY_PIT_FIRE_RISK_REDUCED", text:"Clay pit fire risk reduced"}
  {key:"#TR_CONFIG_CITY_HAS_ANIMALS", text:"City has animals" }
  {key:"#TR_CONFIG_GOLDMINE_REDUCED_PRODUCTION", text:"Gold mine produces at 1/10 worker rate"}
  {key:"#TR_CONFIG_INDUSTRY_REMAKE_RATES", text:"Workshops yield 20-50 per cycle, copper and gem mines and quarries work at half or third speed"}
  {key:"#TR_CONFIG_NEW_TAX_COLLECTION_SYSTEM", text:"New tax collection system"}
  {key:"#TR_CONFIG_SMALL_HUT_NOT_CREATE_EMIGRANT", text:"Small hut houses not create enimgrant"}
  {key:"#TR_CONFIG_DELIVERY_BOY_GOES_TO_MARKET_ALONE", text:"Delivery boy goes to market alone"}
  {key:"#TR_CONFIG_RELIGION_COVERAGE_INFLUENCE_SENTIMENT", text:"Religion coverage influence sentiment"}
  {key:"#TR_CONFIG_MONUMENTS_INFLUENCE_SENTIMENT", text:"Monuments influence sentiment"}
  {key:"#TR_CONFIG_SHRINE_HOUSE_ACCESS", text:"Shrines grant nearby houses religion access without priests"}
  {key:"#TR_CONFIG_WELL_RADIUS_DEPENDS_MOISTURE", text:"Well radius depends from moisture"}
  {key:"#TR_CONFIG_ENTER_POINT_ON_NEAREST_TILE", text:"Building entrance on the neareast tile"}
  {key:"#TR_CONFIG_FISHING_WHARF_SPAWN_BOATS", text:"Fishing wharf spawn boats"}
  {key:"#TR_CONFIG_CITY_FLOTSAM_ENABLED", text:"City flotsam enabled"}
  {key:"#TR_CONFIG_COPPER_NEAR_MOUNTAINS", text:"Copper mine can build near mountains"}
  {key:"#TR_CONFIG_RECRUITER_NOT_NEED_FORTS", text:"Recruiter not need forts"}
  {key:"#TR_CONFIG_BUILDING_CLOSEST_ROAD", text:"Building access tile closest road"}
  {key:"#TR_CONFIG_FLOODPLAIN_RANDOM_GROW", text:"Floodplain random grow"}
  {key:"#TR_CONFIG_DRAW_FPS", text:"Draw FPS"}
  {key:"#TR_CONFIG_SHOW_CURRENT_SELECT_TILE", text:"Show tile under mouse cursor on map"}
  {key:"#TR_CONFIG_SHOW_INPUT_NEAR_CURSOR", text:"Show pressed keys and mouse buttons near cursor"}
  {key:"#TR_CONFIG_ROAD_PREVIEW_IN_MAP_ORDER", text:"Draw road construction preview in map render order"}
  {key:"#TR_CONFIG_HIGHLIGHT_TOP_MENU_HOVER", text:"Highlight Top Menu Items"}
  {key:"#TR_CONFIG_EMPIRE_CITY_OLD_NAMES", text:"Show Old Names for city on empire map"}
  {key:"#TR_CONFIG_DRAW_CLOUD_SHADOWS", text:"Draw cloud shadows (experimental)"}
  {key:"#TR_CONFIG_CONSERVATORY_HELPS_DANCE_SCHOOL", text:"Conservatory helps dance school (reduces spawn delay)"}
  {key:"#TR_CONFIG_JUGGLER_SCHOOL_ONE_WALKER", text:"Juggler school waits for previous juggler (OG allows overlapping)"}
  {key:"#TR_CONFIG_JEWELS_WORKSHOPS_CULTURE_BONUS", text:"Jewels workshops give culture bonus (+1 per 3 workshops)"}
  {key:"#TR_CONFIG_OVERLAY_SHOW_GRAY_BUILDINGS", text:"Show gray buildings on overlays when they are not displayed"}
  {key:"#TR_CONFIG_BREWERY_REQUIRES_WATER", text:"Brewery requires water access"}
  {key:"#needs_water_access", text:"This brewery needs water access"}
  {key:"#brewery_needs_water", text:"This brewery needs water before it can brew beer"}
  {key:"#TR_CONFIG_CARTPUSHERS_YIELD_BY_ID", text:"Cartpushers yield goods by worker ID"}
  {key:"#TR_CONFIG_REBALANCE_WORKSHOP_OUTPUT", text:"Workshop output scales with difficulty"}
  {key:"#TR_CONFIG_SPHINX_ARTISANS", text:"Sphinx is painted by artisans after carving (OG: carving only)"}
  {key:"#TR_CONFIG_CHARIOTS_WORKSHOP_NEEDS_WEAPONS", text:"Chariots workshop also needs weapons (OG uses timber only)"}
  {key:"#TR_CONFIG_PREVENT_DELETE_NEAR_BURNING_RUINS", text:"Prevent deleting buildings near burning ruins"}
  {key:"#TR_CONFIG_DISABLE_NILOMETER_POPUPS", text:"Disable nilometer flood prediction pop-ups"}
  {key:"#TR_CONFIG_ENHANCED_NILOMETER", text:"Enhanced: nilometer HUD (flood quality, phase, floodplain info)"}
  {key:"#TR_CONFIG_ENHANCED_SHRINE_INFO", text:"Enhanced: show shrine description text in examine window"}
  {key:"#flood_phase_imminent", text:"Flood imminent"}
  {key:"#flood_phase_flooding", text:"Flooding"}
  {key:"#flood_phase_inundated", text:"Inundated"}
  {key:"#flood_phase_contracting", text:"Waters receding"}
  {key:"#flood_phase_resting", text:"Flood resting"}
  {key:"#flood_phase_farmable", text:"Floodplain farmable"}
  {key:"#nilometer_last_prefix", text:"Last flood:"}
  {key:"#nilometer_hud_tooltip", text:"Nilometer — next flood prediction and current floodplain phase"}
  {key:"#TR_CONFIG_HEADER_SCENARIO_CHANGES", text:"Change scenarios"}
  {key:"#TR_CONFIG_HEADER_RESOURCES", text:"Change resources"}
  {key:"#TR_CONFIG_ANIMALS", text:"Change animals"}
  {key:"#TR_CONFIG_FLOTSAM", text:"Flotsam"}
  {key:"#TR_GAMEPLAY_GOD_DISABLED", text:"God disabled"}
  {key:"#TR_KEY_MINUS", text:"Minus"}
  {key:"#TR_KEY_EQUALS", text:"Equals"}
  {key:"#TR_KEY_ENTER", text:"Enter"}
  {key:"#TR_KEY_ESCAPE", text:"Esc"}
  {key:"#TR_KEY_BACKSPACE", text:"Backspace"}
  {key:"#TR_KEY_TAB", text:"Tab"}
  {key:"#TR_KEY_SPACE", text:"Space"}
  {key:"#TR_KEY_LEFT_BRACKET", text:"Left bracket"}
  {key:"#TR_KEY_RIGHT_BRACKET", text:"Right bracket"}
  {key:"#TR_KEY_BACKSLASH", text:"Backslash"}
  {key:"#TR_KEY_SEMICOLON", text:"Semicolon"}
  {key:"#TR_KEY_APOSTROPHE", text:"Apostrophe"}
  {key:"#TR_KEY_GRAVE", text:"Backtick"}
  {key:"#TR_KEY_COMMA", text:"Comma"}
  {key:"#TR_KEY_PERIOD", text:"Period"}
  {key:"#TR_KEY_SLASH", text:"Slash"}
  {key:"#TR_KEY_INSERT", text:"Insert"}
  {key:"#TR_KEY_DELETE", text:"Delete"}
  {key:"#TR_KEY_HOME", text:"Home"}
  {key:"#TR_KEY_END", text:"End"}
  {key:"#TR_KEY_PAGE_UP", text:"PageUp"}
  {key:"#TR_KEY_PAGE_DOWN", text:"PageDown"}
  {key:"#TR_KEY_RIGHT", text:"Right"}
  {key:"#TR_KEY_LEFT", text:"Left"}
  {key:"#TR_KEY_DOWN", text:"Down"}
  {key:"#TR_KEY_UP", text:"Up"}
  {key:"#TR_KEY_KP_1", text:"Keypad 1"}
  {key:"#TR_KEY_KP_2", text:"Keypad 2"}
  {key:"#TR_KEY_KP_3", text:"Keypad 3"}
  {key:"#TR_KEY_KP_4", text:"Keypad 4"}
  {key:"#TR_KEY_KP_5", text:"Keypad 5"}
  {key:"#TR_KEY_KP_6", text:"Keypad 6"}
  {key:"#TR_KEY_KP_7", text:"Keypad 7"}
  {key:"#TR_KEY_KP_8", text:"Keypad 8"}
  {key:"#TR_KEY_KP_9", text:"Keypad 9"}
  {key:"#TR_KEY_KP_0", text:"Keypad 0"}
  {key:"#TR_KEY_KP_PERIOD", text:"Keypad ."}
  {key:"#TR_KEY_KP_PLUS", text:"Keypad +"}
  {key:"#TR_KEY_KP_MINUS", text:"Keypad -"}
  {key:"#TR_KEY_KP_MULTIPLY", text:"Keypad *"}
  {key:"#TR_KEY_KP_DIVIDE", text:"Keypad /"}
  {key:"#TR_KEY_NON_US", text:"NonUS"}
  {key:"#TR_KEY_MOD_CTRL", text:"Ctrl"}
  {key:"#TR_KEY_MOD_ALT", text:"Alt"}
  {key:"#TR_KEY_MOD_GUI", text:"Gui"}
  {key:"#TR_KEY_MOD_CMD", text:"Cmd"}
  {key:"#TR_KEY_MOD_SHIFT", text:"Shift"}
  {key:"#TR_HOTKEY_TITLE", text:"Hotkeys configuration"}
  {key:"#TR_HOTKEY_LABEL", text:"Hotkey"}
  {key:"#TR_HOTKEY_ALTERNATIVE_LABEL", text:"Alternative"}
  {key:"#TR_HOTKEY_HEADER_ARROWS", text:"Arrow keys"}
  {key:"#TR_HOTKEY_HEADER_GLOBAL", text:"Global hotkeys"}
  {key:"#TR_HOTKEY_HEADER_CITY", text:"City hotkeys"}
  {key:"#TR_HOTKEY_HEADER_ADVISORS", text:"Advisors"}
  {key:"#TR_HOTKEY_HEADER_OVERLAYS", text:"Overlays"}
  {key:"#TR_HOTKEY_HEADER_BOOKMARKS", text:"City map bookmarks"}
  {key:"#TR_HOTKEY_HEADER_EDITOR", text:"Editor"}
  {key:"#TR_HOTKEY_HEADER_BUILD", text:"Construction hotkeys"}
  {key:"#TR_HOTKEY_ARROW_UP", text:"Up"}
  {key:"#TR_HOTKEY_ARROW_DOWN", text:"Down"}
  {key:"#TR_HOTKEY_ARROW_LEFT", text:"Left"}
  {key:"#TR_HOTKEY_ARROW_RIGHT", text:"Right"}
  {key:"#TR_HOTKEY_TOGGLE_FULLSCREEN", text:"Toggle fullscreen"}
  {key:"#TR_HOTKEY_CENTER_WINDOW", text:"Center window"}
  {key:"#TR_HOTKEY_SAVE_SCREENSHOT", text:"Save screenshot"}
  {key:"#TR_HOTKEY_SAVE_CITY_SCREENSHOT", text:"Save full city screenshot"}
  {key:"#TR_HOTKEY_LOAD_FILE", text:"Load file"}
  {key:"#TR_HOTKEY_SAVE_FILE", text:"Save file"}
  {key:"#TR_HOTKEY_QUICKSAVE", text:"Quicksave"}
  {key:"#TR_HOTKEY_QUICKLOAD", text:"Quickload"}
  {key:"#quicksave_ok", text:"Quicksaved"}
  {key:"#quickload_ok", text:"Quickloaded"}
  {key:"#quicksave_missing", text:"No quicksave"}
  {key:"#quicksave_failed", text:"Quicksave failed"}
  {key:"#quickload_failed", text:"Quickload failed"}
  {key:"#TR_HOTKEY_INCREASE_GAME_SPEED", text:"Increase game speed"}
  {key:"#TR_HOTKEY_DECREASE_GAME_SPEED", text:"Decrease game speed"}
  {key:"#TR_HOTKEY_TOGGLE_PAUSE", text:"Toggle pause"}
  {key:"#TR_HOTKEY_CYCLE_LEGION", text:"Cycle through legions"}
  {key:"#TR_HOTKEY_ROTATE_MAP_LEFT", text:"Rotate map left"}
  {key:"#TR_HOTKEY_ROTATE_MAP_RIGHT", text:"Rotate map right"}
  {key:"#TR_HOTKEY_ROTATE_MAP_NORTH", text:"Rotate map to north"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_LABOR", text:"Labor advisor"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_MILITARY", text:"Military advisor"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_IMPERIAL", text:"Imperial advisor"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_RATINGS", text:"Ratings advisor"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_TRADE", text:"Trade advisor"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_POPULATION", text:"Population advisor"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_HEALTH", text:"Health advisor"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_EDUCATION", text:"Education advisor"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_ENTERTAINMENT", text:"Entertainment advisor"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_RELIGION", text:"Religion advisor"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_FINANCIAL", text:"Financial advisor"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_CHIEF", text:"Chief advisor"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_MONUMENTS", text:"Monuments advisor"}
  {key:"#TR_HOTKEY_SHOW_ADVISOR_HOUSING", text:"Housing advisor"}
  {key:"#TR_HOTKEY_TOGGLE_OVERLAY", text:"Toggle current overlay"}
  {key:"#TR_HOTKEY_SHOW_OVERLAY_WATER", text:"Show water overlay"}
  {key:"#TR_HOTKEY_SHOW_OVERLAY_FIRE", text:"Show fire overlay"}
  {key:"#TR_HOTKEY_TOGGLE_FLAT_BUILDINGS", text:"Toggle flat buildings view"}
  {key:"#TR_TOOLTIP_FLAT_BUILDINGS", text:"Flat buildings view (Shift+F). While On: Ctrl+right-click raises one building."}
  {key:"#TR_HOTKEY_SHOW_OVERLAY_DAMAGE", text:"Damage overlay"}
  {key:"#TR_HOTKEY_SHOW_OVERLAY_CRIME", text:"Crime overlay"}
  {key:"#TR_HOTKEY_ROTATE_BUILDING", text:"Rotate building"}
  {key:"#TR_HOTKEY_COPY_BUILD", text:"Copy build under cursor"}
  {key:"#TR_HOTKEY_BUILD_CLEAR_LAND", group:68, id:21}
  {key:"#TR_HOTKEY_BUILD_VACANT_HOUSE", group:67, id:7}
  {key:"#TR_HOTKEY_BUILD_ROAD", group:28, id:5}
  {key:"#TR_HOTKEY_BUILD_PLAZA", group:28, id:38}
  {key:"#TR_HOTKEY_BUILD_GARDENS", group:28, id:39}
  {key:"#TR_HOTKEY_BUILD_FIREHOUSE", group:28, id:167}
  {key:"#TR_HOTKEY_BUILD_ARCHITECT", group:28, id:81}
  {key:"#TR_HOTKEY_BUILD_APOTHECARY", group:28, id:46}
  {key:"#TR_HOTKEY_BUILD_GRANARY", group:28, id:71}
  {key:"#TR_HOTKEY_BUILD_STORAGE_YARD", group:28, id:72}
  {key:"#TR_HOTKEY_BUILD_BAZAAR", group:28, id:70}
  {key:"#TR_HOTKEY_BUILD_WALL", group:28, id:6}
  {key:"#TR_HOTKEY_BUILD_GATEHOUSE", group:28, id:58}
  {key:"#TR_HOTKEY_BUILD_WATERLIFT", group:28, id:7}
  {key:"#TR_HOTKEY_BUILD_CANAL", group:28, id:8}
  {key:"#TR_HOTKEY_BUILD_WATER_SUPPLY", group:28, id:180}
  {key:"#TR_HOTKEY_BUILD_ROADBLOCK", group:28, id:138}
  {key:"#TR_HOTKEY_SHOW_OVERLAY_PROBLEMS", text:"Problems overlay"}
  {key:"#TR_HOTKEY_SHOW_OVERLAY_TAX_INCOME", text:"Tax income overlay"}
  {key:"#TR_HOTKEY_SHOW_OVERLAY_MALARIA_RISK", text:"Malaria risk overlay"}
  {key:"#TR_HOTKEY_SHOW_OVERLAY_DISEASE", text:"Disease overlay"}
  {key:"#TR_HOTKEY_SHOW_OVERLAY_HIDE_CLIFFS", text:"Hide cliffs overlay"}
  { key: "#grain_stocks_none", text: "This house has no stocks of grain" }
  { key: "#grain_stocks_low", text: "This house will soon eat through its limited stocks of grain" }
  { key: "#grain_stocks_medium", text: "This house has grain stocks to last for at least the coming month" }
  { key: "#grain_stocks_high", text: "This house has no problems in getting the grain it requires" }
  { key: "#chickpeas_stocks_none", text: "This house has no stocks of chickpeas" }
  { key: "#chickpeas_stocks_low", text: "This house will soon eat through its limited stocks of chickpeas" }
  { key: "#chickpeas_stocks_medium", text: "This house has chickpea stocks to last for at least the coming month" }
  { key: "#chickpeas_stocks_high", text: "This house has no problems in getting the chickpeas it requires" }
  { key: "#pomegranates_stocks_none", text: "This house has no stocks of pomegranates" }
  { key: "#pomegranates_stocks_low", text: "This house will soon eat through its limited stocks of pomegranates" }
  { key: "#pomegranates_stocks_medium", text: "This house has pomegranate stocks to last for at least the coming month" }
  { key: "#pomegranates_stocks_high", text: "This house has no problems in getting the pomegranates it requires" }
  { key: "#figs_stocks_none", text: "This house has no stocks of figs" }
  { key: "#figs_stocks_low", text: "This house will soon eat through its limited stocks of figs" }
  { key: "#figs_stocks_medium", text: "This house has fig stocks to last for at least the coming month" }
  { key: "#figs_stocks_high", text: "This house has no problems in getting the figs it requires" }
  { key: "#meat_stocks_none", text: "This house has no stocks of meat" }
  { key: "#meat_stocks_low", text: "This house will soon eat through its limited stocks of meat" }
  { key: "#meat_stocks_medium", text: "This house has meat stocks to last for at least the coming month" }
  { key: "#meat_stocks_high", text: "This house has no problems in getting the meat it requires" }
  { key: "#game_stocks_none", text: "This house has no stocks of game meat" }
  { key: "#game_stocks_low", text: "This house will soon eat through its limited stocks of game meat" }
  { key: "#game_stocks_medium", text: "This house has game meat stocks to last for at least the coming month" }
  { key: "#game_stocks_high", text: "This house has no problems in getting the game meat it requires" }
  { key: "#pottery_stocks_none", text: "This house has no stocks of pottery" }
  { key: "#pottery_stocks_low", text: "This house will soon use up its limited stocks of pottery" }
  { key: "#pottery_stocks_medium", text: "This house has pottery stocks to last for at least the coming month" }
  { key: "#pottery_stocks_high", text: "This house has no problems in getting the pottery it requires" }
  { key: "#jewelry_stocks_none", text: "This house has no stocks of jewelry" }
  { key: "#jewelry_stocks_low", text: "This house will soon use up its limited stocks of jewelry" }
  { key: "#jewelry_stocks_medium", text: "This house has jewelry stocks to last for at least the coming month" }
  { key: "#jewelry_stocks_high", text: "This house has no problems in getting the jewelry it requires" }
  { key: "#linen_stocks_none", text: "This house has no stocks of linen" }
  { key: "#linen_stocks_low", text: "This house will soon use up its limited stocks of linen" }
  { key: "#linen_stocks_medium", text: "This house has linen stocks to last for at least the coming month" }
  { key: "#linen_stocks_high", text: "This house has no problems in getting the linen it requires" }
  { key: "#empty_housing_vacant", text: "No one lives in this dwelling" }
  { key: "#irrigation_none", text: "This land is not irrigated" }
  { key: "#irrigation_low", text: "This land has limited irrigation" }
  { key: "#irrigation_medium", text: "This land is moderately irrigated" }
  { key: "#irrigation_high", text: "This land is well irrigated" }
  { key: "#overlay_water_crossings_ferry", text: "Ferry crossing" }
  { key: "#overlay_water_crossings_bridge", text: "Bridge crossing" }
  { key: "#overlay_city_defenses_structure", text: "City defense structure" }
  { key: "#overlay_hide_cliffs_hint", text: "Cliffs are temporarily flattened" }
  { key: "#overlay_grain", text: "Grain" }
  { key: "#overlay_chickpeas", text: "Chickpeas" }
  { key: "#overlay_pomegranates", text: "Pomegranates" }
  { key: "#overlay_figs", text: "Figs" }
  { key: "#overlay_meat", text: "Meat" }
  { key: "#overlay_game", text: "Game" }
  { key: "#overlay_pottery", text: "Pottery" }
  { key: "#overlay_jewelry", text: "Jewelry" }
  { key: "#overlay_linen", text: "Linen" }
  { key: "#overlay_beer", text: "Beer" }
  { key: "#overlay_disease", text: "Disease" }
  { key: "#overlay_infected_housing", text: "Infected housing" }
  { key: "#overlay_malaria", text: "Malaria" }
  { key: "#overlay_water_crossings", text: "Water Crossings" }
  { key: "#overlay_empty_housing", text: "Empty housing" }
  { key: "#overlay_irrigation", text: "Irrigation" }
  { key: "#overlay_city_defenses", text: "City defenses" }
  { key: "#overlay_hide_cliffs", text: "Hide cliffs" }
  {key:"#TR_HOTKEY_GO_TO_BOOKMARK_1", text:"Go to bookmark 1"}
  {key:"#TR_HOTKEY_GO_TO_BOOKMARK_2", text:"Go to bookmark 2"}
  {key:"#TR_HOTKEY_GO_TO_BOOKMARK_3", text:"Go to bookmark 3"}
  {key:"#TR_HOTKEY_GO_TO_BOOKMARK_4", text:"Go to bookmark 4"}
  {key:"#TR_HOTKEY_SET_BOOKMARK_1", text:"Set bookmark 1"}
  {key:"#TR_HOTKEY_SET_BOOKMARK_2", text:"Set bookmark 2"}
  {key:"#TR_HOTKEY_SET_BOOKMARK_3", text:"Set bookmark 3"}
  {key:"#TR_HOTKEY_SET_BOOKMARK_4", text:"Set bookmark 4"}
  {key:"#TR_HOTKEY_EDITOR_TOGGLE_BATTLE_INFO", text:"Toggle battle info"}
  {key:"#TR_HOTKEY_HEADER_MILITARY_ORDERS", text:"Military orders"}
  {key:"#TR_HOTKEY_LEGION_CHARGE", text:"Company: charge (charioteers)"}
  {key:"#TR_HOTKEY_LEGION_RETURN_TO_FORT", text:"Company: return to fort"}
  {key:"#TR_HOTKEY_LEGION_HOLD_LOOSE", text:"Company: loose formation"}
  {key:"#TR_HOTKEY_LEGION_MOP_UP", text:"Company: mop up"}
  {key:"#TR_HOTKEY_LEGION_ENGAGE", text:"Company: engage"}
  {key:"#TR_HOTKEY_LEGION_TOGGLE_LAYOUT", text:"Company: turn formation"}
  {key:"#TR_HOTKEY_LEGION_HOLD_TIGHT", text:"Company: tight formation"}
  {key:"#TR_HOTKEY_TRANSPORT_HOLD", text:"Transport ship: hold position"}
  {key:"#TR_HOTKEY_TRANSPORT_EVADE", text:"Transport ship: evade"}
  {key:"#TR_HOTKEY_TRANSPORT_TO_LEGION", text:"Transport ship: board or land troops"}
  {key:"#TR_HOTKEY_TRANSPORT_REPAIR", text:"Transport ship: repair"}
  {key:"#TR_HOTKEY_TRANSPORT_RETURN", text:"Transport ship: return to wharf"}
  {key:"#TR_HOTKEY_WARSHIP_HOLD", text:"Warship: hold position"}
  {key:"#TR_HOTKEY_WARSHIP_PATROL", text:"Warship: patrol"}
  {key:"#TR_HOTKEY_WARSHIP_HUNT", text:"Warship: hunt"}
  {key:"#TR_HOTKEY_WARSHIP_REPAIR", text:"Warship: repair"}
  {key:"#TR_HOTKEY_WARSHIP_RETURN", text:"Warship: return to wharf"}
  {key:"#TR_HOTKEY_EDIT_TITLE", text:"Press new hotkey"}
  {key:"#TR_HOTKEY_DUPLICATE_TITLE", text:"Hotkey already used"}
  {key:"#TR_HOTKEY_DUPLICATE_MESSAGE", text:"This key is already assigned to '{0}'."}
  {key:"#TR_BUILDING_ROADBLOCK", text:"Roadblock"}
  {key:"#TR_BUILDING_ROADBLOCK_DESC", text:"Roadblock stops loitering citizens."}
  {key:"#TR_HEADER_HOUSING", text:"Housing"}
  {key:"#TR_ADVISOR_HOUSING_ROOM", text:"City housing has room available for"}
  {key:"#TR_ADVISOR_HOUSING_NO_ROOM", text:"There is no room available in city housing."}
  {key:"#TR_ADVISOR_RESIDENCES_DEMANDING_POTTERY", text:"Residences demanding pottery"}
  {key:"#TR_ADVISOR_RESIDENCES_DEMANDING_FURNITURE", text:"Residences demanding furniture"}
  {key:"#TR_ADVISOR_RESIDENCES_DEMANDING_OIL", text:"Residences demanding oil"}
  {key:"#TR_ADVISOR_RESIDENCES_DEMANDING_LINEN", text:"Residences demanding linen"}
  {key:"#TR_ADVISOR_RESIDENCES_DEMANDING_WINE", text:"Residences demanding wine"}
  {key:"#TR_ADVISOR_RESIDENCES_DEMANDING_BEER", text:"Residences demanding beer"}
  {key:"#TR_ADVISOR_TOTAL_NUM_HOUSES", text:"Total residences:"}
  {key:"#TR_ADVISOR_AVAILABLE_HOUSING_CAPACITY", text:"Available capacity:"}
  {key:"#TR_ADVISOR_TOTAL_HOUSING_CAPACITY", text:"Total capacity:"}
  {key:"#TR_ADVISOR_ADVISOR_HEADER_HOUSING", text:"Population - Housing"}
  {key:"#TR_ADVISOR_BUTTON_GRAPHS", text:"Graphs"}
  {key:"#TR_ADVISOR_HOUSING_PROSPERITY_RATING", text:"Housing prosperity rating is"}
  {key:"#TR_ADVISOR_PERCENTAGE_IN_MANORS", text:"Percentage of your population in villas and palaces is"}
  {key:"#TR_ADVISOR_PERCENTAGE_IN_SHANTIES", text:"Percentage of your population in tents and shacks is"}
  {key:"#TR_ADVISOR_AVERAGE_TAX", text:"Average tax income per residence is"}
  {key:"#TR_ADVISOR_AVERAGE_AGE", text:"Average age of your population is"}
  {key:"#TR_ADVISOR_PERCENT_IN_WORKFORCE", text:"Percentage of your population in the workforce is"}
  {key:"#TR_ADVISOR_BIRTHS_LAST_YEAR", text:"Births last year:"}
  {key:"#TR_ADVISOR_DEATHS_LAST_YEAR", text:"Deaths last year:"}
  {key:"#TR_ADVISOR_TOTAL_POPULATION", text:"residents total"}

  {key: "#main_menu_mods", text:"Mods"}
  {key: "#main_menu_editor", text:"Editor"}
  {key: "#main_menu_free_play", text:"Free play"}
  // strings that used to be hard-coded in ui_*.js
  {key:"#advisor_imperial_political_overseer_for", text:"Political overseer for"}
  {key:"#warship_moving_to_position", text:"Moving to position"}
  {key:"#warship_moving_to_position_text", text:"The ship is sailing to the position you designated and will hold there until ordered otherwise."}
  {key:"#main_menu_update_downloading", text:"Downloading update..."}
  {key:"#main_menu_update_now", text:"update now"}
  {key:"#main_menu_update_later", text:"later"}
  {key:"#main_menu_update_restart", text:"restart now"}
  {key:"#main_menu_update_ready", text:"The update is installed when the game closes."}
  {key:"#main_menu_update_failed", text:"The update could not be downloaded, see the log."}
  {key:"#main_menu_new_build_date", text:"New build from ${date}"}
  {key:"#main_menu_loading_commits", text:"Loading recent commits..."}
  {key:"#engine_switch_text", text:"Tutankhamun - the original game 2.1 written again in C: the same rules, saved games compatible with the original. Switch to Tutankhamun?"}
  {key:"#engine_switch_switch", text:"Switch"}
  {key:"#engine_switch_download", text:"Download"}
  {key:"#engine_switch_cancel", text:"Cancel"}
  {key:"#engine_switch_failed", text:"Could not start Tutankhamun"}
  {key:"#message_dialog_distant_battle", text:"Distant Battle"}
  {key:"#mods_window_title", text:"Mods"}
  {key:"#mods_window_unpack_scripts", text:"Unpack scripts"}
  {key:"#mods_window_refresh_list", text:"Refresh list"}
  {key:"#mods_window_hint", text:"Right click to exit, double click to toggle mod"}
  {key:"#records_not_played_yet", text:"haven't played yet"}
  {key:"#report_bug_title", text:"Report Bug"}
  {key:"#report_bug_field_title", text:"Title"}
  {key:"#report_bug_field_description", text:"Description"}
  {key:"#report_bug_submit_question", text:"Submit?"}
  {key:"#report_bug_error_no_title", text:"Please enter a title."}
  {key:"#report_bug_error_short_description", text:"Please write a description (at least 10 characters)."}
  {key:"#report_bug_sending", text:"Sending..."}
  {key:"#report_bug_sent", text:"Reported! Thank you."}
  {key:"#report_bug_error", text:"Error:"}
  {key:"#report_bug_tooltip", text:"Report bug"}
  {key:"#ai_governor_tooltip", text:"AI governor settings: clears ruins, covers fire and collapse risks, serves house needs, adds housing, defends the city, holds the treasury and manages trade"}
  {key:"#ai_governor_title", text:"AI governor"}
  {key:"#ai_governor_active", text:"Governor on"}
  {key:"#ai_governor_clear_ruins", text:"Clear ruins"}
  {key:"#ai_governor_cover_fire", text:"Firehouses near fire risk"}
  {key:"#ai_governor_cover_collapse", text:"Architects near collapse risk"}
  {key:"#ai_governor_build_housing", text:"Add housing lots"}
  {key:"#ai_governor_serve_water", text:"Water for houses"}
  {key:"#ai_governor_serve_food", text:"Bazaars, granary, farms"}
  {key:"#ai_governor_serve_religion", text:"Temples for houses"}
  {key:"#ai_governor_serve_health", text:"Physicians and dentists"}
  {key:"#ai_governor_serve_entertainment", text:"Entertainment for houses"}
  {key:"#ai_governor_collect_taxes", text:"Tax collectors"}
  {key:"#ai_governor_defend_city", text:"Send companies at invaders"}
  {key:"#ai_governor_hold_funds", text:"Taxes and wages for treasury"}
  {key:"#ai_governor_manage_trade", text:"Imports and exports"}
  {key:"#ai_governor_open_routes", text:"Open needed trade routes"}
  {key:"#ai_governor_target_population", text:"Target population"}
  {key:"#ai_governor_min_funds", text:"Keep in treasury"}
  {key:"#ai_governor_target_funds", text:"Treasury target"}
  {key:"#scenario_selection_file_schema", text:"Fileschema:"}
  {key:"#features_god_enabled", text:"God Enabled"}
  {key:"#features_city_allow", text:"City allow"}
  {key:"#features_prev_page", text:"Prev"}
  {key:"#features_next_page", text:"Next"}
  {key: "#mission2_store_figs", text:"Build a Granary and fill it with figs"}

  {key: "#message_population_title", text:"Population Milestone"}
  {key: "#message_population_100", text:"100 people have moved into your village"}
  {key: "#message_population_500", text:"Your budding town now houses five hundred residents"}
  {key: "#message_population_1000", text:"One thousand people now call your city home."}
  {key: "#message_population_2000", text:"With two thousand residents, your city is growing in importance."}
  {key: "#message_population_3000", text:"Your city's population has reached three thousand for the first time in history."}
  {key: "#message_population_5000", text:"Your city is getting quite large.  Now five thousand people live here."}
  {key: "#message_population_10000", text:"Its population of ten thousand places your city in Egypt's top tier."}
  {key: "#message_population_15000", text:"New cities can rival yours, which now houses fifteen thousand citizens."}
  {key: "#message_population_20000", text:"Other governors and nomarchs are awed that your city houses twenty thousand people!"}
  {key: "#message_population_25000", text:"The few immigrants who founded your city so many years ago never imagined that it would swell to twenty five thousand people!"}

  {key: "#mission0_goal_create_housing", text:"Create an area of housing, and watch immigrants arrive" }
  {key: "#mission0_goal_build_granary", text:"Build a Granary that hunters can fill with game" }
  {key: "#mission1_goal_build_mines", text:"Mine some gold for the Palace's treasury" }
  {key: "#mission1_goal_build_temples", text:"Build some Temples and Shrines to Bast" }
  {key: "#mission1_goal_build_entertainment", text:"Build Booths and Juggler Schools to raise city Culture" }
  {key: "#mission1_goal_evolve_housing", text:"Evolve 10 houses to Ordinary Cottage" }

  {key: "#exit_this_panel", text:"Exit this panel"}
  {key: "#display_options_title", text:"Display options"}
  {key: "#display_options_ui_scale", text:"Interface scale"}
  {key: "#popup_dialog_quit", text:"Quit" }
  {key: "#popup_dialog_open_trade", text:"Open trade route" }
  {key: "#popup_dialog_send_goods", text:"Dispatch goods?" }
  {key: "#popup_dialog_not_enough_goods", text:"Pharaonic request" }
  {key: "#popup_dialog_no_legions_available", text:"Pharaonic request" }
  {key: "#popup_dialog_no_legions_selected", text:"Pharaonic request" }
  {key: "#popup_dialog_send_troops", text:"Pharaonic request" }
  {key: "#popup_dialog_delete_fort", text:"Demolishing a Fort" }
  {key: "#popup_dialog_delete_bridge", text:"Demolishing a bridge" }
  {key: "#popup_dialog_quit_without_saving", text:"Quit" }
  {key: "#popup_dialog_map_file_missing", text:"Map file missing" }
  {key: "#popup_dialog_save_too_old", text:"This save is from an older version of the game and can no longer be loaded" }
  {key: "#popup_dialog_save_mods_differ", text:"Saved with other mods" }
  {key: "#exit_without_saving", text:"Exit without saving?" }
  {key: "#popup_dialog_no_festival_square", text:"Festival: No Festival Square." }
  {key: "#popup_dialog_delete_dynasty", text:"Delete Dynasty?" }
  {key: "#popup_dialog_no_dynasty", text:"No Dynasty" }
  {key: "#popup_dialog_no_player_name", text:"Please enter a family name." }
  {key: "#replay_mission", text:"Replay mission" }
  {key: "#mission_won_culture_rating", text:"Final Culture rating" }
  {key: "#mission_won_prosperity_rating", text:"Final Prosperity rating" }
  {key: "#mission_won_kingdom_rating", text:"Final Kingdom Rating" }
  {key: "#mission_won_population", text:"Final population" }
  {key: "#mission_won_monument_rating", text:"Final Monument rating" }
  {key: "#ui_gift_to_kingdome_window_title", text:"Give to the people of Egypt"}
  {key: "#ui_unable_to_fulfill_request", text:"Unable to fulfill request"}
  {key: "#ui_gift_time_since_last", text:"Time since last gift"}
  {key: "#ui_gift_label_modest", text:"Modest:"}
  {key: "#ui_gift_label_generous", text:"Generous:"}
  {key: "#ui_gift_label_lavish", text:"Lavish:"}
  {key: "#ui_gift_dispatch_modest", text:"Dispatch modest gift"}
  {key: "#ui_gift_dispatch_generous", text:"Dispatch generous gift"}
  {key: "#ui_gift_dispatch_lavish", text:"Dispatch lavish gift"}
  {key: "#ui_gift_cannot_afford_savings", text:"You do not have enough personal savings to make a gift to Egypt. Try paying yourself a bigger salary!"}
  {key: "#ui_mission_choice_prompt", text:"Click on a city to govern "}
  {key: "#granary_info_title", text:"Granary" }
  {key: "#granary_no_road_access", text:"WARNING: This building is not adjacent to a road" }
  {key: "#granary_kingdom_supplies_grain", text:"This Granary is not needed. Egypt provides our city with all the grain it needs. Any food we produce will go straight into any Storage Yards with empty space." }
  {key: "#granary_storing", text:"Storing" }
  {key: "#granary_space_for", text:"Space for" }
  {key: "#granary_units", text:"units." }
  {key: "#chief_overseer", text:"Chief Overseer" }
  {key: "#chief_adv_sentiment", text:"City Sentiment" }
  {key: "#chief_adv_migration", text:"Migration" }
  {key: "#chief_adv_workers", text:"Employment" }
  {key: "#chief_adv_foodstocks", text:"Food Stocks" }
  {key: "#chief_adv_foodconsumption", text:"Food Production" }
  {key: "#chief_adv_health", text:"Health" }
  {key: "#chief_adv_religion", text:"Religion" }
  {key: "#chief_adv_finance", text:"Finances" }
  {key: "#chief_adv_crime", text:"Crime" }
  {key: "#chief_adv_military", text:"Military" }
  {key: "#chief_adv_kingdom", text:"Kingdom" }
  {key: "#chief_adv_nilometr", text:"Nilometer" }
  {key: "#trade_overseer", text:"Overseer of Commerce" }
  {key: "#trade_overseer_hint", group:54, id:1 }
  {key: "#building_have_no_access", text:"WARNING: This building is not adjacent to a road" }
  {key: "#bazaar_info_title", text:"Bazaar" }
  {key: "#well_info_title", text:"Well" }
  {key: "#well_info_necessary", text: "Citizens without clean water deliveries can draw water from Wells, but Well-water neighborhoods are not the healthiest or most desirable places to live."}
  {key: "#well_info_unneeded_fountain", text: "This well is unneeded. All the houses it serves get deliveries from a Water Supply."}
  {key: "#well_info_unneeded_no_houses", text: "This well's water is going to waste, as there are no houses within its service range."}
  {key: "#trade_overseer_prices", group:54, id:2}
  {key: "#trade_overseer_prices_hint", group:68, id:108}
  {key: "#trade_overseer_goto_empire", group:54, id:30}
  {key: "#trade_overseer_goto_empire_hint", group:68, id:42}
  {key: "#festival_square_info_title", group:188, id:0}
  {key: "#visit_rating_advisor", text: "Visit your Ratings Overseer?"}
  {key: "#tax_rate_of", text: "Tax rate of"}
  {key: "#palace_vaults_hold", text: "Vaults hold"}
  {key: "#debens", text: "Debens"}
  {key: "#building_no_road_access", text: "WARNING: This building is not adjacent to a road"}
  {key: "#building_no_people_in_city", text: "No people in the city!"}
  {key: "#building_no_workers_nearby", text: "No workers live nearby"}
  {key: "#building_labor_could_shift", text: "The Overseer of Workers could shift some labor"}
  {key: "#building_poor_worker_access", text: "WARNING: Poor access to workers"}
  {key: "#hunting_lodge", text: "Hunting Lodge"}
  {key: "#hunting_lodge_info", text: "Hunters based here track and hunt local wildlife. The Hunting Lodge then distributes game meat to local Storage Yards or Granaries."}
  {key: "#hunting_lodge_production_is", text: "Production is"}
  {key: "#hunting_lodge_complete", text: "complete."}
  {key: "#hunting_lodge_mothballed", text: "The Overseer of Commerce decreed that hunting should cease."}
  {key: "#hunting_lodge_no_workers", text: "This lodge has no workers. The hunt is cancelled."}
  {key: "#hunting_lodge_workers_full", text: "This lodge has all the workers it needs. The hunters are stalking every herd they can find."}
  {key: "#hunting_lodge_workers_below_max", text: "This lodge is working below maximum capacity. Food collection will be slower as a result."}
  {key: "#hunting_lodge_workers_understaffed", text: "This lodge is understaffed, and it takes longer to collect meat than it should."}
  {key: "#hunting_lodge_workers_few", text: "Very few people work here. Meat collection is slow, indeed."}
  {key: "#hunting_lodge_workers_hardly", text: "With hardly any hunters working here, prey animals cavort unmolested. It could be a very hungry dry season..."}
  {key: "#hunting_lodge_hunters_seeking", text: "This lodge's hunters are out seeking prey."}
  {key: "#hunting_lodge_too_far", text: "It takes too long for meat to get back to the lodge. Try putting it closer to wildlife."}
  {key: "#hunting_lodge_stored_meat", text: "Stored meat,"}
  {key: "#gardens_describe", text: "This pleasant lot gives citizens relief from the noise, heat and dirt of the city with a cool oasis of green space.  Everyone wants a garden next door."}
  {key: "#popup_dialog_proceed", text: "Proceed?"}

  {key: "#must_build_on_cleared_land", group:19, id:0}
  {key: "#out_of_credit", group:19, id:1}
  {key: "#only_one_building_of_this_type", group:19, id:2}
  {key: "#house_evolution_off", group:19, id:3}
  {key: "#house_evolution_on", group:19, id:4}
  {key: "#road_evolution_off", group:19, id:5}
  {key: "#road_evolution_on", group:19, id:6}
  {key: "#show_people_off", group:19, id:7}
  {key: "#show_people_on", group:19, id:8}
  {key: "#needs_road_access", group:19, id:9}
  {key: "#building_not_next_to_water", group:19, id:10}
  {key: "#not_available_in_this_assignment", group:19, id:11}
  {key: "#not_available_yet", group:19, id:12}
  {key: "#unused_alabaster1", group:19, id:13}
  {key: "#unused_alabaster2", group:19, id:14}
  {key: "#city_needs_more_workers", group:19, id:15}
  {key: "#people_eat_more_than_produce", group:19, id:16}
  {key: "#build_bazaars_to_distribute_food", group:19, id:17}
  {key: "#build_farms_on_meadow", group:19, id:18}
  {key: "#build_clay_pits_close_to_water", group:19, id:19}
  {key: "#build_next_to_rocky_areas", group:19, id:20}
  {key: "#build_wood_cutters_next_to_trees", group:19, id:21}
  {key: "#build_next_to_rocky_areas_ex", group:19, id:22}
  {key: "#scout_along_river_for_site", group:19, id:23}
  {key: "#building_needs_copper_ore", group:19, id:24}
  {key: "#needs_barley", group:19, id:25}
  {key: "#building_needs_flax", group:19, id:26}
  {key: "#building_needs_clay", group:19, id:27}
  {key: "#needs_gems", group:19, id:28}
  {key: "#setup_trade_route_to_import", group:19, id:29}
  {key: "#overseer_of_commerce_to_import", group:19, id:30}
  {key: "#build_copper_mine", group:19, id:31}
  {key: "#build_barley_farm", group:19, id:32}
  {key: "#build_flax_farm", group:19, id:33}
  {key: "#build_clay_pit", group:19, id:34}
  {key: "#build_gem_mine", group:19, id:35}
  {key: "#needs_access_to_water_lift", group:19, id:36}
  {key: "#needs_to_be_next_to_water_to_fill", group:19, id:37}
  {key: "#use_irrigation_ditches", group:19, id:38}
  {key: "#must_be_next_to_wall_for_patrol", group:19, id:39}
  {key: "#needs_recruiter_to_conscript", group:19, id:40}
  {key: "#soldiers_need_supplies_of_weapons", group:19, id:41}
  {key: "#build_juggling_school", group:19, id:42}
  {key: "#build_conservatory", group:19, id:43}
  {key: "#build_dance_school", group:19, id:44}
  {key: "#build_senet_house", group:19, id:45}
  {key: "#unused_demo1", group:19, id:46}
  {key: "#build_towers_on_thick_walls", group:19, id:47}
  {key: "#too_close_to_enemy_troops", group:19, id:48}
  {key: "#company_morale_too_low", group:19, id:49}
  {key: "#army_has_full_complement_of_forts", group:19, id:50}
  {key: "#autosave_slots", text: "Autosave slots"}
  {key: "#cannot_demolish_bridge_with_people", group:19, id:53}
  {key: "#inland_lake_has_no_sea_access", group:19, id:54}
  {key: "#cannot_set_windows_mode", group:19, id:55}
  {key: "#build_reed_gatherers_near_marsh", group:19, id:56}
  {key: "#shipwrights_need_wood_for_war_vessels", group:19, id:57}
  {key: "#palace_required_for_gold_conversion", group:19, id:58}
  {key: "#cannot_build_over_animal_breeding_grounds", group:19, id:59}
  {key: "#plots_too_far_from_road", group:19, id:60}
  {key: "#city_isolated_from_kingdom_road", group:19, id:61}
  {key: "#restore_access_or_sector_will_stagnate", group:19, id:62}
  {key: "#data_limit_reached", group:19, id:63}
  {key: "#only_build_roadblocks_on_roads", group:19, id:64}
  {key: "#place_other_ferry_landing", group:19, id:65}
  {key: "#no_valid_spot_for_ferry_landing", group:19, id:66}
  {key: "#maximum_food_types_reached", group:19, id:67}
  {key: "#cannot_add_meat_without_straw", group:19, id:68}
  {key: "#cannot_produce_meat_in_city", group:19, id:69}
  {key: "#only_one_special_rock_type", group:19, id:70}
  {key: "#must_build_temple_complex_first", group:19, id:71}
  {key: "#temple_complex_limits", group:19, id:72}
  {key: "#oracle_altar_placement", group:19, id:73}
  {key: "#needs_groundwater", group:19, id:74}
  {key: "#entertainment_venue_at_intersection", group:19, id:75}
  {key: "#must_have_completed_temple_first", group:19, id:76}
  {key: "#need_500_papyrus_for_library", group:19, id:77}
  {key: "#building_needs_reeds", group:19, id:78}
  {key: "#build_reed_gatherer", group:19, id:79}
  {key: "#building_needs_straw", group:19, id:80}
  {key: "#build_grain_farm", group:19, id:81}
  {key: "#full_complement_of_warship_wharves", group:19, id:82}
  {key: "#need_blocks_of_granite_for_obelisk", group:19, id:83}
  {key: "#need_blocks_of_granite_for_large_obelisk", group:19, id:84}
  {key: "#need_100_blocks_of_granite_for_obelisk", group:19, id:83}
  {key: "#need_200_blocks_of_granite_for_large_obelisk", group:19, id:84}
  {key: "#monuments_removed", group:19, id:85}
  {key: "#only_one_obelisk_at_a_time", group:19, id:86}
  {key: "#no_taxes_without_palace", group:19, id:87}
  {key: "#need_220_blocks_of_sandstone_for_sun_temple", group:19, id:88}
  {key: "#only_one_sun_temple_at_a_time", group:19, id:89}
  {key: "#too_few_jobs_for_population", group:19, id:90}
  {key: "#low_food_levels", group:19, id:91}
  {key: "#people_eating_more_than_produced", group:19, id:92}
  {key: "#city_health_appalling_plague_imminent", group:19, id:93}
  {key: "#city_health_terrible_plague_likely", group:19, id:94}
  {key: "#city_health_worsening_serious_risk", group:19, id:95}
  {key: "#city_health_getting_worse_plague_could_strike", group:19, id:96}
  {key: "#plague_likely_health_improving", group:19, id:97}
  {key: "#risk_of_plague_but_improving", group:19, id:98}
  {key: "#health_improving_plague_still_possible", group:19, id:99}
  {key: "#palace_robbed", group:19, id:100}
  {key: "#thief_stole_savings", group:19, id:101}
  {key: "#no_troops_for_defense", group:19, id:102}
  {key: "#loathed_in_city", group:19, id:103}
  {key: "#people_very_angry", group:19, id:104}
  {key: "#people_angry", group:19, id:105}
  {key: "#people_very_upset", group:19, id:106}
  {key: "#people_upset", group:19, id:107}
  {key: "#people_annoyed", group:19, id:108}
  {key: "#people_indifferent", group:19, id:109}
  {key: "#people_pleased", group:19, id:110}
  {key: "#people_very_pleased", group:19, id:111}
  {key: "#people_extremely_pleased", group:19, id:112}
  {key: "#people_love_you", group:19, id:113}
  {key: "#people_idolize_you", group:19, id:114}
  {key: "#unhappiness_lack_of_food", group:19, id:115}
  {key: "#unhappiness_lack_of_jobs", group:19, id:116}
  {key: "#unhappiness_high_taxes", group:19, id:117}
  {key: "#unhappiness_low_wages", group:19, id:118}
  {key: "#unhappiness_too_many_slums", group:19, id:119}
  {key: "#immigration_people_coming", group:19, id:120}
  {key: "#immigration_people_wont_come", text: "People do not want to come to your city"}
  {key: "#immigration_no_housing", group:19, id:121}
  {key: "#immigration_low_wages_deter", group:19, id:122}
  {key: "#immigration_lack_of_jobs", group:19, id:123}
  {key: "#immigration_lack_of_food", group:19, id:124}
  {key: "#immigration_high_taxes", group:19, id:125}
  {key: "#immigration_slums_deter", group:19, id:126}
  {key: "#immigration_low_sentiment", group:19, id:127}
  {key: "#emigration_no_housing", group:19, id:128}
  {key: "#emigration_low_wages", group:19, id:129}
  {key: "#emigration_high_unemployment", group:19, id:130}
  {key: "#emigration_lack_of_food", group:19, id:131}
  {key: "#emigration_high_taxes", group:19, id:132}
  {key: "#emigration_slums_encourage_leaving", group:19, id:133}
  {key: "#emigration_low_sentiment", group:19, id:134}
  {key: "#building_needs_beer", group:19, id:135}
  {key: "#build_brewery", group:19, id:136}
  {key: "#needs_papyrus", group:19, id:137}
  {key: "#build_papyrus_maker", group:19, id:138}
  {key: "#building_needs_linen", group:19, id:139}
  {key: "#build_weaver", group:19, id:140}
  {key: "#building_needs_wood", group:19, id:141}
  {key: "#build_wood_cutter", group:19, id:142}
  {key: "#building_needs_clay_and_straw", group:19, id:143}
  {key: "#import_clay_trade_route", group:19, id:144}
  {key: "#import_clay_overseer", group:19, id:145}
  {key: "#import_straw_trade_route", group:19, id:146}
  {key: "#import_straw_overseer", group:19, id:147}
  {key: "#monument_needs_stone_and_limestone", group:19, id:148}
  {key: "#build_stone_quarry", group:19, id:149}
  {key: "#import_stone_trade_route", group:19, id:150}
  {key: "#import_stone_overseer", group:19, id:151}
  {key: "#build_limestone_quarry", group:19, id:152}
  {key: "#import_limestone_trade_route", group:19, id:153}
  {key: "#import_limestone_overseer", group:19, id:154}
  {key: "#monument_needs_plain_stone", group:19, id:155}
  {key: "#monument_needs_limestone", group:19, id:156}
  {key: "#monument_needs_bricks_and_limestone", group:19, id:157}
  {key: "#build_brickworks", group:19, id:158}
  {key: "#import_bricks_trade_route", group:19, id:159}
  {key: "#import_bricks_overseer", group:19, id:160}
  {key: "#monument_needs_bricks", group:19, id:161}
  {key: "#monument_needs_sandstone", group:19, id:162}
  {key: "#build_sandstone_quarry", group:19, id:163}
  {key: "#import_beer_overseer", group:19, id:164}
  {key: "#import_beer_trade_route", group:19, id:165}
  {key: "#import_barley_overseer", group:19, id:166}
  {key: "#import_barley_trade_route", group:19, id:167}
  {key: "#import_reeds_overseer", group:19, id:168}
  {key: "#import_reeds_trade_route", group:19, id:169}
  {key: "#import_papyrus_overseer", group:19, id:170}
  {key: "#import_papyrus_trade_route", group:19, id:171}
  {key: "#import_flax_overseer", group:19, id:172}
  {key: "#import_flax_trade_route", group:19, id:173}
  {key: "#import_linen_overseer", group:19, id:174}
  {key: "#import_linen_trade_route", group:19, id:175}
  {key: "#building_removed_mortuaries", group:19, id:176}
  {key: "#building_removed_senet_house", group:19, id:177}
  {key: "#building_removed_scribal_schools", group:19, id:178}
  {key: "#building_removed_libraries", group:19, id:179}
  {key: "#building_removed_weaponsmiths", group:19, id:180}
  {key: "#building_removed_chariot_maker", group:19, id:181}
  {key: "#building_removed_fort_infantry", group:19, id:182}
  {key: "#building_removed_fort_archers", group:19, id:183}
  {key: "#building_removed_fort_charioteers", group:19, id:184}
  {key: "#building_removed_academies", group:19, id:185}
  {key: "#building_removed_fort_infantry_weapons", group:19, id:186}
  {key: "#building_removed_fort_charioteers_chariots", group:19, id:187}
  {key: "#mausoleum_needs_sandstone", group:19, id:188}
  {key: "#build_brewery_or_import_beer", group:19, id:189}
  {key: "#build_brewery_or_import_beer_route", group:19, id:190}
  {key: "#build_papyrus_maker_or_import", group:19, id:191}
  {key: "#build_papyrus_maker_or_import_route", group:19, id:192}
  {key: "#build_weaver_or_import_linen", group:19, id:193}
  {key: "#build_weaver_or_import_linen_route", group:19, id:194}
  {key: "#tax_collector_robbed", group:19, id:195}
  {key: "#courthouse_robbed", group:19, id:196}
  {key: "#mansion_destroyed", group:19, id:197}
  {key: "#mansion_protected_by_police", text:"Protected by police"}
  {key: "#mansion_not_protected_theft", text:"Not protected - thieves may steal savings"}
  {key: "#palace_destroyed", group:19, id:198}
  {key: "#tax_collector_destroyed", group:19, id:199}
  {key: "#courthouse_destroyed", group:19, id:200}
  {key: "#gold_miner_robbed", group:19, id:201}
  {key: "#build_granary", group:19, id:202}
  {key: "#build_granaries", group:19, id:203}
  {key: "#max_docks_reached", group:19, id:204}
  {key: "#shrines_near_road_required", group:19, id:205}
  {key: "#build_jugglers_school", group:19, id:206}
  {key: "#venue_build_conservatory", group:19, id:207}
  {key: "#venue_build_dance_school", group:19, id:208}
  {key: "#company_cannot_reach_destination", group:19, id:209}
  {key: "#game_saved", group:19, id:210}
  {key: "#must_be_on_clear_land", group:19, id:211}
  {key: "#causeway_needs_water", group:19, id:212}
  {key: "#festival_square_on_intersection", group:19, id:213}
  {key: "#no_immigration_with_enemies", group:19, id:214}
  {key: "#cheats_enabled", group:19, id:215}
  {key: "#cheats_disabled", group:19, id:216}
  {key: "#flood_perfect", group:19, id:217}
  {key: "#flood_excellent", group:19, id:218}
  {key: "#flood_good", group:19, id:219}
  {key: "#flood_mediocre", group:19, id:220}
  {key: "#flood_poor", group:19, id:221}
  {key: "#flood_failed", group:19, id:222}
  {key: "#price_increase", group:19, id:223}
  {key: "#price_decrease", group:19, id:224}
  {key: "#wages_lowered", group:19, id:225}
  {key: "#wages_raised", group:19, id:226}
  {key: "#trade_decreases", group:19, id:227}
  {key: "#trade_increases", group:19, id:228}
  {key: "#kingdom_standing_rises", group:19, id:229}
  {key: "#population_milestone", group:19, id:230}
  {key: "#minor_god_blessing", group:19, id:231}
  {key: "#festival_starting", group:19, id:232}
  {key: "#goods_auto_dispatched", group:19, id:233}
  {key: "#building_removed_zoo", group:19, id:234}
  {key: "#building_needs_game_meat", group:19, id:235}
  {key: "#build_hunting_lodge", group:19, id:236}
  {key: "#build_hunting_lodge_or_import", group:19, id:237}
  {key: "#game_meat_import_trade_route", group:19, id:238}
  {key: "#monument_needs_copper", group:19, id:239}
  {key: "#monument_needs_marble", group:19, id:240}
  {key: "#one_library_only", group:19, id:241}
  {key: "#one_pharos_only", group:19, id:242}
  {key: "#one_caesareum_only", group:19, id:243}
  {key: "#disease_strikes", group:19, id:244}
  {key: "#malaria_strikes", group:19, id:245}
  {key: "#monument_needs_granite", group:19, id:246}
  {key: "#must_be_over_rocks", group:19, id:247}
  {key: "#pharos_not_demolishable", group:19, id:248}
  {key: "#abu_simbel_not_demolishable", text: "Abu Simbel can not be demolished"}
  {key: "#tomb_robbers_plundered", group:19, id:249}
  {key: "#mausoleum_plundered", group:19, id:250}
  {key: "#tomb_robbers_stole_provisions", group:19, id:251}
  {key: "#tomb_robber_caught", group:19, id:252}
  {key: "#building_needs_oil_and_pottery", group:19, id:253}
  {key: "#build_potter", group:19, id:254}
  {key: "#import_pottery_trade_route", group:19, id:255}
  {key: "#import_pottery_overseer", group:19, id:256}
  {key: "#import_oil_trade_route", group:19, id:257}
  {key: "#import_oil_overseer", group:19, id:258}
  {key: "#building_needs_henna", group:19, id:259}
  {key: "#build_henna_farm", group:19, id:260}
  {key: "#import_henna_trade_route", group:19, id:262}
  {key: "#import_henna_overseer", group:19, id:261}
  {key: "#building_needs_oil", group:19, id:263}
  {key: "#building_needs_pottery", group:19, id:264}
  {key: "#build_paint_maker_or_import", group:19, id:265}
  {key: "#paint_import_overseer", group:19, id:266}
  {key: "#build_paint_maker", group:19, id:267}
  {key: "#building_needs_clay_and_paint", group:19, id:268}
  {key: "#employees_needed", group:19, id:269}
  {key: "#must_be_over_cliffs", group:19, id:270}
  {key: "#entrance_on_clear_land", group:19, id:271}
  {key: "#warning_shipwright_needed", group:19, id:316}

  {key: "#figure_none", group:64, id:0 }
  {key: "#figure_immigrant", group:64, id:1 }
  {key: "#figure_emigrant", group:64, id:2 }
  {key: "#figure_homeless", group:64, id:3 }
  {key: "#figure_cartpusher", group:64, id:4 }
  {key: "#figure_labor_seeker", group:64, id:5 }
  {key: "#figure_explosion", group:64, id:6 }
  {key: "#figure_tax_collector", group:64, id:7 }
  {key: "#figure_architect", group:64, id:8 }
  {key: "#figure_storageyard_cart", group:64, id:9 }
  {key: "#figure_fireman", group:64, id:10 }
  {key: "#figure_archer", group:64, id:11 }
  {key: "#figure_infantry", group:64, id:12 }
  {key: "#figure_fcharioteer", group:64, id:13 }
  {key: "#figure_standard_bearer", group:64, id:14 }
  {key: "#figure_juggler", group:64, id:15 }
  {key: "#figure_musician", group:64, id:16 }
  {key: "#figure_dancer", group:64, id:17 }
  {key: "#figure_senet_player", group:64, id:18 }
  {key: "#figure_trade_caravan", group:64, id:19 }
  {key: "#figure_trade_ship", group:64, id:20 }
  {key: "#figure_trade_caravan_donkey", group:64, id:21 }
  {key: "#figure_protester", group:64, id:22 }
  {key: "#figure_robber", group:64, id:23 }
  {key: "#figure_tomb_rober", group:64, id:24 }
  {key: "#figure_fishing_boat", group:64, id:25 }
  {key: "#figure_market_trader", group:64, id:26 }
  {key: "#figure_priest", group:64, id:27 }
  {key: "#figure_bubbles", group:64, id:28 }
  {key: "#figure_teacher", group:64, id:29 }
  {key: "#figure_scriber", text: "Scribe" }
  {key: "#figure_librarian", group:64, id:30 }
  {key: "#figure_dentist", group:64, id:31 }
  {key: "#figure_physician", group:64, id:32 }
  {key: "#figure_herbalist", group:64, id:33 }
  {key: "#figure_embalmer", group:64, id:34 }
  {key: "#figure_worker", group:64, id:35 }
  {key: "#figure_map_flag", group:64, id:36 }
  {key: "#figure_flotsam", group:64, id:37 }
  {key: "#figure_docker", group:64, id:38 }
  {key: "#figure_market_buyer", group:64, id:39 }
  {key: "#figure_nobles", group:64, id:40 }
  { key: "#pharaoh_inspecting_city", text: "I walk among my people. Let them see their Pharaoh." }
  { key: "#pharaoh_disease_risk", text: "Fever in my streets? My physicians will put this right." }
  { key: "#pharaoh_no_food_in_city", text: "Empty granaries under my rule? That will not stand." }
  { key: "#pharaoh_city_have_no_army", text: "No forts? One raid and my city falls. Raise the banners." }
  { key: "#pharaoh_gods_are_angry", text: "The gods frown upon us. Even Pharaoh must heed the temples." }
  { key: "#pharaoh_low_entertainment", text: "No festival for ages. My people deserve music and wine." }
  { key: "#pharaoh_city_is_good", text: "A fine city. Order, bread, and loyalty — as it should be." }
  { key: "#pharaoh_city_is_amazing", text: "This city shines like the Nile at dawn. Egypt itself is proud!" }

  { key: "#plagued_i_feel_awful", text: "I feel awful... everything spins and burns." }
  { key: "#plagued_fever_spreads", text: "The fever spreads. Stay back — I cannot stop walking." }
  { key: "#plagued_no_food_in_city", text: "Empty granaries and a burning fever. What a way to starve." }
  { key: "#plagued_city_have_no_army", text: "No forts? Disease will take this city before any enemy can." }
  { key: "#plagued_gods_are_angry", text: "The gods are angry. Is this their curse crawling through me?" }
  { key: "#plagued_low_entertainment", text: "No festival for ages... only coughing in the streets." }
  { key: "#plagued_city_is_good", text: "The city seemed fine. Why did this fever choose me?" }
  { key: "#plagued_city_is_amazing", text: "They call this the best city — then why am I dying in its streets?" }

  { key: "#protestor_we_want_justice", text: "We want justice! Hear our voices in the street!" }
  { key: "#protestor_tax_too_high", text: "These taxes bleed us dry! No more!" }
  { key: "#protestor_wages_too_low", text: "Our wages won't buy bread. Fair pay or we stay!" }
  { key: "#protestor_no_jobs", text: "No work, no hope — and you expect silence?" }
  { key: "#protestor_no_food_in_city", text: "Empty granaries! How long must we starve quietly?" }
  { key: "#protestor_city_have_no_army", text: "No forts? They leave us undefended and overtaxed!" }
  { key: "#protestor_gods_are_angry", text: "Even the gods frown. This city has lost its way!" }
  { key: "#protestor_low_entertainment", text: "No festivals, only hunger and taxes. What kind of life is this?" }
  { key: "#protestor_city_is_good", text: "They say the city is fine. Fine for whom?" }
  { key: "#protestor_city_is_amazing", text: "Amazing city? Tell that to empty stomachs and empty purses!" }

  { key: "#rioter_burn_it_down", text: "Burn it down! This city will listen to fire!" }
  { key: "#rioter_tax_too_high", text: "Tax collectors first — then the rest of your pretty city!" }
  { key: "#rioter_wages_too_low", text: "Starve us on scraps and we smash what we can't buy!" }
  { key: "#rioter_no_jobs", text: "No work? Then we make our own work — with torches!" }
  { key: "#rioter_no_food_in_city", text: "Empty granaries! We'll take what we need from your stores!" }
  { key: "#rioter_city_have_no_army", text: "No forts? Nothing stands between us and the palace!" }
  { key: "#rioter_gods_are_angry", text: "The gods rage — so do we! Tear it all down!" }
  { key: "#rioter_low_entertainment", text: "No festivals? Here's a show — watch the buildings fall!" }
  { key: "#rioter_city_is_good", text: "Good city? Good for the rich. Not for us!" }
  { key: "#rioter_city_is_amazing", text: "Amazing streets to burn. Watch them glow tonight!" }

  { key: "#robber_maybe_stealing_will_get_attention", text: "Maybe stealing will get me some attention!" }
  { key: "#robber_i_take_what_i_want", text: "I take what I want!" }
  { key: "#robber_more_profitable_than_other_jobs", text: "More profitable than other jobs in this city." }
  { key: "#robber_take_take_take", text: "Take, take, take!" }
  { key: "#robber_tax_too_high", text: "Taxes take from you — I take from the palace!" }
  { key: "#robber_wages_too_low", text: "Wages too low? My hands find better pay." }
  { key: "#robber_no_jobs", text: "No honest work? Fine. Dishonest work pays." }
  { key: "#robber_no_food_in_city", text: "Empty granaries? Gold still fills pockets." }
  { key: "#robber_city_have_no_army", text: "No forts? Easy streets for a quiet thief." }
  { key: "#robber_gods_are_angry", text: "Gods angry? Good cover — blame heaven, not me." }
  { key: "#robber_low_entertainment", text: "No festivals? Stealing is my entertainment." }
  { key: "#robber_city_is_good", text: "Nice city. Nice purses to lighten." }
  { key: "#robber_city_is_amazing", text: "Best city to rob — fat purses everywhere!" }

  { key: "#slave_break_our_chains", text: "Break the chains! No more masters!" }
  { key: "#slave_tax_too_high", text: "They tax you — they whip us. Rise!" }
  { key: "#slave_wages_too_low", text: "Free men starve on scraps. Slaves take what we need!" }
  { key: "#slave_no_jobs", text: "No work for freemen? Then freemen join the revolt!" }
  { key: "#slave_no_food_in_city", text: "Empty granaries while we starve in chains. Enough!" }
  { key: "#slave_city_have_no_army", text: "No forts? Nothing stops us from the palace!" }
  { key: "#slave_gods_are_angry", text: "Even the gods hate this city. Strike with us!" }
  { key: "#slave_low_entertainment", text: "No festivals for slaves — only the torch!" }
  { key: "#slave_city_is_good", text: "Good city for the free. We take our share now!" }
  { key: "#slave_city_is_amazing", text: "Amazing streets to free — or to burn!" }

  { key: "#soldier_no_enemies_sighted", text: "No enemies sighted. The watch is quiet." }
  { key: "#soldier_ready_approaching_enemy", text: "Ready! Approaching enemy — hold formation!" }
  { key: "#soldier_no_trouble_defeating_army", text: "We'll have no trouble defeating this army." }
  { key: "#soldier_enemy_is_fierce", text: "This enemy is fierce. Stand firm for Pharaoh!" }
  { key: "#soldier_disease_risk", text: "Fever in the ranks. Hard to march with shaky hands." }
  { key: "#soldier_no_food_in_city", text: "Empty granaries? A hungry soldier fights poorly." }
  { key: "#soldier_gods_are_angry", text: "The gods look angry. Bad omen before battle." }
  { key: "#soldier_low_entertainment", text: "No festivals for ages. Even soldiers need a day off watch." }
  { key: "#soldier_city_is_good", text: "A solid city. Worth defending." }
  { key: "#soldier_city_is_amazing", text: "Best city I've guarded. For Pharaoh!" }

  { key: "#tower_sentry_no_enemies_sighted", text: "No enemies sighted. The wall is quiet." }
  { key: "#tower_sentry_ready_approaching_enemy", text: "Ready! Enemy approaching — loose arrows!" }
  { key: "#tower_sentry_no_trouble_defeating_army", text: "We'll have no trouble defeating this army from the tower." }
  { key: "#tower_sentry_enemy_is_fierce", text: "This enemy is fierce. Hold the wall for Pharaoh!" }
  { key: "#tower_sentry_disease_risk", text: "Fever on the walls. Hard to keep watch with shaky hands." }
  { key: "#tower_sentry_no_food_in_city", text: "Empty granaries? A hungry sentry watches poorly." }
  { key: "#tower_sentry_gods_are_angry", text: "The gods look angry. Bad omen for the watch." }
  { key: "#tower_sentry_low_entertainment", text: "No festivals for ages. Even sentries need a day off the wall." }
  { key: "#tower_sentry_city_is_good", text: "A solid city. Worth guarding from this tower." }
  { key: "#tower_sentry_city_is_amazing", text: "Best city I've watched over. For Pharaoh!" }

  { key: "#stonemason_ready", text: "Stone ready. Time to raise the monument!" }
  { key: "#stonemason_going_to_work", text: "Off to the site — those blocks won't place themselves." }
  { key: "#stonemason_working_ground", text: "Setting stone on solid ground. Steady now." }
  { key: "#stonemason_working_wall", text: "Up the wall with another course of stone!" }
  { key: "#stonemason_work_complete", text: "Work done for now. Back to the guild." }
  { key: "#stonemason_looking_for_work", text: "Looking for the next place to set stone." }
  { key: "#stonemason_disease_risk", text: "Fever on the site. Hard to lift stone with shaky hands." }
  { key: "#stonemason_no_food_in_city", text: "Empty granaries? A hungry mason lays crooked courses." }
  { key: "#stonemason_city_have_no_army", text: "No forts? One raid and this monument is rubble." }
  { key: "#stonemason_gods_are_angry", text: "The gods look angry. Even good stone cracks under their gaze." }
  { key: "#stonemason_low_entertainment", text: "No festivals for ages. Even masons need a day off the scaffold." }
  { key: "#stonemason_city_is_good", text: "This city is solid! Good foundations for great monuments." }
  { key: "#stonemason_city_is_amazing", text: "Best city I've built for. These stones will stand forever!" }

  { key: "#reed_to_the_marsh_i_march", text: "To the marsh I march!" }
  { key: "#reed_will_make_some_fine_papyrus", text: "These reeds will make some fine papyrus." }
  { key: "#reed_disease_risk", text: "Fever in the marshes. Hard to cut reeds with shaky hands." }
  { key: "#reed_no_food_in_city", text: "Empty granaries? A hungry reed gatherer cuts crooked bundles." }
  { key: "#reed_city_have_no_army", text: "No forts? One raid and these marshes belong to invaders." }
  { key: "#reed_gods_are_angry", text: "The gods look angry. Even good reeds wilt under their gaze." }
  { key: "#reed_low_entertainment", text: "No festivals for ages. Even marsh workers need a day off the mud." }
  { key: "#reed_city_is_good", text: "This city is solid! Good reeds for fine papyrus." }
  { key: "#reed_city_is_amazing", text: "Best city I've gathered for. These reeds will make scrolls forever!" }

  { key: "#noble_taking_a_stroll", text: "A leisurely stroll. The common folk should make way." }
  { key: "#noble_returning_home", text: "Back to my manor. These dusty streets tire a person of quality." }
  { key: "#noble_disease_risk", text: "Fever in the streets? Keep the rabble away from my courtyard." }
  { key: "#noble_no_food_in_city", text: "Empty granaries? A noble should never dine on excuses." }
  { key: "#noble_city_have_no_army", text: "No forts? One raid and my estate is ashes. Unacceptable." }
  { key: "#noble_gods_are_angry", text: "The gods look angry. Even linen and gold cannot bribe heaven." }
  { key: "#noble_low_entertainment", text: "No festivals for ages. A noble needs music, wine, and spectacle." }
  { key: "#noble_city_is_good", text: "A decent city. My neighbors almost look respectable." }
  { key: "#noble_city_is_amazing", text: "Finest city for a manor! Even Pharaoh would envy these streets." }
  {key: "#figure_indigenous_native", group:64, id:41 }
  {key: "#figure_tower_sentry", group:64, id:42 }
  {key: "#figure_enemy_egyptian_spear", group:64, id:43 }
  {key: "#figure_enemy_egyptian_archer", group:64, id:44 }
  {key: "#figure_enemy_egyptian_fast_sword", group:64, id:45 }
  {key: "#figure_enemy_egyptian_camel", group:64, id:46 }
  {key: "#figure_enemy_egyptian_elephant", group:64, id:47 }
  {key: "#figure_enemy_egyptian_chariot", group:64, id:48 }
  {key: "#figure_enemy_egyptian_sword", group:64, id:49 }
  {key: "#figure_enemy_egyptian_heavy_sword", group:64, id:50 }
  {key: "#figure_enemy_reserved_51", group:64, id:51 }
  {key: "#figure_enemy_egyptian_mounted_archer", group:64, id:52 }
  {key: "#figure_enemy_egyptian_axe", group:64, id:53 }
  {key: "#figure_rioter", group:64, id:54 }
  {key: "#figure_enemy_kingdome_javelin", group:64, id:55 }
  {key: "#figure_enemy_kingdome_mounted", group:64, id:56 }
  {key: "#figure_enemy_kingdome_infantry", group:64, id:57 }
  {key: "#figure_native_trader", group:64, id:58 }
  {key: "#figure_arrow", group:64, id:59 }
  {key: "#figure_javelin", group:64, id:60 }
  {key: "#figure_bolt", group:64, id:61 }
  {key: "#figure_ballista", group:64, id:62 }
  {key: "#figure_creature", group:64, id:63 }
  {key: "#figure_missionary", group:64, id:64 }
  {key: "#figure_seagulls", group:64, id:65 }
  {key: "#figure_fishing_point", group:64, id:95 }
  {key: "#figure_delivery_boy", group:64, id:66 }
  {key: "#figure_shipwreck", group:64, id:67 }
  {key: "#figure_birds", group:64, id:68 }
  {key: "#figure_ostrich", group:64, id:69 }
  {key: "#figure_antelope", group:64, id:70 }
  {key: "#figure_spear", group:64, id:71 }
  {key: "#figure_charior_racer", group:64, id:72 }
  {key: "#figure_ostrich_hunter", group:64, id:73 }
  {key: "#figure_hunter_spear", group:64, id:74 }
  {key: "#figure_antelope_hunter", text: "Antelope Hunter" }
  {key: "#figure_antelope_hunter_javelin", text: "Hunter Javelin" }
  {key: "#figure_birds_hunter", text: "Bird Hunter" }
  {key: "#figure_lumberjack", group:64, id:75 }
  {key: "#figure_ferry_boat", group:64, id:76 }
  {key: "#figure_transport_ship", group:64, id:77 }
  {key: "#figure_warship", group:64, id:78 }
  {key: "#figure_carpenter", group:64, id:79 }
  {key: "#figure_bricklayer", group:64, id:80 }
  {key: "#figure_stonemason", group:64, id:81 }
  {key: "#figure_crocodile", group:64, id:82 }
  {key: "#figure_hyena", group:64, id:83 }
  {key: "#figure_hippo", group:64, id:84 }
  {key: "#figure_laborer", group:64, id:85 }
  {key: "#figure_sled", group:64, id:86 }
  {key: "#figure_water_carrier", group:64, id:87 }
  {key: "#figure_constable", group:64, id:88 }
  {key: "#figure_magistrate", group:64, id:89 }
  {key: "#figure_reed_gatherer", group:64, id:90 }
  {key: "#figure_festival_priest", group:64, id:91 }
  {key: "#figure_enemy_transport", group:64, id:92 }
  {key: "#figure_enemy_warship", group:64, id:93 }
  {key: "#figure_funeral_walker", group:64, id:94 }
  {key: "#figure_fishing_spot", group:64, id:95 } // legacy key → same OG jumping-fish string
  {key: "#figure_sled_puller", group:64, id:96 }
  {key: "#figure_showman", group:64, id:97 }
  {key: "#figure_plagued_citizen", group:64, id:98 }
  {key: "#figure_bedouin_infantry", group:64, id:99 }
  {key: "#figure_egyptian_war_ship", group:64, id:100 }
  {key: "#figure_egyptian_transport_ship", group:64, id:101 }
  {key: "#figure_asp", group:64, id:102 }
  {key: "#figure_lion", group:64, id:103 }
  {key: "#figure_scorpion", group:64, id:104 }
  {key: "#figure_zookeeper", group:64, id:105 }
  {key: "#figure_frog", group:64, id:106 }
  {key: "#figure_locust", group:64, id:107 }
  {key: "#figure_tomb_artisan", group:64, id:108 }
  {key: "#figure_mummy", group:64, id:109 }
  { key: "#mummy_risen", text: "The seal is broken. I walk again." }
  { key: "#mummy_walks_streets", text: "These streets will know the curse." }
  { key: "#mummy_attacking", text: "Flesh is soft. Wrappings remember how to strike." }
  { key: "#mummy_disease_risk", text: "Your city already reeks of the tomb. I feel at home." }
  { key: "#mummy_no_food_in_city", text: "Empty granaries? The living starve; the dead endure." }
  { key: "#mummy_city_have_no_army", text: "No forts? Then nothing stands between me and your houses." }
  { key: "#mummy_need_workers", text: "So few workers... and so many tombs still empty." }
  { key: "#mummy_gods_are_angry", text: "The gods turn away. Perfect weather for a curse." }
  { key: "#mummy_city_is_bad", text: "Pharaoh's favor fades. My wrapping tightens with joy." }
  { key: "#mummy_much_unemployment", text: "Idle hands? Idle souls? I can use both." }
  { key: "#mummy_low_entertainment", text: "No festivals? Then my parade will have to do." }
  { key: "#mummy_city_is_good", text: "A tidy city. Shame it must fall to dust." }
  { key: "#mummy_city_is_amazing", text: "Such glory! I will haunt every splendid street." }
  {key: "#figure_pharaoh", group:64, id:110 }
  {key: "#figure_governor", group:64, id:111 }
  {key: "#figure_drunkard", group:64, id:112 }

  {key: "#figure_barbarian_archer", text : "Enemy Barbarian Archer" }
  {key: "#figure_barbarian_sword", text : "Enemy Barbarian Swordman" }
  {key: "#figure_barbarian_transport_ship", text : "Enemy Barbarian Transport Ship" }
  {key: "#figure_canaanite_archer", text : "Enemy Canaanite Archer" }
  {key: "#figure_canaanite_sword", text : "Enemy Canaanite Sword" }
  {key: "#figure_canaanite_transport_ship", text : "Enemy Canaanite Transport Ship" }
  {key: "#figure_canaanite_war_ship", text : "Enemy Canaanite War Ship" }
  {key: "#figure_canaanite_chariot", text : "Enemy Canaanite Chariot" }
  {key: "#figure_kushite_spearman", text : "Enemy Kushite Spearman" }
  {key: "#figure_kushite_axeman", text : "Enemy Kushite Axeman" }
  {key: "#figure_kushite_transport_ship", text : "Enemy Kushite Transport Ship" }
  {key: "#figure_kushite_war_ship", text : "Enemy Kushite War Ship" }
  {key: "#figure_kushite_chariot", text : "Enemy Kushite Chariot" }
  {key: "#figure_hittite_archer", text : "Enemy Hittite Archer" }
  {key: "#figure_hittite_spearman", text : "Enemy Hittite Spearman" }
  {key: "#figure_hittite_transport_ship", text : "Enemy Hittite Transport Ship" }
  {key: "#figure_hittite_war_ship", text : "Enemy Hittite War Ship" }
  {key: "#figure_hittite_chariot", text : "Enemy Hittite Chariot" }
  {key: "#figure_persian_archer", text : "Enemy Persian Archer" }
  {key: "#figure_persian_spearman", text : "Enemy Persian Spearman" }
  {key: "#figure_persian_transport_ship", text : "Enemy Persian Transport Ship" }
  {key: "#figure_persian_war_ship", text : "Enemy Persian War Ship" }
  {key: "#figure_persian_chariot", text : "Enemy Persian Chariot" }
  {key: "#figure_assyrian_archer", text : "Enemy Assyrian Archer" }
  {key: "#figure_assyrian_sword", text : "Enemy Assyrian Sword" }
  {key: "#figure_assyrian_transport_ship", text : "Enemy Assyrian Transport Ship" }
  {key: "#figure_assyrian_war_ship", text : "Enemy Assyrian War Ship" }
  {key: "#figure_assyrian_chariot", text : "Enemy Assyrian Chariot" }
  {key: "#figure_egyptian_galera", text : "Enemy Egyptian Galera" }
  {key: "#figure_libian_archer", text : "Enemy Libian Archer" }
  {key: "#figure_libian_swordman", text : "Enemy Libian Swordman" }
  {key: "#figure_libian_transport_ship", text : "Enemy Libian Transport Ship" }
  {key: "#figure_libian_war_ship", text : "Enemy Libian War Ship" }
  {key: "#figure_libian_chariot", text : "Enemy Libian Chariot" }
  {key: "#figure_nubian_archer", text : "Enemy Nubian Archer" }
  {key: "#figure_nubian_axeman", text : "Enemy Nubian Axeman" }
  {key: "#figure_nubian_transport_ship", text : "Enemy Nubian Transport Ship" }
  {key: "#figure_nubian_war_ship", text : "Enemy Nubian War Ship" }
  {key: "#figure_nubian_chariot", text : "Enemy Nubian Chariot" }
  {key: "#figure_phoenician_spearman", text : "Enemy Phoenician Spearman" }
  {key: "#figure_phoenician_swordman", text : "Enemy Phoenician Swordman" }
  {key: "#figure_phoenician_transport_ship", text : "Enemy Phoenician Transport Ship" }
  {key: "#figure_phoenician_war_ship", text : "Enemy Phoenician War Ship" }
  {key: "#figure_phoenician_chariot", text : "Enemy Phoenician Chariot" }
  {key: "#figure_roman_archer", text : "Enemy Roman Archer" }
  {key: "#figure_roman_legioner", text : "Enemy Roman Legioner" }
  {key: "#figure_roman_transport_ship", text : "Enemy Roman Transport Ship" }
  {key: "#figure_roman_war_ship", text : "Enemy Roman War Ship" }
  {key: "#figure_roman_chariot", text : "Enemy Roman Chariot" }
  {key: "#figure_seapeople_archer", text : "Enemy Seapeople Archer" }
  {key: "#figure_seapeople_swordman", text : "Enemy Seapeople Swordman" }
  {key: "#figure_seapeople_transport_ship", text : "Enemy Seapeople Transport Ship" }
  {key: "#figure_seapeople_war_ship", text : "Enemy Seapeople War Ship" }
  {key: "#figure_seapeople_chariot", text : "Enemy Seapeople Chariot" }
  {key: "#figure_hyksos_archer", text : "Enemy Hyksos Archer" }
  {key: "#figure_hyksos_swordman", text : "Enemy Hyksos Swordman" }
  {key: "#figure_hyksos_transport_ship", text : "Enemy Hyksos Transport Ship" }
  {key: "#figure_hyksos_war_ship", text : "Enemy Hyksos War Ship" }
  {key: "#figure_hyksos_chariot", text : "Enemy Hyksos Chariot" }

  {key: "#house_low_desirabilty", text:"This house will devolve soon. The falling desirability of living in this locality is dragging it down"}
  {key: "#lacks_access_primitive_water", text:"This house will devolve soon, as it lacks access to even the most primitive water source."}
  {key: "#not_visited_by_water_carrier", text:"This house will devolve soon, as it is not visited by a water carrier"}
  {key: "#no_entertainment_to_be_found", text:"This house will devolve soon, as there is no entertainment to be found in the location"}
  {key: "#any_entertainment_in_location", text:"This house will devolve soon, as there is hardly any entertainment in the location"}
  {key: "#too_little_entertainment_in_location", text:"This house will devolve soon, as there is too little entertainment in the location"}
  {key: "#some_entertainment_found_location", text:"This house will devolve soon. There is some entertainment to be found in the location, but not enough"}
  {key: "#good_entertainment_found_location", text:"This house will devolve soon. There is good entertainment to be found in the location, but not enough variety"}
  {key: "#excellent_entertainment_found_location", text:"This house will devolve soon. There is excellent entertainment to be found in the location, but venues are too crowded, or lack enough variety for the discerning scribal classes"}
  {key: "#one_food_type_need", text:"This house will devolve soon, as it has not received any supplies of food recently from a local Bazaar"}
  {key: "#two_food_types_need", text:"This house will devolve soon, as it currently only has access to a single type of food from its local Bazaar. This discourages the wealthier citizens."}
  {key: "#three_food_types_need", text:"This house will devolve soon, as it currently gets only two types of food from its local Bazaar. This is discouraging the scribal classes."}
  {key: "#no_bazaar_access", text:"This house will devolve soon. It has lost access to a Bazaar."}
  {key: "#low_bazaar_access", text:"This house will devolve soon. Although it has access to a Bazaar, the Bazaar itself finds it hard to get supplies of food."}
  {key: "#lost_basic_educational_facilities ", text:"This house will devolve soon, as it has lost all basic educational facilities provided by either a Scribal School or a Library."}
  {key: "#lost_access_to_library ", text:"This house will devolve soon. Its access to education has been downgraded, as it has lost access to its Library."}
  {key: "#lost_access_to_scribal_school ", text:"This house will devolve soon. Its access to education has been downgraded, as it has lost access to its Scribal School."}
  {key: "#lost_access_to_higher_education ", text:"This house will devolve soon. Its previously excellent access to education was downgraded when it lost access to higher education."}
  {key: "#no_access_to_magistrates", text:"This house will devolve soon, as it has no access to magistrates from Courthouses."}
  {key: "#run_out_of_pottery", text:"This house will devolve soon. It has run out of pottery, and its local Bazaar has at best an erratic supply."}
  {key: "#lost_all_access_to_local_religious", text:"This house will devolve soon, as it has lost all access to local religious facilities."}
  {key: "#access_to_one_local_religious", text:"This house will devolve soon. Its access to local religious facilities was reduced to the Temple of only one god."}
  {key: "#access_to_two_local_religious", text:"This house will devolve soon. Its previously excellent religious facilities were reduced to the Temples of only two gods."}
  {key: "#lost_dentist_access", text:"This house will devolve soon, as it has lost Dentist access."}
  {key: "#no_access_to_physician", text:"This house will devolve soon, as it now has woeful health provision. Not only does it lack access to a Mortician, but Physician access is also less than perfect."}
  {key: "#no_access_to_mortuary", text:"This house will devolve soon, as its health provision has been cut. Physician coverage is good, but there is no local access to a Mortuary."}
  {key: "#hard_access_to_physician", text:"This house will devolve soon, as its health provision has been cut. There is local access to a Mortuary, but a Physician's office is hard to find."}
  {key: "#run_out_of_linen", text:"This house will devolve soon, as it has run out of linen and its local Bazaar has at best an erratic supply."}
  {key: "#run_out_of_beer", text:"This house will devolve soon, as it has run out of beer and its local Bazaar has at best an erratic supply."}
  {key: "#cannot_evolve_cause_low_desirability", text:"This dwelling cannot evolve until the desirability of the area improves."}
  {key: "#cannot_evolve_most_primitive_water_source", text:"This house cannot evolve, as it does not have access to even the most primitive water source."}
  {key: "#cannot_evolve_access_to_water_carrier", text:"This house cannot evolve, as it does not have access to a water carrier's services "}
  {key: "#cannot_evolve_no_entertainment", text:"This house cannot evolve, as there is no entertainment to be found in the location."}
  {key: "#cannot_evolve_hardly_any_entertainment", text:"This house cannot evolve, as there is hardly any entertainment to be found in the location."}
  {key: "#cannot_evolve_too_little_entertainment", text:"This house cannot evolve, as there is too little entertainment to be found in the location."}
  {key: "#cannot_evolve_some_entertainment", text:"This house cannot evolve, as there is some entertainment to be found in the location, but not enough."}
  {key: "#cannot_evolve_good_entertainment", text:"This house cannot evolve, as there is good entertainment to be found in the location, but not enough variety."}
  {key: "#cannot_evolve_excellent_entertainment", text:"This house cannot evolve, as there is excellent entertainment to be found in the location, but the venues are too crowded or lack enough variety for the discerning scribal classes."}
  {key: "#cannot_evolve_needs_supply_food", text:"This house cannot evolve, as it needs a supply of food from a local Bazaar."}
  {key: "#cannot_evolve_needs_second_type_food", text:"This house cannot evolve, as it needs a second type of food, supplied from a local Bazaar, to encourage wealthier Egyptians to move in."}
  {key: "#cannot_evolve_needs_third_type_food", text:"This house cannot evolve, as it needs a third type of food, supplied from a local Bazaar, to encourage a higher class of Egyptians to move in."}
  {key: "#cannot_evolve_needs_access_bazaar", text:"This house cannot evolve, as it does not have access to a local Bazaar."}
  {key: "#cannot_evolve_needs_low_access_bazaar", text:"This house cannot evolve. Although it has access to a local Bazaar, the Bazaar itself has trouble getting supplies of food."}
  {key: "#cannot_evolve_needs_basic_education", text:"This house cannot evolve, as it has no basic educational facilities provided by either a Scribal School or a Library."}
  {key: "#cannot_evolve_needs_library_education", text:"This house cannot evolve, as its access to education needs to be improved by access to a Library."}
  {key: "#cannot_evolve_needs_school_education", text:"This house cannot evolve, as its access to education needs to be improved by access to a Scribal School."}
  {key: "#cannot_evolve_needs_academy_education", text:"unused line reporting evolution halted by lack of academy access."}
  {key: "#cannot_evolve_needs_magistrate", text:"This house cannot evolve, as it does not have access to a local magistrate from a Courthouse."}
  {key: "#cannot_evolve_needs_pottery", text:"This house cannot evolve. It needs supplies of pottery provided to it by its local Bazaar before a wealthier class of citizen will move in."}
  {key: "#cannot_evolve_needs_religious", text:"This house cannot evolve, as it has no access to any local religious facilities."}
  {key: "#cannot_evolve_needs_religious_two_gods", text:"This house has access to Temples of a single god only. It will not improve until residents can pay homage to other gods."}
  {key: "#cannot_evolve_needs_religious_three_gods", text:"This house has access to Temples of only two gods. It will not improve until residents can pay homage to other gods."}
  {key: "#cannot_evolve_needs_dentist", text:"This house cannot evolve, as it has no local access to a Dentist."}
  {key: "#cannot_evolve_needs_physician", text:"This house cannot evolve, as it effectively has no health provision. It does not have access to a Physician or a Mortuary."}
  {key: "#cannot_evolve_needs_mortuary_has_physician", text:"This house cannot evolve, as it wants greater health provision. Physician coverage is good, but there is no local access to a Mortuary."}
  {key: "#cannot_evolve_needs_physician_mortuary_has", text:"This house cannot evolve, as it wants greater health provision. There is local access to a Mortuary, but access to a Physician is needed."}
  {key: "#cannot_evolve_needs_linen", text:"This house cannot evolve. It needs supplies of linen provided to it by its local Bazaar before a wealthier class of citizen will move in."}
  {key: "#cannot_evolve_needs_beer", text:"This house cannot evolve. It needs supplies of beer provided to it by its local Bazaar before a wealthier class of citizen will move in."}
  {key: "#cannot_evolve_needs_jewlery", text:"This house cannot evolve. Before a wealthier class of citizen will move in, the local Bazaar must supply this dwelling with luxury goods, like"}
  {key: "#cannot_evolve_needs_second_luxury", text:"In order to evolve, a Bazaar must provide this house with a second type of luxury good, like"}
  {key: "#run_out_of_jewelry", text:"This house will devolve soon. The idle scribes who live here need a Bazaar to provide luxury goods, like"}
  {key: "#run_out_of_second_luxury", text:"This house will devolve soon, as its discerning residents want a second type of luxury good, like"}
  {key: "#trader_from", text:"from"}
  {key: "#trader_capacity", text:"Capacity"}
  {key: "#trader_buys", text:"Buys"}
  {key: "#trader_sells", text:"Sells"}
  {key: "#trader_bought", text:"Bought"}
  {key: "#trader_sold", text:"Sold"}
  {key: "#trader_returning_home", text:"Returning home"}
  {key: "#trader_trading_goods", text:"Trading goods"}
  {key: "#trader_heading_storage", text:"Heading to city Storage Yards"}
  {key: "#trader_nothing_to_trage", text:"Nothing to trade here, just passing through"}
  {key: "#trader_ship_waiting_free_dock", text:"Anchored, waiting for free Dock"}
  {key: "#trader_ship_docking_trading", text:"Docked, buying and selling goods"}
  {key: "#trader_ship_returning_home", text:"Returning home"}
  {key: "#trader_ship_sailing_dock", text:"Sailing to city Docks"}
  {key: "#building_employee", text:"Employee"}
  {key: "#building_employee_needed", text:"needed"}
  {key: "#AD", text:"AD"}
  {key: "#BC", text:"BC"}

  { key: "#trader_city_not_trades", text: "Our long and dangerous trek here was for nothing! This city won't trade." }
  { key: "#trader_buy_for_less_sell_for_more", text: "Buy low, sell high.  That's my motto!" }
  { key: "#trader_its_my_life", text: "It's the trader's life for me!" }
  { key: "#trader_i_ll_be_a_hero", text: "I'll be a hero when I bring these goods back to my home land." }
  { key: "#trader_you_talk_a_fine_bargain", text: "You talk a fine bargain, my friend.  I'll barely make back my costs." }

  { key: "#donkey_cicero_breathe", text: "While I breathe, I hope. Also, while I haul pottery." }
  { key: "#donkey_cicero_books", text: "A room without books is like a body without a soul. A caravan without grain is worse." }
  { key: "#donkey_cicero_garden", text: "If you have a garden and a library, you have everything you need. I have a saddle. Close enough." }
  { key: "#donkey_cicero_gratitude", text: "Gratitude is the parent of all virtues. A carrot would also help." }
  { key: "#donkey_cicero_friendship", text: "Friendship improves happiness and abates misery. So does walking slower than the lead trader." }
  { key: "#donkey_cicero_money", text: "Nothing is so firmly established that money cannot destroy it. Ask my saddle sores." }
  { key: "#donkey_cicero_memory", text: "The life of the dead is placed in the memory of the living. I still remember that oasis." }
  { key: "#donkey_cicero_moderation", text: "Never go to excess, but let moderation be your guide. Especially with cargo weight." }
  { key: "#donkey_cicero_mistakes", text: "Any man can make mistakes, but only an idiot persists in his error. I took a wrong turn once. Once." }
  { key: "#donkey_cicero_history", text: "To be ignorant of what occurred before you were born is to remain always a child. Or a donkey. Wait." }
  { key: "#donkey_cicero_laws", text: "Laws are silent in times of war. Donkeys are not. Hee-haw." }
  { key: "#donkey_cicero_not_alone", text: "We are not born for ourselves alone. Clearly. I was born for this pack." }
  { key: "#donkey_cicero_meta", text: "They call me a beast of burden, yet I quote Cicero. Who is the philosopher now?" }
  { key: "#donkey_cicero_runaway", text: "I flee, therefore I am. Cicero would understand. Probably." }

  { key: "#flotsam_plato_unexamined", text: "The unexamined life is not worth living. The unexamined current is how I got here." }
  { key: "#flotsam_plato_cave", text: "Prisoners in a cave see only shadows. I see the riverbank — upside down." }
  { key: "#flotsam_plato_wise", text: "Wise men speak because they have something to say. Driftwood just floats." }
  { key: "#flotsam_plato_courage", text: "Courage is knowing what not to fear. I do not fear the Nile. I am of the Nile." }
  { key: "#flotsam_plato_knowledge", text: "Knowledge under compulsion obtains no hold. Neither does cargo, apparently." }
  { key: "#flotsam_plato_opinion", text: "Opinion is the medium between knowledge and ignorance. I am the medium between ship and shore." }
  { key: "#flotsam_plato_love", text: "At the touch of love, everyone becomes a poet. At the touch of a reef, everyone becomes flotsam." }
  { key: "#flotsam_plato_justice", text: "Justice first resides in the hearts of citizens. Also: cork helps." }
  { key: "#flotsam_plato_music", text: "Music gives a soul to the universe. The Nile gives me a destination I did not choose." }
  { key: "#flotsam_plato_ignorance", text: "Ignorance is the root and stem of every evil. Also poor caulking." }
  { key: "#flotsam_plato_excess", text: "Excess produces a change in the opposite direction. Ask this barrel." }
  { key: "#flotsam_plato_war", text: "Only the dead have seen the end of war. The rest of us have seen the end of the hull." }
  { key: "#flotsam_plato_meta", text: "They call me debris. I quote Plato. Who is the philosopher now?" }

  { key: "#frog_joke_ribbit", text: "Ribbit. That's all. No wait — also, your house is mine now." }
  { key: "#frog_joke_plague", text: "They call it a plague. I call it a family reunion." }
  { key: "#frog_joke_pad", text: "I asked for a lily pad. They gave me a mudbrick. Close enough." }
  { key: "#frog_joke_pharaoh", text: "Pharaoh says hop to it. Joke's on him — I already hop." }
  { key: "#frog_joke_flies", text: "What do frogs order at the bazaar? Whatever bugs them." }
  { key: "#frog_joke_happy", text: "Why are frogs so happy? They eat whatever bugs them. Twice." }
  { key: "#frog_joke_croak", text: "I came here to croak and chew flies. And I'm all out of flies." }
  { key: "#frog_joke_swarm", text: "One frog is cute. Ten is a meeting. Twenty is policy." }
  { key: "#frog_joke_happiness", text: "City happiness just dropped. You're welcome." }
  { key: "#frog_joke_nile", text: "The Nile rises. So do I. Mostly on your doorstep." }
  { key: "#frog_joke_amphibious", text: "Amphibious means land and water. Your pantry qualifies as both." }
  { key: "#frog_joke_meta", text: "I'm a biblical omen with standup material. Ribbit." }

  {key: "#dwellers_palace_are_pinnacle", group:127, id:100}
  {key: "#house_upgrade_inprogress", group:127, id:101}
  {key: "#house_nearby_building", group:127, id:102}
  {key: "#having_detrimental_effect", group:127, id:103}
  {key: "#house_upgrade_nospace", group:127, id:104}
  {key: "#TR_CONFIG_HEADER_LANGUAGES", lang:"en", text: "Game language"}

  { key: "#hunter_ostrich_good_city", lang:"en", text: "I like it here, but there is always room for improvement."}

  { key: "#immigrant_im_new_here", text: "I'm new here.  I wonder what the city will offer to a person like me." }
  { key: "#immigrant_heard_there_is_a_job_here", text: "I heard there is a job here for anyone who wants one." }
  { key: "#immigrant_city_has_plenty_of_food", text: "People say that this city has plenty of food to go around." }
  { key: "#immigrant_disease_risk", text: "Sickness in the streets? I hoped this city would be healthier." }
  { key: "#immigrant_city_have_no_army", text: "No forts? I left danger behind — or so I thought." }
  { key: "#immigrant_need_workers", text: "So many empty workshops. Good — that means work for me." }
  { key: "#immigrant_gods_are_angry", text: "Even the gods seem restless. Bad omen for a newcomer." }
  { key: "#immigrant_city_is_bad", text: "Pharaoh's favour feels thin. Did I come to the wrong city?" }
  { key: "#immigrant_much_unemployment", text: "Crowds of idle folk. Will there still be a place for me?" }
  { key: "#immigrant_low_entertainment", text: "No festivals for ages. A dull welcome for new arrivals." }
  { key: "#immigrant_city_is_good", text: "This looks like a fine place to start anew!" }
  { key: "#immigrant_city_is_amazing", text: "What a city! I am glad I made the journey." }

  { key: "#emigrant_no_job_in_city", text: "I can't find a job here. I will look elsewhere." }
  { key: "#emigrant_no_food_in_city", text: "There's not enough food for me to eat. I'm moving out of this desert!" }
  { key: "#emigrant_tax_too_high", text: "Taxes are too high here. I'm surprised I wasn't taxed for leaving." }
  { key: "#emigrant_salary_too_low", text: "I can't live on what they pay me here." }
  { key: "#emigrant_no_house_for_me", text: "Houses I've seen are overstuffed with people. I can't stay here without a place to live." }
  { key: "#emigrant_disease_risk", text: "This place reeks of sickness. I'm not waiting around for plague." }
  { key: "#emigrant_city_have_no_army", text: "No forts? One raid and there'd be nothing left of us. I'm gone." }
  { key: "#emigrant_need_workers", text: "They cry for workers, yet there's no work for me. Time to leave." }
  { key: "#emigrant_gods_are_angry", text: "The gods look furious. I'd rather pray somewhere safer." }
  { key: "#emigrant_city_is_bad", text: "This city's name is mud. I won't be buried with its reputation." }
  { key: "#emigrant_low_entertainment", text: "No festivals for ages. Even the road out of town feels livelier." }
  { key: "#emigrant_city_is_good", text: "Nice enough city — for someone else. My cart is packed." }
  { key: "#emigrant_city_is_amazing", text: "Amazing city, they say. Still not enough to keep me here." }

  { key: "#recruiter_disease_in_city", text: "I see sick people everywhere. A plague could break out!" }
  { key: "#recruiter_no_food_in_city", text: "I'm starving. I'd rather be looking for food than for workers. " }
  { key: "#recruiter_city_not_safety", text: "City defenses are so weak, I could soon be filling jobs with foreigners instead of Egyptians." }
  { key: "#recruiter_need_workers", text: "Without workers available, my job is impossible." }
  { key: "#recruiter_gods_are_angry", text: "I hope the gods don't unleash their fury. We need to pay more attention to them." }
  { key: "#recruiter_enemies_attack", text: "Enemies could attack at any time. Our reputation is low, and no one respects us." }
  { key: "#recruiter_i_looking_for_the_workers", text: "With so many able people out of work, my job ought to be easy." }
  { key: "#recruiter_boring", text: "It's boring here. I wish I could hire more entertainers." }
  { key: "#recruiter_living_here", text: "I don't mind living here. Things could certainly be worse." }
  { key: "#recruiter_city_is_amazing", text: "This city is the best!" }
  { key: "#recruiter_i_want_to_leave_city", text: "I'm the most popular person in the city. A lot of people need jobs." }
  { key: "#recruiter_much_unemployments", text: "My list of job openings is huge, and I can't find any workers to fill the posts." }
  { key: "#recruiter_no_jobs", text: "No jobs for them, no workers for me. Something's broken here." }
  { key: "#recruiter_no_some_workers", text: "I'm still looking for a few more workers to fill the posts." }
  { key: "#recruiter_need_more_workers", text: "We need many more workers. My list keeps growing." }

  { key: "#barge_have_no_place_for_dock", text: "I wonder if this city has any sights I could see while they unload my ship." }
  { key: "#barge_docked_wait_for_dockpushers", text: "We're waiting for some cargo to be delivered to our ship." }
  { key: "#barge_city_not_trades", text: "I don't know why we came. This city never trades, and the shore leave is boring." }
  { key: "#barge_i_like_to_trage", text: "I love the art of the deal! I can't wait to trade my supplies." }
  { key: "#barge_amazing_trades", text: "What a bountiful journey!" }

  { key: "#dancer_i_like_festivals", text: "Many people have taken ill in the city. I hope I don't catch anything!" }
  { key: "#dancer_desease_can_start_at_any_moment", text: "I can't prance and leap very well without enough food!" }
  { key: "#dancer_no_food_in_city", text: "Invaders would have little trouble taking over our city. Nothing defends it." }
  { key: "#dancer_city_not_safety_workers_leaving", text: "Another dance partner lost to the worker shortage! I hate dancing alone." }
  { key: "#dancer_need_workers", text: "We should do more to appease the gods - and quickly!" }
  { key: "#dancer_gods_are_angry", text: "This city's reputation is worse than a juggler's! I hope we aren't attacked." }
  { key: "#dancer_city_is_bad", text: "If I weren't so light on my feet, I would trip over all these jobless people!" }
  { key: "#dancer_much_unemployments", text: "(Yawn) I need to be entertained!" }
  { key: "#dancer_salary_too_low", text: "This city is just about as good as any other city, I guess." }
  { key: "#dancer_city_is_good", text: "This city is fantastic!" }
  { key: "#dancer_city_is_amazing", text: "These festival crowds are so enthusiastic, they make me want to leap higher." }

  { key: "#homeless_i_was_kicked_out_of_my_home", text: "I've been kicked out of my home, and through no fault of my own." }
  { key: "#homeless_i_cant_find_a_place_to_live", text: "I can't find a place to live!" }
  { key: "#homeless_no_job_in_city", text: "No work and no roof. This city has nothing for me." }
  { key: "#homeless_no_food_in_city", text: "I'm starving and homeless. I can't stay here." }
  { key: "#homeless_tax_too_high", text: "Taxes took my house. Now they want what's left of my dignity." }
  { key: "#homeless_salary_too_low", text: "Wages here won't even buy me a corner to sleep in." }
  { key: "#homeless_found_new_house", text: "A house with room! Maybe my luck is turning." }
  { key: "#homeless_no_house_for_me", text: "There's nowhere left for me in this city. I'm leaving." }
  { key: "#homeless_need_workers", text: "They need workers, yet I sleep in the street. Make it make sense." }
  { key: "#homeless_city_is_bad", text: "Pharaoh's favour is ash. No wonder I lost my home." }
  { key: "#homeless_gods_are_angry", text: "The gods are angry. First the temples suffer — then people like me." }
  { key: "#homeless_city_bad_reputation", text: "This city's reputation is as empty as my bedroll." }
  { key: "#homeless_city_is_good", text: "The city seems fine for others. I just need a door that opens for me." }

  { key: "#buyer_goto_store", text: "I'm off to the granary and storage yard. Wish me strong legs!" }
  { key: "#buyer_back_to_market", text: "Back to the bazaar with a full load. Don't dawdle, boys!" }
  { key: "#buyer_city_has_low_health", text: "People are sick — and they still expect fresh food on their tables." }
  { key: "#buyer_no_food_in_city", text: "Empty granaries! How am I supposed to fill these baskets?" }
  { key: "#buyer_city_have_no_army", text: "No forts? Raiders could snatch every basket on the road." }
  { key: "#buyer_much_unemployments", text: "So many idle hands, yet nobody helps me haul the goods." }
  { key: "#buyer_gods_are_angry", text: "The gods look angry. Even the bazaar can't bargain with them." }
  { key: "#buyer_city_is_bad_reputation", text: "This city's reputation is so low, traders won't risk their carts here." }
  { key: "#buyer_too_much_unemployments", text: "Unemployment is high. Hungry people make poor customers." }
  { key: "#buyer_low_entertainment", text: "No festival for ages. A little music would make these trips shorter." }
  { key: "#buyer_city_is_good", text: "This city is fine — short roads and full shelves." }
  { key: "#buyer_city_is_amazing", text: "Best city for a bazaar buyer! Everything I need is just around the corner." }

  { key: "#marketboy_these_baskets_are_too_heavy", text: "These baskets are too heavy for a little kid like me!" }
  { key: "#marketboy_bossy_lady_makes_me_carry_goods", text: "That bossy lady makes me carry goods all day!" }
  { key: "#marketboy_one_day_ill_run_the_bazaar", text: "Maybe I just carry baskets now, but one day I'll run the Bazaar." }
  { key: "#marketboy_runaway", text: "She left me behind! Fine — I'm taking these baskets home myself." }
  { key: "#marketboy_disease_risk", text: "Everyone's coughing. Can I put the baskets down and wash my hands?" }
  { key: "#marketboy_no_food_in_city", text: "Empty granaries? Then why am I hauling food all over town?" }
  { key: "#marketboy_city_have_no_army", text: "No forts? If raiders come, they'll snatch my baskets first!" }
  { key: "#marketboy_need_workers", text: "The bazaar needs more hands. Mine are already full!" }
  { key: "#marketboy_gods_are_angry", text: "The gods look angry. Maybe they don't like bruised fruit either." }
  { key: "#marketboy_city_is_bad", text: "This city feels mean. Even the dogs bark at my baskets." }
  { key: "#marketboy_much_unemployment", text: "So many idle people — and nobody offers to help carry!" }
  { key: "#marketboy_low_entertainment", text: "No festivals for ages. At least a parade would make this walk shorter." }
  { key: "#marketboy_city_is_good", text: "This city's alright. Short roads and a buyer who knows the way." }
  { key: "#marketboy_city_is_amazing", text: "Best city to run baskets in! Someday I'll own the stall." }

  { key: "#engineer_extreme_damage_level", text: "A lot of people are in much worse condition than the buildings. I hope things don't get worse." }
  { key: "#engineer_i_am_works", text: "These walls won't collapse on my watch." }
  { key: "#engineer_no_food_in_city", text: "Starvation might not affect the strength of these buildings, but it sure affects mine!" }
  { key: "#engineer_city_not_safety", text: "How are we to defend ourselves? The city's defenses are laughable." }
  { key: "#engineer_high_damage_level", text: "Why does it matter if these buildings collapse? No workers are in them anyway." }
  { key: "#engineer_gods_are_angry", text: "If the gods are angry, not even the best architect can fix the damage they cause." }
  { key: "#engineer_city_has_bad_reputation", text: "Our city's reputation is so low, I fear our enemies will attack." }
  { key: "#engineer_need_more_workers", text: "By my estimation, a lot of people are out of work." }
  { key: "#engineer_low_entertainment", text: "Ho hum. Even architects like a little fun every now and then." }
  { key: "#engineer_city_is_bad", text: "Life here could be a lot worse." }
  { key: "#engineer_life_here_could_be_worse", text: "Life here could be a lot worse." }
  { key: "#engineer_city_is_good", text: "This city has everything an architect's heart could desire!" }
  { key: "#engineer_so_many_places_in_poor_condition", text: "There are so many places in poor condition, I can barely keep up." }
  { key: "#engineer_city_is_amazing", text: "I hope I'm credited for the great condition of this city." }

  { key: "#brick_bricklaying_time_at_monument", text: "It's bricklaying time at the monument!" }
  { key: "#brick_monument_will_be_strong", text: "This monument will be strong!" }
  { key: "#brick_waiting_for_bricks", text: "Still waiting on those bricks. Peasants, hurry up!" }
  { key: "#brick_looking_for_spot", text: "Looking for the next stretch of wall to raise." }
  { key: "#brick_work_statue", text: "A little mortar and this statue will look proud again." }
  { key: "#brick_return_to_guild", text: "Back to the guild. My arms could use a rest." }
  { key: "#brick_leaving_site", text: "Nothing more to do here — clearing off the site." }
  { key: "#brick_disease_risk", text: "This place smells of sickness. Hard to lay bricks when your hands shake." }
  { key: "#brick_no_food_in_city", text: "Empty granaries? A hungry bricklayer lays crooked walls." }
  { key: "#brick_city_have_no_army", text: "No forts? One raid and this monument is rubble before it's finished." }
  { key: "#brick_gods_are_angry", text: "The gods look angry. Even mudbricks crack under their gaze." }
  { key: "#brick_low_entertainment", text: "No festivals for ages. Even bricklayers need a day off the scaffold." }
  { key: "#brick_city_is_good", text: "This city is solid! Good foundations for great monuments." }
  { key: "#brick_city_is_amazing", text: "Best city I've built for. These walls will stand forever!" }

  { key: "#carpenter_work_my_tools_need_for_monument", text: "My tools are needed at the monument!" }
  { key: "#carpenter_this_monument_will_be_short", text: "This monument won't take long — the timber's ready." }
  { key: "#carpenter_work_wall", text: "Scaffolding first. Then the real work begins up high." }
  { key: "#carpenter_looking_for_spot", text: "Looking for the next beam that needs setting." }
  { key: "#carpenter_return_to_guild", text: "Back to the guild. Sawdust in my hair again." }
  { key: "#carpenter_work_garden", text: "A little joinery and this garden will look proper." }
  { key: "#carpenter_disease_risk", text: "This place smells of sickness. Hard to hold a chisel with shaky hands." }
  { key: "#carpenter_no_food_in_city", text: "Empty granaries? A hungry carpenter cuts crooked timber." }
  { key: "#carpenter_city_have_no_army", text: "No forts? One raid and this scaffolding is firewood." }
  { key: "#carpenter_gods_are_angry", text: "The gods look angry. Even good cedar warps under their gaze." }
  { key: "#carpenter_low_entertainment", text: "No festivals for ages. Even carpenters need a day off the scaffold." }
  { key: "#carpenter_city_is_good", text: "This city is solid! Good timber work deserves good foundations." }
  { key: "#carpenter_city_is_amazing", text: "Best city I've built for. These beams will hold forever!" }

  { key: "#fireman_desease_can_start_at_any_moment", text: "I hope a plague doesn't break out. Plagues can spread like wildfire." }
  { key: "#fireman_no_food_in_city", text: "Even when fires are burning, all I can think about is how hungry I am." }
  { key: "#fireman_city_not_safety_workers_leaving", text: "If our enemies invade, the whole city could go up in flames." }
  { key: "#fireman_need_workers", text: "I fear that some of these half-empty buildings could catch fire. I wish there were more workers." }
  { key: "#fireman_gods_are_angry", text: "The gods' fiery wrath will come down on us if we don't pay more respect." }
  { key: "#fireman_hight_fire_level", text: "I wouldn't dream of letting my reputation sink so low. Our city's bad reputation is inviting attack." }
  { key: "#fireman_need_more_workers", text: "I've had more people volunteer for the fire department. These people need jobs." }
  { key: "#fireman_low_entertainment", text: "Firefighting is hard work, and I'd love to cool off with a good show.  There's not enough of that here." }
  { key: "#fireman_gods_are_pleasures", text: "I'm satisfied with this city." }
  { key: "#fireman_city_is_amazing", text: "This city is cool." }
  { key: "#fireman_fighting_fire", text: "I can't talk now.  I'm busy dousing this fire." }
  { key: "#fireman_going_to_fire", text: "This fire could burn the whole city down if I don't act fast!" }
  { key: "#fireman_fighting_fire_also", text: "Ooh, that's hot!" }

  { key: "#cartpusher_have_no_place_for_goods", text: "I'm not taking these supplies any further until someone's available to unload them."}
  { key: "#cartpusher_i_have_time_for_rest", text: "No one can accept these goods! That's okay, I can use the rest."}
  { key: "#cartpusher_road_too_long", text: "I have to go clear across the city with these goods. It'll take all day!"}
  { key: "#cartpusher_i_have_no_destination", text: "We're doing more than our share of work.  We need more help."}
  { key: "#cartpusher_back_to_home", text: "I'll wait here until some space for this stuff opens up."}
  { key: "#cartpusher_delivering_items", text: "Am I there yet?  I can't haul these goods much further."}
  { key: "#cartpusher_disease_risk", text: "This place smells of sickness. Hard to push a cart when you feel feverish." }
  { key: "#cartpusher_no_food_in_city", text: "Empty granaries? Then what am I hauling all this for?" }
  { key: "#cartpusher_city_have_no_army", text: "No forts? One raid and my cart is spoils of war." }
  { key: "#cartpusher_gods_are_angry", text: "The gods look angry. Even the wheels squeak like an omen." }
  { key: "#cartpusher_low_entertainment", text: "No festivals for ages. A cartpusher's back needs a holiday too." }
  { key: "#cartpusher_city_is_good", text: "This city is solid! Short roads and full warehouses." }
  { key: "#cartpusher_city_is_amazing", text: "Best city I've hauled for. These loads practically roll themselves!" }

  { key: "#docker_need_more_help", text: "We're doing more than our share of work. We need more help." }
  { key: "#docker_wait_until_space_opens_up", text: "I'll wait here until some space for this stuff opens up." }
  { key: "#docker_cant_haul_goods_much_farther", text: "Am I there yet? I can't haul these goods much farther." }
  { key: "#docker_disease_risk", text: "This dock smells of sickness. Hard to haul cargo when the air is foul." }
  { key: "#docker_no_food_in_city", text: "Empty granaries? Ships come in hungry, and so do we." }
  { key: "#docker_city_have_no_army", text: "No forts? One raid and this harbor is loot." }
  { key: "#docker_gods_are_angry", text: "The gods look angry. Even the river seems to pull the wrong way." }
  { key: "#docker_low_entertainment", text: "No festivals for ages. Dockers need a shore leave too." }
  { key: "#docker_city_is_good", text: "This harbor runs smooth! Short hauls and full warehouses." }
  { key: "#docker_city_is_amazing", text: "Best port I've worked. These crates practically walk ashore!" }

  { key: "#enemy_chariot_attacking", text: "Forward! Crush them under the wheels!" }
  { key: "#enemy_chariot_marching", text: "The dust of our wheels will choke this city." }
  { key: "#enemy_chariot_waiting", text: "Hold the line. The charge comes soon." }
  { key: "#enemy_chariot_leaving", text: "Fall back! Live to ride again." }
  { key: "#enemy_chariot_city_will_fall", text: "Your walls won't stop chariots." }
  { key: "#enemy_chariot_no_match", text: "Infantry is no match for us!" }
  { key: "#enemy_chariot_for_glory", text: "For glory and plunder!" }

  { key: "#enemy_archer_shooting", text: "Loose! Fill the sky with arrows!" }
  { key: "#enemy_archer_marching", text: "March on. Their walls won't stop our shafts." }
  { key: "#enemy_archer_waiting", text: "Hold. Draw when the signal comes." }
  { key: "#enemy_archer_leaving", text: "Fall back! We'll rain death another day." }
  { key: "#enemy_archer_city_will_fall", text: "This city will fall under our arrows." }
  { key: "#enemy_archer_arrows_ready", text: "Bows ready! None will escape." }
  { key: "#enemy_archer_for_glory", text: "For glory and plunder!" }

  { key: "#enemy_sword_attacking", text: "Steel and blood! Cut them down!" }
  { key: "#enemy_sword_marching", text: "Keep moving. Their city will burn by nightfall." }
  { key: "#enemy_sword_waiting", text: "Hold. When the signal comes, we strike." }
  { key: "#enemy_sword_leaving", text: "Fall back! We return with more blades." }
  { key: "#enemy_sword_no_army", text: "No forts? This city is already ours." }
  { key: "#enemy_sword_no_food", text: "They're starving. Soft targets make easy plunder." }
  { key: "#enemy_sword_disease", text: "Their streets reek of sickness. Even easier." }
  { key: "#enemy_sword_need_workers", text: "They can't even man their workshops. Pathetic." }
  { key: "#enemy_sword_gods_angry", text: "Their gods have turned away. So will we — after we take the gold." }
  { key: "#enemy_sword_city_is_bad", text: "Pharaoh's favour is ash. No one will mourn this place." }
  { key: "#enemy_sword_low_entertainment", text: "No festivals, no spirit. They'll break at the first charge." }
  { key: "#enemy_sword_city_is_good", text: "A tidy city. Shame we're here to wreck it." }
  { key: "#enemy_sword_city_is_amazing", text: "So prosperous. The spoils will be magnificent." }
  { key: "#enemy_sword_for_glory", text: "For glory and the sword!" }

  { key: "#enemy_spearman_shooting", text: "Throw! Let the spears find their mark!" }
  { key: "#enemy_spearman_marching", text: "Advance. Our spears will thin their ranks." }
  { key: "#enemy_spearman_waiting", text: "Hold. Ready the next cast." }
  { key: "#enemy_spearman_leaving", text: "Fall back! Keep the spears for another day." }
  { key: "#enemy_spearman_city_will_fall", text: "This city will fall under our spears." }
  { key: "#enemy_spearman_spears_ready", text: "Spears ready! None will stand." }
  { key: "#enemy_spearman_for_glory", text: "For glory and the spear!" }

  { key: "#enemy_archer_shooting", text: "Loose! Fill the sky with arrows!" }
  { key: "#enemy_archer_marching", text: "Bows ready. Their streets will run red." }
  { key: "#enemy_archer_waiting", text: "Hold. Wait for the range." }
  { key: "#enemy_archer_leaving", text: "Fall back! Save the shafts for another day." }
  { key: "#enemy_archer_city_will_fall", text: "Your walls are nothing to a rain of arrows." }
  { key: "#enemy_archer_arrows_ready", text: "Nocked and ready. Who dies first?" }
  { key: "#enemy_archer_for_glory", text: "For glory — and a clean shot!" }

  { key: "#enemy_transport_created", text: "Cast off! Their coast is ours to take." }
  { key: "#enemy_transport_sailing", text: "Steady the oars. Landfall comes soon." }
  { key: "#enemy_transport_disembarking", text: "Onto the shore! Empty the hold of steel!" }
  { key: "#enemy_transport_idle", text: "Hull waiting. Troops ready for the beach." }
  { key: "#enemy_transport_no_army", text: "No warships of theirs? We own these waters." }
  { key: "#enemy_transport_no_food", text: "A hungry city. Our landing will be easy." }
  { key: "#enemy_transport_disease", text: "Sickness on their docks. Soft prey ashore." }
  { key: "#enemy_transport_need_workers", text: "They can't even man the yards. Pathetic harbor." }
  { key: "#enemy_transport_gods_angry", text: "Their gods abandon them. The tide favors us." }
  { key: "#enemy_transport_city_is_bad", text: "Pharaoh's favour is ash. No fleet will save them." }
  { key: "#enemy_transport_low_entertainment", text: "No festivals, no spirit. They'll break at the beach." }
  { key: "#enemy_transport_city_is_good", text: "A fine port. Shame we're here to seize it." }
  { key: "#enemy_transport_city_is_amazing", text: "Wealthy quays. The plunder will fill our holds." }
  { key: "#enemy_transport_for_glory", text: "For glory — and a beachhead!" }

  { key: "#enemy_warship_created", text: "Raise the sails! Their harbor is ours." }
  { key: "#enemy_warship_idle", text: "Hold position. Watch for their fleet." }
  { key: "#enemy_warship_pursuing", text: "Chase them down! No ship escapes." }
  { key: "#enemy_warship_attacking", text: "Fire! Ram and sink them!" }
  { key: "#enemy_warship_no_army", text: "No forts on shore? Their docks are defenseless." }
  { key: "#enemy_warship_no_food", text: "They're starving. Soft plunder awaits." }
  { key: "#enemy_warship_disease", text: "Plague in their city. Easy prey." }
  { key: "#enemy_warship_need_workers", text: "Labor shortages. Their walls will crumble." }
  { key: "#enemy_warship_gods_angry", text: "Even their gods have turned away." }
  { key: "#enemy_warship_city_is_bad", text: "A weak city. Perfect for a raid." }
  { key: "#enemy_warship_low_entertainment", text: "No festivals. Morale is broken already." }
  { key: "#enemy_warship_city_is_good", text: "Wealthy docks. Rich cargo ahead." }
  { key: "#enemy_warship_city_is_amazing", text: "Such prosperity. The spoils will be magnificent." }
  { key: "#enemy_warship_for_glory", text: "For glory and the sea!" }

  { key: "#ferry_landing_ok", text: "This Ferry Landing is linked across the water and staffed. Walkers can cross." }
  { key: "#ferry_boat_ready", text: "Ready at the landing. Who's crossing?" }
  { key: "#ferry_boat_going", text: "Cast off! Next shore ahead." }
  { key: "#ferry_boat_at_destination", text: "We've arrived. Step carefully onto the dock." }
  { key: "#ferry_boat_returning", text: "Heading back. Keep clear of the current." }
  { key: "#ferry_boat_waiting", text: "Waiting for a destination ferry across the water." }
  { key: "#ferry_boat_disease_risk", text: "This crossing smells of sickness. Hard to pole when the air is foul." }
  { key: "#ferry_boat_no_food_in_city", text: "Empty granaries? Hungry passengers still want across." }
  { key: "#ferry_boat_city_have_no_army", text: "No forts? One raid and this ferry is loot." }
  { key: "#ferry_boat_gods_are_angry", text: "The gods look angry. Even the current pulls the wrong way." }
  { key: "#ferry_boat_low_entertainment", text: "No festivals for ages. Ferrymen need a shore leave too." }
  { key: "#ferry_boat_city_is_good", text: "This crossing runs smooth! Short trips and full landings." }
  { key: "#ferry_boat_city_is_amazing", text: "Best ferry I've worked. These landings practically greet you!" }

  { key: "#governor_city_left_much_nobles", text: "Too many nobles are leaving this city!" }
  { key: "#governor_festival_was_near", text: "Ah, that festival was splendid! Still warm in the streets." }
  { key: "#governor_disease_risk", text: "Sickness in the streets. A governor's city should not smell of fever." }
  { key: "#governor_no_food_in_city", text: "Empty granaries? Nobles will not stay where bread runs short." }
  { key: "#governor_city_have_no_army", text: "No forts? One raid and this palace is loot." }
  { key: "#governor_gods_are_angry", text: "The gods look angry. Even the court whispers of ill omens." }
  { key: "#governor_low_entertainment", text: "No festivals for ages. Even governors need diversion." }
  { key: "#governor_city_is_good", text: "A solid city! Order in the streets and coin in the coffers." }
  { key: "#governor_city_is_amazing", text: "Finest city I've governed. Pharaoh himself would be proud!" }

  { key: "#fishing_boat_ready", text: "Boat ready at the wharf. Crew waiting for the tide." }
  { key: "#fishing_boat_going_to_fish", text: "Sailing out to the fishing grounds." }
  { key: "#fishing_boat_fishing", text: "Hauling in fish. Keep the nets steady!" }
  { key: "#fishing_boat_going_to_wharf", text: "Heading back to the wharf with empty holds." }
  { key: "#fishing_boat_at_wharf", text: "Tied up at the wharf. Restocking for another trip." }
  { key: "#fishing_boat_returning_with_fish", text: "Sailing back with a full catch!" }
  { key: "#fishing_boat_looking_for_spot", text: "Looking for a fishing spot. These waters are tricky." }
  { key: "#fishing_boat_disease_risk", text: "The harbor reeks of sickness. Hard to fish when the crew is weak." }
  { key: "#fishing_boat_no_food_in_city", text: "City granaries empty? Good — they'll want our catch." }
  { key: "#fishing_boat_city_have_no_army", text: "No forts? Raiders could seize every boat on this shore." }
  { key: "#fishing_boat_need_workers", text: "Wharves need hands. A boat alone can't feed the city." }
  { key: "#fishing_boat_gods_are_angry", text: "The gods are angry. Even the fish avoid our nets." }
  { key: "#fishing_boat_city_is_bad", text: "Pharaoh's favour is ash. No fleet will mourn this place." }
  { key: "#fishing_boat_much_unemployment", text: "Idle folk ashore, and still not enough crews for the boats." }
  { key: "#fishing_boat_low_entertainment", text: "No festivals for ages. Fishermen need a shore leave too." }
  { key: "#fishing_boat_city_is_good", text: "Fine waters and a busy wharf. Not a bad berth." }
  { key: "#fishing_boat_city_is_amazing", text: "Best fishing I've known. Nets fill before noon!" }

  { key: "#funeral_walker_ready", text: "The procession is ready. We walk for the honoured dead." }
  { key: "#funeral_walker_going_to_tomb", text: "To the tomb. Keep the path clear and the lamps steady." }
  { key: "#funeral_walker_arrived", text: "We have arrived. May the tomb receive them in peace." }
  { key: "#funeral_walker_lost_path", text: "The road failed us. We must try the way again." }
  { key: "#funeral_walker_disease_risk", text: "Sickness walks the streets. Even a funeral feels crowded." }
  { key: "#funeral_walker_no_food_in_city", text: "Empty granaries, and still we bury. The living grow thin." }
  { key: "#funeral_walker_city_have_no_army", text: "No forts? Raiders could desecrate every tomb we tend." }
  { key: "#funeral_walker_need_workers", text: "Too few hands. Processions wait while monuments stand unfinished." }
  { key: "#funeral_walker_gods_are_angry", text: "The gods are angry. What burial can soothe them now?" }
  { key: "#funeral_walker_city_is_bad", text: "Pharaoh's favour is ash. Even tombs feel abandoned." }
  { key: "#funeral_walker_much_unemployment", text: "Idle folk ashore, yet few will walk the funeral road." }
  { key: "#funeral_walker_low_entertainment", text: "No festivals for ages. Mourning fills every plaza." }
  { key: "#funeral_walker_city_is_good", text: "A fine city for the living — and a proper rest for the dead." }
  { key: "#funeral_walker_city_is_amazing", text: "Such splendour! Even the tombs gleam with honour." }

  { key: "#malaria_problem", text: "(Not used)" }
  { key: "#malaria_not_a_problem", text: "Malaria doesn't seem to be a problem here." }
  { key: "#malaria_outbreak_could_strike", text: "An outbreak of malaria could strike if something isn't done." }

  { key: "#herbalist_no_food_in_city", text: "Empty granaries? Hard to heal when the city starves." }
  { key: "#herbalist_city_have_no_army", text: "No forts? One raid and my herbs are ash." }
  { key: "#herbalist_gods_are_angry", text: "The gods look angry. Even good remedies fail under their gaze." }
  { key: "#herbalist_low_entertainment", text: "No festivals for ages. Even herbalists need a day off the rounds." }
  { key: "#herbalist_city_is_good", text: "This city is healthy enough! Short walks and strong houses." }
  { key: "#herbalist_city_is_amazing", text: "Best city I've tended. These streets almost heal themselves!" }

  { key: "#policeman_desease_can_start_at_any_moment", text: "With so many people so weak and sickly, I fear for the future." }
  { key: "#policeman_no_food_in_city", text: "I haven't eaten in so long, even I'm considering stealing food!" }
  { key: "#policeman_city_not_safety", text: "If invaders do come, it looks like it will be up to me to defend the city." }
  { key: "#policeman_need_workers", text: "If I didn't enjoy the danger of police work, I'd quickly take one of the many available jobs." }
  { key: "#policeman_gods_are_angry", text: "If I were running things, I'd pay more attention to the gods." }
  { key: "#policeman_no_army", text: "I've heard our city is an easy mark for invaders. We have a bad reputation." }
  { key: "#policeman_much_unemployments", text: "I don't like to see this many jobless loiterers. I can't walk my beat without tripping over them!" }
  { key: "#policeman_low_entertainment", text: "This city is dull. I can't find any good shows to see." }
  { key: "#policeman_city_is_good", text: "This city isn't perfect, but then what city is?" }
  { key: "#policeman_city_is_amazing", text: "I've never felt safer walking a beat. This city is amazing!" }
  { key: "#policeman_very_low_crime_level", text: "If only the Bazaar carried donuts, this city would be perfect." }
  { key: "#policeman_low_crime_level", text: "Everybody's friendly here. No one is reporting any crimes." }
  { key: "#policeman_usual_crime_level", text: "A few crimes here, a few crimes there, but nothing out of the ordinary." }
  { key: "#policeman_need_more_workers", text: "Even I don't like to walk in this part of town!" }
  { key: "#policeman_iam_too_busy_that_talk", text: "I'm really too busy to talk right now - ask me again later." }
  { key: "#policeman_i_hope_my_work_is_need", text: "I'll do my part to make sure this city is safe!" }
  { key: "#policeman_no_army_2", text: "Fighting invaders wasn't in my job description!" }
  { key: "#policeman_enemies_are_coming_2", text: "These rascals aren't taking over the city on my watch!" }
  { key: "#policeman_enemies_are_coming", text: "The enemy could soon win if I don't get some help! " }

  { key: "#hunter_ostrich_investigate", text: "Tracks in the sand... an ostrich was here not long ago." }
  { key: "#hunter_ostrich_chase", text: "There it goes! Those legs are fast, but my arrows are faster." }
  { key: "#hunter_ostrich_hunting", text: "Ostriches are nearly invisible when they put their heads in the sand." }
  { key: "#hunter_ostrich_back", text: "Now, those are some BIG drumsticks!" }
  { key: "#hunter_ostrich_reroute_packed", text: "Heavy load, wrong path. I'll find another way back." }
  { key: "#hunter_ostrich_look_packed", text: "Need a clear trail to the lodge with this bird on my back." }
  { key: "#hunter_ostrich_unloading", text: "Fresh game for the lodge. Smells better than barley already." }
  { key: "#hunter_ostrich_disease_risk", text: "This place smells like sickness. Bad hunting weather." }
  { key: "#hunter_ostrich_no_food_in_city", text: "Empty granaries? Then I had better bring back a big bird." }
  { key: "#hunter_ostrich_city_have_no_army", text: "No forts? One crocodile raid and this city is dinner." }
  { key: "#hunter_ostrich_need_workers", text: "We need more hands. I can't fill every pot alone." }
  { key: "#hunter_ostrich_gods_are_angry", text: "The gods look angry. Even the ostriches sense it." }
  { key: "#hunter_ostrich_city_is_bad", text: "Pharaoh is not pleased with us. That never ends well." }
  { key: "#hunter_ostrich_much_unemployment", text: "Too many idle people. At least hunting still feeds someone." }
  { key: "#hunter_ostrich_low_entertainment", text: "No festivals for ages. A feast of ostrich would cheer everyone up." }
  { key: "#hunter_ostrich_city_is_good", text: "This city is fantastic!" }
  { key: "#hunter_ostrich_city_is_amazing", text: "Best city I've hunted for. Keep it that way!" }

  { key: "#hunter_antelope_investigate", text: "Hoofprints in the dust... an antelope passed this way." }
  { key: "#hunter_antelope_chase", text: "There it bounds! Fast as the wind, but my javelin is faster." }
  { key: "#hunter_antelope_hunting", text: "Antelopes are no match for us! Those horns won't save them." }
  { key: "#hunter_antelope_back", text: "There will be steaks for everyone tonight." }
  { key: "#hunter_antelope_reroute_packed", text: "Heavy carcass, wrong trail. I'll find another way to the lodge." }
  { key: "#hunter_antelope_look_packed", text: "Need a clear path home with this antelope on my shoulders." }
  { key: "#hunter_antelope_unloading", text: "Fresh antelope for the lodge. The cooks will be pleased." }
  { key: "#hunter_antelope_disease_risk", text: "This place smells like sickness. Even the herds stay away." }
  { key: "#hunter_antelope_no_food_in_city", text: "Empty granaries? Then I had better bring back a fat antelope." }
  { key: "#hunter_antelope_city_have_no_army", text: "No forts? One raid and this city is as doomed as a cornered gazelle." }
  { key: "#hunter_antelope_need_workers", text: "We need more hands. I can't fill every pot with game alone." }
  { key: "#hunter_antelope_gods_are_angry", text: "The gods look angry. The herds are restless too." }
  { key: "#hunter_antelope_city_is_bad", text: "Pharaoh is not pleased with us. That never ends well." }
  { key: "#hunter_antelope_much_unemployment", text: "Too many idle people. At least hunting still feeds someone." }
  { key: "#hunter_antelope_low_entertainment", text: "No festivals for ages. A feast of antelope would cheer everyone up." }
  { key: "#hunter_antelope_city_is_good", text: "This city is good! Fine hunting grounds nearby." }
  { key: "#hunter_antelope_city_is_amazing", text: "Best city I've hunted for. The antelope practically leap into the pot!" }

  { key: "#hunter_birds_investigate", text: "Feathers in the reeds... a flock was feeding here." }
  { key: "#hunter_birds_chase", text: "Up they go! My arrows will bring a few down." }
  { key: "#hunter_birds_hunting", text: "These birds are wily!" }
  { key: "#hunter_birds_back", text: "These birds are ready for roasting!" }
  { key: "#hunter_birds_reroute_packed", text: "Heavy net of birds, wrong path. I'll find another way back." }
  { key: "#hunter_birds_look_packed", text: "Need a clear trail to the lodge with this catch." }
  { key: "#hunter_birds_unloading", text: "Fresh fowl for the lodge. The cooks will be busy." }
  { key: "#hunter_birds_disease_risk", text: "This place smells like sickness. Even the birds keep clear." }
  { key: "#hunter_birds_no_food_in_city", text: "Empty granaries? Then I had better bring back a full bag of birds." }
  { key: "#hunter_birds_city_have_no_army", text: "No forts? One raid and this city is as helpless as a grounded bird." }
  { key: "#hunter_birds_gods_are_angry", text: "The gods look angry. The flocks are restless too." }
  { key: "#hunter_birds_low_entertainment", text: "No festivals for ages. A feast of roast birds would cheer everyone up." }
  { key: "#hunter_birds_city_is_good", text: "This city is good! Fine marshes for bird hunting nearby." }
  { key: "#hunter_birds_city_is_amazing", text: "Best city I've hunted for. The birds practically fly into the pot!" }

  { key: "#lumberjack_hunting", text: "I am off for a hard day's logging." }
  { key: "#lumberjack_back", text: "This timber will be put to good use, I am sure." }
  { key: "#lumberjack_disease_risk", text: "Fever in the city. Hard to swing an axe with shaky hands." }
  { key: "#lumberjack_no_food_in_city", text: "Empty granaries? A hungry woodcutter cuts crooked timber." }
  { key: "#lumberjack_city_have_no_army", text: "No forts? One raid and these trees are firewood for invaders." }
  { key: "#lumberjack_gods_are_angry", text: "The gods look angry. Even good cedar warps under their gaze." }
  { key: "#lumberjack_low_entertainment", text: "No festivals for ages. Even woodcutters need a day off the trees." }
  { key: "#lumberjack_city_is_good", text: "This city is solid! Good timber deserves good foundations." }
  { key: "#lumberjack_city_is_amazing", text: "Best city I've logged for. These beams will hold forever!" }

  { key: "#musician_i_like_festivals", text: "These festival crowds are wonderful! Everyone sings along." }

  { key: "#musician_city_heath_too_low", text: "If health doesn't improve in this city, I'll be playing only funeral dirges." }
  { key: "#musician_no_food_in_city", text: "I'd sing for my supper, but this city doesn't have enough food." }
  { key: "#musician_city_not_safety_workers_leaving", text: "Maybe I could beat invaders over the head with my sistrum.  The city is not defended well." }
  { key: "#musician_need_workers", text: "All my performances are solos.  This city doesn't have enough workers." }
  { key: "#musician_gods_are_angry", text: "I hope my music soothes the gods. Their anger could soon rain down on us." }
  { key: "#musician_city_is_bad_reputation", text: "Our terrible reputation could provoke an attack!" }
  { key: "#musician_much_unemployments", text: "For the last time, I am not hiring any more roadies! So many people are looking for work." }
  { key: "#musician_no_entertainment", text: "Even an entertainer likes to be entertained! There's not enough to do here." }
  { key: "#musician_no_entertainment_need", text: "Even an entertainer likes to be entertained! There's not enough to do here." }
  { key: "#musician_city_not_bad", text: "This city could be a lot worse, I suppose." }
  { key: "#musician_city_is_good", text: "I hope we continue to make beautiful music in this city for a long time." }

  { key: "#juggler_disease_in_city", group:226, id:0 }
  { key: "#juggler_city_low_sentiment", group:226, id:1 }
  { key: "#juggler_city_not_safety_workers_leaving", group:226, id:2 }
  { key: "#juggler_salary_too_low", group:226, id:3 }
  { key: "#juggler_gods_are_angry", group:226, id:4 }
  { key: "#juggler_city_verylow_sentiment", group:226, id:5 }
  { key: "#juggler_much_unemployments", group:226, id:6 }
  { key: "#juggler_low_entertainment", group:226, id:7 }
  { key: "#juggler_city_is_good", group:226, id:8 }
  { key: "#juggler_city_is_amazing", group:226, id:9 }
  { key: "#juggler_i_like_festivals", group:226, id:10 }

  { key: "#senet_disease_in_city", group:229, id:0 }
  { key: "#senet_city_low_sentiment", group:229, id:1 }
  { key: "#senet_city_not_safety_workers_leaving", group:229, id:2 }
  { key: "#senet_salary_too_low", group:229, id:3 }
  { key: "#senet_gods_are_angry", group:229, id:4 }
  { key: "#senet_city_verylow_sentiment", group:229, id:5 }
  { key: "#senet_much_unemployments", group:229, id:6 }
  { key: "#senet_low_entertainment", group:229, id:7 }
  { key: "#senet_city_is_good", group:229, id:8 }
  { key: "#senet_city_is_amazing", group:229, id:9 }
  { key: "#senet_i_like_festivals", text: "Festival games are the finest. Everyone wants a match." }


  
  { key: "#taxman_desease_can_start_at_any_moment", text: "It seems an illness is taxing the people's health. I pray a plague doesn't strike." }
  { key: "#taxman_no_food_in_city", text: "I wish people could pay their taxes in food. I'm so hungry!" }
  { key: "#taxman_city_have_no_army", text: "Our city doesn't seem capable of defending itself!" }
  { key: "#taxman_need_more_tax_collectors", text: "No amount of tax money is going to make this city run smoothly. We need more workers!" }
  { key: "#taxman_gods_are_angry", text: "We owe the gods a great debt, and I don't want to be here when they come to collect!" }
  { key: "#taxman_city_is_bad", text: "I've heard that invasion is imminent given our standing in Egypt." }
  { key: "#taxman_much_unemployments", text: "Many of these houses have unemployed workers! How can they be expected to pay tax?" }
  { key: "#taxman_low_entertainment", text: "As much as I like collecting taxes, I'd still like to see some professional entertainment." }
  { key: "#taxman_city_is_good", text: "Life isn't too bad here." }
  { key: "#taxman_city_is_amazing", text: "I'd rather live here than anywhere else!" }
  { key: "#taxman_need_workers", text: "This city could bring in so much more revenue if they'd just hire some more tax collectors." }
  { key: "#taxman_high_taxes", text: "Seems like the nicer their houses, the more people grumble about paying their share." }
  { key: "#taxman_much_pooh_houses", text: "I hate collecting taxes from these run-down houses. It's hardly worth my time." }

  { key: "#worker_desease_can_start_at_any_moment", text: "So many people are sick. I hope things don't get worse." }
  { key: "#worker_no_food_in_city", text: "I'm famished. It's hard to work on an empty stomach." }
  { key: "#worker_enemies_in_city", text: "I hope our enemies don't know how easy it would be to invade us." }
  { key: "#worker_need_workers", text: "Job openings are everywhere! Maybe I can get a job as a fire marshal!" }
  { key: "#worker_gods_are_angry", text: "I hope the gods don't unleash their wrath.  " }
  { key: "#worker_city_is_bad", text: "I hear that our city doesn't have a good reputation. We could come under attack!" }
  { key: "#worker_much_unemployments", text: "I'll hold on to this job as tightly as I can. I know many people who are out of work." }
  { key: "#worker_low_entertainment", text: "All I ever do is work. There's nothing else to do in this city." }
  { key: "#worker_city_is_good", text: "I like it here, but there is always room for improvement." }
  { key: "#worker_city_is_amazing", text: "I hope I live here forever!" }
  { key: "#worker_unused", text: "(not used)" }
  { key: "#worker_going_to_workplace", text: "I'm ready to work!" }
  { key: "#worker_farm_is_flooded", text: "With the fields under water, I work now for glory everlasting." }    

  { key: "#doctor_concerned_about_plague", text: "With city health so dismal, I'm a busy man. Still, plague threatens." }
  { key: "#doctor_no_food_in_city", text: "Being hungry all the time isn't good for me." }
  { key: "#doctor_defenses_are_weak", text: "I'd advise this city to bolster its defenses so our enemies do not do us damage." }
  { key: "#doctor_need_more_workers", text: "I've seen many workers pushed to their limits. This city could use more employees." }
  { key: "#doctor_gods_are_angry", text: "I don't think we're paying the gods enough respect. This is terribly risky behavior." }
  { key: "#doctor_reputation_is_low", text: "Our base reputation invites others to attack." }
  { key: "#doctor_unemployment_is_high", text: "Sitting idly by waiting for jobs is bad for our people's health!" }
  { key: "#doctor_low_entertainment", text: "I've had people come in for checkups just because they've got nothing better to do!" }
  { key: "#doctor_city_is_ok", text: "This city is good enough, I guess." }
  { key: "#doctor_city_is_the_best", text: "I cannot imagine a healthier place to live." }
  { key: "#doctor_plague_could_strike_us_dead", text: "Plague could strike us dead at any moment!" }

  { key: "#water_desease_can_start_at_any_moment", text: "I'm afraid to go into some neighborhoods. People are sick, and I don't want to catch anything." }
  { key: "#water_no_food_in_city", text: "I'm weak from hunger. I'm nearly collapsing under the weight of all this water." }
  { key: "#water_city_have_no_army", text: "It seems that it will be up to the citizens to defend this city if it comes under attack." }
  { key: "#water_need_workers", text: "Jobs, jobs everywhere, and not a worker to fill them." }
  { key: "#water_gods_are_angry", text: "If I were a god, I wouldn't be pleased with this city's lack of attention to me." }
  { key: "#water_city_is_bad", text: "I hear that other cities are laughing at us and are planning to invade." }
  { key: "#water_much_unemployments", text: "I see plenty of people out of work as I make my deliveries." }
  { key: "#water_low_entertainment", text: "Carrying water is not entertainment. I wish we had some real diversions here." }
  { key: "#water_city_is_good", text: "I like living here, but if I were running the town I'd do some things differently." }
  { key: "#water_city_is_amazing", text: "There is no better place upon this earth." }

  { key: "#osiris_city_low_health", text: "The city is flooded with sick people. I hope a plague doesn't break out." }
  { key: "#osiris_no_food_in_city", text: "No priest of Osiris should have to suffer from hunger!" }
  { key: "#osiris_city_not_safety", text: "Our city is almost defenseless. I hope no one attacks." }
  { key: "#osiris_need_workers", text: "Without workers, we may not be able to pay Osiris the respect he deserves." }
  { key: "#osiris_gods_are_angry", text: "Osiris is not the only god made angry by neglect." }
  { key: "#osiris_low_sentiment", text: "Our city is the laughingstock of Egypt. We are ripe for attack." }
  { key: "#osiris_much_unemployments", text: "Unemployment is a serious problem in this city. I hope more jobs open up soon." }
  { key: "#osiris_low_entertainment", text: "Even a priest needs more than prayers to be entertained." }
  { key: "#osiris_city_is_good", text: "This city is adequate." }
  { key: "#osiris_city_is_amazing", text: "Osiris is proud to be worshiped in such a fine city." }
  { key: "#osiris_god_love_festival", text: "Festivals warm Osiris' heart." }
  { key: "#osiris_city_low_mood", text: "Osiris could punish the city for its neglect with a low flood." }
  { key: "#osiris_disease_in_city", text: "Disease walks the streets. Osiris watches the living and the dead." }
  { key: "#osiris_need_entertainment", text: "A little music would lift prayers as well as spirits." }

  { key: "#ra_city_low_health", text: "The people coming to the Temple don't look healthy. I hope the illness doesn't escalate." }
  { key: "#ra_no_food_in_city", text: "I don't have enough food to feed Ra or myself!" }
  { key: "#ra_city_not_safety", text: "I wish it were up to Ra to defend our city. I don't think this city does a good job of it." }
  { key: "#ra_need_workers", text: "I hope this city finds more workers soon. Services could soon suffer." }
  { key: "#ra_gods_are_angry", text: "This city would do well to pay more respect to the gods." }
  { key: "#ra_low_sentiment", text: "Reputation is important. Without it, the city is prone to hostile take over." }
  { key: "#ra_much_unemployments", text: "I've never heard more people ask Ra whether they'll finally land a job." }
  { key: "#ra_low_entertainment", text: "I need more entertainment. Pleasing Ra all day isn't easy, and I need to relax." }
  { key: "#ra_city_is_good", text: "I have no major complaints about this city." }
  { key: "#ra_city_is_amazing", text: "The only place better than this city is the Field of Reeds." }
  { key: "#ra_god_love_festival", text: "Ra loves to see his people during the festival." }
  { key: "#ra_city_low_mood", text: "Our city is an embarrassment to the rest of the Kingdom." }
  { key: "#ra_disease_in_city", text: "Illness spreads under Ra's sun. The temples must help." }
  { key: "#ra_need_entertainment", text: "Even Ra's priests need diversion after long days of ritual." }

  { key: "#ptah_city_low_health", text: "Poor health could result in plague if nothing is done about conditions in the city." }
  { key: "#ptah_no_food_in_city", text: "The rumbling of my empty stomach distracts me from my duties to Ptah." }
  { key: "#ptah_city_not_safety", text: "Our holey defenses will be useless if anyone chooses to attack us." }
  { key: "#ptah_need_workers", text: "It saddens Ptah to see industries idle because of the worker shortage." }
  { key: "#ptah_gods_are_angry", text: "The gods my inflict a just retribution if the city continues to ignore them." }
  { key: "#ptah_low_sentiment", text: "Our ill repute could encourage invaders." }
  { key: "#ptah_much_unemployments", text: "Ptah wishes that all the unemployed in the city could find productive work." }
  { key: "#ptah_low_entertainment", text: "I like to have a good time, just like anyone else. I wish there were more entertainers in this city." }
  { key: "#ptah_city_is_good", text: "This city has its problems, but its a good place to live." }
  { key: "#ptah_city_is_amazing", text: "This is the best crafted city in all of Egypt!" }
  { key: "#ptah_god_love_festival", text: "Ptah knows that holidays make workers happier." }
  { key: "#ptah_city_low_mood", text: "Ptah's guiding hand can do only so much. The industries in this city need more workers!" }
  { key: "#ptah_disease_in_city", text: "Plague threatens the workshops. Ptah cannot craft health from neglect." }
  { key: "#ptah_need_entertainment", text: "Craftsmen and priests alike need more than labor and prayer." }

  { key: "#seth_city_low_health", text: "A plague may wreak havoc on the city if health does not improve." }
  { key: "#seth_no_food_in_city", text: "All day, I battle my hunger. I need more food." }
  { key: "#seth_city_not_safety", text: "We'll have to rely on Seth to protect us in battle. The city isn't prepared to defend itself." }
  { key: "#seth_need_workers", text: "Services are suffering because no workers can be found!" }
  { key: "#seth_gods_are_angry", text: "This city should stop provoking the gods' anger with its inaction." }
  { key: "#seth_low_sentiment", text: "We may soon find out how little others think of our city when they sweep in and destroy it." }
  { key: "#seth_much_unemployments", text: "The legions of the unemployed clog the streets." }
  { key: "#seth_low_entertainment", text: "It's hard to believe how dull it is here!" }
  { key: "#seth_city_is_good", text: "This city is suitable enough for me." }
  { key: "#seth_city_is_amazing", text: "This city is unrivaled in all Egypt!" }
  { key: "#seth_god_love_festival", text: "Even Seth's warriors need the occasional festival." }
  { key: "#seth_city_low_mood", text: "Glory is on the horizon! Enemies are fast approaching the city." }
  { key: "#seth_disease_in_city", text: "Disease weakens warriors. Seth cannot defend a sick city alone." }
  { key: "#seth_need_entertainment", text: "Even Seth's priests need more than drills and omens." }

  { key: "#bast_city_low_health", text: "Bast cries to see so many sickly people. I hope the plague doesn't strike." }
  { key: "#bast_no_food_in_city", text: "It's hard to get enough food in this city. Hunger strikes everyone." }
  { key: "#bast_city_not_safety", text: "Our city's woeful defenses invite our foes to attack us." }
  { key: "#bast_need_workers", text: "Our city cannot possible run well with so many job openings." }
  { key: "#bast_gods_are_angry", text: "The gods are turning their backs on this city. We should pay them more respect." }
  { key: "#bast_low_sentiment", text: "The city's reputation is terrible. An invasion could come at any time." }
  { key: "#bast_much_unemployments", text: "Not even Bast can lighten the hearts of so many jobless people." }
  { key: "#bast_low_entertainment", text: "Bast is horrified by the lack of entertainment in this city." }
  { key: "#bast_need_entertainment", text: "What's a priestess to do? There is so little diversion here." }
  { key: "#bast_city_is_good", text: "This city isn't a bad place to live." }
  { key: "#bast_city_is_amazing", text: "This city is the greatest!" }
  { key: "#bast_god_love_festival", text: "Bast loves a good festival." }
  { key: "#bast_city_low_mood", text: "People in the city are deeply unhappy. They could soon turn to crime." }
  { key: "#bast_disease_in_city", text: "Bast grants me power to heal the sick before they spread their disease." }

  { key: "#hunt_bird_birds_are_wily", text: "These birds are wily!" }
  { key: "#hunt_bird_birds_ready_for_roasting", text: "These birds are ready for roasting!" }

  { key: "#mission2_pottery_step1", text: "Fill a Storage Yard with pottery" }
  { key: "#mission2_pottery_step2", text: "Beautify your city, then review the Mission Briefing" }

  { key: "#mission3_brew_beer", text: "Brew some beer for Bazaars to distribute" }
  { key: "#reach_modest_houses_number", text: "Evolve 10 houses to Modest Homestead" }
  { key: "#build_tax_collector", text: "Build a Tax Collector" }

  { key: "#market_buyer_returning_to", text: "Returning to" }
  { key: "#market_buyer_collecting", text: "Collecting" }

  { key: "#tutorial_goal_education", text: "Make a house evolve into a 'spacious apartment'" }
  { key: "#tutorial_goal_scribal_school", text: "Make some papyrus and build a Scribal School" }
  { key: "#tutorial_goal_import_bricks", text: "Import some bricks so that you can build a mastaba" }

  { key: "#mission4_goal_spacious_apartment", text: "1/4 Evolve a house into a Spacious Apartment (food, water, pottery, entertainment)" }
  { key: "#mission4_goal_reed_gatherer", text: "2/4 Build a Reed Gatherer near marshland" }
  { key: "#mission4_goal_papyrus_maker", text: "2/4 Build a Papyrus Maker and supply it with reeds" }
  { key: "#mission4_goal_scribal_school", text: "2/4 Build a Scribal School, then store 100 papyrus in a Yard" }
  { key: "#mission4_goal_store_papyrus", text: "2/4 Store 100 papyrus in a Storage Yard to unlock trade" }
  { key: "#mission4_goal_import_bricks", text: "3/4 Perwadjyt (300 db) sells bricks only — import 100. Nekhen (550) buys papyrus" }
  { key: "#mission4_goal_build_mastaba", text: "4/4 Build a Bricklayers' Guild and place a Small Mastaba" }
  { key: "#mission4_goal_export_papyrus", text: "Open Nekhen (550 db), export papyrus, then hit ratings (1500 / 15 / 20 / 9 / 40)" }

  { key: "#mission5_goal_food", text: "1/6 Build a Hunting Lodge, Granary and Bazaar — food comes from game meat and imports" }
  { key: "#mission5_goal_water", text: "1/6 Add a Water Supply plus Firehouse, Architect's Post and Police Station" }
  { key: "#mission5_goal_mines", text: "2/6 Build Copper and Gemstone Mines and a Storage Yard" }
  { key: "#mission5_goal_stock_copper", text: "2/6 Stock 5 copper in a Yard — Pharaoh requests it by month 8 of year 0" }
  { key: "#mission5_goal_military_industry", text: "3/6 Build a Weaponsmith and Recruiter before Libyan raids in year 2" }
  { key: "#mission5_goal_fort", text: "3/6 Build an Infantry or Archers Fort — raids start year 2 month 7 (9, then 16, then 24)" }
  { key: "#mission5_goal_gems_trade", text: "4/6 Open Nubt (850 db) or Thinis (800 db) for food; stock 15 gems by year 2 month 4" }
  { key: "#mission5_goal_deben", text: "5/6 Keep 885 deben in the treasury — Pharaoh requests it by year 2 month 8" }
  { key: "#mission5_goal_weapons", text: "5/6 Produce weapons — Pharaoh requests 11 by year 7 month 3" }
  { key: "#mission5_goal_win", text: "6/6 Hit goals: 2000 population, 15 prosperity, 70 kingdom; evolve housing with entertainment" }

  { key: "#none", text: "Nothing" }
  { key: "#grain", text: "Grain" }
  { key: "#meat", text: "Meat" }
  { key: "#lettuce", text: "Lettuce" }
  { key: "#chickpeas", text: "Chickpeas" }
  { key: "#pomegranates", text: "Pomegranates" }
  { key: "#figs", text: "Figs" }
  { key: "#fish", text: "Fish" }
  { key: "#gamemeat", text: "Game meat" }
  { key: "#straw", text: "Straw" }
  { key: "#weapons", text: "Weapons" }
  { key: "#clay", text: "Clay" }
  { key: "#bricks", text: "Bricks" }
  { key: "#pottery", text: "Pottery" }
  { key: "#barley", text: "Barley" }
  { key: "#beer", text: "Beer" }
  { key: "#flax", text: "Flax" }
  { key: "#linen", text: "Linen" }
  { key: "#gems", text: "Gems" }
  { key: "#luxury_goods", text: "Luxury goods" }
  { key: "#timber", text: "Wood" }
  { key: "#gold", text: "Gold" }
  { key: "#reeds", text: "Reeds" }
  { key: "#papyrus", text: "Papyrus" }
  { key: "#stone", text: "Plain stone" }
  { key: "#limestone", text: "Limestone" }
  { key: "#granite", text: "Granite" }
  { key: "#chariots", text: "Chariot" }
  { key: "#copper", text: "Copper" }
  { key: "#sandstone", text: "Sandstone" }
  { key: "#oil", text: "Oil" }
  { key: "#henna", text: "Henna" }
  { key: "#paint", text: "Paint" }
  { key: "#lamps", text: "Lamps" }
  { key: "#marble", text: "Marble" }
  { key: "#deben", text: "Deben" }
  { key: "#troops", text: "Troops" }
  { key: "#jewelry_luxury", text: "Jewelry (luxury goods)" }
  { key: "#jewelry", text: "Jewelry" }
  { key: "#wine_luxury", text: "Wine (luxury goods)" }
  { key: "#wine", text: "Wine" }
  { key: "#ivory_luxury", text: "Ivory (luxury goods)" }
  { key: "#ivory", text: "Ivory" }
  { key: "#ebony_luxury", text: "Ebony (luxury goods)" }
  { key: "#ebony", text: "Ebony" }
  { key: "#incense_luxury", text: "Incense (luxury goods)" }
  { key: "#incense", text: "Incense" }
  { key: "#olive_oil_luxury", text: "Olive oil (luxury goods)" }
  { key: "#olive_oil", text: "Olive oil" }
  { key: "#leopard_skins_luxury", text: "Leopard skins (luxury goods)" }
  { key: "#leopard_skins", text: "Leopard skins" }
  { key: "#perfume_luxury", text: "Perfume (luxury goods)" }
  { key: "#perfume", text: "Perfume" }

  { key: "#bandstand_none", text: "This house has no access to a musicians' stage" }
  { key: "#bandstand_medium", text: "This house was recently passed by a musician. It will have musician access for a long time" }
  { key: "#bandstand_high", text: "This house has musician access" }
  { key: "#bandstand_low", text: "This house has not been passed by a musician for a while. It will soon lose musician access" }

  { key: "#goods_are_finished", text: "My supplies sold like hot cakes! I'm going back to the Bazaar for more." }
  { key: "#we_are_selling_goods", text: "I do my best to give the people what they want." }
  { key: "#seller_city_has_low_health", text: "People are sick — hard to sell when nobody wants to leave the house." }
  { key: "#seller_no_food_in_city", text: "Empty shelves and empty stomachs. What am I supposed to sell?" }
  { key: "#seller_city_have_no_army", text: "No forts? Raiders will loot this bazaar before I finish my round." }
  { key: "#seller_much_unemployments", text: "Idle people hang around, but their purses are empty." }
  { key: "#seller_gods_are_angry", text: "The gods look angry. Even the best bargains won't appease them." }
  { key: "#seller_city_is_bad_reputation", text: "This city's reputation is so low, customers don't trust the prices." }
  { key: "#seller_too_much_unemployments", text: "Too many out of work. Hungry folk make poor customers." }
  { key: "#seller_low_entertainment", text: "No festival for ages. A parade would bring buyers to my baskets." }
  { key: "#seller_city_is_good", text: "This city is fine — short streets and steady customers." }
  { key: "#seller_city_is_amazing", text: "Best city to hawk goods in! My baskets empty themselves." }


  { key: "#scriber_dicease_can_start", text: "People are sick. My medical papyri tell me that the illness could soon escalate to plague!" }
  { key: "#scriber_these_festivals", text: "These festivals! I've read of grander ones — we could use another here." }
  { key: "#scriber_plague_could_break_out", text: "People are sick. My medical papyri tell me that the illness could soon escalate to plague!" }
  { key: "#scriber_no_food_in_city", text: "I'm famished. It's hard to lift my scrolls on an empty stomach." }
  { key: "#scriber_defenses_are_weak", text: "Even the simplest enemy could manage to get through our defenses!" }
  { key: "#scriber_need_more_workers", text: "Unless more workers arrive soon, the city will surely suffer." }
  { key: "#scriber_gods_are_angry", text: "The literature is replete with stories of angry gods and their vengeance." }
  { key: "#scriber_reputation_is_low", text: "History shows that a city like ours will pay serious consequences for its poor reputation." }
  { key: "#scriber_much_unemployments", text: "There are a lot of unemployed in the city. At least they have plenty of time to read." }
  { key: "#scriber_high_unemployment", text: "There are a lot of unemployed in the city. At least they have plenty of time to read." }
  { key: "#scriber_low_entertainment", text: "Sometimes my eyes like to rest on something other than hieroglyphs. I want to see a show!" }
  { key: "#scriber_city_is_ok", text: "This city is comparable to others I've read about." }
  { key: "#scriber_city_is_amazing", text: "This city is the best that history has ever known!" }

  { key: "#teacher_festival_info", text: "Festivals teach as much as papyrus — the city could use another." }
  { key: "#teacher_low_entertainment", text: "No shows for ages. Even pupils tire of only hieroglyphs." }
  { key: "#teacher_desease_can_start_at_any_moment", text: "Illness in the streets. Hard to teach when the young are feverish." }
  { key: "#teacher_no_food_in_city", text: "Empty granaries? Hungry students learn poorly." }
  { key: "#teacher_city_not_safety", text: "No forts? Schools are little shelter from invaders." }
  { key: "#teacher_need_workers", text: "We need more workers — education alone won't fill every job." }
  { key: "#teacher_gods_are_angry", text: "The gods look angry. Even the wisest texts warn of their wrath." }
  { key: "#teacher_low_rating", text: "Our standing with Pharaoh is poor. History will not be kind." }
  { key: "#teacher_much_unemployments", text: "So many unemployed. At least they have time to study." }
  { key: "#teacher_city_is_good", text: "This city is a fair place to learn and teach." }
  { key: "#teacher_city_much_better", text: "Things are much better here than in cities I've read about." }
  { key: "#teacher_city_is_amazing", text: "Best city I've taught in. These pupils will write history!" }

  { key: "#tomb_artisan_ready", text: "Clay and paint ready. Time to dress the tomb!" }
  { key: "#tomb_artisan_going_to_work", text: "Off to the tomb — walls wait for color." }
  { key: "#tomb_artisan_decorating", text: "Steady brush. These walls will speak for eternity." }
  { key: "#tomb_artisan_return_home", text: "Decoration done for now. Back to the guild." }
  { key: "#tomb_artisan_disease_risk", text: "Fever in the shafts. Hard to paint with shaky hands." }
  { key: "#tomb_artisan_no_food_in_city", text: "Empty granaries? A hungry artisan paints crooked lines." }
  { key: "#tomb_artisan_city_have_no_army", text: "No forts? One raid and these tombs are plundered." }
  { key: "#tomb_artisan_gods_are_angry", text: "The gods look angry. Even sacred paint may crack." }
  { key: "#tomb_artisan_low_entertainment", text: "No festivals for ages. Even tomb painters need daylight." }
  { key: "#tomb_artisan_city_is_good", text: "This city is solid! Fine tombs for fine rulers." }
  { key: "#tomb_artisan_city_is_amazing", text: "Best city I've painted for. These walls will last forever!" }

  { key: "#tomb_robber_gold_should_be_for_living", text: "Gold in tombs? It should be for the living!" }
  { key: "#tomb_robber_just_think_of_the_fortune", text: "Just think of the fortune waiting in that tomb!" }
  { key: "#tomb_robber_tax_too_high", text: "Taxes take from you — I take from the dead!" }
  { key: "#tomb_robber_wages_too_low", text: "Wages too low? Tombs pay better than honest work." }
  { key: "#tomb_robber_no_jobs", text: "No honest work? Fine. Tomb-robbing pays." }
  { key: "#tomb_robber_no_food_in_city", text: "Empty granaries? Gold still fills pockets." }
  { key: "#tomb_robber_city_have_no_army", text: "No forts? Easy nights among the tombs." }
  { key: "#tomb_robber_gods_are_angry", text: "Gods angry? Good cover — blame heaven, not me." }
  { key: "#tomb_robber_low_entertainment", text: "No festivals? Plundering tombs is my entertainment." }
  { key: "#tomb_robber_city_is_good", text: "Nice city. Nice tombs to lighten." }
  { key: "#tomb_robber_city_is_amazing", text: "Best city to rob — fat tombs everywhere!" }

  { key: "#dentist_concerned_about_plague", text: "People are so concerned about catching the plague that they're neglecting their teeth." }
  { key: "#dentist_no_food_in_city", text: "I've had so little to eat lately...what a sad waste of perfect teeth." }
  { key: "#dentist_defenses_are_weak", text: "The city's defenses are full of gaps. Our enemies could have their way with us." }
  { key: "#dentist_need_more_workers", text: "This city's workforce is like an old man's mouth. So many holes to be filled!" }
  { key: "#dentist_gods_are_angry", text: "I'm worried about this city's molars - I mean morals! We need to pay the gods more respect." }
  { key: "#dentist_reputation_is_low", text: "Our reputation is rotten. We could be attacked." }
  { key: "#dentist_much_unemployments", text: "I've never seen so many people out of work before!" }
  { key: "#dentist_low_entertainment", text: "I'm bored! I guess I'll brush my teeth again." }
  { key: "#dentist_city_is_ok", text: "This city is okay. Only a few cavities!" }
  { key: "#dentist_city_is_amazing", text: "This city has the brightest smile in all of Egypt." }

  { key: "#zookeeper_danger_of_plague", text: "Plague in the streets? I won't risk bringing sickness back to the animals." }
  { key: "#zookeeper_no_food_in_city", text: "Empty granaries for people — and the cages still need feeding. This can't last." }
  { key: "#zookeeper_defenses_are_weak", text: "Enemies at the gates? Keep the cages locked and the visitors indoors." }
  { key: "#zookeeper_need_more_workers", text: "Jobs everywhere — even the zoo could use more keepers." }
  { key: "#zookeeper_gods_are_angry", text: "Angry gods make restless beasts. We should show more respect." }
  { key: "#zookeeper_reputation_is_low", text: "Our city's reputation is as wild as a hungry lion. We could be attacked." }
  { key: "#zookeeper_high_unemployment", text: "So many idle hands. At least the animals never complain about overtime." }
  { key: "#zookeeper_low_entertainment", text: "No festivals for ages. The zoo is the only show left in town." }
  { key: "#zookeeper_city_is_ok", text: "This city is fine enough — the animals seem content, and so am I." }
  { key: "#zookeeper_city_is_amazing", text: "Best city a keeper could ask for. Even the lions purr for Pharaoh!" }

  { key: "#warship_well_fight_to_the_death", text: "We'll fight to the death! For Pharaoh and the river!" }
  { key: "#warship_enemy_is_too_much_for_us", text: "This enemy is too much for us. Fall back to the wharf!" }
  { key: "#warship_enemies_coming_this_way", text: "Enemies coming this way! Ready the archers!" }
  { key: "#warship_ready_to_attack_invaders", text: "Ready to attack invaders. The Nile is ours." }
  { key: "#warship_ready_if_foes_come", text: "Ready if foes come. Our hull is strong." }

  { key: "#transport_must_protect_our_ship", text: "We must protect our ship and the troops aboard." }
  { key: "#transport_enemy_is_here", text: "The enemy is here! Guard the transport!" }
  { key: "#transport_were_prepared", text: "We're prepared. Troops can embark when ordered." }
  { key: "#transport_ready_if_need_arises", text: "Ready if the need arises. Pharaoh's soldiers wait." }

  { key: "#embalmer_concerned_about_plague", text: "Judging by the number of sick people in this city, I could soon have my hands full!" }
  { key: "#embalmer_no_food_in_city", text: "I'm famished. Before long, I'll be skinnier than a mummy!" }
  { key: "#embalmer_defenses_weak", text: "The city is not securely wrapped in defenses. An enemy could easily defeat us." }
  { key: "#embalmer_need_more_workers", text: "If I ever wanted to leave embalming behind, now is my chance. So many job openings!" }
  { key: "#embalmer_gods_are_angry", text: "The gods could soon unravel our city if we don't pay them more respect." }
  { key: "#embalmer_reputation_is_low", text: "The city's bad reputation could be the death of us all. We could be attacked at any moment." }
  { key: "#embalmer_unemployment_is_high", text: "When I see so many people out of work, it makes me glad that I have a job." }
  { key: "#embalmer_low_entertainment", text: "This city is as dead as the bodies I work with all day. I wish the city were alive with entertainment." }
  { key: "#embalmer_city_is_ok", text: "I might as well live here. It's about as good as anywhere else." }
  { key: "#embalmer_city_is_the_best", text: "I feel truly sorry for my clients. They aren't around to enjoy this incredible city!" }
  { key: "#embalmer_health_worsening", text: "Health seems to be worsening throughout the city." }

  { key: "#drunkard_need_drink", text: "I'm as dry as the desert. Time for a drink!" }
  { key: "#drunkard_going_to_tavern", text: "Senet House, here I come! Don't start without me." }
  { key: "#drunkard_time_for_beer", text: "Ah, beer! The only river I never mind drowning in." }
  { key: "#drunkard_feeling_dizzy", text: "The street keeps moving. Or is that just me?" }
  { key: "#drunkard_oh_my_stomach", text: "Ugh... my stomach. Too much beer, not enough sense." }
  { key: "#drunkard_going_home", text: "Home... if I can remember which door is mine." }
  { key: "#drunkard_disease_risk", text: "Everyone's sick. Beer is the only medicine I trust." }
  { key: "#drunkard_no_food_in_city", text: "No food in the city? Fine — beer is a meal if you squint." }
  { key: "#drunkard_city_have_no_army", text: "No forts? If invaders come, hide me behind a beer jar." }
  { key: "#drunkard_need_workers", text: "Not enough workers? Hire me — I'll fetch the beer." }
  { key: "#drunkard_gods_are_angry", text: "The gods are angry. Pour them a round and maybe they'll calm down." }
  { key: "#drunkard_city_is_bad", text: "This city's reputation is worse than my hangover." }
  { key: "#drunkard_much_unemployment", text: "So many idle people. Perfect drinking company!" }
  { key: "#drunkard_low_entertainment", text: "No festivals? Then the Senet House is the only show in town." }
  { key: "#drunkard_city_is_good", text: "This city isn't bad. Short walk to the beer, long walk home." }
  { key: "#drunkard_city_is_amazing", text: "Best city for a tippler! May the jars never run dry." }

  { key: "#magistrate_i_hope_we_are_ready", text: "I hope I will earn a funeral procession when the time comes." }
  { key: "#magistrate_no_criminals_in_city", text: "All is quiet in the court. There is no crime here." }
  { key: "#magistrate_all_good_in_city", text: "I've been trying only petty cases. Nothing too serious!" }
  { key: "#magistrate_streets_still_arent_safety", text: "I can barely manage my caseload, yet the streets are still unsafe." }
  { key: "#magistrate_disease_in_city", text: "Health conditions in this city are criminal. Plague is the punishment that fits the crime." }
  { key: "#magistrate_no_food_in_city", text: "I'm so hungry, a good meal will buy you any verdict you want." }
  { key: "#magistrate_city_not_safety", text: "What woeful defenses! Our enemies could walk right into the city and take over." }
  { key: "#magistrate_need_workers", text: "I've never seen so many job openings before!" }
  { key: "#magistrate_gods_are_angry", text: "The gods will find us guilty of neglect if we don't start paying more attention to them." }
  { key: "#magistrate_city_bad_reputation", text: "Our city is judged among the worst in the Kingdom. I dread the execution of our punishment." }
  { key: "#magistrate_much_unemployments", text: "Unemployed people have too much time on their hands, and that's dangerous." }
  { key: "#magistrate_no_entertainment_need", text: "This city is guilty of poor entertainment options!" }
  { key: "#magistrate_city_not_bad", text: "This city is balanced: nothing too good, but nothing too bad." }
  { key: "#magistrate_city_is_amazing", text: "I judge this city to be the best." }
  { key: "#magistrate_not_used", text: "(not used)" }
  { key: "#magistrate_need_embalmers", text: "I hope I will earn a funeral procession when the time comes." }
  { key: "#magistrate_courthouse_in_peace", text: "All is quiet in the court. There is no crime here." }
  { key: "#magistrate_i_have_only_minor_cases", text: "I've been trying only petty cases. Nothing too serious!" }
  { key: "#magistrate_i_am_overwhelmed", text: "I can barely manage my caseload, yet the streets are still unsafe." }

  { key: "#goto_site_of_event", text: "Go to site of event" }
  { key: "#gift_refuse", text: "Refuse" }
  { key: "#gift_later", text: "Later" }
  { key: "#gift_accept", text: "Accept" }
  { key: "#hold_festival_to", text: "Hold festival to" }
  { key: "#god_osiris", text: "Osiris" }
  { key: "#god_ra", text: "Ra" }
  { key: "#god_ptah", text: "Ptah" }
  { key: "#god_seth", text: "Seth" }
  { key: "#god_bast", text: "Bast" }

  { key: "#god_to_osiris", text: "Osiris" }
  { key: "#god_to_ra", text: "Ra" }
  { key: "#god_to_ptah", text: "Ptah" }
  { key: "#god_to_seth", text: "Seth" }
  { key: "#god_to_bast", text: "Bast" }

  // group 153
  { key: "#difficulty_settings", text: "Difficulty settings" }
  { key: "#difficulty_row_difficulty", text: "Difficulty" }
  { key: "#difficulty_row_gods", text: "Gods effects" }
  { key: "#difficulty_right_click_to_continue", text: "Right click to continue" }

  { key: "#difficulty_very_easy", text: "Very easy" }
  { key: "#difficulty_easy", text: "Easy" }
  { key: "#difficulty_normal", text: "Normal" }
  { key: "#difficulty_hard", text: "Hard" }
  { key: "#difficulty_very_hard", text: "Very hard" }

  { key: "#difficulty_gods_effects_off", text: "Gods effects OFF" }
  { key: "#difficulty_gods_effects_on", text: "Gods effects ON" }

  // overlays. tooltips for buildings. group 66
  // bazaar access (food stocks)
  { key: "#food_stocks_not_provided", text: "This hut scavenges for its own food..." }
  { key: "#food_stocks_none", text: "This house has no stocks of food" }
  { key: "#food_stocks_low", text: "This house will soon eat through its limited stocks of food" }
  { key: "#food_stocks_medium", text: "This house has food stocks to last for at least the coming month" }
  { key: "#food_stocks_high", text: "This house has no problems in getting the food it requires to survive" }

  // brewery overlay (beer stocks)
  { key: "#beer_stocks_none", text: "This house has no stocks of beer" }
  { key: "#beer_stocks_low", text: "This house will soon drink through its limited stocks of beer" }
  { key: "#beer_stocks_medium", text: "This house has beer stocks to last for at least the coming month" }
  { key: "#beer_stocks_high", text: "This house has no problems in getting the beer it requires" }

  // apothecary access
  { key: "#apothecary_access_none", text: "This house has no access to an Apothecary" }
  { key: "#apothecary_access_high", text: "This house was recently passed by an herbalist. It will have Apothecary access for a long time" }
  { key: "#apothecary_access_medium", text: "This house has Apothecary access" }
  { key: "#apothecary_access_low", text: "Unless an herbalist passes it soon, this house will lose Apothecary access" }

  // magistrate access
  { key: "#magistrate_access_none", text: "This house has no access to a Courthouse" }
  { key: "#magistrate_access_high", text: "This house was recently passed by a magistrate. It will have Courthouse access for a long time" }
  { key: "#magistrate_access_medium", text: "This house has Courthouse access" }
  { key: "#magistrate_access_low", text: "This house has not been passed by a magistrate for a while. It will soon lose Courthouse access" }

  // booth access
  { key: "#booth_access_none", text: "This house has no access to a juggler" }
  { key: "#booth_access_high", text: "This house was recently passed by a juggler. It will have juggler access for a long time" }
  { key: "#booth_access_medium", text: "This house has juggler access" }
  { key: "#booth_access_low", text: "This house has not been passed by a juggler for a while. It will soon lose juggler access" }

  // health overlay
  { key: "#health_risk_none", text: "This building has no likelihood of disease." }
  { key: "#health_risk_negligible", text: "This building is a negligible disease risk." }
  { key: "#health_risk_some", text: "This building has some risk of disease." }
  { key: "#health_risk_high", text: "This building has a risk of disease" }
  { key: "#health_diseased", text: "This building is disease ridden." }

  // malaria risk overlay
  { key: "#malaria_risk_negligible", text: "This building is a negligible malaria risk." }
  { key: "#malaria_risk_some", text: "This building has some risk of malaria." }
  { key: "#malaria_risk_present", text: "This building has a risk of malaria" }
  { key: "#malaria_risk_imminent", text: "This building will have malaria soon." }
  { key: "#malaria_risk_critical", text: "Risk of malaria" }

  // damage overlay
  { key: "#damage_risk_perfect", text: "This building is in perfect structural condition" }
  { key: "#damage_risk_negligible", text: "This building has a negligible risk of collapse" }
  { key: "#damage_risk_low", text: "This building has a low risk of collapse" }
  { key: "#damage_risk_some", text: "This building has some structural faults" }
  { key: "#damage_risk_many", text: "This building has many structural faults and cracks" }
  { key: "#damage_risk_critical", text: "This building is unstable, and is likely to collapse soon" }

  // fire overlay
  { key: "#fire_risk_none", text: "This building has no likelihood of catching fire" }
  { key: "#fire_risk_negligible", text: "This building is a negligible fire risk" }
  { key: "#fire_risk_low", text: "This building has some risk of fire" }
  { key: "#fire_risk_some", text: "This building has a risk of fire" }
  { key: "#fire_risk_high", text: "This building is a fire trap" }
  { key: "#fire_risk_critical", text: "This building could catch fire at any moment!" }

  // crime overlay
  { key: "#crime_level_low", group:66, id:58 }
  { key: "#crime_level_normal", group:66, id:59 }
  { key: "#crime_level_high", group:66, id:60 }

  // criminal overlay
  { key: "#criminal_level_secure", group:66, id:61 }
  { key: "#criminal_level_high", group:66, id:62 }
  { key: "#criminal_level_worst", group:66, id:63 }

  // desirability overlay
  { key: "#desirability_level_low", group:66, id:91 }
  { key: "#desirability_level_normal", group:66, id:92 }
  { key: "#desirability_level_high", group:66, id:93 }

  // labor access overlay
  { key: "#labor_access_tooltip", group:66, id:57 }

  // tax income overlay
  { key: "#tax_income_not_registered", text: "This house is not registered for taxes, and so does not pay any tax" }
  { key: "#tax_income_none_yet", text: "No tax collected from this house so far this year." }
  { key: "#tax_income_collected", text: " deben collected so far this year." }

  // entertainment overlay
  { key: "#entertainment_access_none", text: "This dwelling has no access to any entertainment whatsoever" }
  { key: "#entertainment_access_barely", text: "This dwelling barely has access to any entertainment" }
  { key: "#entertainment_access_very_limited", text: "This dwelling has very limited access to entertainment venues" }
  { key: "#entertainment_access_limited", text: "This dwelling has limited access to entertainment venues" }
  { key: "#entertainment_access_some", text: "This dwelling has some access to entertainment venues" }
  { key: "#entertainment_access_several", text: "This dwelling has access to several entertainment venues" }
  { key: "#entertainment_access_reasonable", text: "This dwelling has reasonable access to entertainment venues" }
  { key: "#entertainment_access_good", text: "This dwelling has good access to entertainment venues" }
  { key: "#entertainment_access_very_good", text: "This dwelling has very good access to entertainment venues" }
  { key: "#entertainment_access_excellent", text: "This dwelling has excellent access to entertainment venues" }
  { key: "#entertainment_access_max", text: "This dwelling has access to all the entertainment it could ever desire" }

  // senet house overlay
  { key: "#senet_access_none", text: "This house has no access to a Senet House" }
  { key: "#senet_access_high", text: "This house was recently passed by a senet master. It will have Senet House access for a long time" }
  { key: "#senet_access_medium", text: "This house has Senet House access" }
  { key: "#senet_access_low", text: "This house has not been passed by a senet master for a while. It will soon lose Senet House access" }
  // zoo overlay (group 66 ids 168–171)
  { key: "#zoo_access_none", group:66, id:168 }
  { key: "#zoo_access_high", group:66, id:169 }
  { key: "#zoo_access_medium", group:66, id:170 }
  { key: "#zoo_access_low", group:66, id:171 }
  { key: "#overlay_zoo", text: "Zoo" }
  // zoo info window (group 308)
  { key: "#zoo_info_ok", group:308, id:1 }
  { key: "#zoo_info_needs_meat", group:308, id:2 }
  { key: "#zoo_info_needs_straw", group:308, id:3 }
  { key: "#zoo_info_no_workers", group:308, id:4 }
  { key: "#zoo_info_empty_cages", group:308, id:5 }
  { key: "#zoo_info_game_meat", group:308, id:6 }
  { key: "#zoo_info_straw", group:308, id:7 }

  // pavilion overlay
  { key: "#pavilion_access_none", text: "This house has no access to a dance stage" }
  { key: "#pavilion_access_high", text: "This house was recently passed by a dancer. It will have dance stage access for a long time" }
  { key: "#pavilion_access_medium", text: "This house has dance stage access" }
  { key: "#pavilion_access_low", text: "This house has not been passed by a dancer for a while. It will soon lose dance access" }

  // mortuary overlay
  { key: "#mortuary_access_none", text: "This house has no access to a Mortuary" }
  { key: "#mortuary_access_high", text: "This house was recently passed by a embalmer. It will have Mortuary access for a long time" }
  { key: "#mortuary_access_medium", text: "This house has Mortuary access" }
  { key: "#mortuary_access_low", text: "Unless a embalmer passes it soon, this house will lose Mortuary access" }

  // dentist overlay
  { key: "#dentist_access_none", text: "This house has no access to a Dentist's office" }
  { key: "#dentist_access_high", text: "This house was recently passed by a dentist. It will have Dentist access for a long time" }
  { key: "#dentist_access_medium", text: "This house has Dentist access" }
  { key: "#dentist_access_low", text: "Unless a dentist walks by soon, this house will lose Dentist office access" }

  // physician overlay
  { key: "#physician_access_none", text: "No Physician access." }
  { key: "#physician_access_low", text: "This house hasn't been passed by a physician in a while." }
  { key: "#physician_access_medium", text: "This house has had a physician pass by." }
  { key: "#physician_access_high", text: "This house has recently had a physician pass by." }

  // education overlay
  { key: "#education_access_none", text: "This house has no access to any Scribal Schools or Libraries" }
  { key: "#education_access_school_or_library", text: "This house has access to a Scribal School or to a Library" }
  { key: "#education_access_school_and_library", text: "This house has access to both a Scribal School and a Library" }
  { key: "#education_access_academy_district", text: "This house has Scribal School and Library access. Its children are also in an Academy district" }

  // religion overlay
  { key: "#religion_access_none", text: "This house has no access to any Temples or Shrines" }
  { key: "#religion_access_one", text: "This house has access to a Temple to a single god only" }
  { key: "#religion_access_two", text: "This house has access to Temples to 2 different gods" }
  { key: "#religion_access_three", text: "This house has access to Temples to 3 different gods" }
  { key: "#religion_access_four", text: "This house has access to Temples to 4 different gods" }
  { key: "#religion_access_all", text: "This house has access to Temples to all the gods" }
  { key: "#religion_access_shrine_and_all", text: "This house has access to a Shrine, and Temples to all the gods" }

  // scribal school overlay
  { key: "#school_access_none", text: "This house has no access to a Scribal School" }
  { key: "#school_access_high", text: "This house was recently passed by a scholar. It will have Scribal School access for a long time" }
  { key: "#school_access_medium", text: "This house has Scribal School access" }
  { key: "#school_access_low", text: "Unless a scholar passes by soon, this house will lose Scribal School access" }

  // library overlay
  { key: "#library_access_none", text: "This house has no access to a Library" }
  { key: "#library_access_high", text: "This house was recently passed by a librarian. It will have Library access for a long time" }
  { key: "#library_access_medium", text: "This house has Library access" }
  { key: "#library_access_low", text: "Unless a librarian passes it soon, this house will lose Library access" }
  { key: "#library_read_about_festivals", text: "I've read about festivals in far-off cities. We could use one here." }
  { key: "#library_people_are_sick", text: "People are sick. Even the medical papyri look worried." }
  { key: "#library_no_food_in_city", text: "It's hard to focus on scrolls when the city is hungry." }
  { key: "#library_defenses_are_weak", text: "Our defenses are as thin as papyrus. One raid and the library burns." }
  { key: "#library_need_more_workers", text: "Without more workers, even the shelves will go unread." }
  { key: "#library_gods_are_angry", text: "The texts warn of angry gods. We should heed them." }
  { key: "#library_reputation_is_low", text: "A city with a poor reputation seldom keeps its libraries long." }
  { key: "#library_high_unemployment", text: "So many idle hands. At least they have time to borrow a scroll." }
  { key: "#library_low_entertainment", text: "Sometimes the eyes need rest from hieroglyphs. I want a show!" }
  { key: "#library_city_is_ok", text: "This city is fine — comparable to others I've catalogued." }
  { key: "#library_city_is_amazing", text: "This city belongs in the finest histories!" }
  { key: "#library_info", group:87, id:1 }
  { key: "#library_info_idle", group:87, id:2 }
  { key: "#library_info_ok", group:87, id:3 }
  { key: "#sheets_of_papyrus", group:23, id:77 }

  // academy overlay
  { key: "#academy_access_none", text: "This house has no access to an Academy" }
  { key: "#academy_access_high", text: "This house was recently passed by a teacher. It will have Academy access for a long time" }
  { key: "#academy_access_medium", text: "This house has Academy access" }
  { key: "#academy_access_low", text: "Unless a teacher passes it soon, this house will lose Academy access" }

  { key: "#top_menu_file", text: "File" }
  { key: "#top_menu_file_tooltip", text: "Load, save, new game and exit" }
  { key: "#top_menu_options", text: "Options" }
  { key: "#top_menu_options_tooltip", text: "Display, sound, speed and difficulty settings" }
  { key: "#top_menu_help", text: "Help" }
  { key: "#top_menu_help_tooltip", text: "Get help, hints and information about the game" }
  { key: "#top_menu_overseers", text: "Advisors" }
  { key: "#top_menu_overseers_tooltip", text: "Consult your advisors about the state of the city" }
  { key: "#top_menu_funds", text: "Db" }
  { key: "#top_menu_population", text: "Pop" }
  { key: "#top_menu_new_game", text: "New game" }
  { key: "#top_menu_load_game", text: "Load game" }
  { key: "#top_menu_save_game", text: "Save game" }
  { key: "#top_menu_exit_game", text: "Exit game" }
  { key: "#top_menu_delete_game", text: "Delete game" }
  { key: "#top_menu_display_settings", text: "Display settings" }
  { key: "#top_menu_sound_settings", text: "Sound settings" }
  { key: "#top_menu_speed_settings", text: "Speed settings" }
  { key: "#top_menu_pyramid_speedup_off", text: "Pyramid Speedup - OFF" }
  { key: "#top_menu_pyramid_speedup_on", text: "Pyramid Speedup - ON" }
  { key: "#top_menu_difficulty", text: "Difficulty" }
  { key: "#top_menu_cities_egyptian", text: "Cities - Egyptian" }
  { key: "#top_menu_cities_classical", text: "Cities - Classical" }
  { key: "#top_menu_popup_messages", text: "Popup Messages" }
  { key: "#top_menu_help_item", text: "Help" }
  { key: "#top_menu_mouse_help_off", text: "Mouse help - OFF" }
  { key: "#top_menu_mouse_help_some", text: "Mouse help - SOME" }
  { key: "#top_menu_mouse_help_full", text: "Mouse help - FULL" }
  { key: "#top_menu_warnings_off", text: "Warnings - OFF" }
  { key: "#top_menu_warnings_on", text: "Warnings - ON" }
  { key: "#top_menu_about", text: "About" }
  { key: "#top_menu_advisor_labor", text: "Overseer of the Workers" }
  { key: "#top_menu_advisor_military", text: "Overseer of the Military" }
  { key: "#top_menu_advisor_imperial", text: "Political Overseer" }
  { key: "#top_menu_advisor_ratings", text: "Ratings Overseer" }
  { key: "#top_menu_advisor_trade", text: "Overseer of Commerce" }
  { key: "#top_menu_advisor_population", text: "Overseer of the Granaries" }
  { key: "#top_menu_advisor_health", text: "Overseer of Public Health" }
  { key: "#top_menu_advisor_education", text: "Overseer of Learning" }
  { key: "#top_menu_advisor_entertainment", text: "Overseer of Diversions" }
  { key: "#top_menu_advisor_religion", text: "Overseer of the Temples" }
  { key: "#top_menu_advisor_financial", text: "Overseer of the Treasury" }
  { key: "#top_menu_advisor_chief", text: "Chief Overseer" }
  { key: "#monthly_autosave_on", text: "Monthly autosave ON" }
  { key: "#monthly_autosave_off", text: "Monthly autosave OFF" }
  { key: "#top_menu_funds_tooltip", text: "Current city funds" }
  { key: "#top_menu_population_tooltip", text: "Current city population" }
  { key: "#top_menu_date_tooltip", text: "The current date!" }
  { key: "#month_jan", text: "Jan" }
  { key: "#month_feb", text: "Feb" }
  { key: "#month_mar", text: "Mar" }
  { key: "#month_apr", text: "Apr" }
  { key: "#month_may", text: "May" }
  { key: "#month_jun", text: "Jun" }
  { key: "#month_jul", text: "Jul" }
  { key: "#month_aug", text: "Aug" }
  { key: "#month_sep", text: "Sep" }
  { key: "#month_oct", text: "Oct" }
  { key: "#month_nov", text: "Nov" }
  { key: "#month_dec", text: "Dec" }
  { key: "#top_menu_debug", text: "Debug" }
  { key: "#top_menu_debug_render", text: "Render" }
  { key: "#top_menu_cheat_console", text: "Cheat console" }
  { key: "#top_menu_properties_on", text: "Properties ON" }
  { key: "#top_menu_properties_off", text: "Properties OFF" }
  { key: "#top_menu_terrain_paint_on", text: "Terrain paint ON" }
  { key: "#top_menu_terrain_paint_off", text: "Terrain paint OFF" }
  { key: "#top_menu_write_video_on", text: "Write Video ON" }
  { key: "#top_menu_write_video_off", text: "Write Video OFF" }
  { key: "#top_menu_buildings_on", text: "Buildings ON" }
  { key: "#top_menu_buildings_off", text: "Buildings OFF" }
  { key: "#top_menu_js_debugger_on", text: "JS debugger ON" }
  { key: "#top_menu_js_debugger_off", text: "JS debugger OFF" }
  { key: "#top_menu_editor_new_map", text: "New map" }
  { key: "#top_menu_editor_load_map", text: "Load map" }
  { key: "#top_menu_editor_save_map", text: "Save map" }
  { key: "#top_menu_editor_exit", text: "Exit builder" }
  { key: "#top_menu_editor_resets", text: "Resets" }
  { key: "#top_menu_editor_clear_herds", text: "Clear Killer Pts." }
  { key: "#top_menu_editor_clear_fish", text: "Clear fish" }
  { key: "#top_menu_editor_clear_invasions", text: "Clear invasions" }
  { key: "#top_menu_editor_empire", text: "Kingdom" }
  { key: "#top_menu_editor_empire_choose", text: "Edit Kingdom" }

  { key: "#sidebar_speed_header", text: "Speed" }
  { key: "#sidebar_flat_buildings", text: "Flat view" }
  { key: "#sidebar_flat_buildings_on", text: "Flat view: ON" }
  { key: "#no_requests", text: "There are no requests outstanding at the moment." }

  // overlay menu categories
  { key: "#overlay_menu_normal", text: "Normal" }
  { key: "#overlay_menu_risks", text: "Risks" }
  { key: "#overlay_menu_water", text: "Water" }
  { key: "#overlay_menu_entertainment", text: "Entertainment" }
  { key: "#overlay_menu_religion", text: "Religion" }
  { key: "#overlay_menu_education", text: "Education" }
  { key: "#overlay_menu_health", text: "Health" }
  { key: "#overlay_menu_administration", text: "Administration" }
  { key: "#overlay_menu_food", text: "Food" }
  { key: "#overlay_menu_other", text: "Other" }

  { key: "#overlay_fire", text: "Fire" }
  { key: "#overlay_damage", text: "Damage" }
  { key: "#overlay_architect_reach", text: "Architect reach" }
  { key: "#overlay_architect_reach_hint", text: "Click an architect post" }
  { key: "#overlay_architect_reach_tile", text: "Within architect patrol range" }
  { key: "#overlay_crime", text: "Crime" }
  { key: "#overlay_entertainment", text: "Entertainment" }
  { key: "#overlay_booth", text: "Booth" }
  { key: "#overlay_bandstand", text: "Bandstand" }
  { key: "#overlay_pavilion", text: "Pavilion" }
  { key: "#overlay_senet_house", text: "Senet house" }
  { key: "#overlay_education", text: "Education" }
  { key: "#overlay_scribal_school", text: "Scribal school" }
  { key: "#overlay_library", text: "Library" }
  { key: "#overlay_academy", text: "Academy" }
  { key: "#overlay_apothecary", text: "Apothecary" }
  { key: "#overlay_dentist", text: "Dentist" }
  { key: "#overlay_physician", text: "Physician" }
  { key: "#overlay_mortuary", text: "Mortuary" }
  { key: "#overlay_tax_income", text: "Tax income" }
  { key: "#overlay_bazaar_access", text: "Bazaar access" }
  { key: "#overlay_desirability", text: "Desirability" }
  { key: "#overlay_fertility", text: "Fertility" }
  { key: "#overlay_magistrate", text: "Magistrate" }
  { key: "#overlay_food_stocks", text: "Food stocks" }
  { key: "#overlay_labor", text: "Labor" }
  { key: "#overlay_labor_access", text: "Labor access" }
  { key: "#overlay_native", text: "Native" }
  { key: "#overlay_problems", text: "Problems" }
  { key: "#overlay_routing", text: "Routing" }
  { key: "#overlay_malaria_risk", text: "Malaria risk" }
  { key: "#overlay_health", text: "Health" }
  { key: "#overlay_criminal", text: "Criminal" }
  { key: "#overlay_osiris", text: "Osiris" }
  { key: "#overlay_ra", text: "Ra" }
  { key: "#overlay_ptah", text: "Ptah" }
  { key: "#overlay_seth", text: "Seth" }
  { key: "#overlay_bast", text: "Bast" }
  { key: "#TR_PALACE_TOOLTIP_UNEMPLOYMENT", text: "Unemployment" }
  { key: "#TR_PALACE_TOOLTIP_CULTURE_RATING", text: "Culture rating" }
  { key: "#TR_PALACE_TOOLTIP_PROSPERITY_RATING", text: "Prosperity rating" }
  { key: "#TR_PALACE_TOOLTIP_MONUMENT_RATING", text: "Monument rating" }
  { key: "#TR_PALACE_TOOLTIP_KINGDOM_RATING", text: "Kingdom rating" }
  { key: "#crete", text: "CRETE" }
  { key: "#cyprus", text: "CYPRUS" }
  { key: "#eastern_africa", text: "EASTERN AFRICA" }
  { key: "#eastern_desert", text: "EASTERN DESERT" }
  { key: "#greece", text: "GREECE" }
  { key: "#libya", text: "LIBYA" }
  { key: "#lower_egypt", text: "LOWER EGYPT" }
  { key: "#delta", text: "DELTA" }
  { key: "#fayuum", text: "FAYUUM" }
  { key: "#nubia", text: "NUBIA" }
  { key: "#palestine", text: "PALESTINE" }
  { key: "#sinai", text: "SINAI" }
  { key: "#syria", text: "SYRIA" }
  { key: "#upper_egypt", text: "UPPER EGYPT" }
  { key: "#western_desert", text: "WESTERN DESERT" }
  { key: "#lebanon", text: "LEBANON" }
  { key: "#canaan", text: "CANAAN" }
  { key:"#must_build_on_explored_land", text:"You can only build on land you have explored" }
  { key:"#TR_CONFIG_FOG_OF_WAR", text:"Enhanced: fog of war (unexplored land is black, unwatched land is dark)" }
]

log_info("akhenaten: hotkey defaults started")

hotkey_defaults {
    mappings : [
        { action: HOTKEY_ARROW_UP, name: "arrow_up", keys: ["Up"] }
        { action: HOTKEY_ARROW_DOWN, name: "arrow_down", keys: ["Down"] }
        { action: HOTKEY_ARROW_LEFT, name: "arrow_left", keys: ["Left"] }
        { action: HOTKEY_ARROW_RIGHT, name: "arrow_right", keys: ["Right"] }
        { action: HOTKEY_TOGGLE_PAUSE, name: "toggle_pause", keys: ["P"], windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_LEGION, HOTKEY_WINDOW_TRANSPORT, HOTKEY_WINDOW_WARSHIP] }
        { action: HOTKEY_TOGGLE_OVERLAY, name: "toggle_overlay", keys: ["Space"], windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_CYCLE_LEGION, name: "cycle_legion", keys: ["L"], windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_INCREASE_GAME_SPEED, name: "increase_game_speed", keys: ["]"], repeat: true, windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_DECREASE_GAME_SPEED, name: "decrease_game_speed", keys: ["["], repeat: true, windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_ROTATE_MAP_LEFT, name: "rotate_map_left", keys: ["PageUp"], windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_ROTATE_MAP_RIGHT, name: "rotate_map_right", keys: ["PageDown"], windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_ROTATE_MAP_NORTH, name: "rotate_map_north", keys: ["Home"], windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_BUILD_VACANT_HOUSE, name: "build_vacant_house", keys: [], building: BUILDING_HOUSE_VACANT_LOT }
        { action: HOTKEY_BUILD_CLEAR_LAND, name: "build_clear_land", keys: [], building: BUILDING_CLEAR_LAND }
        { action: HOTKEY_BUILD_ROAD, name: "build_road", keys: [], building: BUILDING_ROAD }
        { action: HOTKEY_BUILD_PLAZA, name: "build_plaza", keys: [], building: BUILDING_PLAZA }
        { action: HOTKEY_BUILD_GARDENS, name: "build_gardens", keys: [], building: BUILDING_GARDENS }
        { action: HOTKEY_BUILD_FIREHOUSE, name: "build_firehouse", keys: [], building: BUILDING_FIREHOUSE }
        { action: HOTKEY_BUILD_ARCHITECT, name: "build_architect", keys: [], building: BUILDING_ARCHITECT_POST }
        { action: HOTKEY_BUILD_APOTHECARY, name: "build_apothecary", keys: [], building: BUILDING_APOTHECARY }
        { action: HOTKEY_BUILD_GRANARY, name: "build_granary", keys: [], building: BUILDING_GRANARY }
        { action: HOTKEY_BUILD_STORAGE_YARD, name: "build_storage_yard", keys: [], building: BUILDING_STORAGE_YARD }
        { action: HOTKEY_BUILD_BAZAAR, name: "build_bazaar", keys: [], building: BUILDING_BAZAAR }
        { action: HOTKEY_BUILD_WALL, name: "build_wall", keys: [], building: BUILDING_MUD_WALL }
        { action: HOTKEY_BUILD_GATEHOUSE, name: "build_gatehouse", keys: [], building: BUILDING_DECORATIVE_GATEHOUSE }
        { action: HOTKEY_BUILD_WATERLIFT, name: "build_waterlift", keys: [], building: BUILDING_WATER_LIFT }
        { action: HOTKEY_BUILD_CANAL, name: "build_canal", keys: [], building: BUILDING_IRRIGATION_DITCH }
        { action: HOTKEY_BUILD_WATER_SUPPLY, name: "build_water_supply", keys: [], building: BUILDING_WATER_SUPPLY }
        { action: HOTKEY_BUILD_ROADBLOCK, name: "build_roadblock", keys: [], building: BUILDING_ROADBLOCK }
        { action: HOTKEY_COPY_BUILD, name: "copy_build", keys: [] }
        { action: HOTKEY_SHOW_ADVISOR_LABOR, name: "show_advisor_labor", keys: ["`"], advisor: ADVISOR_LABOR, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_ADVISOR_MILITARY, name: "show_advisor_military", keys: ["1", "Kp1"], advisor: ADVISOR_MILITARY, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_ADVISOR_KINGDOME, name: "show_advisor_kingdome", keys: ["2", "Kp2"], advisor: ADVISOR_KINGDOM, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_ADVISOR_RATINGS, name: "show_advisor_ratings", keys: ["3", "Kp3"], advisor: ADVISOR_RATINGS, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_ADVISOR_TRADE, name: "show_advisor_trade", keys: ["4", "Kp4"], advisor: ADVISOR_TRADE, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_ADVISOR_POPULATION, name: "show_advisor_population", keys: ["5", "Kp5"], advisor: ADVISOR_POPULATION, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_ADVISOR_HEALTH, name: "show_advisor_health", keys: ["6", "Kp6"], advisor: ADVISOR_HEALTH, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_ADVISOR_EDUCATION, name: "show_advisor_education", keys: ["7", "Kp7"], advisor: ADVISOR_EDUCATION, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_ADVISOR_ENTERTAINMENT, name: "show_advisor_entertainment", keys: ["8", "Kp8"], advisor: ADVISOR_ENTERTAINMENT, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_ADVISOR_RELIGION, name: "show_advisor_religion", keys: ["9", "Kp9"], advisor: ADVISOR_RELIGION, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_ADVISOR_FINANCIAL, name: "show_advisor_financial", keys: ["0", "Kp0"], advisor: ADVISOR_FINANCIAL, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_ADVISOR_CHIEF, name: "show_advisor_chief", keys: ["-", "Kp-"], advisor: ADVISOR_CHIEF, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_ADVISOR_MONUMENTS, name: "show_advisor_monuments", keys: ["="], advisor: ADVISOR_MONUMENTS, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_ADVISOR_HOUSING, name: "show_advisor_housing", keys: [], advisor: ADVISOR_HOUSING, windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_ADVISORS] }
        { action: HOTKEY_SHOW_OVERLAY_WATER, name: "show_overlay_water", keys: ["W"], overlay: OVERLAY_WATER, windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_SHOW_OVERLAY_FIRE, name: "show_overlay_fire", keys: ["F"], overlay: OVERLAY_FIRE, windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_SHOW_OVERLAY_DAMAGE, name: "show_overlay_damage", keys: ["D"], overlay: OVERLAY_DAMAGE, windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_SHOW_OVERLAY_CRIME, name: "show_overlay_crime", keys: ["C"], overlay: OVERLAY_CRIME, windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_SHOW_OVERLAY_PROBLEMS, name: "show_overlay_problems", keys: ["T"], overlay: OVERLAY_PROBLEMS, windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_SHOW_OVERLAY_TAX_INCOME, name: "show_overlay_tax_income", keys: ["X"], overlay: OVERLAY_TAX_INCOME, windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_SHOW_OVERLAY_MALARIA_RISK, name: "show_overlay_malaria_risk", keys: ["Y"], overlay: OVERLAY_MALARIA_RISK, windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_SHOW_OVERLAY_DISEASE, name: "show_overlay_disease", keys: ["Z"], overlay: OVERLAY_DISEASE, windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_SHOW_OVERLAY_HIDE_CLIFFS, name: "show_overlay_hide_cliffs", keys: ["H"], overlay: OVERLAY_HIDE_CLIFFS, windows: [HOTKEY_WINDOW_CITY] }
        { action: HOTKEY_EDITOR_TOGGLE_BATTLE_INFO, name: "editor_toggle_battle_info", keys: ["Ctrl A"] }
        { action: HOTKEY_LOAD_FILE, name: "load_file", keys: ["Ctrl O"] }
        { action: HOTKEY_SAVE_FILE, name: "save_file", keys: ["Ctrl S"] }
        { action: HOTKEY_QUICKSAVE, name: "quicksave", keys: [] }
        { action: HOTKEY_QUICKLOAD, name: "quickload", keys: [] }
        { action: HOTKEY_ROTATE_BUILDING, name: "rotate_building", keys: ["R"] }
        { action: HOTKEY_CHANGE_BUILDING_VARIANT, name: "change_building_variant", keys: ["Ctrl R"] }
        { action: HOTKEY_GO_TO_BOOKMARK_1, name: "go_to_bookmark_1", keys: ["F1"], windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_LEGION] }
        { action: HOTKEY_GO_TO_BOOKMARK_2, name: "go_to_bookmark_2", keys: ["F2"], windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_LEGION] }
        { action: HOTKEY_GO_TO_BOOKMARK_3, name: "go_to_bookmark_3", keys: ["F3"], windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_LEGION] }
        { action: HOTKEY_GO_TO_BOOKMARK_4, name: "go_to_bookmark_4", keys: ["F4"], windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_LEGION] }
        { action: HOTKEY_SET_BOOKMARK_1, name: "set_bookmark_1", keys: ["Ctrl F1"], windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_LEGION, HOTKEY_WINDOW_TRANSPORT, HOTKEY_WINDOW_WARSHIP] }
        { action: HOTKEY_SET_BOOKMARK_2, name: "set_bookmark_2", keys: ["Ctrl F2"], windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_LEGION, HOTKEY_WINDOW_TRANSPORT, HOTKEY_WINDOW_WARSHIP] }
        { action: HOTKEY_SET_BOOKMARK_3, name: "set_bookmark_3", keys: ["Ctrl F3"], windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_LEGION, HOTKEY_WINDOW_TRANSPORT, HOTKEY_WINDOW_WARSHIP] }
        { action: HOTKEY_SET_BOOKMARK_4, name: "set_bookmark_4", keys: ["Ctrl F4"], windows: [HOTKEY_WINDOW_CITY, HOTKEY_WINDOW_LEGION, HOTKEY_WINDOW_TRANSPORT, HOTKEY_WINDOW_WARSHIP] }
        { action: HOTKEY_CENTER_WINDOW, name: "center_screen", keys: ["F5"] }
        { action: HOTKEY_TOGGLE_FULLSCREEN, name: "toggle_fullscreen_alt", keys: ["F6"] }
        { action: HOTKEY_SAVE_SCREENSHOT, name: "save_screenshot", keys: ["F12"] }
        { action: HOTKEY_SAVE_CITY_SCREENSHOT, name: "save_city_screenshot", keys: ["Ctrl F12"] }
        { action: HOTKEY_TOGGLE_FLAT_BUILDINGS, name: "toggle_flat_buildings", keys: ["Shift F"] }
        { action: HOTKEY_LEGION_CHARGE, name: "legion_charge", keys: ["C"], windows: [HOTKEY_WINDOW_LEGION, HOTKEY_WINDOW_LEGION_INFO] }
        { action: HOTKEY_LEGION_RETURN_TO_FORT, name: "legion_return_to_fort", keys: ["F"], windows: [HOTKEY_WINDOW_LEGION, HOTKEY_WINDOW_LEGION_INFO] }
        { action: HOTKEY_LEGION_HOLD_LOOSE, name: "legion_hold_loose", keys: ["L"], windows: [HOTKEY_WINDOW_LEGION, HOTKEY_WINDOW_LEGION_INFO] }
        { action: HOTKEY_LEGION_MOP_UP, name: "legion_mop_up", keys: ["M"], windows: [HOTKEY_WINDOW_LEGION, HOTKEY_WINDOW_LEGION_INFO] }
        { action: HOTKEY_LEGION_ENGAGE, name: "legion_engage", keys: ["N"], windows: [HOTKEY_WINDOW_LEGION, HOTKEY_WINDOW_LEGION_INFO] }
        { action: HOTKEY_LEGION_TOGGLE_LAYOUT, name: "legion_toggle_layout", keys: ["R"], windows: [HOTKEY_WINDOW_LEGION, HOTKEY_WINDOW_LEGION_INFO] }
        { action: HOTKEY_LEGION_HOLD_TIGHT, name: "legion_hold_tight", keys: ["T"], windows: [HOTKEY_WINDOW_LEGION, HOTKEY_WINDOW_LEGION_INFO] }
        { action: HOTKEY_TRANSPORT_HOLD, name: "transport_hold", keys: ["H"], windows: [HOTKEY_WINDOW_TRANSPORT, HOTKEY_WINDOW_TRANSPORT_INFO] }
        { action: HOTKEY_TRANSPORT_EVADE, name: "transport_evade", keys: ["E"], windows: [HOTKEY_WINDOW_TRANSPORT, HOTKEY_WINDOW_TRANSPORT_INFO] }
        { action: HOTKEY_TRANSPORT_TO_LEGION, name: "transport_to_legion", keys: ["K"], windows: [HOTKEY_WINDOW_TRANSPORT, HOTKEY_WINDOW_TRANSPORT_INFO] }
        { action: HOTKEY_TRANSPORT_REPAIR, name: "transport_repair", keys: ["R"], windows: [HOTKEY_WINDOW_TRANSPORT, HOTKEY_WINDOW_TRANSPORT_INFO] }
        { action: HOTKEY_TRANSPORT_RETURN, name: "transport_return", keys: ["W"], windows: [HOTKEY_WINDOW_TRANSPORT, HOTKEY_WINDOW_TRANSPORT_INFO] }
        { action: HOTKEY_WARSHIP_HOLD, name: "warship_hold", keys: ["H"], windows: [HOTKEY_WINDOW_WARSHIP, HOTKEY_WINDOW_WARSHIP_INFO] }
        { action: HOTKEY_WARSHIP_PATROL, name: "warship_patrol", keys: ["N"], windows: [HOTKEY_WINDOW_WARSHIP, HOTKEY_WINDOW_WARSHIP_INFO] }
        { action: HOTKEY_WARSHIP_HUNT, name: "warship_hunt", keys: ["A"], windows: [HOTKEY_WINDOW_WARSHIP, HOTKEY_WINDOW_WARSHIP_INFO] }
        { action: HOTKEY_WARSHIP_REPAIR, name: "warship_repair", keys: ["R"], windows: [HOTKEY_WINDOW_WARSHIP, HOTKEY_WINDOW_WARSHIP_INFO] }
        { action: HOTKEY_WARSHIP_RETURN, name: "warship_return", keys: ["W"], windows: [HOTKEY_WINDOW_WARSHIP, HOTKEY_WINDOW_WARSHIP_INFO] }
        { action: HOTKEY_DEBUG_RENDER_UP, name: "debug_range2_up", keys: ["Alt PageUp"], repeat: true }
        { action: HOTKEY_DEBUG_RENDER_DOWN, name: "debug_range2_down", keys: ["Alt PageDown"], repeat: true }
    ]
}

log_info("akhenaten: hotkey defaults started")

hotkey_defaults {
    mappings : [
        { action: HOTKEY_ARROW_UP, name: "arrow_up", keys: ["Up"] }
        { action: HOTKEY_ARROW_DOWN, name: "arrow_down", keys: ["Down"] }
        { action: HOTKEY_ARROW_LEFT, name: "arrow_left", keys: ["Left"] }
        { action: HOTKEY_ARROW_RIGHT, name: "arrow_right", keys: ["Right"] }
        { action: HOTKEY_TOGGLE_PAUSE, name: "toggle_pause", keys: ["P"] }
        { action: HOTKEY_TOGGLE_OVERLAY, name: "toggle_overlay", keys: ["Space"] }
        { action: HOTKEY_CYCLE_LEGION, name: "cycle_legion", keys: ["L"] }
        { action: HOTKEY_INCREASE_GAME_SPEED, name: "increase_game_speed", keys: ["]"] }
        { action: HOTKEY_DECREASE_GAME_SPEED, name: "decrease_game_speed", keys: ["["] }
        { action: HOTKEY_ROTATE_MAP_LEFT, name: "rotate_map_left", keys: ["PageUp"] }
        { action: HOTKEY_ROTATE_MAP_RIGHT, name: "rotate_map_right", keys: ["PageDown"] }
        { action: HOTKEY_ROTATE_MAP_NORTH, name: "rotate_map_north", keys: ["Home"] }
        { action: HOTKEY_BUILD_VACANT_HOUSE, name: "build_vacant_house", keys: [] }
        { action: HOTKEY_BUILD_CLEAR_LAND, name: "build_clear_land", keys: [] }
        { action: HOTKEY_BUILD_ROAD, name: "build_road", keys: [] }
        { action: HOTKEY_BUILD_PLAZA, name: "build_plaza", keys: [] }
        { action: HOTKEY_BUILD_GARDENS, name: "build_gardens", keys: [] }
        { action: HOTKEY_BUILD_FIREHOUSE, name: "build_firehouse", keys: [] }
        { action: HOTKEY_BUILD_ARCHITECT, name: "build_architect", keys: [] }
        { action: HOTKEY_BUILD_APOTHECARY, name: "build_apothecary", keys: [] }
        { action: HOTKEY_BUILD_GRANARY, name: "build_granary", keys: [] }
        { action: HOTKEY_BUILD_STORAGE_YARD, name: "build_storage_yard", keys: [] }
        { action: HOTKEY_BUILD_BAZAAR, name: "build_bazaar", keys: [] }
        { action: HOTKEY_BUILD_WALL, name: "build_wall", keys: [] }
        { action: HOTKEY_BUILD_GATEHOUSE, name: "build_gatehouse", keys: [] }
        { action: HOTKEY_BUILD_WATERLIFT, name: "build_waterlift", keys: [] }
        { action: HOTKEY_BUILD_CANAL, name: "build_canal", keys: [] }
        { action: HOTKEY_BUILD_WATER_SUPPLY, name: "build_water_supply", keys: [] }
        { action: HOTKEY_BUILD_ROADBLOCK, name: "build_roadblock", keys: [] }
        { action: HOTKEY_COPY_BUILD, name: "copy_build", keys: [] }
        { action: HOTKEY_SHOW_ADVISOR_LABOR, name: "show_advisor_labor", keys: ["`"] }
        { action: HOTKEY_SHOW_ADVISOR_MILITARY, name: "show_advisor_military", keys: ["1", "Kp1"] }
        { action: HOTKEY_SHOW_ADVISOR_KINGDOME, name: "show_advisor_kingdome", keys: ["2", "Kp2"] }
        { action: HOTKEY_SHOW_ADVISOR_RATINGS, name: "show_advisor_ratings", keys: ["3", "Kp3"] }
        { action: HOTKEY_SHOW_ADVISOR_TRADE, name: "show_advisor_trade", keys: ["4", "Kp4"] }
        { action: HOTKEY_SHOW_ADVISOR_POPULATION, name: "show_advisor_population", keys: ["5", "Kp5"] }
        { action: HOTKEY_SHOW_ADVISOR_HEALTH, name: "show_advisor_health", keys: ["6", "Kp6"] }
        { action: HOTKEY_SHOW_ADVISOR_EDUCATION, name: "show_advisor_education", keys: ["7", "Kp7"] }
        { action: HOTKEY_SHOW_ADVISOR_ENTERTAINMENT, name: "show_advisor_entertainment", keys: ["8", "Kp8"] }
        { action: HOTKEY_SHOW_ADVISOR_RELIGION, name: "show_advisor_religion", keys: ["9", "Kp9"] }
        { action: HOTKEY_SHOW_ADVISOR_FINANCIAL, name: "show_advisor_financial", keys: ["0", "Kp0"] }
        { action: HOTKEY_SHOW_ADVISOR_CHIEF, name: "show_advisor_chief", keys: ["-", "Kp-"] }
        { action: HOTKEY_SHOW_ADVISOR_MONUMENTS, name: "show_advisor_monuments", keys: ["="] }
        { action: HOTKEY_SHOW_ADVISOR_HOUSING, name: "show_advisor_housing", keys: [] }
        { action: HOTKEY_SHOW_OVERLAY_WATER, name: "show_overlay_water", keys: ["W"] }
        { action: HOTKEY_SHOW_OVERLAY_FIRE, name: "show_overlay_fire", keys: ["F"] }
        { action: HOTKEY_SHOW_OVERLAY_DAMAGE, name: "show_overlay_damage", keys: ["D"] }
        { action: HOTKEY_SHOW_OVERLAY_CRIME, name: "show_overlay_crime", keys: ["C"] }
        { action: HOTKEY_SHOW_OVERLAY_PROBLEMS, name: "show_overlay_problems", keys: ["T"] }
        { action: HOTKEY_SHOW_OVERLAY_TAX_INCOME, name: "show_overlay_tax_income", keys: ["X"] }
        { action: HOTKEY_SHOW_OVERLAY_MALARIA_RISK, name: "show_overlay_malaria_risk", keys: ["Y"] }
        { action: HOTKEY_SHOW_OVERLAY_DISEASE, name: "show_overlay_disease", keys: ["Z"] }
        { action: HOTKEY_SHOW_OVERLAY_HIDE_CLIFFS, name: "show_overlay_hide_cliffs", keys: ["H"] }
        { action: HOTKEY_EDITOR_TOGGLE_BATTLE_INFO, name: "editor_toggle_battle_info", keys: ["Ctrl A"] }
        { action: HOTKEY_LOAD_FILE, name: "load_file", keys: ["Ctrl O"] }
        { action: HOTKEY_SAVE_FILE, name: "save_file", keys: ["Ctrl S"] }
        { action: HOTKEY_QUICKSAVE, name: "quicksave", keys: [] }
        { action: HOTKEY_QUICKLOAD, name: "quickload", keys: [] }
        { action: HOTKEY_ROTATE_BUILDING, name: "rotate_building", keys: ["R"] }
        { action: HOTKEY_CHANGE_BUILDING_VARIANT, name: "change_building_variant", keys: ["Ctrl R"] }
        { action: HOTKEY_GO_TO_BOOKMARK_1, name: "go_to_bookmark_1", keys: ["F1"] }
        { action: HOTKEY_GO_TO_BOOKMARK_2, name: "go_to_bookmark_2", keys: ["F2"] }
        { action: HOTKEY_GO_TO_BOOKMARK_3, name: "go_to_bookmark_3", keys: ["F3"] }
        { action: HOTKEY_GO_TO_BOOKMARK_4, name: "go_to_bookmark_4", keys: ["F4"] }
        { action: HOTKEY_SET_BOOKMARK_1, name: "set_bookmark_1", keys: ["Ctrl F1"] }
        { action: HOTKEY_SET_BOOKMARK_2, name: "set_bookmark_2", keys: ["Ctrl F2"] }
        { action: HOTKEY_SET_BOOKMARK_3, name: "set_bookmark_3", keys: ["Ctrl F3"] }
        { action: HOTKEY_SET_BOOKMARK_4, name: "set_bookmark_4", keys: ["Ctrl F4"] }
        { action: HOTKEY_CENTER_WINDOW, name: "center_screen", keys: ["F5"] }
        { action: HOTKEY_TOGGLE_FULLSCREEN, name: "toggle_fullscreen_alt", keys: ["F6"] }
        { action: HOTKEY_SAVE_SCREENSHOT, name: "save_screenshot", keys: ["F12"] }
        { action: HOTKEY_SAVE_CITY_SCREENSHOT, name: "save_city_screenshot", keys: ["Ctrl F12"] }
        { action: HOTKEY_TOGGLE_FLAT_BUILDINGS, name: "toggle_flat_buildings", keys: ["Shift F"] }
        { action: HOTKEY_DEBUG_1_UP, name: "debug_range1_up", keys: ["Ctrl PageUp"] }
        { action: HOTKEY_DEBUG_1_DOWN, name: "debug_range1_down", keys: ["Ctrl PageDown"] }
        { action: HOTKEY_DEBUG_RENDER_UP, name: "debug_range2_up", keys: ["Alt PageUp"] }
        { action: HOTKEY_DEBUG_RENDER_DOWN, name: "debug_range2_down", keys: ["Alt PageDown"] }
    ]
}

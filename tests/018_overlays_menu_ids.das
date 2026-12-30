require tests/integral_test

let OVERLAYS = fixed_array(
    Overlay.grain, Overlay.chickpeas, Overlay.pomegranates, Overlay.figs, Overlay.meat, Overlay.game, Overlay.pottery,
    Overlay.jewelry, Overlay.linen, Overlay.brewery, Overlay.disease, Overlay.infected_housing, Overlay.malaria,
    Overlay.water_crossings, Overlay.empty_housing, Overlay.irrigation, Overlay.flood_basin, Overlay.city_defenses,
    Overlay.hide_cliffs, Overlay.malaria_risk, Overlay.problems, Overlay.couthouse
)

let KEY_NONE = 0
let KEY_H = 8
let KEY_Y = 25
let KEY_Z = 26

let POTTERY_SLOT = 0

struct Stock {
    amount : int
    height : int
    tooltip : string
}

let STOCKS = fixed_array(
    Stock(amount = 0, height = -1, tooltip = "#pottery_stocks_none"),
    Stock(amount = 30, height = 3, tooltip = "#pottery_stocks_low"),
    Stock(amount = 70, height = 7, tooltip = "#pottery_stocks_medium"),
    Stock(amount = 71, height = 7, tooltip = "#pottery_stocks_high"),
    Stock(amount = 99, height = 9, tooltip = "#pottery_stocks_high"),
    Stock(amount = 100, height = 10, tooltip = "#pottery_stocks_high"),
    Stock(amount = 250, height = 10, tooltip = "#pottery_stocks_high")
)

function check_titles() {
    for (overlay in OVERLAYS) {
        city_set_current_overlay(overlay)
        check_equal(city_get_current_overlay(), overlay, "the overlay that is shown")
        check(!empty(city_get_overlay_title(int(overlay))), "{overlay} has a title")
        test_pump_frames(1)
    }
    city_set_current_overlay(Overlay.none)
}

function check_default_key(action : HotkeyAction; key : int) {
    let keys = hotkey_keys(action, true)
    check_equal(keys.x, key, "the default key of {action}")
    if (key != KEY_NONE) {
        check_equal(keys.y, 0, "the default modifiers of {action}")
    }
}

function check_pottery_column() {
    let house = create_building(BuildingType.house_crude_hut)
    test_house_set_population(house, 20)
    for (stock in STOCKS) {
        test_house_set_good(house, POTTERY_SLOT, stock.amount)
        check_equal(building_at(house).house_good(POTTERY_SLOT), stock.amount, "the pottery of the house")
        check_equal(test_overlay_column_height(int(Overlay.pottery), house), stock.height, "the column of {stock.amount}")
        check_equal(test_overlay_tooltip(int(Overlay.pottery), house), loc(stock.tooltip), "the tooltip of {stock.amount}")
    }
}

[export]
function run_test() {
    test_ensure_city_session()
    check_titles()
    check_default_key(HotkeyAction.show_overlay_malaria_risk, KEY_Y)
    check_default_key(HotkeyAction.show_overlay_disease, KEY_Z)
    check_default_key(HotkeyAction.show_overlay_hide_cliffs, KEY_H)
    check_default_key(HotkeyAction.build_vacant_house, KEY_NONE)
    check_default_key(HotkeyAction.build_plaza, KEY_NONE)
    check_pottery_column()
}

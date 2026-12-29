require tests/integral_test

// OG window/advisor/population.c draw_migration_panel: "food for about N people" and the outlook text
// (group 55: 36/39/42/45/48/51 by food supply%*100/pop over 70/85/95/110/150, +1 shrinking, +2 growing).

function check_outlook(percentage, migration, people, text : int; what : string) {
    test_advisor_state_clear()
    test_advisor_state_set("population", people)
    test_advisor_state_set("migration_percentage", migration)
    test_advisor_state_set("food_supply_percentage", percentage)
    check_equal(food_supply_percentage(), percentage, "food for people, {what}")
    check_equal(food_supply_text(), text, "the outlook, {what}")
}

[export]
function run_test() {
    test_ensure_city_session()
    check_outlook(151, 0, 100, 51, "plenty")
    check_outlook(151, -5, 100, 52, "plenty, shrinking")
    check_outlook(151, 5, 100, 53, "plenty, growing")
    check_outlook(111, 0, 100, 48, "enough")
    check_outlook(96, 0, 100, 45, "just enough")
    check_outlook(86, 0, 100, 42, "a little short")
    check_outlook(71, 0, 100, 39, "short")
    check_outlook(70, 0, 100, 36, "far short")
    check_outlook(500, 0, 0, 36, "no people")
    test_advisor_state_clear()

    show_advisor(Advisor.population)
    check_not_equal(test_window_list_draw_text("advisor_population_window", "info_lines_list", 0), "", "the food line")
    ui_window_city_show()
}

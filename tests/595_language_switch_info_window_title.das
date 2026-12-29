require tests/integral_test

// The labels of the building info windows are translated when the window configs load; a language switch
// must reload them too, otherwise the title of the previous language stays.

function check_title(language : string; granary : int) : string {
    game_language_set_current(language)
    test_pump_frames(5)
    let want = loc("#granary_info_title")
    check_not_equal(want, "", "the granary title of {language}")
    with_info_window(granary) {
        check_equal(test_info_ui_text("title"), want, "the title of the window in {language}")
    }
    return want
}

[export]
function run_test() {
    let language = game_language_current()
    test_ensure_city_session()
    let granary = create_building(BuildingType.granary)

    let english = check_title("en", granary)
    let hungarian = check_title("hu", granary)
    check_not_equal(hungarian, english, "the Hungarian title")

    game_language_set_current(language != "" ? language : "en")
    test_pump_frames(2)
}

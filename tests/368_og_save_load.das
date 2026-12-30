require tests/integral_test
require daslib/strings_boost

let ROSTJA = "og_saves/m018_rostja_v160.sav"
let ROSTJA_SUMMARY = "160,18490,4100,679,341"
let OLD_SAVES = "/og_saves/v147_"
let WRONG_VERSION = "error:save version"
let ROUND_TRIP = "368_og_roundtrip.svx"
let FIELDS = fixed_array("treasury", "population", "buildings in use")
let FIGURES = 4

function check_city(path, saved : string) {
    let want <- split(saved, ",")
    let got <- split(test_city_og_summary(), ",")
    for (field, i in FIELDS, count(1)) {
        check_equal(got[i], want[i], "{field} of {path}")
    }
    check_equal(got[FIGURES], "0", "figures of {path}, none are converted yet")
}

function check_save(path : string) {
    let saved = test_og_read_summary(path)
    let refused = starts_with(saved, WRONG_VERSION)
    check(refused || find(path, OLD_SAVES) < 0, "a save before Cleopatra is refused, {path}: {saved}")
    if (refused) {
        return
    }
    if (!check(!starts_with(saved, "error:"), "{path} is read: {saved}") || !check(test_og_load(path), "{path} is loaded")) {
        return
    }
    check_city(path, saved)
    if (find(path, ROSTJA) >= 0) {
        check_equal(saved, ROSTJA_SUMMARY, "the summary of {path}")
    }
    test_save_roundtrip(ROUND_TRIP)
    check_equal(test_save_roundtrip(ROUND_TRIP), "", "the chunks of {path} that differ after the second load")
}

[export]
function run_test() {
    check_equal(test_og_reader_synthetic(), "", "the errors of the reader")
    let paths = test_og_save_files()
    check(find(paths, ROSTJA) >= 0, "the save of Rostja is there")
    check(find(paths, OLD_SAVES) >= 0, "a save before Cleopatra is there")
    for (path in split(paths, "|")) {
        check_save(path)
    }
}

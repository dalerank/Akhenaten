require tests/integral_test

let TITLES = fixed_array(
    "Nubt", "Thinis", "Perwadjyt", "Nekhen", "Men-nefer", "Timna", "Behdet", "Abedju", "Selima", "Abu", "Saqqara"
)

[export]
function run_test() {
    for (title, id in TITLES, count()) {
        check_equal(mission_title(id), title, "the title of the mission {id}")
    }
}

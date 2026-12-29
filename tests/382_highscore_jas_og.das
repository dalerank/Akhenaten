require tests/integral_test
require strings

// OG high scores (window/high_scores.c highscore_record_mission / highscore_set_entry): a campaign victory writes
// highscore.jas, 100 records of 76 bytes, when the mission has no record or the record is beaten. The file goes to
// the user directory and reads back into the records window. Also the OG score formula (city_victory_score).

// The last slot: no campaign mission uses it, so a highscore.jas of an installed game cannot hold it.
let MISSION = 99
let RECORDS = 100
let RECORD_SIZE = 76

enum Offset {
    score = 0
    mission = 4
    culture = 40
    population = 52
    treasury = 56
    months = 60
    difficulty = 64
    monuments = 68
    used = 72
}

enum Result {
    new_record = 1
    own_kept = 2
    own_beaten = 3
    other_kept = 4
    other_beaten = 5
}

function check_field(field : Offset; want : int) {
    let got = test_file_read_i32(highscores_path(), MISSION * RECORD_SIZE + int(field))
    check_equal(got, want, "{field} of the record in the file")
}

function check_record(player : string; score : int; want : Result; kept_score : int) {
    set_city_kingdome_player_name(player)
    let got = highscores_record_mission(MISSION, 30, score, 0)
    check_equal(got, int(want), "the result of {player} with {score}")
    check_field(Offset.score, kept_score)
    if (want == Result.other_kept || want == Result.other_beaten) {
        check_equal(highscores_previous_name(), "Ramses", "the previous player before {player} with {score}")
    }
}

function check_record_window(player : string; score, months, monuments : int) {
    highscores_load()
    var found = 0
    for (rank in range(highscores_count())) {
        if (highscore_mission(rank) == MISSION) {
            found++
            check_equal(highscore_player_name(rank), player, "the player read back")
            check_equal(highscore_score(rank), score, "the score read back")
            check_equal(highscore_months(rank), months, "the months read back")
            check_equal(highscore_monuments(rank), monuments, "the monuments read back")
        }
    }
    check_equal(found, 1, "records of the mission")
}

function og_score(months, monument_weight : int) : int {
    let time = double(months)
    let weight = double(monument_weight)
    let ratings = double(city().kingdom_rating + city().prosperity_rating + city().culture_rating)
    let monuments = (weight / (time * time * 0.00015625lf)) * (weight * 20.0lf)
    let people = ratings * (double(city_population()) * 0.002lf)
    let funds = double(city_finance_treasury()) / (time * 0.03333333333333333lf)
    return int((monuments + people + funds) * ((double(game_difficulty()) + 1.0lf) * 0.3333333333333333lf))
}

[export]
function run_test() {
    test_ensure_city_session()
    let own_name = string(city_kingdome_player_name())
    let path = string(highscores_path())
    let user_dir = replace(string(test_user_dir()), "\\", "/")
    let folder = ends_with(user_dir, "/") ? user_dir : "{user_dir}/"
    check_equal(path, "{folder}highscore.jas", "the file")

    test_file_remove(path)
    set_city_kingdome_player_name("Ramses")
    check_equal(highscores_record_mission(MISSION, 24, 1234, 1), int(Result.new_record), "the first record")
    check_equal(test_file_size(path), RECORDS * RECORD_SIZE, "the size of the file")
    check_field(Offset.score, 1234)
    check_field(Offset.mission, MISSION)
    check_field(Offset.culture, city().culture_rating)
    check_field(Offset.population, city_population())
    check_field(Offset.treasury, city_finance_treasury())
    check_field(Offset.months, 24)
    check_field(Offset.difficulty, game_difficulty())
    check_field(Offset.monuments, 1)
    check_field(Offset.used, 1)

    check_record("ramses", 1000, Result.own_kept, 1234)
    check_record("Ramses", 2000, Result.own_beaten, 2000)
    check_record("Hatshepsut", 1500, Result.other_kept, 2000)
    check_record("Hatshepsut", 3000, Result.other_beaten, 3000)
    check_record_window("Hatshepsut", 3000, 30, 0)

    check_equal(city_score(40, 9), og_score(40, 9), "the score of 40 months and monuments of 9")

    set_city_kingdome_player_name(own_name)
    test_file_remove(path)
    highscores_load()
}

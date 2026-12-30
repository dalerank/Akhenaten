require tests/integral_test

let SAVINGS = 1234

struct NextMission {
    id : int
    carried : int
    rank : int
}

let MISSIONS = fixed_array(NextMission(id = 48, carried = SAVINGS, rank = 5), NextMission(id = 41, carried = 0, rank = 6))

[export]
function run_test() {
    for (mission in MISSIONS) {
        set_city_kingdome_campaign_carry_personal_savings(mission.carried)
        game_load_mission(mission.id, 1)
        test_pump_frames(2)
        check_equal(city_kingdome_personal_savings(), mission.carried, "the savings in the mission {mission.id}")
        check_equal(city_kingdome_player_rank(), mission.rank, "the rank in the mission {mission.id}")
        if (mission.carried != 0) {
            check_equal(int(city_kingdome_salary_rank()), mission.rank, "the salary rank in the mission {mission.id}")
        }
    }
}

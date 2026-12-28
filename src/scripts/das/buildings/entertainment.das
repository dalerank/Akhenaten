module entertainment

require service public

struct Entertainment : ServiceBuilding {
    function conservatories_help() : bool {
        return game_feature("gameplay_conservatory_helps_dance_school")
    }
}

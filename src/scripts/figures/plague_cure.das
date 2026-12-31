module plague_cure

let plague_complexes = fixed_array(
    BuildingType.temple_complex_osiris, BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah,
    BuildingType.temple_complex_seth, BuildingType.temple_complex_bast
)

function bast_complex_has_altar() : bool {
    for (complex in plague_complexes) {
        if (temple_complex_id(complex) != 0) {
            return complex == BuildingType.temple_complex_bast && temple_complex_has_altar(complex)
        }
    }
    return false
}

function cures_plague(var healer : Figure) : bool {
    let kind = healer.figure_type
    return (kind == FigureType.herbalist
        || kind == FigureType.priest && healer.home_god == int(God.god_bast) && bast_complex_has_altar())
}

function cure_carrier(var carrier, healer : Figure) : bool {
    if (carrier.figure_type != FigureType.plagued_citizen || !cures_plague(healer)) {
        return false
    }
    carrier.poof()
    return true
}

[script_call]
function cure_on_meeting(walker_id, opponent_id : int) : bool {
    var walker & = unsafe(figure_record(walker_id))
    var opponent & = unsafe(figure_record(opponent_id))
    return cure_carrier(opponent, walker) || cure_carrier(walker, opponent)
}

function cure_plagued_at(tile : Tile) {
    var id = figure_id(tile)
    while (id > 0) {
        let walker = figure_view(id)
        if (walker.figure_type == FigureType.plagued_citizen && walker.alive) {
            figure_record(id).poof()
        }
        id = walker.next_on_tile
    }
}

function cure_plagued_nearby(healer : Figure; radius : int) {
    if (!game_feature.gameplay_change_plagued_citizen_remake) {
        return
    }
    for (y in range(-radius, radius + 1)) {
        for (x in range(-radius, radius + 1)) {
            cure_plagued_at(Tile(healer.tile.x + x, healer.tile.y + y))
        }
    }
}

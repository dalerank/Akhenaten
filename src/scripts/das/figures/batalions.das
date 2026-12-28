module batalions

enum Recruits {
    none = 0
    archers = 1
    infantry = 2
    charioteers = 3
}

function operator . recruits(m : Formation) : Recruits {
    return unsafe(reinterpret<Recruits>(int(m.recruit_type)))
}

function each_batalion(blk : block<(m : Formation) : void>) {
    var id = next_formation(0)
    while (id != 0) {
        let m & = unsafe(get_formation(id))
        if (m.own_batalion) {
            invoke(blk, m)
        }
        id = next_formation(id)
    }
}

function count_soldiers(m : Formation) : int {
    var soldiers = 0
    for (place in 0..FORMATION_FIGURES) {
        let id = m.figure_at_place(place)
        if (id == 0) {
            break
        }
        let f = figure_at(id)
        if (f != null && f.figure_type != FigureType.standard_bearer) {
            soldiers++
        }
    }
    return soldiers
}

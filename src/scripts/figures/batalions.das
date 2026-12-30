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

function recruits_needed() : bool {
    var needed = false
    each_batalion($(m : Formation) {
        needed ||= m.recruits != Recruits.none
    })
    return needed
}

module random_streams shared public

function lfsr_next(seed : int) : int {
    var bits = seed
    for (_ in range(31)) {
        let feedback = ((bits & 16) >> 4) ^ (bits & 1)
        bits = bits >> 1 | feedback << 30
    }
    return bits
}

function crt_next(state : int) : int {
    return int((uint(state) * 214013u + 2531011u) & 0x7fffffffu)
}

function crt_advance(state, draws : int) : int {
    var last = state
    for (_ in range(draws)) {
        last = crt_next(last)
    }
    return last
}

function crt_number(state : int) : int {
    return state >> 16
}

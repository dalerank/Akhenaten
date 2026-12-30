module plague_random

function random_15bit() : int {
    random_next()
    return random_short() & 0x7fff
}

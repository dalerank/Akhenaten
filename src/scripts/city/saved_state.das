module saved_state

function add_saved_state(section : string; t : type<auto(TT)>) {
    concept_assert(typeinfo is_raw(type<TT>), "saved state is written as raw bytes: numbers and structs of numbers only")
    let initial = TT()
    add_saved_state(section, unsafe(addr(initial)), typeinfo sizeof(type<TT>))
}

function saved_state(section : string; t : type<auto(TT)>) : TT -const? {
    return unsafe(reinterpret<TT -const?>(saved_state_bytes(section, typeinfo sizeof(type<TT>))))
}

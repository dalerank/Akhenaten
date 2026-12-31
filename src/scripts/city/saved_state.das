module saved_state

function add_saved_state(section : string; t : type<auto(TT)>) {
    concept_assert(typeinfo is_raw(type<TT>), "saved state is written as raw bytes: numbers and structs of numbers only")
    let initial = TT()
    add_saved_state(section, unsafe(addr(initial)), typeinfo sizeof(type<TT>))
}

function saved_state(section : string; t : type<auto(TT)>) : TT -const? {
    return unsafe(reinterpret<TT -const?>(saved_state_bytes(section, typeinfo sizeof(type<TT>))))
}

function add_kept_state(name : string; t : type<auto(TT)>) {
    concept_assert(typeinfo is_raw(type<TT>), "kept state is copied as raw bytes: numbers and structs of numbers only")
    let initial = TT()
    add_kept_state(name, unsafe(addr(initial)), typeinfo sizeof(type<TT>))
}

function kept_state(name : string; t : type<auto(TT)>) : TT -const? {
    return unsafe(reinterpret<TT -const?>(kept_state_bytes(name, typeinfo sizeof(type<TT>))))
}

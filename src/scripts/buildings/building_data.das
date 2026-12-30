module building_data

function data(var b : Building; t : type<auto(TT)>) : TT -const? {
    concept_assert(typeinfo is_raw(type<TT>), "building data is saved as raw bytes: numbers and structs of numbers only")
    concept_assert(typeinfo sizeof(type<TT>) <= BUILDING_DATA_SIZE, "building data does not fit into the building record")
    return unsafe(reinterpret<TT -const?>(b.runtime_data()))
}
